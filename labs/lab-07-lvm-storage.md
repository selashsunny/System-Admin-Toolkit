# Lab 07 - Storage with LVM 🟡
**Time:** 60 min · **Needs:** VM with two spare virtual disks (or loop devices)

## No spare disks? Use loop devices
```bash
sudo truncate -s 1G /tmp/d1.img /tmp/d2.img
sudo losetup -fP --show /tmp/d1.img      # e.g. /dev/loop10
sudo losetup -fP --show /tmp/d2.img      # e.g. /dev/loop11
```

## Steps (replace devices with yours)
```bash
sudo pvcreate /dev/loop10 /dev/loop11
sudo vgcreate vg_lab /dev/loop10 /dev/loop11
sudo lvcreate -n lv_data -L 500M vg_lab
sudo mkfs.ext4 /dev/vg_lab/lv_data
sudo mkdir /mnt/lab && sudo mount /dev/vg_lab/lv_data /mnt/lab
df -h /mnt/lab
sudo lvextend -r -L +700M /dev/vg_lab/lv_data     # grow online
df -h /mnt/lab
sudo lvcreate -s -n snap -L 100M /dev/vg_lab/lv_data   # snapshot
sudo pvs ; sudo vgs ; sudo lvs
```
Add to `/etc/fstab` by UUID, run `sudo mount -a` to test.

## Verify
Filesystem grew without unmounting; snapshot exists.

## Cleanup
```bash
sudo umount /mnt/lab ; sudo lvremove -f vg_lab ; sudo vgremove vg_lab
sudo pvremove /dev/loop10 /dev/loop11 ; sudo losetup -d /dev/loop10 /dev/loop11 ; rm /tmp/d?.img
```
(Remove your fstab line too!)

## Challenge
Build a RAID1 with `mdadm` on the two loop devices, fail one (`mdadm --fail`), and rebuild.
