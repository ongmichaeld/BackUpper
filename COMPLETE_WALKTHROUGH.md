# Complete Walkthrough: From Download to System Backup

This guide walks you through the entire process from downloading the code to creating a bootable ISO and backing up a system.

## 📋 Prerequisites

### What You Need:
- **Linux system** (Ubuntu/Debian recommended) for creating the ISO
- **4GB+ USB drive** or **blank DVD** for the bootable media
- **Target Windows 11 system** to backup
- **External storage** for backup files (should be larger than source disk)

### System Requirements:
- **RAM**: 4GB+ recommended
- **Storage**: 10GB+ free space for ISO creation
- **Network**: Internet connection for initial setup

## 🚀 Step 1: Download and Setup

### 1.1 Download the Code
```bash
# Create a working directory
mkdir -p ~/disk-imager
cd ~/disk-imager

# Download all files (you already have them)
# The files should be in your current directory:
ls -la
```

**Expected files:**
```
main.py
main_no_psutil.py
create_bootable_media.sh
install_dependencies.sh
download_psutil.sh
test_psutil.py
check_sparse.py
compression_options.py
config.json
autostart_config.sh
burn_dvd_windows.bat
README.md
MEDIA_GUIDE.md
STANDALONE_PSUTIL.md
COMPRESSION_GUIDE.md
```

### 1.2 Make Scripts Executable
```bash
chmod +x create_bootable_media.sh
chmod +x install_dependencies.sh
chmod +x download_psutil.sh
chmod +x autostart_config.sh
chmod +x test_psutil.py
chmod +x check_sparse.py
chmod +x compression_options.py
```

### 1.3 Test the Setup (Optional)
```bash
# Test psutil functionality
python3 test_psutil.py

# Test compression options
python3 compression_options.py
```

## 🔧 Step 2: Create Bootable Media

### 2.1 Choose Your Method

**Option A: Interactive Mode (Recommended)**
```bash
sudo ./create_bootable_media.sh
```
Then select your preferred media type from the menu.

**Option B: Direct USB Creation**
```bash
# List available USB devices
lsblk -d -o NAME,SIZE,MODEL | grep -E "(sd|usb)"

# Create USB (replace /dev/sdX with your USB device)
sudo ./create_bootable_media.sh -d /dev/sdX
```

**Option C: Create ISO Files Only**
```bash
sudo ./create_bootable_media.sh -iso
```

### 2.2 What Happens During Creation

The script will:
1. **Download Ubuntu 22.04.3 ISO** (~3GB)
2. **Mount and extract** the ISO
3. **Install dependencies** (Python, dd, gzip, etc.)
4. **Install the application** with standalone psutil
5. **Configure auto-start** behavior
6. **Create bootable ISO** (3 variants)
7. **Write to media** (if specified)

**Expected output:**
```
[INFO] Starting Windows Disk Imager bootable media creation...
[INFO] Downloading Ubuntu 22.04.3 ISO...
[INFO] Mounting ISO...
[INFO] Creating chroot environment...
[INFO] Installing dependencies in chroot...
[INFO] Installing Windows Disk Imager application...
[INFO] Setting up standalone psutil...
[INFO] Setting up autostart...
[INFO] Creating custom ISO...
[INFO] ISO files created:
  - windows-disk-imager.iso (BIOS only)
  - windows-disk-imager-uefi.iso (UEFI only)
  - windows-disk-imager-hybrid.iso (BIOS + UEFI)
[INFO] Writing to USB device /dev/sdX...
[INFO] Bootable media creation completed!
```

### 2.3 Verify the Creation

**Check ISO files:**
```bash
ls -lh *.iso
```

**Expected output:**
```
-rw-r--r-- 1 user user 3.2G Dec 15 10:30 windows-disk-imager.iso
-rw-r--r-- 1 user user 3.2G Dec 15 10:35 windows-disk-imager-uefi.iso
-rw-r--r-- 1 user user 3.2G Dec 15 10:40 windows-disk-imager-hybrid.iso
```

## 💿 Step 3: Prepare Bootable Media

### 3.1 For USB Drive

**Using the created USB:**
- The USB is ready to boot immediately
- No additional setup required

**Using ISO files manually:**
```bash
# Using dd (Linux/Mac)
sudo dd if=windows-disk-imager-hybrid.iso of=/dev/sdX bs=4M status=progress

# Using balenaEtcher (Cross-platform)
# Download from: https://www.balena.io/etcher/
# Select ISO file and USB drive

# Using Rufus (Windows)
# Download from: https://rufus.ie/
# Select ISO file and USB drive
```

### 3.2 For DVD

**Using the created DVD:**
- The DVD is ready to boot immediately
- No additional setup required

**Using ISO files manually:**
```bash
# Using wodim (Linux)
wodim -v -eject dev=/dev/sr0 windows-disk-imager-hybrid.iso

# Using Windows built-in
# Right-click ISO → "Burn disc image"

# Using ImgBurn (Windows)
# Download from: http://www.imgburn.com/
```

## 🖥️ Step 4: Boot from Media

### 4.1 Boot Process

1. **Insert USB/DVD** into target Windows 11 system
2. **Restart the computer**
3. **Access BIOS/UEFI** (usually F2, F12, Del, or Esc during boot)
4. **Select boot device** (USB or DVD)
5. **Boot from media**

### 4.2 What You'll See

**Boot sequence:**
```
Ubuntu 22.04.3 LTS
[Boot menu appears]
[System loads Ubuntu]
[Desktop environment starts]
[Windows Disk Imager launches automatically]
```

**Application interface:**
- **Title**: "Windows Disk Imager"
- **Disk selection**: Dropdown with available disks
- **Backup section**: Location selection and start button
- **Restore section**: File selection and start button
- **Progress section**: Status and progress bar
- **Log section**: Real-time operation logs

## 💾 Step 5: Backup a System

### 5.1 Prepare for Backup

**Before starting:**
- **Close all applications** on the Windows system
- **Ensure stable power** (use UPS if possible)
- **Prepare external storage** (larger than source disk)
- **Note the disk size** for planning

### 5.2 Perform the Backup

**Step 5.2.1: Select Source Disk**
1. **Click "Refresh"** to detect available disks
2. **Select the Windows disk** from dropdown
3. **Verify the selection** (usually `/dev/sda` or `/dev/nvme0n1`)

**Step 5.2.2: Choose Backup Location**
1. **Click "Browse"** next to "Backup Location"
2. **Select external storage** (USB drive, network share, etc.)
3. **Verify sufficient space** (should be larger than source disk)

**Step 5.2.3: Start Backup**
1. **Click "Start Backup"**
2. **Confirm the operation** in the dialog
3. **Monitor progress** in the log window

**Expected log output:**
```
[10:30:15] Starting backup of /dev/sda to /media/usb/backup_20241215_103015.img.gz
[10:30:15] Running command: dd if=/dev/sda bs=4M status=progress conv=sparse | gzip -c > /media/usb/backup_20241215_103015.img.gz
[10:30:15] 1234567890+0 records in
[10:30:15] 1234567890+0 records out
[10:30:15] 5000000000 bytes (5.0 GB, 4.7 GiB) copied, 120.5 s, 41.5 MB/s
[10:30:20] Backup completed successfully
[10:30:20] Compressed backup size: 150.00 GB
[10:30:20] Actual disk usage: 150.00 GB
[10:30:20] Space saved: 85.0% (compression + sparse)
[10:30:20] ✓ Backup compressed with gzip + sparse file optimization
[10:30:20] Calculating checksum...
[10:30:25] Checksum saved to /media/usb/backup_20241215_103015.img.gz.md5
```

### 5.3 Verify the Backup

**Check backup files:**
```bash
# List backup files
ls -lh /media/usb/backup_*

# Check file integrity
gunzip -t /media/usb/backup_20241215_103015.img.gz

# Verify checksum
md5sum -c /media/usb/backup_20241215_103015.img.gz.md5
```

**Expected output:**
```
-rw-r--r-- 1 user user 150G Dec 15 10:30 backup_20241215_103015.img.gz
-rw-r--r-- 1 user user 1.2K Dec 15 10:30 backup_20241215_103015.img.gz.md5
```

## 🔄 Step 6: Restore a System (Optional)

### 6.1 Prepare for Restore

**⚠️ WARNING: This will completely overwrite the target disk!**

**Before starting:**
- **Backup any important data** on the target disk
- **Ensure the target disk is larger** than the backup
- **Verify the backup file** is not corrupted

### 6.2 Perform the Restore

**Step 6.2.1: Select Backup File**
1. **Click "Browse"** next to "Backup File"
2. **Select the backup file** (.img.gz)
3. **Verify the file** is accessible

**Step 6.2.2: Select Target Disk**
1. **Click "Refresh"** to detect available disks
2. **Select the target disk** (will be overwritten)
3. **Verify the selection** carefully

**Step 6.2.3: Start Restore**
1. **Click "Start Restore"**
2. **Confirm the operation** (read the warning!)
3. **Monitor progress** in the log window

**Expected log output:**
```
[11:00:15] Starting restore of /media/usb/backup_20241215_103015.img.gz to /dev/sda
[11:00:15] Verifying backup file integrity...
[11:00:16] Backup file integrity verified
[11:00:16] Running command: gunzip -c /media/usb/backup_20241215_103015.img.gz | dd of=/dev/sda bs=4M status=progress conv=sparse,fsync
[11:00:16] 1234567890+0 records in
[11:00:16] 1234567890+0 records out
[11:00:16] 5000000000 bytes (5.0 GB, 4.7 GiB) copied, 120.5 s, 41.5 MB/s
[11:00:20] Restore completed successfully
```

## 🧪 Step 7: Test the Restored System

### 7.1 Boot the Restored System

1. **Remove the bootable media**
2. **Boot from the restored disk**
3. **Verify Windows starts** normally
4. **Check that all data** is present
5. **Test applications** and functionality

### 7.2 Verify System Integrity

**Check disk properties:**
- **Disk size** should match original
- **Partitions** should be identical
- **File system** should be intact
- **Data** should be accessible

## 🔧 Troubleshooting

### Common Issues

**"No disks found"**
- Ensure you're running from bootable media
- Check disk detection commands work manually
- Verify system has proper permissions

**"Permission denied"**
- Run with appropriate permissions (usually root)
- Check USB device is properly mounted
- Verify file system permissions

**"Backup file corrupted"**
- Check available disk space
- Verify source disk is not in use
- Re-run backup process
- Check for hardware issues

**"Restore failed"**
- Verify target disk is not in use
- Check backup file integrity
- Ensure target disk is large enough
- Verify checksum file

### Getting Help

**Check logs:**
- Look at the log window in the application
- Check system logs: `journalctl -u disk-imager`
- Verify command output for errors

**Test components:**
```bash
# Test psutil
python3 test_psutil.py

# Test compression
python3 compression_options.py

# Check sparse files
python3 check_sparse.py backup.img.gz
```

## 📊 Expected Results

### Backup Performance
- **Size reduction**: 50-85% smaller than original disk
- **Backup time**: 1-2 hours per TB (depends on disk speed)
- **Compression**: Gzip + Sparse file optimization
- **Integrity**: MD5 checksum verification

### Restore Performance
- **Restore time**: 1-2 hours per TB (depends on disk speed)
- **Data integrity**: Bit-for-bit identical to original
- **Boot capability**: Fully functional Windows system
- **Applications**: All programs work normally

## 🎯 Summary

**Complete workflow:**
1. **Download code** → Setup scripts
2. **Create ISO** → Bootable media
3. **Boot from media** → Windows Disk Imager
4. **Select disk** → Choose backup location
5. **Start backup** → Monitor progress
6. **Verify backup** → Check integrity
7. **Restore (optional)** → Test system

**Total time:**
- **Setup**: 30-60 minutes (one-time)
- **Backup**: 1-4 hours (per system)
- **Restore**: 1-4 hours (per system)

**Storage requirements:**
- **ISO creation**: 10GB+ free space
- **Backup storage**: 15-50% of source disk size
- **Bootable media**: 4GB+ USB or DVD

The system is now ready for production use!
