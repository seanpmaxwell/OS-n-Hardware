# Creating an Xubuntu VM in QEMU on macOS

QEMU is fast only when the guest OS matches your Mac's CPU architecture. In that case macOS's Hypervisor framework (`hvf`) runs the guest at near-native speed. If they don't match, QEMU falls back to software emulation (`tcg`), which is 5-20x slower, and typing lags by a second or more.

| Your Mac | Guest to install | Accelerator | Speed |
|---|---|---|---|
| Intel (or AMD Hackintosh) | x86-64 Xubuntu (amd64) | `hvf` | Near-native |
| Apple silicon (M1 and later) | ARM64 Ubuntu/Xubuntu (arm64) | `hvf` | Near-native |

Check which Mac you have:

```bash
uname -m
```

`x86_64` means follow [Intel/AMD](#1-intelamd). `arm64` means follow [Apple silicon](#2-apple-silicon).

## Table of contents

1. [Intel/AMD](#1-intelamd)
2. [Apple silicon](#2-apple-silicon)
3. [Sharing files and folders](#3-sharing-files-and-folders)
4. [Connecting external media (e.g. thumb drive)](#4-connecting-external-media-eg-thumb-drive)
5. [Troubleshooting](#5-troubleshooting)

<p align="center">· · ·</p>

## 1. Intel/AMD

### Step 1: Install QEMU

```bash
brew install qemu
qemu-system-x86_64 --version
```

<p align="center">· · ·</p>

### Step 2: Make a work folder

Every later command uses bare filenames, so run them all from this folder.

```bash
mkdir -p ~/xubuntu-vm && cd ~/xubuntu-vm
```

### Step 3: Download and verify the ISO

Download `xubuntu-26.10-desktop-amd64.iso` from <https://cdimage.ubuntu.com/xubuntu/releases/26.10/release/>. Download the `SHA256SUMS` file from the same directory, then verify:

```bash
shasum -a 256 -c SHA256SUMS --ignore-missing
```

You should see `OK` next to the ISO filename.

### Step 4: Create the virtual disk

```bash
qemu-img create -f qcow2 xubuntu.qcow2 30G
```

The file starts small and grows to about 10 GB after the install.

### Step 5: Boot the installer

Replace `<iso>` with your ISO's filename. Each `\` must be the last character on its line, with no trailing space.

```bash
qemu-system-x86_64 \
  -machine q35 \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -cdrom <iso> -boot d \
  -device virtio-vga \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci
```

`-accel hvf -cpu host` is the important part. It lets the VM use your real CPU instead of emulating one.

### Step 6: Install

1. On the live desktop, start **Install Xubuntu**.
2. Choose **Erase disk and install Xubuntu**. This only affects the empty virtual disk, not your Mac.
3. Create an account and wait for the install to finish.
4. If buttons are cut off, change the resolution in **Settings → Display**.
5. `Ctrl+Option+G` releases the mouse from the VM window.

### Step 7: Shut down

Shut down from inside Xubuntu. I/O errors mentioning `sr0` or SquashFS after the virtual CD is ejected are harmless.

### Step 8: Snapshot and backup

With the VM window closed, save a restore point:

```bash
qemu-img snapshot -c fresh-install xubuntu.qcow2
qemu-img snapshot -l xubuntu.qcow2
```

Restore it later with:

```bash
qemu-img snapshot -a fresh-install xubuntu.qcow2
```

To back up to an external drive (APFS, exFAT or HFS+, not FAT32):

```bash
qemu-img convert -p -O qcow2 xubuntu.qcow2 /Volumes/<drive>/xubuntu-backup.qcow2
qemu-img check /Volumes/<drive>/xubuntu-backup.qcow2
```

### Step 9: Boot the installed system

This is the Step 5 command without `-cdrom` and `-boot d`, plus clipboard sharing.

```bash
qemu-system-x86_64 \
  -machine q35 \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-vga \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

For clipboard sharing to work, run `sudo apt install spice-vdagent` inside the VM and restart it. Clipboard sharing exposes anything you copy, passwords included, to the Mac side, so drop the last three lines if you don't want that.

### 10. Tips

Run this command and reboot to increase the size of the image to use all available space:

```bash
sudo lvextend -r -l +100%FREE /dev/ubuntu-vg/ubuntu-lv
df -h /
```

For routine updates, I recommend this script [here](https://github.com/seanpmaxwell/OS-n-Hardware/blob/main/linux/routine-update/routine-update--xubuntu-qemu.sh) because it contains safety measures geared towards VMs.

<p align="center">· · ·</p>

## 2. Apple silicon

Follow **Steps 1, 2, 4, 7, 8 and 10 from [Intel/AMD](#1-intelamd) exactly as written**, with two changes: in Step 1 you'll use `qemu-system-aarch64` (it's installed with the same `brew install qemu`), and the disk can be named anything, so `xubuntu.qcow2` is fine. Only the steps below differ.

### Differences from Intel/AMD

| | Intel/AMD | Apple silicon |
|---|---|---|
| QEMU binary | `qemu-system-x86_64` | `qemu-system-aarch64` |
| ISO | amd64 | **arm64** |
| Machine | `q35` | `virt` |
| Firmware | automatic | UEFI file passed with `-bios` |
| GPU | `virtio-vga` | `virtio-gpu-pci` |

Find your UEFI firmware file. This path is the usual one for Homebrew on Apple silicon:

```bash
ls /opt/homebrew/share/qemu/edk2-aarch64-code.fd
```

### Step 3 (Apple silicon): ARM64 ISO

Xubuntu 26.10 has no arm64 desktop ISO. Its release page only lists amd64 desktop and minimal images plus a riscv64 minimal one. So install **Ubuntu Server for ARM** and add the Xubuntu desktop afterwards (see [Step 6](#step-6-apple-silicon-install)).

Download `ubuntu-26.10-live-server-arm64.iso` and `SHA256SUMS` from <https://cdimage.ubuntu.com/releases/26.10/release/>, then verify as in Step 3 above. Skip the `+largemem` variant.

### Step 5 (Apple silicon): Boot the installer

```bash
qemu-system-aarch64 \
  -machine virt,highmem=on \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -drive file=<iso>,media=cdrom,if=virtio,readonly=on \
  -device virtio-gpu-pci \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci
```

The first boot takes a minute or two with a black screen. That's normal.

### Step 6 (Apple silicon): Install

The Ubuntu Server installer is text-based. Accept the defaults, use the whole virtual disk, and skip the extra snap packages. After it finishes, shut the VM down, remove the `-drive ...<iso>...` line, boot with the Step 9 command below, log in, and run:

Troubleshooting:
- If you can't see the bottom of the screen on some pages, push the down arrow a bunch of times then push up once to select done, except for the server configuration page, that also has a reset button so hit up twice.
- The command below to install `xubuntu-desktop` takes a while, if it asks you to choose a display manager, pick lightdm.

```bash
sudo apt update
sudo apt install xubuntu-desktop
sudo reboot
```

The desktop installs from the network and takes a while.

Don't skip `xubuntu-desktop`: without it the VM is terminal-only, with no graphical desktop.

### Step 9 (Apple silicon): Boot the installed system

```bash
qemu-system-aarch64 \
  -machine virt,highmem=on \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file=xubuntu.qcow2,if=virtio,format=qcow2 \
  -device virtio-gpu-pci,xres=1280,yres=800 \          # <-- Change size here
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

Clipboard setup and its caveat are the same as in Intel/AMD Step 9.

<p align="center">· · ·</p>

## 3. Handling the VMs window size and sharpness

If your monitor has very different display configurations than the VM, this can make the content of the VM very ugly. To fix this, we need to set a window resolution in the boot command and also in Xubuntu. Note: your setting may not be available in the Systems Settings UI so use the terminal:

Boot command:

```sh
qemu-system-aarch64 \
  -machine virt,highmem=on \
  -accel hvf \
  -cpu host \
  -smp 4 -m 6144 \
  -bios "$FIRMWARE" \
  -drive file="$DISK_IMAGE",if=virtio,format=qcow2 \
  -device virtio-gpu-pci,xres=1680,yres=1340 \
  -display cocoa,zoom-to-fit=on,zoom-interpolation=on \
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
  ```

Below are the steps for Xubuntu:

**1. Find your display's name**
```bash
xrandr
```
Look for the line that says `connected`. In a QEMU VM it's usually `Virtual-1`.

**2. Generate the timing line**, using your own width and height in the boot command:
```bash
cvt 1680 1340 60
```

**3. Add and apply it.** Paste everything after `Modeline` from that output into the first command:
```bash
xrandr --newmode <everything after Modeline>
xrandr --addmode Virtual-1 "1280x720_60.00"
xrandr --output Virtual-1 --mode "1280x720_60.00"
```

Example:
```sh
xrandr --newmode "1280x720_60.00" 189.25 1680 1800 1976 2272 1340 1343 1353 1389 -hsync +vsync
xrandr --addmode Virtual-1 "1280x720_60.00"
xrandr --output Virtual-1 --mode "1280x720_60.00"
```

`cvt` may round the width to a multiple of 8, so use the exact mode name it prints.

**This lasts only until you log out.** To keep it, put the three `xrandr` commands, with the real numbers filled in, in `~/.xprofile`. 

The `<everything after Modeline>` part was a placeholder. Here it is filled in with your numbers; paste all three lines:

```bash
xrandr --newmode "1280x720_60.00" 189.25 1680 1800 1976 2272 1340 1343 1353 1389 -hsync +vsync
xrandr --addmode Virtual-1 "1280x720_60.00"
xrandr --output Virtual-1 --mode "1280x720_60.00"
```

The screen should switch right away. If you want to undo it:

```bash
xrandr --output Virtual-1 --mode 1600x1200
```

Once you're happy with it, this saves it for future logins. It replaces any existing `~/.xprofile`, which a fresh install usually doesn't have:

- Replace <> values with your settings:

```bash
cat > ~/.xprofile <<'EOF'
xrandr --newmode <"1280x720_60.00" 189.25 1680 1800 1976 2272 1340 1343 1353 1389 -hsync +vsync>
xrandr --addmode Virtual-1 <"1280x720_60.00">
xrandr --output Virtual-1 --mode <"1280x720_60.00">
EOF
```

Xfce's saved display settings can sometimes override it. In that case, add them as a startup command under **Settings → Session and Startup → Application Autostart**.

If `xrandr` reports that it can't open the display, you're probably at a text console or in an SSH session, so run it from a terminal on the desktop. For your setup, changing `xres` and `yres` in the boot script is still the simpler option.

<p align="center">· · ·</p>

## 4. Sharing files and folders

### 4.a Creating a shared folder

**If you only want to move files between the Mac and the VM,** a shared folder is easier than swapping the card. Add this to your QEMU command, above the last line:

```bash
  -virtfs local,path="$HOME/vmshare",mount_tag=share,security_model=mapped-xattr \
```

Run `mkdir -p ~/vmshare` on the Mac before starting the VM, then in the guest:

```bash
sudo mkdir -p /mnt/share
sudo mount -t 9p -o trans=virtio share /mnt/share
```

Both sides can then use the folder while the VM is running.

### 4.b Connecting external media

QEMU doesn't pass host devices to the guest automatically, so `qemu-xhci` only gives the VM a USB controller with your virtual keyboard and tablet on it. On macOS, the most reliable fix is to hand the stick to the VM as a raw disk.

1. Find the stick** (on the Mac):

```bash
diskutil list external physical
```

Note its identifier, for example `/dev/disk4`. Check the size and name carefully, because the guest gets full write access to that disk.

2. Unmount it (don't eject it) and give your user access:**

```bash
diskutil unmountDisk /dev/disk4
sudo chown "$USER" /dev/disk4 /dev/rdisk4
```

3. Shut down the VM and add these two lines** to your command, after the `-device qemu-xhci ...` line:

```bash
  -drive if=none,id=stick,format=raw,file=/dev/rdisk4 \
  -device usb-storage,drive=stick \
```

4. In the guest**, assuming it runs Linux:

```bash
lsblk
sudo mount /dev/sda1 /mnt   # use the name lsblk shows
```

- **"Permission denied":** run the whole QEMU command with `sudo`. If `$FIRMWARE` and `$DISK_IMAGE` are only shell variables, use full paths or `sudo FIRMWARE="$FIRMWARE" DISK_IMAGE="$DISK_IMAGE" qemu-system-aarch64 ...`.
- **"Resource busy":** macOS has mounted the stick again, so rerun `diskutil unmountDisk`.
- **After replugging:** the disk number can change, so check it again.
- **When you're done:** unmount it in the guest, shut down the VM, then run `diskutil eject /dev/disk4`.

QEMU can also pass through the USB device itself (`-device usb-host,vendorid=...,productid=...`). For storage sticks on macOS this often fails because the system's own driver holds on to the device, so I'd use the raw disk method.

5. If the external device is a microSD card:

The same commands work, because macOS treats a microSD card as just another disk. There's one difference in step 1, depending on how it's connected:

- **USB card reader:** `diskutil list external physical` should show it.
- **Built-in SD slot:** macOS may list it as *internal*, so that command can miss it. Run `diskutil list` instead and identify the card by its size and name. Be extra careful here, since your Mac's own drive is in that list too.

Then use the card's number in place of `disk4`. Pass the whole disk (`/dev/rdisk4`), not a partition (`/dev/rdisk4s1`).

The guest will still see it as a USB drive, so it will probably show up as `/dev/sda` rather than `/dev/mmcblk0`. If it mounts read-only and you're using a full-size SD adapter, check that the adapter's lock switch is off.

You don't have to shut it down, but **unmounting in the guest isn't enough**, because the VM still has the card attached. The Mac and the VM should never use it at the same time, or you can corrupt it.

6. To make it detachable, give the device an ID (this takes one restart):

```bash
  -device usb-storage,drive=stick,id=sdcard \
```

**VM → Mac**

1. In the guest: `sudo umount /mnt`
2. In the QEMU window, open **View → compatmonitor0** and type `device_del sdcard`
3. On the Mac: `diskutil mountDisk /dev/disk5`

**Mac → VM**

1. On the Mac: `diskutil unmountDisk /dev/disk5`
2. In the QEMU monitor:
   ```
   drive_add 0 if=none,id=stick,format=raw,file=/dev/rdisk5
   device_add usb-storage,drive=stick,id=sdcard
   ```
3. In the guest, check the name with `lsblk` and mount it again.

Use a format both systems can read and write, such as exFAT. macOS can't read ext4 without extra software.

<p align="center">· · ·</p>

## 5. Troubleshooting

| Problem | Fix |
|---|---|
| `Could not open ...` | You're in the wrong folder. `cd ~/xubuntu-vm`. |
| Typing still lags | Check you used `-accel hvf`, not `tcg`, and that the guest architecture matches your Mac (`uname -m`). |
| `hvf` fails to start | Update macOS and QEMU (`brew upgrade qemu`). |
| `Could not load firmware` (Apple silicon) | Fix the `-bios` path: `ls $(brew --prefix)/share/qemu \| grep edk2`. |
| Installer stalls | Retry with a fresh disk, or raise memory to `-m 8192` if your Mac has 16 GB or more. |
| VM boots back into the installer | You're still using the Step 5 command. Use the Step 9 command. |
| `unknown option` or odd parse errors | A stray space after a `\`. Each `\` must end its line. |
