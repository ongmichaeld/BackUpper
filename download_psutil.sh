#!/bin/bash
# Script to download psutil as a standalone package
# This eliminates the need for pip installation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Configuration
PSUTIL_VERSION="5.9.6"
PSUTIL_DIR="psutil_standalone"
PYTHON_VERSION=$(python3 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")

print_status "Downloading psutil $PSUTIL_VERSION for Python $PYTHON_VERSION"

# Create directory for psutil
mkdir -p "$PSUTIL_DIR"

# Download psutil wheel file
download_psutil_wheel() {
    local arch=$(uname -m)
    local platform="linux"
    
    # Determine architecture
    case $arch in
        x86_64) arch="x86_64" ;;
        i386|i686) arch="i386" ;;
        armv7l) arch="armv7l" ;;
        aarch64) arch="aarch64" ;;
        *) print_warning "Unknown architecture: $arch" ;;
    esac
    
    # Construct download URL
    local wheel_file="psutil-${PSUTIL_VERSION}-cp${PYTHON_VERSION//./}-cp${PYTHON_VERSION//./}-${platform}_${arch}.whl"
    local download_url="https://files.pythonhosted.org/packages/source/p/psutil/psutil-${PSUTIL_VERSION}.tar.gz"
    
    print_status "Downloading psutil source..."
    wget -O "psutil-${PSUTIL_VERSION}.tar.gz" "$download_url"
    
    # Extract source
    tar -xzf "psutil-${PSUTIL_VERSION}.tar.gz"
    
    # Copy psutil to standalone directory
    cp -r "psutil-${PSUTIL_VERSION}/psutil" "$PSUTIL_DIR/"
    
    # Clean up
    rm -rf "psutil-${PSUTIL_VERSION}"
    rm -f "psutil-${PSUTIL_VERSION}.tar.gz"
    
    print_status "psutil source downloaded and extracted"
}

# Create a simple psutil replacement for systems without it
create_psutil_fallback() {
    print_status "Creating psutil fallback implementation..."
    
    cat > "$PSUTIL_DIR/psutil_fallback.py" << 'EOF'
"""
Fallback implementation of psutil for systems where psutil is not available
This provides basic functionality needed by the disk imager
"""

import os
import subprocess
import platform

class _FallbackPsutil:
    """Fallback psutil implementation using system commands"""
    
    def __init__(self):
        self.system = platform.system().lower()
    
    def disk_partitions(self, all=False):
        """Get disk partitions using system commands"""
        partitions = []
        
        if self.system == "linux":
            try:
                # Use lsblk to get partition information
                result = subprocess.run(['lsblk', '-P', '-o', 'NAME,TYPE,MOUNTPOINT,FSTYPE'], 
                                      capture_output=True, text=True, check=True)
                
                for line in result.stdout.strip().split('\n'):
                    if not line:
                        continue
                    
                    # Parse lsblk output
                    parts = {}
                    for item in line.split():
                        if '=' in item:
                            key, value = item.split('=', 1)
                            parts[key] = value.strip('"')
                    
                    if parts.get('TYPE') == 'part':
                        device = f"/dev/{parts['NAME']}"
                        mountpoint = parts.get('MOUNTPOINT', '')
                        fstype = parts.get('FSTYPE', '')
                        
                        partitions.append(type('Partition', (), {
                            'device': device,
                            'mountpoint': mountpoint,
                            'fstype': fstype,
                            'opts': 'rw'
                        })())
                        
            except (subprocess.CalledProcessError, FileNotFoundError):
                # Fallback to /proc/mounts
                try:
                    with open('/proc/mounts', 'r') as f:
                        for line in f:
                            parts = line.split()
                            if len(parts) >= 3:
                                device, mountpoint, fstype = parts[0], parts[1], parts[2]
                                if device.startswith('/dev/'):
                                    partitions.append(type('Partition', (), {
                                        'device': device,
                                        'mountpoint': mountpoint,
                                        'fstype': fstype,
                                        'opts': 'rw'
                                    })())
                except FileNotFoundError:
                    pass
        
        elif self.system == "windows":
            # Windows fallback
            try:
                result = subprocess.run(['wmic', 'logicaldisk', 'get', 'size,freespace,caption'], 
                                      capture_output=True, text=True, check=True)
                
                for line in result.stdout.strip().split('\n')[1:]:
                    if line.strip():
                        parts = line.split()
                        if len(parts) >= 3:
                            device = parts[0] + '\\'
                            partitions.append(type('Partition', (), {
                                'device': device,
                                'mountpoint': device,
                                'fstype': 'NTFS',
                                'opts': 'rw'
                            })())
            except (subprocess.CalledProcessError, FileNotFoundError):
                pass
        
        return partitions
    
    def disk_usage(self, path):
        """Get disk usage for a path"""
        try:
            if self.system == "linux":
                result = subprocess.run(['df', '-B1', path], 
                                      capture_output=True, text=True, check=True)
                lines = result.stdout.strip().split('\n')
                if len(lines) > 1:
                    parts = lines[1].split()
                    if len(parts) >= 4:
                        total = int(parts[1])
                        used = int(parts[2])
                        free = int(parts[3])
                        return type('Usage', (), {
                            'total': total,
                            'used': used,
                            'free': free,
                            'percent': (used / total * 100) if total > 0 else 0
                        })()
            elif self.system == "windows":
                import ctypes
                free_bytes = ctypes.c_ulonglong(0)
                total_bytes = ctypes.c_ulonglong(0)
                ctypes.windll.kernel32.GetDiskFreeSpaceExW(
                    ctypes.c_wchar_p(path),
                    ctypes.pointer(free_bytes),
                    ctypes.pointer(total_bytes),
                    None
                )
                total = total_bytes.value
                free = free_bytes.value
                used = total - free
                return type('Usage', (), {
                    'total': total,
                    'used': used,
                    'free': free,
                    'percent': (used / total * 100) if total > 0 else 0
                })()
        except:
            pass
        
        # Fallback
        return type('Usage', (), {
            'total': 0,
            'used': 0,
            'free': 0,
            'percent': 0
        })()

# Try to import real psutil, fallback to our implementation
try:
    import psutil
    print("Using real psutil")
except ImportError:
    print("psutil not available, using fallback implementation")
    import sys
    sys.modules['psutil'] = _FallbackPsutil()
    psutil = _FallbackPsutil()
EOF

    print_status "Fallback psutil implementation created"
}

# Create a simple installer script
create_installer() {
    print_status "Creating psutil installer..."
    
    cat > "install_psutil.py" << 'EOF'
#!/usr/bin/env python3
"""
psutil installer for Windows Disk Imager
This script installs psutil without requiring pip
"""

import os
import sys
import shutil

def install_psutil():
    """Install psutil from standalone directory"""
    
    # Determine installation path
    if hasattr(sys, 'real_prefix'):
        # Virtual environment
        site_packages = os.path.join(sys.prefix, 'lib', 'python{}'.format(sys.version_info.major), 'site-packages')
    else:
        # System installation
        site_packages = os.path.join(sys.prefix, 'lib', 'python{}'.format(sys.version_info.major), 'site-packages')
    
    # Create site-packages directory if it doesn't exist
    os.makedirs(site_packages, exist_ok=True)
    
    # Copy psutil directory
    psutil_source = 'psutil_standalone/psutil'
    psutil_dest = os.path.join(site_packages, 'psutil')
    
    if os.path.exists(psutil_source):
        if os.path.exists(psutil_dest):
            shutil.rmtree(psutil_dest)
        shutil.copytree(psutil_source, psutil_dest)
        print(f"psutil installed to {psutil_dest}")
    else:
        print("psutil source not found, using fallback implementation")
        # Copy fallback implementation
        fallback_source = 'psutil_standalone/psutil_fallback.py'
        fallback_dest = os.path.join(site_packages, 'psutil_fallback.py')
        if os.path.exists(fallback_source):
            shutil.copy2(fallback_source, fallback_dest)
            print(f"psutil fallback installed to {fallback_dest}")

if __name__ == "__main__":
    install_psutil()
EOF

    chmod +x install_psutil.py
    print_status "Installer script created: install_psutil.py"
}

# Main execution
main() {
    print_status "Setting up standalone psutil package..."
    
    # Try to download real psutil
    if command -v wget &> /dev/null; then
        download_psutil_wheel
    else
        print_warning "wget not available, creating fallback only"
    fi
    
    # Always create fallback
    create_psutil_fallback
    
    # Create installer
    create_installer
    
    print_status "Standalone psutil setup completed!"
    print_status ""
    print_status "To install psutil:"
    print_status "  python3 install_psutil.py"
    print_status ""
    print_status "Files created:"
    print_status "  - psutil_standalone/psutil/ (real psutil if available)"
    print_status "  - psutil_standalone/psutil_fallback.py (fallback implementation)"
    print_status "  - install_psutil.py (installer script)"
}

# Run main function
main "$@"
