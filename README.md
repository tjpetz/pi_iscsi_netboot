# pi_nfs_netboot

Scripts to configure a Raspberry Pi 4 to PXE boot with root on an ISCSI drive.

However, as of Nov 2026, I am moving toward NFS booting as performance is similar and it's a bit
easier to manage and version the files on a Synology NAS.

Additionally I've moved from PXE booting by MAC address to PXE booting by the serial number.  It seems
a little easier to manage and it's the default setting.

## NAS Configuration

Setup the share for the server and create folders for os_version_name/root.  This is where the root will be mounted.

Setup the share for the PXE boot image.  This needs to be a single share for all machines that will PXE boot.  Create the 
share and optionally a folder underneath.  All boot images will be created within this share based on the the serial number
of the Raspberry PI client.

## Update for Raspberry Pi OS (Debian Trixie)

No changes requires from Bookwork to Pixie for network booting.

## Install on a fresh Raspberry Pi OS image

Use the Raspberry Pi OS imager to build an image on an SD card.  Configure with your default
settings.

Boot with the new SD card.

Make sure you have all the latest upgrades.

```#!/bin/bash
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y git
```

Reboot

Get the configuration scrips from GitHub

```#!/bin/bash
git clone -b trixie https://github.com/tjpetz/pi_iscsi_netboot.git
```

Configure the boot rom to boot off the network first

```#!/bin/bash
sudo rpi-eeprom-config --apply netboot.conf
```

Run the script to configure the system for nfs booting

```#!/bin/bash
. pi_iscsi_netboot/config_nfs_netboot.sh
```

Note, for the root filesyste the NFS server must be identified by IP address
as when the root fs is mounted DNS name resolution is not yet available in that 
phase of the boot process.

## NAS layout and naming conventions

There are no hard and fast requirements, this is the convention I use.

One share per host using the host name as the share name.  This allows simple tracking as well as make it simples to apply NFS access controls such that only the specified host can mount the share.

Under the share, one folder per operating system version.  This makes it possible to roll back to prior versions.
