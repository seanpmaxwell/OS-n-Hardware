# This file is for smaller one line scripts

### Boot/GRUB stuff

Change the name that displays for the Boot Manager (the BIOS boot manager before the GRUB)

> In below example we're changing it to "VivienneOS". This also makes the stick the first boot option

```sh
sudo apt update && sudo apt install -y efibootmgr
sudo efibootmgr --create --disk /dev/sda --part 1 --label "VivienneOS" --loader '\EFI\BOOT\BOOTX64.EFI'
```
