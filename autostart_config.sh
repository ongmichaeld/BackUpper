#!/bin/bash
# Configuration script for Windows Disk Imager autostart behavior
# This script can be run on the bootable media to configure startup behavior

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

# Configuration options
AUTO_START=true
WAIT_TIME=10
SHOW_DESKTOP=false

show_usage() {
    echo "Windows Disk Imager Autostart Configuration"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --no-autostart    Disable automatic startup"
    echo "  --wait SECONDS    Wait time before starting (default: 10)"
    echo "  --show-desktop    Show desktop environment instead of direct app"
    echo "  --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                           # Default: auto-start after 10 seconds"
    echo "  $0 --no-autostart           # Disable auto-start"
    echo "  $0 --wait 30                # Wait 30 seconds before starting"
    echo "  $0 --show-desktop           # Show full desktop environment"
}

configure_autostart() {
    local app_dir="/opt/disk-imager"
    
    if [ "$AUTO_START" = true ]; then
        print_status "Enabling auto-start..."
        
        # Create autostart desktop entry
        cat > /etc/xdg/autostart/disk-imager.desktop << EOF
[Desktop Entry]
Type=Application
Name=Windows Disk Imager
Comment=Full disk backup and restore tool
Exec=python3 $app_dir/main.py
Icon=utilities-system-monitor
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
StartupNotify=false
EOF

        # Create startup script with configurable wait time
        cat > /usr/local/bin/disk-imager-startup.sh << EOF
#!/bin/bash
# Windows Disk Imager Auto-Start Script

echo "Windows Disk Imager will start in $WAIT_TIME seconds..."
echo "Press Ctrl+C to cancel and access desktop"

# Countdown
for i in \$(seq $WAIT_TIME -1 1); do
    echo -n "\$i... "
    sleep 1
done
echo ""

# Start the application
echo "Starting Windows Disk Imager..."
cd $app_dir
python3 main.py
EOF
        chmod +x /usr/local/bin/disk-imager-startup.sh
        
        # Update autostart to use the new script
        sed -i "s|Exec=python3 $app_dir/main.py|Exec=/usr/local/bin/disk-imager-startup.sh|" /etc/xdg/autostart/disk-imager.desktop
        
    else
        print_status "Disabling auto-start..."
        rm -f /etc/xdg/autostart/disk-imager.desktop
        print_status "Auto-start disabled. Application can be started manually from desktop or terminal."
    fi
}

configure_desktop() {
    if [ "$SHOW_DESKTOP" = true ]; then
        print_status "Configuring full desktop environment..."
        
        # Enable full desktop session
        systemctl enable lightdm
        systemctl set-default graphical.target
        
        print_status "Full desktop environment enabled. Login normally to access the system."
    else
        print_status "Configuring minimal environment for direct app launch..."
        
        # Set up minimal window manager
        cat > /home/ubuntu/.xinitrc << EOF
#!/bin/bash
# Minimal window manager for Windows Disk Imager

# Start openbox
openbox &

# Start the disk imager application
python3 /opt/disk-imager/main.py &

# Keep the session running
wait
EOF
        chmod +x /home/ubuntu/.xinitrc
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --no-autostart)
            AUTO_START=false
            shift
            ;;
        --wait)
            WAIT_TIME="$2"
            shift 2
            ;;
        --show-desktop)
            SHOW_DESKTOP=true
            shift
            ;;
        --help)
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

# Main configuration
main() {
    print_status "Configuring Windows Disk Imager startup behavior..."
    
    configure_autostart
    configure_desktop
    
    print_status "Configuration completed!"
    print_status ""
    if [ "$AUTO_START" = true ]; then
        print_status "Application will auto-start in $WAIT_TIME seconds after boot"
    else
        print_status "Auto-start disabled. Start manually from desktop or terminal"
    fi
    
    if [ "$SHOW_DESKTOP" = true ]; then
        print_status "Full desktop environment enabled"
    else
        print_status "Minimal environment configured for direct app launch"
    fi
}

# Run main function
main "$@"
