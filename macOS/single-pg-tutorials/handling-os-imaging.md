# Handling OS Images

## Create a bootable thumb drive in macOS using only the terminal

```bash
diskutil list external
```

```bash
diskutil unmountDisk /dev/diskN
```

```bash
sudo dd if=$HOME/Downloads/some-image-file.iso of=/dev/rdiskN bs=4m && sync && diskutil eject /dev/diskN
```

Use the `rdisk` name (several times faster) and double-check `N`. Afterwards macOS will say it can't read the disk: click **Ignore**, not Initialize. Then take the stick to the Windows machine and boot it with F12 as in section 2.

## Flash an a usb-stick image to a file

```sh
N=4
diskutil unmountDisk /dev/disk$N && sudo dd if=/dev/rdisk$N bs=4m status=progress | gzip -1 > ~/debian-live-base.img.gz && shasum -a 256 ~/debian-live-base.img.gz > ~/debian-live-base.img.gz.sha256
```
