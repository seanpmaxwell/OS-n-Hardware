# Creating an Xubuntu VM in QEMU

Install Xubuntu (Intel/AMD version) into a virtual PC on a Mac with an Apple chip, using QEMU from the terminal. No `sudo` is needed except to install QEMU, and for the optional real thumb drive in the bonus section.

> **Expect it to be slow.** An Apple chip can't run Intel instructions, so QEMU *translates* every one of them into Apple-chip instructions as it goes. The VM runs roughly **5–20× slower** than a real PC, and the installer takes **30–90 minutes**.

**What you end up with:** one file, `xubuntu.qcow2` (about 10 GB), that holds the whole installed Xubuntu, plus a checkpoint inside it that lets you reset to a fresh install at any time.

---

## 1. Install QEMU

```bash
brew install qemu
```

Check it worked:

```bash
qemu-system-x86_64 --version
```

You should see `QEMU emulator version …`.

## 2. Make a work folder

Everything for the VM lives here, so it's easy to delete later.

```bash
mkdir -p ~/xubuntu-vm && cd ~/xubuntu-vm
```

**Run every command below from this folder.** The QEMU commands refer to files by name only, so QEMU looks for them in the folder your terminal is in.

## 3. Download Xubuntu and check it

Use the **amd64** desktop ISO (amd64 = Intel/AMD PCs). An `arm64` ISO would run faster on a Mac but can't run Intel-only programs.

```bash
curl -fLO https://cdimage.ubuntu.com/xubuntu/releases/26.10/release/xubuntu-26.10-desktop-amd64.iso
```

```bash
curl -fL -o SHA256SUMS https://cdimage.ubuntu.com/xubuntu/releases/26.10/release/SHA256SUMS
```

```bash
shasum -a 256 -c SHA256SUMS --ignore-missing
```

You should see `xubuntu-26.10-desktop-amd64.iso: OK`. If it says `FAILED`, the download is damaged: delete it and download again.

If you already downloaded the ISO elsewhere, copy it into this folder instead of downloading it again (`cp ~/Downloads/xubuntu-26.10-desktop-amd64.iso .`), then run the two checksum commands.

## 4. Create the virtual hard disk

```bash
qemu-img create -f qcow2 xubuntu.qcow2 30G
```

You should see `Formatting 'xubuntu.qcow2' …`. The 30 GB is the most the disk can grow to; the file starts tiny and ends up around 10 GB after the install.

## 5. Start the virtual PC from the installer

Paste this as one command. Each `\` continues it onto the next line, so it must be the **last character on its line**: a space after a `\` breaks the command.

```bash
qemu-system-x86_64 -machine q35 -accel tcg,thread=multi -cpu max -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -cdrom xubuntu-26.10-desktop-amd64.iso -boot d \
  -device virtio-vga,xres=1280,yres=1024 -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci
```

| Part | What it does |
|---|---|
| `-machine q35` | A modern PC chipset. |
| `-accel tcg,thread=multi` | Translate Intel instructions in software, giving each virtual core its own Mac core. |
| `-cpu max` | Imitate a modern Intel CPU. Recent Ubuntu won't start on QEMU's basic default CPU. |
| `-smp 4 -m 6144` | 4 processor cores, 6 GB of memory. |
| `-drive file=xubuntu.qcow2,…` | The virtual hard disk from step 4. |
| `-cdrom … -boot d` | Put the ISO in the virtual CD drive and start from it. |
| `-device virtio-vga,xres=1280,yres=1024` | Graphics card, with a starting screen size of 1280×1024. Change the numbers to suit your Mac's screen, e.g. `xres=1600,yres=900`. |
| `-device qemu-xhci -device usb-tablet` | USB, and a mouse that moves smoothly between your Mac and the window. |
| `-nic user,model=virtio-net-pci` | Internet access through your Mac. |

A QEMU window opens. It's black for a few minutes, then shows the Xubuntu desktop. Your terminal stays busy until the window closes.

There's no firmware file to name: QEMU's default PC firmware (BIOS) comes with Homebrew's QEMU and is found automatically.

## 6. Install Xubuntu

1. The ISO starts a live **"Try Xubuntu"** desktop by itself. Nothing is installed yet. Everything you do here lives in RAM and disappears.
2. **Double-click "Install Xubuntu 26.10"** on the desktop. It can take a minute or two to open.
3. In the installer:
   - Choose **interactive installation** if it asks.
   - Choose **"Erase disk and install Xubuntu"**. This only erases the empty virtual disk from step 4; the VM can't see your Mac's disk.
   - Disk encryption: your choice (off is fine for a test VM).
   - Third-party software: leave unticked unless you need it.
   - Your account: any name, and a password you don't use anywhere else.
4. Wait. This is the slow part.

**If the installer's buttons are still cut off** (for example, because you lowered `xres`/`yres`): click the round blue Xubuntu menu at the top left → **Settings → Display**, pick a bigger **Resolution**, click **Apply**, then **Keep this configuration**. Dragging the QEMU window's corner doesn't reliably resize the VM's screen on a Mac. *View → Zoom To Fit* in QEMU's menu bar only scales the picture up; it doesn't give the installer more room.

**Mouse stuck in the window?** Press **Ctrl+Option+G**.

## 7. Shut down after the install

When the installer says **"Installation complete"**:

- Xubuntu menu → orange button at its top right → **Shut Down**, or simply close the QEMU window. The install is already saved.
- If it asks you to remove the installation medium and press Enter, and then fills the screen with errors like `I/O error, dev sr0` and `SQUASHFS error`: **that's harmless.** The CD was ejected while the live desktop was still running from it. Close the QEMU window.

Don't let it restart into the installer: the next start uses a different command (step 9).

## 8. Save a "fresh install" checkpoint

With the QEMU window **closed**:

```bash
qemu-img snapshot -c fresh-install xubuntu.qcow2 && qemu-img snapshot -l xubuntu.qcow2
```

You should see a table with one row, `fresh-install`.

- **`VM_SIZE` shows `0 B`. That's correct.** That column is the size of saved *memory*, which only exists for checkpoints taken while the VM is running. This one saves only the disk.
- **There's no separate snapshot file.** The checkpoint is stored inside `xubuntu.qcow2`. Copying the file copies the checkpoint; deleting it deletes the checkpoint.
- The file grows as you use the VM, because it keeps the old versions of anything that changes.

**To reset the VM to a fresh install** (QEMU closed):

```bash
qemu-img snapshot -a fresh-install xubuntu.qcow2
```

### Optional: back up the VM to an external drive

Useful if you want a copy that survives the Mac's copy being deleted. First check the drive's format and free space:

```bash
diskutil info /Volumes/YOUR-DRIVE | grep -E "File System Personality|Container Free Space|Volume Free Space"; ls -lh xubuntu.qcow2
```

APFS, exFAT or Mac OS Extended are fine. **FAT32 won't work**: it can't hold files over 4 GB. With QEMU closed:

```bash
qemu-img convert -p -O qcow2 xubuntu.qcow2 /Volumes/YOUR-DRIVE/xubuntu-fresh-install.qcow2
```

```bash
qemu-img check /Volumes/YOUR-DRIVE/xubuntu-fresh-install.qcow2
```

You should see `No errors were found on the image.` To restore it later, run the same `convert` command with the two paths swapped. Keep running the VM from the copy on your Mac, not from the external drive.

## 9. Start your installed Xubuntu

The same command as step 5, without the ISO, and with clipboard sharing added (the last three lines):

```bash
qemu-system-x86_64 -machine q35 -accel tcg,thread=multi -cpu max -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-vga,xres=1280,yres=1024 -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

Log in with the account you created. If you want a different screen size, change `xres`/`yres`, or set it in **Settings → Display**.

### Clipboard sharing

The last three lines connect the VM's clipboard to your Mac's: copy in one, paste in the other. They add a small helper channel to the VM, which Xubuntu's clipboard helper (`spice-vdagent`) talks to. If copy and paste don't work between the two, install the helper in a VM terminal, then restart the VM:

```bash
sudo apt install spice-vdagent
```

> **Warning: clipboard sharing breaks the wall between the VM and your Mac.** Anything you copy in either one, passwords included, lands in the other's clipboard. On the Mac side, that means it can also reach clipboard history apps and, with Universal Clipboard, your other Apple devices. Leave out the last three lines when you don't need it, and **always** leave them out when the VM is for testing something you don't trust, or for checking that data doesn't leak out of the VM.

Always shut down from inside Xubuntu (menu → Shut Down) rather than closing the window, the same as you would with a real PC.

## Troubleshooting

| Problem | Fix |
|---|---|
| `Could not open 'xubuntu.qcow2'` | You're not in the work folder. Run `cd ~/xubuntu-vm` first, or give the full path in `file=`. |
| Black screen for a long time | Normal under emulation. Give it 5 minutes. |
| Installer stuck on one step for 20+ minutes | Close the window, run step 4's command again to start with a fresh empty disk, and repeat step 5. Try `-m 8192` if your Mac has 16 GB or more. |
| Mouse trapped in the window | **Ctrl+Option+G**. |
| VM starts the installer again after the install | You used step 5's command. Use step 9's. |
| `hdiutil` or `qemu-img` prints a "deprecated" warning | Only a warning; check that the command's result is there. |
| `command not found` for a line starting with `-nic`, `-drive` etc. | A `\` at the end of the line before it is followed by a space. Delete the space so `\` is the last character. |
| Copy and paste don't work between the VM and the Mac | Install `spice-vdagent` in the VM (see [Clipboard sharing](#clipboard-sharing)) and restart it. |

---

## Bonus: Booting your VM so that it can read External Thumb Drives

QEMU can present a drive to the VM as a USB stick, which Xubuntu mounts under `/media/<your-user>/<drive-name>` just like on a real PC. There are two ways:

- **A. A disk image file that acts as a thumb drive.** No `sudo`, and there's no risk to real drives. Best for testing.
- **B. A real thumb drive plugged into your Mac.** Needs one `sudo` command, and care.

Either way, the drive has to be added when the VM starts, so **shut the VM down first**.

### A. A disk image file as a thumb drive

Run from your work folder on the Mac.

**1. Create an empty 2 GB exFAT image and open it on the Mac.** Change `-fs ExFAT` to `-fs "MS-DOS FAT32"` for FAT32.

```bash
hdiutil create -size 2g -fs ExFAT -volname TESTSTICK -layout MBRSPUD test-stick.dmg && hdiutil attach test-stick.dmg
```

**2. Copy files onto it**, then remove the hidden `._` files macOS leaves on exFAT/FAT drives:

```bash
rsync -rt --exclude=.DS_Store /path/to/your/files/ /Volumes/TESTSTICK/ && dot_clean -m /Volumes/TESTSTICK
```

**3. Close it on the Mac and convert it to a raw disk QEMU can use:**

```bash
hdiutil detach /Volumes/TESTSTICK && hdiutil convert test-stick.dmg -format UDTO -o test-stick && rm test-stick.dmg
```

You'll get `test-stick.cdr` (about 2 GB). The "deprecated" warning is harmless; check the file exists with `ls -lh test-stick.*`.

**4. Start the VM with the image plugged in.** It's step 9's command plus the two `stick` lines. Leave out the last three lines if you don't want clipboard sharing (see the [warning](#clipboard-sharing)).

```bash
qemu-system-x86_64 -machine q35 -accel tcg,thread=multi -cpu max -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-vga,xres=1280,yres=1024 -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -drive file=test-stick.cdr,format=raw,if=none,id=stick \
  -device usb-storage,drive=stick,removable=on \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

`removable=on` makes Xubuntu treat it as a USB stick rather than a hard drive, so it gets automounted the way a real stick would.

To get files back out of it on the Mac later, with the VM shut down: `hdiutil attach test-stick.cdr`.

### B. A real thumb drive

> **Read this first.** You're giving QEMU direct access to a physical disk. Picking the wrong disk number can damage another drive, including your Mac's. Double-check the number at every step, and start **read-only**.

**1. Plug in the thumb drive and find its disk number.**

```bash
diskutil list external
```

Find your drive by its size and name, e.g. `/dev/disk4`. The number (`4` here) is what you need. Your Mac's internal disk is never listed under `external`. If macOS says the disk "is not readable" (normal for Linux-formatted drives), click **Ignore**, never **Initialize**.

**2. Unmount it on the Mac** (don't eject it). The Mac and the VM must never use it at the same time.

```bash
diskutil unmountDisk /dev/disk4
```

**3. Let your account use the raw drive.** By default only the system can open raw disks. This hands that one drive to you until it's unplugged, so QEMU itself doesn't need `sudo`:

```bash
sudo chown "$USER" /dev/rdisk4
```

(`rdisk4` is the faster "raw" name for the same `disk4`.)

**4. Start the VM with the drive attached, read-only.** As in option A, leave out the last three lines if you don't want clipboard sharing.

```bash
qemu-system-x86_64 -machine q35 -accel tcg,thread=multi -cpu max -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-vga,xres=1280,yres=1024 -device qemu-xhci -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -drive file=/dev/rdisk4,format=raw,if=none,id=thumb,readonly=on \
  -device usb-storage,drive=thumb,removable=on \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

In the VM, the drive shows up in the File Manager and under `/media/<your-user>/`.

**To let the VM write to the drive,** remove `,readonly=on`. Back up the drive first, and always shut the VM down from inside Xubuntu before unplugging anything: pulling the drive or closing the QEMU window mid-write can corrupt it.

**5. When you're done:** shut down the VM, then eject the drive on the Mac:

```bash
diskutil eject /dev/disk4
```

The ownership change from step 3 is undone automatically when the drive is unplugged. Next time, start again from step 1: the disk number can change between plug-ins.

**If something goes wrong:**

| Problem | Fix |
|---|---|
| `Resource busy` | macOS re-mounted the drive. Run step 2 again. |
| `Permission denied` on `/dev/rdisk4` | Run step 3 again (it resets each time the drive is plugged in), and check the number. |
| Drive doesn't appear in Xubuntu | Open the File Manager and click it on the left, or run `lsblk` in a VM terminal to see if it's detected. |
| macOS shows "disk not readable" afterwards | Normal for Linux formats like ext4. Click **Ignore**. |
