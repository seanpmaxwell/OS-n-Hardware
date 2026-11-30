Formatting a USB Stick Using Windows PowerShell

This tutorial explains how to format a USB flash drive using Windows PowerShell 5.1.

It covers how to:

Identify a USB flash drive.
Remove existing partitions and data.
Initialize a disk if necessary.
Create a new partition.
Assign a drive letter.
Format the USB stick using your preferred filesystem.
Set a custom volume label.
Verify that formatting was successful.

Supported Windows filesystems include:

FAT32 – Provides compatibility with older computers, devices, consoles, and firmware.
exFAT – Ideal for modern USB storage and transferring files larger than 4 GB.
NTFS – Primarily used with Windows systems and supports advanced filesystem features.
1. Important: Back Up Your Data

Warning: Formatting a USB drive will erase its existing data.

Make sure you have backed up any files you want to keep.

Be especially careful when selecting the disk number. Formatting the wrong disk could erase your Windows installation or other important data.

2. Open Windows PowerShell as Administrator
Open the Windows Start menu.
Search for PowerShell.
Right-click Windows PowerShell.
Select Run as administrator.

These instructions are intended for Windows PowerShell 5.1.

3. Identify Your USB Flash Drive

List all available disks:

powershell
Get-Disk


Example output:

text
Number Friendly Name       HealthStatus OperationalStatus Total Size Partition Style
------ -------------       ------------ ----------------- ---------- ---------------
0      Internal Disk       Healthy      Online             500 GB    GPT
1      USB Flash Drive     Healthy      Online              32 GB    MBR


Identify your USB drive using its:

Disk number.
Friendly name.
Capacity.
Operational status.

Important: Do not assume your USB drive will always be Disk 1. Disk numbers can change depending on connected storage devices.

For the following examples, replace N with your USB disk number.

You can inspect a specific disk using:

powershell
Get-Disk -Number N

4. Clear the USB Flash Drive

Run:

powershell
Clear-Disk -Number N -RemoveData -Confirm:$false


This removes the existing partition information and data from the selected disk.

There may be no output if the command succeeds.

5. Initialize the Disk (If Necessary)

A disk needs a partition style before creating partitions.

You can choose between:

MBR:

powershell
Initialize-Disk -Number N -PartitionStyle MBR


GPT:

powershell
Initialize-Disk -Number N -PartitionStyle GPT


Generally:

MBR provides compatibility with older hardware.
GPT is recommended for modern systems.

If PowerShell reports that the disk has already been initialized, skip this step and continue.

6. Check Existing Partitions

Run:

powershell
Get-Partition -DiskNumber N


If the disk has already been cleared, PowerShell may report that no partitions were found.

This is expected when the disk has no existing partitions.

7. Create a New Partition and Assign a Drive Letter

Create a partition using the entire available USB capacity:

powershell
New-Partition -DiskNumber N -UseMaximumSize -AssignDriveLetter


Windows will automatically assign an available drive letter.

To verify the new partition:

powershell
Get-Partition -DiskNumber N


Take note of the assigned drive letter.

In the following examples, replace X with that drive letter.

8. Select Your Preferred Filesystem

Choose the filesystem that best suits your requirements.

Filesystem	Best use
FAT32	Compatibility with older devices and firmware
exFAT	Modern USB storage and large files
NTFS	Windows-focused storage and advanced features
Option A: FAT32
powershell
Format-Volume -DriveLetter X -FileSystem FAT32 -NewFileSystemLabel "USB" -Confirm:$false


Note: Windows' built-in formatting tools generally impose a 32 GB limit when creating FAT32 volumes. Larger drives may require a dedicated FAT32 formatting utility.

Option B: exFAT
powershell
Format-Volume -DriveLetter X -FileSystem exFAT -NewFileSystemLabel "USB" -Confirm:$false


exFAT is a good general-purpose choice for modern USB drives. It supports individual files larger than 4 GB.

Option C: NTFS
powershell
Format-Volume -DriveLetter X -FileSystem NTFS -NewFileSystemLabel "USB" -Confirm:$false


NTFS is useful when the USB drive will primarily be used with Windows computers.

Note: Replace "USB" with your preferred volume label.

9. Verify the Final Filesystem

After formatting, run:

powershell
Get-Volume -DriveLetter X


Check that the filesystem matches your selection:

FAT32
exFAT
NTFS

For more detailed information, run:

powershell
Get-Volume -DriveLetter X | Format-List DriveLetter,FileSystem,FileSystemLabel,Size,SizeRemaining

10. Complete PowerShell Command Sequence

The following is the complete formatting workflow.

Before running it, verify that the selected disk number belongs to your USB flash drive.

powershell
# 1. List available disks
Get-Disk

# 2. Clear the USB flash drive
Clear-Disk -Number N -RemoveData -Confirm:$false

# 3. Initialize the disk (skip if already initialized)
Initialize-Disk -Number N -PartitionStyle GPT

# 4. Check existing partitions
Get-Partition -DiskNumber N

# 5. Create a new partition and assign a drive letter
New-Partition -DiskNumber N -UseMaximumSize -AssignDriveLetter

# 6. Verify the new partition
Get-Partition -DiskNumber N

# 7. Format
