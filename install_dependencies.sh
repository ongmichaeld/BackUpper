#!/bin/bash
# Installation script for Windows Disk Imager dependencies
# Run this script to set up the environment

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

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_warning "Running as root. This is not recommended for Python package installation."
    print_warning "Consider running as a regular user and using sudo only when necessary."
fi

# Detect operating system
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$NAME
    VER=$VERSION_ID
else
    print_error "Cannot detect operating system"
    exit 1
fi

print_status "Detected OS: $OS $VER"

# Install system dependencies
install_system_deps() {
    print_status "Installing system dependencies..."
    
    if [[ "$OS" == *"Ubuntu"* ]] || [[ "$OS" == *"Debian"* ]]; then
        sudo apt-get update
        sudo apt-get install -y python3 python3-pip python3-tk python3-venv
        sudo apt-get install -y dd coreutils util-linux
        sudo apt-get install -y gparted parted
        sudo apt-get install -y wget curl
    elif [[ "$OS" == *"CentOS"* ]] || [[ "$OS" == *"Red Hat"* ]] || [[ "$OS" == *"Fedora"* ]]; then
        sudo yum update -y
        sudo yum install -y python3 python3-pip tkinter
        sudo yum install -y coreutils util-linux
        sudo yum install -y gparted parted
        sudo yum install -y wget curl
    elif [[ "$OS" == *"Arch"* ]]; then
        sudo pacman -Syu --noconfirm
        sudo pacman -S --noconfirm python python-pip tk
        sudo pacman -S --noconfirm coreutils util-linux
        sudo pacman -S --noconfirm gparted parted
        sudo pacman -S --noconfirm wget curl
    else
        print_warning "Unsupported operating system: $OS"
        print_warning "Please install the following manually:"
        print_warning "- Python 3.6+ with tkinter"
        print_warning "- dd utility"
        print_warning "- coreutils and util-linux"
    fi
}

# Create virtual environment
create_venv() {
    print_status "Creating Python virtual environment..."
    
    if [ -d "venv" ]; then
        print_warning "Virtual environment already exists"
        read -p "Remove existing virtual environment? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf venv
        else
            print_status "Using existing virtual environment"
            return
        fi
    fi
    
    python3 -m venv venv
    print_status "Virtual environment created"
}

# Install standalone psutil
install_psutil_standalone() {
    print_status "Setting up standalone psutil..."
    
    # Download and setup psutil
    if [ -f "download_psutil.sh" ]; then
        chmod +x download_psutil.sh
        ./download_psutil.sh
        python3 install_psutil.py
        print_status "Standalone psutil installed"
    else
        print_warning "download_psutil.sh not found, using fallback implementation"
    fi
}

# Create launcher script
create_launcher() {
    print_status "Creating launcher script..."
    
    cat > run_disk_imager.sh << 'EOF'
#!/bin/bash
# Launcher script for Windows Disk Imager

# Get the directory where this script is located
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Change to the script directory
cd "$DIR"

# Activate virtual environment
source venv/bin/activate

# Run the application
python main.py
EOF

    chmod +x run_disk_imager.sh
    print_status "Launcher script created: run_disk_imager.sh"
}

# Test installation
test_installation() {
    print_status "Testing installation..."
    
    source venv/bin/activate
    
    # Test Python imports
    python3 -c "import tkinter; print('tkinter: OK')"
    
    # Test psutil (either real or fallback)
    if python3 -c "import psutil; print('psutil: OK')" 2>/dev/null; then
        print_status "psutil: OK"
    else
        print_warning "psutil not available, using fallback implementation"
    fi
    
    # Test dd command
    if command -v dd &> /dev/null; then
        print_status "dd utility: OK"
    else
        print_error "dd utility not found"
        return 1
    fi
    
    # Run comprehensive test
    if [ -f "test_psutil.py" ]; then
        python3 test_psutil.py
    fi
    
    print_status "Installation test completed successfully"
}

# Main installation process
main() {
    print_status "Starting Windows Disk Imager installation..."
    
    install_system_deps
    create_venv
    install_psutil_standalone
    create_launcher
    test_installation
    
    print_status "Installation completed successfully!"
    print_status ""
    print_status "To run the application:"
    print_status "  ./run_disk_imager.sh"
    print_status ""
    print_status "Or activate the virtual environment manually:"
    print_status "  source venv/bin/activate"
    print_status "  python main.py"
}

# Run main function
main "$@"
