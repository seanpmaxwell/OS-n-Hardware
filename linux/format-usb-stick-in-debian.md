Check your stick's device label with `lsblk`. Below commands assume your device is: `sdb1`.

```sh
sudo mkfs.exfat -n <name_to_give_the_stick> /dev/sdb1
sudo umount /dev/sdb1 2>/dev/null || true
sudo parted -s /dev/sdb mklabel gpt mkpart primary 0% 100%
sudo mkfs.exfat -n USBSTICK /dev/sdb1
```

You should see the output:

```sh
exfatprogs version : 1.2.9
Creating exFAT filesystem(/dev/sdb1, cluster size=131072)
```
