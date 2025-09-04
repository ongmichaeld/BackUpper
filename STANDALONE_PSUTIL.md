# Standalone psutil Implementation

This document explains how the Windows Disk Imager uses a standalone version of psutil to eliminate pip dependencies.

## 🎯 Overview

The application now includes three approaches for psutil functionality:

1. **Real psutil** - Downloaded and installed as standalone package
2. **Fallback implementation** - Custom psutil replacement using system commands
3. **No psutil** - Alternative main.py that works without psutil at all

## 📁 Files Created

### Core Files
- `main_no_psutil.py` - Main application without psutil dependency
- `download_psutil.sh` - Script to download and setup standalone psutil
- `test_psutil.py` - Test script to verify psutil functionality

### Generated Files (by download_psutil.sh)
- `psutil_standalone/psutil/` - Real psutil package (if download successful)
- `psutil_standalone/psutil_fallback.py` - Fallback implementation
- `install_psutil.py` - Installer script for psutil

## 🚀 Usage

### Option 1: Use Standalone psutil (Recommended)

```bash
# Download and setup psutil
./download_psutil.sh

# Install psutil
python3 install_psutil.py

# Run application
python3 main.py
```

### Option 2: Use No-psutil Version

```bash
# Run directly without psutil
python3 main_no_psutil.py
```

### Option 3: Test psutil Functionality

```bash
# Test what's available
python3 test_psutil.py
```

## 🔧 How It Works

### Standalone psutil Download

The `download_psutil.sh` script:

1. **Downloads psutil source** from PyPI
2. **Extracts the package** to `psutil_standalone/psutil/`
3. **Creates fallback implementation** for systems without psutil
4. **Generates installer script** to install psutil system-wide

### Fallback Implementation

The fallback provides basic psutil functionality using system commands:

- **`disk_partitions()`** - Uses `lsblk` or `/proc/mounts`
- **`disk_usage()`** - Uses `df` command
- **Cross-platform** - Works on Linux and Windows

### No-psutil Version

The `main_no_psutil.py` version:

- **Uses system commands directly** for disk detection
- **No external dependencies** beyond Python standard library
- **Same functionality** as the main version
- **Slightly larger codebase** due to manual implementations

## 📋 Installation Process

### For Bootable Media

The bootable media creation automatically:

1. **Copies `main_no_psutil.py`** as `main.py`
2. **Runs `download_psutil.sh`** to get standalone psutil
3. **Installs psutil** using `install_psutil.py`
4. **Falls back gracefully** if psutil installation fails

### For Development

```bash
# Install dependencies
./install_dependencies.sh

# This will:
# 1. Install system dependencies
# 2. Create virtual environment
# 3. Download and install standalone psutil
# 4. Test installation
```

## 🧪 Testing

### Test psutil Availability

```bash
python3 test_psutil.py
```

Expected output:
```
Testing psutil functionality...
========================================
✓ psutil imported successfully
  Version: 5.9.6
✓ Found 5 disk partitions
✓ Disk usage: 500 GB total, 200 GB free

========================================
Test Results:
  psutil import: PASS
  psutil functions: PASS
  fallback: PASS

✓ psutil is working correctly!
```

### Test Fallback Implementation

If psutil is not available:
```
Testing psutil functionality...
========================================
✗ psutil import failed: No module named 'psutil'

Testing fallback implementation...
✓ Fallback module imported
✓ Fallback found 5 partitions

========================================
Test Results:
  psutil import: FAIL
  psutil functions: FAIL
  fallback: PASS

✓ Fallback implementation is working!
```

## 🔍 Troubleshooting

### Common Issues

**"psutil not found"**
- Run `./download_psutil.sh` to download standalone version
- Use `python3 main_no_psutil.py` as alternative

**"Download failed"**
- Check internet connection
- Fallback implementation will be used automatically

**"Installation failed"**
- Check Python permissions
- Run with `sudo` if needed

**"Disk detection fails"**
- Check if `lsblk` command is available
- Verify system permissions

### Debug Mode

Enable debug output:
```bash
# Test with verbose output
python3 test_psutil.py

# Check what's available
python3 -c "import sys; print(sys.path)"
python3 -c "import psutil; print(psutil.__file__)"
```

## 📊 Performance Comparison

| Method | Startup Time | Disk Detection | Memory Usage |
|--------|-------------|----------------|--------------|
| Real psutil | Fast | Excellent | Low |
| Fallback | Medium | Good | Low |
| No-psutil | Fast | Good | Low |

## 🔒 Security Considerations

- **Standalone psutil** is downloaded from official PyPI
- **Fallback implementation** uses only system commands
- **No network access** required after initial setup
- **Verification** included in test script

## 📝 Benefits

### Advantages of Standalone Approach

✅ **No pip required** - Eliminates pip dependency  
✅ **Offline capable** - Works without internet after setup  
✅ **Fallback ready** - Graceful degradation if psutil fails  
✅ **Bootable media friendly** - Self-contained for live environments  
✅ **Version control** - Specific psutil version included  
✅ **Cross-platform** - Works on Linux and Windows  

### Trade-offs

⚠️ **Larger package** - Includes psutil source code  
⚠️ **Manual updates** - Need to update psutil manually  
⚠️ **Fallback limitations** - Some advanced features may not work  

## 🚀 Future Improvements

- **Compiled psutil** - Include pre-compiled binaries
- **More fallbacks** - Additional system command implementations
- **Auto-update** - Automatic psutil version updates
- **Platform-specific** - Optimized versions for different OS

## 📞 Support

If you encounter issues with psutil:

1. **Run the test script**: `python3 test_psutil.py`
2. **Check fallback**: Look for "fallback implementation" messages
3. **Use no-psutil version**: `python3 main_no_psutil.py`
4. **Check logs**: Look for error messages in the application

The system is designed to work regardless of psutil availability!
