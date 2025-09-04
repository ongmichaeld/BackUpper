#!/bin/bash
# Script to create bootable media with Windows Disk Imager
# This script should be run on a Linux system

set -e

# Configuration
ISO_URL="https://releases.ubuntu.com/22.04.3/ubuntu-22.04.3-desktop-amd64.iso"
ISO_FILE="ubuntu-22.04.3-desktop-amd64.iso"
MOUNT_POINT="/mnt/ubuntu"
CHROOT_DIR="/mnt/chroot"
APP_DIR="/opt/disk-imager"
USB_DEVICE=""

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

check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run as root (use sudo)"
        exit 1
    fi
}

download_iso() {
    if [ ! -f "$ISO_FILE" ]; then
        print_status "Downloading Ubuntu 22.04.3 ISO..."
        wget "$ISO_URL" -O "$ISO_FILE"
    else
        print_status "ISO file already exists"
    fi
}

mount_iso() {
    print_status "Mounting ISO..."
    mkdir -p "$MOUNT_POINT"
    mount -o loop "$ISO_FILE" "$MOUNT_POINT"
}

create_chroot() {
    print_status "Creating chroot environment..."
    mkdir -p "$CHROOT_DIR"
    
    # Copy files from ISO
    rsync -av "$MOUNT_POINT/" "$CHROOT_DIR/"
    
    # Mount necessary filesystems
    mount --bind /dev "$CHROOT_DIR/dev"
    mount --bind /proc "$CHROOT_DIR/proc"
    mount --bind /sys "$CHROOT_DIR/sys"
    mount --bind /dev/pts "$CHROOT_DIR/dev/pts"
}

install_dependencies() {
    print_status "Installing dependencies in chroot..."
    
    chroot "$CHROOT_DIR" /bin/bash -c "
        apt-get update
        apt-get install -y python3 python3-tk
        apt-get install -y dd coreutils util-linux
        apt-get install -y gparted parted
        apt-get install -y nano vim
        apt-get install -y openbox xinit
        apt-get install -y lightdm
        apt-get install -y wodim growisofs xorriso
        apt-get install -y wget curl
    "
}

install_application() {
    print_status "Installing Windows Disk Imager application..."
    
    # Create application directory
    mkdir -p "$CHROOT_DIR$APP_DIR"
    
    # Copy application files
    cp main_no_psutil.py "$CHROOT_DIR$APP_DIR/main.py"
    cp download_psutil.sh "$CHROOT_DIR$APP_DIR/"
    
    # Download and install psutil standalone
    print_status "Setting up standalone psutil..."
    chroot "$CHROOT_DIR" /bin/bash -c "
        cd $APP_DIR
        chmod +x download_psutil.sh
        ./download_psutil.sh
        python3 install_psutil.py
    "
    
    # Create desktop entry
    cat > "$CHROOT_DIR/usr/share/applications/disk-imager.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Windows Disk Imager
Comment=Full disk backup and restore tool
Exec=python3 $APP_DIR/main.py
Icon=utilities-system-monitor
Terminal=false
Categories=System;Backup;
EOF

    # Create launcher script
    cat > "$CHROOT_DIR/usr/local/bin/disk-imager" << EOF
#!/bin/bash
cd $APP_DIR
python3 main.py
EOF
    chmod +x "$CHROOT_DIR/usr/local/bin/disk-imager"
}

create_autostart() {
    print_status "Setting up autostart..."
    
    # Create autostart script for desktop environment
    cat > "$CHROOT_DIR/etc/xdg/autostart/disk-imager.desktop" << EOF
[Desktop Entry]
Type=Application
Name=Windows Disk Imager
Comment=Full disk backup and restore tool
Exec=python3 $APP_DIR/main.py
Icon=utilities-system-monitor
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
StartupNotify=false
EOF

    # Create desktop shortcut
    cat > "$CHROOT_DIR/home/ubuntu/Desktop/disk-imager.desktop" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Windows Disk Imager
Comment=Full disk backup and restore tool
Exec=python3 $APP_DIR/main.py
Icon=utilities-system-monitor
Terminal=false
Categories=System;Backup;
EOF
    chmod +x "$CHROOT_DIR/home/ubuntu/Desktop/disk-imager.desktop"

    # Create startup script for console mode
    cat > "$CHROOT_DIR/usr/local/bin/startup.sh" << EOF
#!/bin/bash
# Windows Disk Imager Auto-Start Script

# Function to check if desktop is running
check_desktop() {
    pgrep -x "gnome-session\|xfce4-session\|kde-session\|lxde-session" > /dev/null
}

# Function to start the application
start_app() {
    echo "Starting Windows Disk Imager..."
    cd $APP_DIR
    python3 main.py
}

# Wait for desktop environment to load
echo "Waiting for desktop environment..."
for i in {1..30}; do
    if check_desktop; then
        echo "Desktop environment detected"
        break
    fi
    sleep 2
done

# Additional wait for full desktop initialization
sleep 5

# Start the application
start_app
EOF
    chmod +x "$CHROOT_DIR/usr/local/bin/startup.sh"

    # Create systemd service for auto-start
    cat > "$CHROOT_DIR/etc/systemd/system/disk-imager.service" << EOF
[Unit]
Description=Windows Disk Imager
After=graphical.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=$APP_DIR
ExecStart=/usr/bin/python3 $APP_DIR/main.py
Restart=no
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=graphical.target
EOF

    # Enable the service
    chroot "$CHROOT_DIR" /bin/bash -c "systemctl enable disk-imager.service"

    # Create custom desktop session
    cat > "$CHROOT_DIR/usr/share/xsessions/disk-imager.desktop" << EOF
[Desktop Entry]
Name=Windows Disk Imager
Comment=Boot directly into Windows Disk Imager
Exec=$APP_DIR/main.py
TryExec=$APP_DIR/main.py
Type=Application
EOF

    # Create a simple window manager configuration
    cat > "$CHROOT_DIR/home/ubuntu/.xinitrc" << EOF
#!/bin/bash
# Simple window manager for Windows Disk Imager

# Start a minimal window manager
openbox &

# Start the disk imager application
python3 $APP_DIR/main.py &

# Keep the session running
wait
EOF
    chmod +x "$CHROOT_DIR/home/ubuntu/.xinitrc"
}

cleanup_chroot() {
    print_status "Cleaning up chroot environment..."
    
    # Unmount filesystems
    umount "$CHROOT_DIR/dev/pts" 2>/dev/null || true
    umount "$CHROOT_DIR/dev" 2>/dev/null || true
    umount "$CHROOT_DIR/proc" 2>/dev/null || true
    umount "$CHROOT_DIR/sys" 2>/dev/null || true
}

create_custom_iso() {
    print_status "Creating custom ISO..."
    
    # Create new ISO with our modifications
    mkisofs -D -r -V "Windows Disk Imager" -cache-inodes -J -l \
        -b isolinux/isolinux.bin -c isolinux/boot.cat \
        -no-emul-boot -boot-load-size 4 -boot-info-table \
        -o "windows-disk-imager.iso" "$CHROOT_DIR"
    
    # Create UEFI-compatible ISO
    print_status "Creating UEFI-compatible ISO..."
    mkisofs -D -r -V "Windows Disk Imager UEFI" -cache-inodes -J -l \
        -b isolinux/isolinux.bin -c isolinux/boot.cat \
        -no-emul-boot -boot-load-size 4 -boot-info-table \
        -eltorito-alt-boot -e isolinux/efiboot.img -no-emul-boot \
        -o "windows-disk-imager-uefi.iso" "$CHROOT_DIR"
    
    # Create hybrid ISO (works on both BIOS and UEFI)
    print_status "Creating hybrid ISO (BIOS + UEFI)..."
    xorriso -as mkisofs \
        -iso-level 3 \
        -full-iso9660-filenames \
        -volid "Windows Disk Imager" \
        -appid "Windows Disk Imager v1.0" \
        -publisher "Custom Build" \
        -preparer "Windows Disk Imager Builder" \
        -eltorito-boot isolinux/isolinux.bin \
        -eltorito-catalog isolinux/boot.cat \
        -no-emul-boot -boot-load-size 4 -boot-info-table \
        -eltorito-alt-boot -e isolinux/efiboot.img -no-emul-boot \
        -output "windows-disk-imager-hybrid.iso" \
        "$CHROOT_DIR"
    
    print_status "ISO files created:"
    print_status "  - windows-disk-imager.iso (BIOS only)"
    print_status "  - windows-disk-imager-uefi.iso (UEFI only)" 
    print_status "  - windows-disk-imager-hybrid.iso (BIOS + UEFI)"
}

write_to_usb() {
    if [ -z "$USB_DEVICE" ]; then
        print_warning "USB device not specified. Please specify with -d option"
        print_status "Available USB devices:"
        lsblk -d -o NAME,SIZE,MODEL | grep -E "(sd|usb)"
        return
    fi
    
    # Select ISO file
    local iso_file="windows-disk-imager-hybrid.iso"
    if [ ! -f "$iso_file" ]; then
        iso_file="windows-disk-imager.iso"
    fi
    
    print_warning "This will completely erase $USB_DEVICE"
    print_status "Using ISO: $iso_file"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Writing to USB device $USB_DEVICE..."
        
        # Unmount any mounted partitions
        umount ${USB_DEVICE}* 2>/dev/null || true
        
        # Write ISO to USB
        dd if="$iso_file" of="$USB_DEVICE" bs=4M status=progress
        sync
        
        print_status "USB device created successfully"
        print_status "You can now boot from this USB device"
    else
        print_status "USB creation cancelled"
    fi
}

burn_to_dvd() {
    local dvd_device=""
    local iso_file="windows-disk-imager-hybrid.iso"
    
    # Detect DVD writer
    if command -v wodim &> /dev/null; then
        dvd_device=$(wodim --devices | grep -E "DVD|CD" | head -1 | awk '{print $2}' | tr -d ':')
    elif command -v growisofs &> /dev/null; then
        dvd_device=$(growisofs -list-devices 2>&1 | grep -E "DVD|CD" | head -1 | awk '{print $2}')
    fi
    
    if [ -z "$dvd_device" ]; then
        print_error "No DVD writer found. Please install wodim or growisofs"
        print_status "Available options:"
        print_status "1. Install DVD burning tools: sudo apt-get install wodim"
        print_status "2. Use USB method instead"
        return 1
    fi
    
    if [ ! -f "$iso_file" ]; then
        iso_file="windows-disk-imager.iso"
    fi
    
    print_status "DVD Writer: $dvd_device"
    print_status "ISO File: $iso_file"
    print_warning "This will burn the ISO to DVD. Insert a blank DVD first."
    read -p "Continue? (y/N): " -n 1 -r
    echo
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Burning DVD..."
        
        if command -v wodim &> /dev/null; then
            wodim -v -eject dev="$dvd_device" "$iso_file"
        elif command -v growisofs &> /dev/null; then
            growisofs -dvd-compat -Z "$dvd_device"="$iso_file"
        fi
        
        print_status "DVD burned successfully"
        print_status "You can now boot from this DVD"
    else
        print_status "DVD burning cancelled"
    fi
}

create_bootable_media() {
    print_status "Creating bootable media..."
    print_status "Available options:"
    print_status "1. USB Drive (recommended)"
    print_status "2. DVD"
    print_status "3. ISO files only"
    
    read -p "Select option (1-3): " -n 1 -r
    echo
    
    case $REPLY in
        1)
            write_to_usb
            ;;
        2)
            burn_to_dvd
            ;;
        3)
            print_status "ISO files are ready for manual burning/writing"
            print_status "Files created:"
            ls -lh *.iso 2>/dev/null || print_status "No ISO files found"
            ;;
        *)
            print_error "Invalid option"
            ;;
    esac
}

show_usage() {
    echo "Windows Disk Imager Bootable Media Creator"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d DEVICE    USB device to write to (e.g., /dev/sdb)"
    echo "  -u           Create USB drive only"
    echo "  -dvd         Create DVD only"
    echo "  -iso         Create ISO files only"
    echo "  -h           Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                    # Interactive mode - choose media type"
    echo "  $0 -d /dev/sdb        # Create USB drive on /dev/sdb"
    echo "  $0 -u                 # Create USB drive (interactive device selection)"
    echo "  $0 -dvd               # Burn to DVD"
    echo "  $0 -iso               # Create ISO files only"
    echo ""
    echo "Output Files:"
    echo "  - windows-disk-imager.iso         (BIOS only)"
    echo "  - windows-disk-imager-uefi.iso    (UEFI only)"
    echo "  - windows-disk-imager-hybrid.iso  (BIOS + UEFI - recommended)"
}

# Parse command line arguments
MODE="interactive"
while [[ $# -gt 0 ]]; do
    case $1 in
        -d)
            USB_DEVICE="$2"
            MODE="usb"
            shift 2
            ;;
        -u)
            MODE="usb"
            shift
            ;;
        -dvd)
            MODE="dvd"
            shift
            ;;
        -iso)
            MODE="iso"
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Main execution
main() {
    print_status "Starting Windows Disk Imager bootable media creation..."
    
    check_root
    download_iso
    mount_iso
    create_chroot
    install_dependencies
    install_application
    create_autostart
    cleanup_chroot
    create_custom_iso
    
    # Handle different modes
    case $MODE in
        "usb")
            if [ -z "$USB_DEVICE" ]; then
                print_status "No USB device specified. Available devices:"
                lsblk -d -o NAME,SIZE,MODEL | grep -E "(sd|usb)"
                read -p "Enter USB device (e.g., /dev/sdb): " USB_DEVICE
            fi
            write_to_usb
            ;;
        "dvd")
            burn_to_dvd
            ;;
        "iso")
            print_status "ISO files created successfully!"
            print_status "Files available:"
            ls -lh *.iso 2>/dev/null || print_status "No ISO files found"
            ;;
        "interactive")
            create_bootable_media
            ;;
    esac
    
    print_status "Bootable media creation completed!"
}

# Run main function
main "$@"
