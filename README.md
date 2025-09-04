# Windows Disk Imager

A Python-based backup solution that uses `dd` for full disk imaging on Windows 11 systems. This tool creates bootable media that allows you to backup and restore entire disk images without relying on third-party backup software.

## ⚠️ Important Warnings

**This tool performs low-level disk operations that can cause data loss if used incorrectly. Always:**
- Test on non-critical systems first
- Verify backup integrity before deleting original data
- Ensure you have proper backups before attempting restore operations
- Use the tool from a bootable environment, not on a running Windows system

## Features

- **Full Disk Imaging**: Creates complete disk images using `dd`
- **Progress Tracking**: Real-time progress monitoring during backup/restore
- **Integrity Verification**: MD5 checksums for backup validation
- **Simple GUI**: Easy-to-use interface for backup and restore operations
- **Bootable Media**: Self-contained bootable USB with the application
- **Safety Checks**: Confirmation dialogs and warnings for destructive operations

## Requirements

### For Development/Testing
- Python 3.6+
- tkinter (usually included with Python)
- psutil
- dd utility
- Linux environment (for creating bootable media)

### For Bootable Media
- Ubuntu 22.04.3 LTS base
- 4GB+ USB drive
- Target system with UEFI/BIOS boot support

## Installation

### Option 1: Direct Python Installation (Development)

1. Clone or download this repository
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run the application:
   ```bash
   python main.py
   ```

### Option 2: Bootable Media Creation

1. **Prepare a Linux system** (Ubuntu/Debian recommended)
2. **Download the script** and make it executable:
   ```bash
   chmod +x create_bootable_media.sh
   ```
3. **Create bootable media** (choose one):

   **USB Drive (Recommended):**
   ```bash
   sudo ./create_bootable_media.sh -d /dev/sdX
   ```

   **DVD:**
   ```bash
   sudo ./create_bootable_media.sh -dvd
   ```

   **ISO Files Only:**
   ```bash
   sudo ./create_bootable_media.sh -iso
   ```

   **Interactive Mode:**
   ```bash
   sudo ./create_bootable_media.sh
   ```

## Usage

### Bootable Media Usage

1. **Boot from USB**: Insert the created USB drive and boot from it
2. **Select Disk**: Choose the disk you want to backup or restore to
3. **Backup Process**:
   - Click "Browse" to select backup location
   - Click "Start Backup" to begin imaging
   - Monitor progress in the log window
4. **Restore Process**:
   - Click "Browse" to select backup file (.img.gz)
   - Click "Start Restore" to restore the image
   - **WARNING**: This will overwrite the target disk completely

### Backup File Format

- **File Extension**: `.img.gz` (compressed)
- **Checksum File**: `.img.gz.md5` (automatically created)
- **Compression**: Gzip + Sparse file optimization
- **Size**: Typically 50-85% smaller than source disk size
- **Unallocated Space**: Stored as sparse (empty) sectors
- **Compression**: Gzip compression for maximum compatibility

## Technical Details

### Disk Detection
The application automatically detects available disks using:
- `psutil` for partition enumeration
- `lsblk` for physical disk detection
- Linux device naming conventions (`/dev/sdX`)

### Backup Process
1. **Disk Selection**: User selects source disk
2. **Destination**: User specifies backup location
3. **Imaging**: `dd` command creates raw disk image
4. **Verification**: MD5 checksum calculated and stored
5. **Completion**: Progress logged and file size displayed

### Restore Process
1. **File Selection**: User selects backup image file
2. **Verification**: Checksum verification (if available)
3. **Target Selection**: User selects destination disk
4. **Restoration**: `dd` command writes image to disk
5. **Completion**: Process logged and verified

### Safety Features
- **Confirmation Dialogs**: All operations require user confirmation
- **Checksum Verification**: Automatic integrity checking
- **Progress Monitoring**: Real-time operation status
- **Error Handling**: Comprehensive error reporting
- **Operation Locking**: Prevents multiple simultaneous operations

## Troubleshooting

### Common Issues

**"No disks found"**
- Ensure you're running from a bootable environment
- Check that the system has proper disk access permissions
- Verify disk detection commands work manually

**"Permission denied"**
- Run with appropriate permissions (usually root/sudo)
- Ensure USB device is properly mounted

**"Backup file corrupted"**
- Check available disk space
- Verify source disk is not in use
- Re-run backup process

**"Restore failed"**
- Verify target disk is not in use
- Check backup file integrity
- Ensure target disk is large enough

### Manual Disk Detection

If automatic detection fails, you can manually identify disks:

```bash
# List all block devices
lsblk

# List physical disks
lsblk -d

# Check disk information
fdisk -l
```

## File Structure

```
backupper/
├── main.py                    # Main application
├── requirements.txt           # Python dependencies
├── create_bootable_media.sh  # Bootable media creation script
└── README.md                 # This file
```

## Security Considerations

- **Data Sensitivity**: Backup files contain complete disk images
- **Access Control**: Ensure backup files are stored securely
- **Encryption**: Consider encrypting backup files for sensitive data
- **Physical Security**: Protect bootable media from unauthorized access

## Limitations

- **Disk Size**: Backup files are the same size as source disks
- **Platform**: Designed for Windows 11 systems
- **Hardware**: May require drivers for specific hardware
- **UEFI/BIOS**: Compatibility depends on target system configuration

## Contributing

This is a specialized tool for specific use cases. If you encounter issues:

1. Check the troubleshooting section
2. Verify system requirements
3. Test on non-critical systems first
4. Document any new issues or solutions

## License

This project is provided as-is for educational and backup purposes. Use at your own risk.

## Disclaimer

**This software is provided without warranty. The authors are not responsible for any data loss or system damage that may occur from using this tool. Always test thoroughly and maintain proper backups before using on production systems.**
