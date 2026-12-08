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
   - [Step 1: Install QEMU](#step-1-install-qemu)
   - [Step 2: Make a work folder](#step-2-make-a-work-folder)
   - [Step 3: Download and verify the ISO](#step-3-download-and-verify-the-iso)
   - [Step 4: Create the virtual disk](#step-4-create-the-virtual-disk)
   - [Step 5: Boot the installer](#step-5-boot-the-installer)
   - [Step 6: Install](#step-6-install)
   - [Step 7: Shut down](#step-7-shut-down)
   - [Step 8: Snapshot and backup](#step-8-snapshot-and-backup)
   - [Step 9: Boot the installed system](#step-9-boot-the-installed-system)
2. [Apple silicon](#2-apple-silicon)
   - [Differences from Intel/AMD](#differences-from-intelamd)
   - [Step 3 (Apple silicon): ARM64 ISO](#step-3-apple-silicon-arm64-iso)
   - [Step 5 (Apple silicon): Boot the installer](#step-5-apple-silicon-boot-the-installer)
   - [Step 6 (Apple silicon): Install](#step-6-apple-silicon-install)
   - [Step 9 (Apple silicon): Boot the installed system](#step-9-apple-silicon-boot-the-installed-system)
3. [Troubleshooting](#3-troubleshooting)

---

## 1. Intel/AMD

### Step 1: Install QEMU

```bash
brew install qemu
qemu-system-x86_64 --version
```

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

---

## 2. Apple silicon

Follow **Steps 1, 2, 4, 7 and 8 from [Intel/AMD](#1-intelamd) exactly as written**, with two changes: in Step 1 you'll use `qemu-system-aarch64` (it's installed with the same `brew install qemu`), and the disk can be named anything, so `xubuntu.qcow2` is fine. Only the steps below differ.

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
  -device virtio-gpu-pci,xres=1280,yres=800 \     <-- // Change size here
  -device qemu-xhci -device usb-kbd -device usb-tablet \
  -nic user,model=virtio-net-pci \
  -chardev qemu-vdagent,id=vdagent,clipboard=on \
  -device virtio-serial-pci \
  -device virtserialport,chardev=vdagent,name=com.redhat.spice.0
```

Clipboard setup and its caveat are the same as in Intel/AMD Step 9.

---

## 3. Troubleshooting

| Problem | Fix |
|---|---|
| `Could not open ...` | You're in the wrong folder. `cd ~/xubuntu-vm`. |
| Typing still lags | Check you used `-accel hvf`, not `tcg`, and that the guest architecture matches your Mac (`uname -m`). |
| `hvf` fails to start | Update macOS and QEMU (`brew upgrade qemu`). |
| `Could not load firmware` (Apple silicon) | Fix the `-bios` path: `ls $(brew --prefix)/share/qemu \| grep edk2`. |
| Installer stalls | Retry with a fresh disk, or raise memory to `-m 8192` if your Mac has 16 GB or more. |
| VM boots back into the installer | You're still using the Step 5 command. Use the Step 9 command. |
| `unknown option` or odd parse errors | A stray space after a `\`. Each `\` must end its line. |
