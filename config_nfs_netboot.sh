#!/bin/bash

# Configure a system so it will network boot to an nfs root share.  The boot
# partition is on an NFS share which is configured as the source for the PXE boot.
# The SD card will remain in the machine and is configured to boot if the network
# boot fails
#
# History
# 2 Jan 2025 - updated to support Bookworm version of Raspberry Pi OS
# 3 Jan 2025 - converted to support NFS booting rather than iscsi
# 27 Nov 2026 - updated to suppport Trixie.  Also refactored where the NFS root is stored on the NAS.
#

# Edit the following to match your configuration.
OS_NAME=trixie
NFS_SRV=nas02.bb.tjpetz.com
ROOT_SHARE_PATH=/volume1/bbsrv04
BOOT_SHARE_PATH=/volume1/nas02-pxe_boot/pi_boot

# Install prerequisite packages
sudo apt-get install -y dnsutils nfs-common

# Calculate dependent name variants
SRV_NAME=`hostname`
NFS_SRV_SHORT=$(echo $NFS_SRV | cut -d . -f 1)
NFS_BOOT=$NFS_SRV:$BOOT_SHARE_PATH

# compute key system configuration variables.
NFS_SRV_IP=$(nslookup $NFS_SRV | grep "Address: " | head -n 1 | cut -d " " -f 2)
SERIAL=$(cat /proc/cpuinfo | grep Serial | head -n 1 | cut -d : -f 2 | sed 's/ 10000000//')
NFS_ROOT=$NFS_SRV:$ROOT_SHARE_PATH/$OS_NAME/root 

echo "SRV_NAME: $SRV_NAME"
echo "NFS Server: $NFS_SRV"
echo "NFS Server IP: $NFS_SRV_IP"
echo "NFS_ROOT: $NFS_ROOT"
echo "NFS_BOOT: $NFS_BOOT"
echo "Serial: $SERIAL"

# make our mount points
sudo mkdir /mnt/nfs_root
sudo mkdir /mnt/boot

# mount the filesystem
sudo mount $NFS_ROOT /mnt/nfs_root
# sudo mkdir /mnt/nfs_root/$SRV_NAME
# sudo mount $NFS_BOOT /mnt/boot
# sudo mkdir /mnt/boot/$SERIAL

# sync the root except dynamic directories to the nfs share
sudo rsync -axP --exclude /proc --exclude /run --exclude /sys --exclude /mnt --exclude /media --exclude /tmp —-sparse / /mnt/nfs_root
# make the special directories
sudo mkdir /mnt/nfs_root/{proc,run,sys,mnt,media,tmp}

# Update configuration files

# update fstab to not mount the SD card and to mount the boot directory via NFS
sudo sed "s/^PARTUUID/#PARTUUID/" -i /mnt/nfs_root/$SRV_NAME/etc/fstab
sudo echo "$NFS_BOOT/$SERIAL /boot/firmware nfs defaults" | sudo tee -a /mnt/nfs_root/$SRV_NAME/etc/fstab

# Build our NFS mounted /boot and make the machine specific boot directory
sudo mount $NFS_BOOT /mnt/boot
sudo mkdir /mnt/boot/$SERIAL
sudo cp -r /boot/firmware/* /mnt/boot/$SERIAL/

# make up the cmdline.txt
cat << EOF | sudo tee /mnt/boot/$SERIAL/cmdline.txt
root=/dev/nfs nfsroot=$NFS_ROOT,vers=3 rw ip=dhcp rootwait
EOF

# enable SSH
sudo touch /mnt/boot/$SERIAL/ssh

