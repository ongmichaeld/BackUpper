# Bootable Media Creation Guide

This guide explains how to create bootable media for the Windows Disk Imager in various formats.

## 📀 Supported Media Types

### 1. **USB Drive** (Recommended)
- **Speed**: Fastest boot and operation
- **Capacity**: 4GB+ recommended
- **Compatibility**: Works on most modern systems
- **Reusability**: Can be reformatted and reused

### 2. **DVD**
- **Speed**: Slower than USB but reliable
- **Capacity**: 4.7GB (single layer) or 8.5GB (dual layer)
- **Compatibility**: Works on older systems without USB boot
- **Permanence**: Good for archival purposes

### 3. **ISO Files**
- **Flexibility**: Can be used with any burning software
- **Storage**: Keep multiple copies easily
- **Distribution**: Easy to share or backup

## 🚀 Quick Start

### Interactive Mode (Easiest)
```bash
sudo ./create_bootable_media.sh
```
Then select your preferred media type from the menu.

### Command Line Options
```bash
# Create USB drive
sudo ./create_bootable_media.sh -d /dev/sdb

# Create USB drive (interactive device selection)
sudo ./create_bootable_media.sh -u

# Burn to DVD
sudo ./create_bootable_media.sh -dvd

# Create ISO files only
sudo ./create_bootable_media.sh -iso
```

## 📱 USB Drive Creation

### Prerequisites
- USB drive (4GB+ recommended)
- Linux system with root access
- `dd` utility (usually pre-installed)

### Steps
1. **Insert USB drive** and identify device:
   ```bash
   lsblk -d -o NAME,SIZE,MODEL | grep -E "(sd|usb)"
   ```

2. **Create bootable USB**:
   ```bash
   sudo ./create_bootable_media.sh -d /dev/sdX
   ```
   Replace `/dev/sdX` with your USB device

3. **Boot from USB**:
   - Restart computer
   - Select USB as boot device
   - Windows Disk Imager will start automatically

### USB Troubleshooting
- **Device not detected**: Try different USB port
- **Boot fails**: Check BIOS/UEFI settings
- **Slow performance**: Use USB 3.0 port if available

## 💿 DVD Creation

### Prerequisites
- Blank DVD (4.7GB+)
- DVD writer
- Linux system with burning tools

### Automatic DVD Burning
```bash
sudo ./create_bootable_media.sh -dvd
```

### Manual DVD Burning
1. **Create ISO files**:
   ```bash
   sudo ./create_bootable_media.sh -iso
   ```

2. **Burn using command line**:
   ```bash
   # Using wodim
   wodim -v -eject dev=/dev/sr0 windows-disk-imager-hybrid.iso
   
   # Using growisofs
   growisofs -dvd-compat -Z /dev/sr0=windows-disk-imager-hybrid.iso
   ```

3. **Burn using GUI software**:
   - **Brasero** (Linux): File → Burn Image
   - **K3b** (Linux): Tools → Burn CD Image
   - **ImgBurn** (Windows): Write → Image File

### Windows DVD Burning
1. **Create ISO files** using the Linux script
2. **Transfer ISO to Windows** system
3. **Run the helper script**:
   ```cmd
   burn_dvd_windows.bat
   ```
4. **Follow the instructions** provided by the script

### DVD Troubleshooting
- **Burn fails**: Try slower burn speed (4x or 2x)
- **Boot fails**: Check if DVD is properly finalized
- **Read errors**: Clean DVD writer lens

## 📁 ISO File Management

### Creating ISO Files
```bash
sudo ./create_bootable_media.sh -iso
```

### Available ISO Types
- **`windows-disk-imager.iso`**: BIOS only (legacy systems)
- **`windows-disk-imager-uefi.iso`**: UEFI only (modern systems)
- **`windows-disk-imager-hybrid.iso`**: Both BIOS and UEFI (recommended)

### Using ISO Files
1. **Burn to DVD**: Use any DVD burning software
2. **Write to USB**: Use tools like Rufus, balenaEtcher, or dd
3. **Virtual Machine**: Mount ISO in VM for testing
4. **Network Boot**: Use PXE server for network booting

## 🔧 Advanced Configuration

### Custom ISO Creation
```bash
# Create specific ISO type
sudo ./create_bootable_media.sh -iso

# The script creates all three types automatically
```

### USB Device Selection
```bash
# List available devices
lsblk -d -o NAME,SIZE,MODEL

# Create on specific device
sudo ./create_bootable_media.sh -d /dev/sdb
```

### DVD Writer Detection
```bash
# List DVD writers
wodim --devices

# Or
growisofs -list-devices
```

## 🛠️ Troubleshooting

### Common Issues

**"Permission denied"**
- Run with `sudo` or as root
- Check device permissions

**"No space left on device"**
- Use larger USB drive or DVD
- Check available space: `df -h`

**"Device busy"**
- Unmount device: `umount /dev/sdX*`
- Close any file managers accessing the device

**"Boot fails"**
- Check BIOS/UEFI boot order
- Try different USB port
- Verify ISO integrity

**"Application doesn't start"**
- Check desktop environment
- Run manually: `python3 /opt/disk-imager/main.py`
- Check logs: `journalctl -u disk-imager`

### System Requirements

**Minimum Requirements:**
- 4GB RAM
- 4GB storage (USB/DVD)
- Network connection (for initial setup)

**Recommended:**
- 8GB RAM
- 8GB+ USB drive
- USB 3.0 port

## 📋 File Sizes

| Component | Size |
|-----------|------|
| Base Ubuntu | ~2.5GB |
| Python Application | ~50MB |
| Dependencies | ~200MB |
| **Total ISO** | **~3GB** |

## 🔒 Security Notes

- **Backup files**: Store securely as they contain complete disk images
- **Physical security**: Protect bootable media from unauthorized access
- **Network**: Disconnect from internet when working with sensitive data
- **Verification**: Always verify backup integrity before deleting originals

## 📞 Support

If you encounter issues:
1. Check this troubleshooting guide
2. Verify system requirements
3. Test on non-critical systems first
4. Check logs for error messages

Remember: This tool performs low-level disk operations. Always test thoroughly before using on production systems!
