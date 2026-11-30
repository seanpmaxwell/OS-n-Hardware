# Formatting a USB Stick Using Windows PowerShell

This tutorial explains how to format a USB flash drive using **Windows PowerShell 5.1**.

It covers how to:

- Identify a USB flash drive
- Remove existing partitions and data
- Initialize a disk if necessary
- Create a new partition
- Assign a drive letter
- Format the USB stick using your preferred filesystem
- Set a custom volume label
- Verify that formatting was successful

### Supported Filesystems

| Filesystem | Description |
|------------|-------------|
| **FAT32** | Provides compatibility with older computers, devices, consoles, and firmware. |
| **exFAT** | Ideal for modern USB storage and transferring files larger than 4 GB. |
| **NTFS** | Primarily used with Windows systems and supports advanced filesystem features. |

---

## Table of Contents

1. [Back Up Your Data](#1-important-back-up-your-data)
2. [Open Windows PowerShell as Administrator](#2-open-windows-powershell-as-administrator)
3. [Identify Your USB Flash Drive](#3-identify-your-usb-flash-drive)
4. [Clear the USB Flash Drive](#4-clear-the-usb-flash-drive)
5. [Initialize the Disk (If Necessary)](#5-initialize-the-disk-if-necessary)
6. [Check Existing Partitions](#6-check-existing-partitions)
7. [Create a New Partition and Assign a Drive Letter](#7-create-a-new-partition-and-assign-a-drive-letter)
8. [Select Your Preferred Filesystem](#8-select-your-preferred-filesystem)
9. [Verify the Final Filesystem](#9-verify-the-final-filesystem)
10. [Complete PowerShell Command Sequence](#10-complete-powershell-command-sequence)
11. [Using microSD Cards](#11-using-microsd-cards)

---

## 1. Important: Back Up Your Data

> [!WARNING]
> Formatting a USB drive will **erase its existing data**. Make sure you have backed up any files you want to keep.

> [!CAUTION]
> Be especially careful when selecting the disk number. Formatting the wrong disk could erase your Windows installation or other important data.

## 2. Open Windows PowerShell as Administrator

1. Open the Windows **Start** menu.
2. Search for **PowerShell**.
3. Right-click **Windows PowerShell**.
4. Select **Run as administrator**.

> [!NOTE]
> These instructions are intended for Windows PowerShell 5.1.

## 3. Identify Your USB Flash Drive

List all available disks:

```powershell
Get-Disk
```

Example output:

```text
Number Friendly Name       HealthStatus OperationalStatus Total Size Partition Style
------ -------------       ------------ ----------------- ---------- ---------------
0      Internal Disk       Healthy      Online             500 GB    GPT
1      USB Flash Drive     Healthy      Online              32 GB    MBR
```

Identify your USB drive using its:

- Disk number
- Friendly name
- Capacity
- Operational status

> [!IMPORTANT]
> Do not assume your USB drive will always be Disk 1. Disk numbers can change depending on connected storage devices.

For the following examples, replace `N` with your USB disk number.

You can inspect a specific disk using:

```powershell
Get-Disk -Number N
```

## 4. Clear the USB Flash Drive

Run:

```powershell
Clear-Disk -Number N -RemoveData -Confirm:$false
```

This removes the existing partition information and data from the selected disk. There may be no output if the command succeeds.

## 5. Initialize the Disk (If Necessary)

A disk needs a partition style before creating partitions. Choose **one** of the following.

**MBR**

```powershell
Initialize-Disk -Number N -PartitionStyle MBR
```

**GPT**

```powershell
Initialize-Disk -Number N -PartitionStyle GPT
```

Generally:

| Partition Style | When to use |
|-----------------|-------------|
| **MBR** | Provides compatibility with older hardware. |
| **GPT** | Recommended for modern systems. |

> [!TIP]
> If PowerShell reports that the disk has already been initialized, skip this step and continue.

## 6. Check Existing Partitions

Run:

```powershell
Get-Partition -DiskNumber N
```

If the disk has already been cleared, PowerShell may report that no partitions were found. This is expected when the disk has no existing partitions.

## 7. Create a New Partition and Assign a Drive Letter

Create a partition using the entire available USB capacity:

```powershell
New-Partition -DiskNumber N -UseMaximumSize -AssignDriveLetter
```

Windows will automatically assign an available drive letter.

To verify the new partition:

```powershell
Get-Partition -DiskNumber N
```

Take note of the assigned drive letter. In the following examples, replace `X` with that drive letter.

## 8. Select Your Preferred Filesystem

Choose the filesystem that best suits your requirements.

| Filesystem | Best use |
|------------|----------|
| **FAT32** | Compatibility with older devices and firmware |
| **exFAT** | Modern USB storage and large files |
| **NTFS** | Windows-focused storage and advanced features |

> [!NOTE]
> Replace `"USB"` with your preferred volume label.

### Option A: FAT32

```powershell
Format-Volume -DriveLetter X -FileSystem FAT32 -NewFileSystemLabel "USB" -Confirm:$false
```

> [!NOTE]
> Windows' built-in formatting tools generally impose a 32 GB limit when creating FAT32 volumes. Larger drives may require a dedicated FAT32 formatting utility.

### Option B: exFAT

```powershell
Format-Volume -DriveLetter X -FileSystem exFAT -NewFileSystemLabel "USB" -Confirm:$false
```

exFAT is a good general-purpose choice for modern USB drives. It supports individual files larger than 4 GB.

### Option C: NTFS

```powershell
Format-Volume -DriveLetter X -FileSystem NTFS -NewFileSystemLabel "USB" -Confirm:$false
```

NTFS is useful when the USB drive will primarily be used with Windows computers.

## 9. Verify the Final Filesystem

After formatting, run:

```powershell
Get-Volume -DriveLetter X
```

Check that the filesystem matches your selection (**FAT32**, **exFAT**, or **NTFS**).

For more detailed information, run:

```powershell
Get-Volume -DriveLetter X | Format-List DriveLetter,FileSystem,FileSystemLabel,Size,SizeRemaining
```

## 10. Complete PowerShell Command Sequence

The following is the complete formatting workflow.

> [!CAUTION]
> Before running it, verify that the selected disk number belongs to your USB flash drive. Run these commands one at a time, replacing `N` and `X` as you go.

```powershell
# 1. List available disks
Get-Disk

# 2. Clear the USB flash drive
Clear-Disk -Number N -RemoveData -Confirm:$false

# 3. Initialize the disk (skip if already initialized)
# For microSD cards, use MBR instead of GPT
Initialize-Disk -Number N -PartitionStyle GPT

# 4. Check existing partitions
Get-Partition -DiskNumber N

# 5. Create a new partition and assign a drive letter
New-Partition -DiskNumber N -UseMaximumSize -AssignDriveLetter

# 6. Verify the new partition
Get-Partition -DiskNumber N

# 7. Format (change exFAT to FAT32 or NTFS if preferred)
Format-Volume -DriveLetter X -FileSystem exFAT -NewFileSystemLabel "USB" -Confirm:$false

# 8. Verify the result
Get-Volume -DriveLetter X
```

## 11. Using microSD Cards

The steps above generally work for microSD cards in a card reader, with these differences.

> [!TIP]
> If the card is for a camera, phone, or console, it's usually best to format it in that device.

- **Identifying the card:** `Get-Disk` often shows the reader's name instead of the card's. Check the size, and run `Get-Disk` before and after inserting the card to see which entry changes. A multi-slot reader may also list empty slots as `No Media`.
- **Partition style:** Use **MBR** rather than GPT. Cameras, phones, consoles, and single-board computers generally expect MBR.
- **Filesystem:** Cards up to 32 GB (SDHC) normally use FAT32, and larger cards (SDXC) normally use exFAT. Some devices require FAT32 even on large cards, where the 32 GB limit described in section 8 applies.
- **Write protection:** Full-size SD adapters have a small lock switch. If you get a write-protected error, check it first.
- **Removable media:** With some readers, `Clear-Disk` or `Initialize-Disk` may fail. Try a different USB reader or Disk Management.
- **Multiple partitions:** A card from a Raspberry Pi or Android device may have several partitions, some without drive letters. `Clear-Disk` removes all of them, so back up anything you need first.
