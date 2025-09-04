#!/usr/bin/env python3
"""
Compression options utility for Windows Disk Imager
Provides different compression algorithms and their trade-offs
"""

import subprocess
import os
import time

class CompressionOptions:
    """Different compression options for disk imaging"""
    
    @staticmethod
    def gzip_compression(source_disk, backup_file):
        """Gzip compression - good balance of speed and compression"""
        cmd = f'dd if={source_disk} bs=4M status=progress conv=sparse | gzip -c > {backup_file}'
        return ['sh', '-c', cmd]
    
    @staticmethod
    def bzip2_compression(source_disk, backup_file):
        """Bzip2 compression - better compression, slower"""
        cmd = f'dd if={source_disk} bs=4M status=progress conv=sparse | bzip2 -c > {backup_file}'
        return ['sh', '-c', cmd]
    
    @staticmethod
    def xz_compression(source_disk, backup_file):
        """XZ compression - best compression, slowest"""
        cmd = f'dd if={source_disk} bs=4M status=progress conv=sparse | xz -c > {backup_file}'
        return ['sh', '-c', cmd]
    
    @staticmethod
    def lz4_compression(source_disk, backup_file):
        """LZ4 compression - fastest, moderate compression"""
        cmd = f'dd if={source_disk} bs=4M status=progress conv=sparse | lz4 -c > {backup_file}'
        return ['sh', '-c', cmd]
    
    @staticmethod
    def zstd_compression(source_disk, backup_file):
        """Zstandard compression - modern, good balance"""
        cmd = f'dd if={source_disk} bs=4M status=progress conv=sparse | zstd -c > {backup_file}'
        return ['sh', '-c', cmd]
    
    @staticmethod
    def get_compression_info():
        """Get information about available compression methods"""
        return {
            'gzip': {
                'extension': '.img.gz',
                'speed': 'Fast',
                'compression': 'Good',
                'compatibility': 'Excellent',
                'description': 'Best balance of speed and compression'
            },
            'bzip2': {
                'extension': '.img.bz2',
                'speed': 'Slow',
                'compression': 'Better',
                'compatibility': 'Good',
                'description': 'Better compression, slower speed'
            },
            'xz': {
                'extension': '.img.xz',
                'speed': 'Very Slow',
                'compression': 'Best',
                'compatibility': 'Good',
                'description': 'Maximum compression, very slow'
            },
            'lz4': {
                'extension': '.img.lz4',
                'speed': 'Very Fast',
                'compression': 'Moderate',
                'compatibility': 'Good',
                'description': 'Fastest compression, moderate size reduction'
            },
            'zstd': {
                'extension': '.img.zst',
                'speed': 'Fast',
                'compression': 'Better',
                'compatibility': 'Good',
                'description': 'Modern compression with good balance'
            }
        }
    
    @staticmethod
    def get_restore_command(backup_file, target_disk):
        """Get restore command based on file extension"""
        if backup_file.endswith('.gz'):
            return ['sh', '-c', f'gunzip -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
        elif backup_file.endswith('.bz2'):
            return ['sh', '-c', f'bunzip2 -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
        elif backup_file.endswith('.xz'):
            return ['sh', '-c', f'unxz -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
        elif backup_file.endswith('.lz4'):
            return ['sh', '-c', f'lz4 -d -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
        elif backup_file.endswith('.zst'):
            return ['sh', '-c', f'zstd -d -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
        else:
            # Fallback to uncompressed
            return ['dd', f'if={backup_file}', f'of={target_disk}', 'bs=4M', 'status=progress', 'conv=sparse,fsync']

def test_compression_methods():
    """Test available compression methods"""
    print("Testing compression methods...")
    print("=" * 50)
    
    # Create a test file
    test_file = "test_data.bin"
    test_size = 100 * 1024 * 1024  # 100MB
    
    print(f"Creating {test_size // (1024*1024)}MB test file...")
    with open(test_file, 'wb') as f:
        f.write(b'0' * test_size)
    
    methods = CompressionOptions.get_compression_info()
    
    for method, info in methods.items():
        print(f"\n{method.upper()}:")
        print(f"  Description: {info['description']}")
        print(f"  Speed: {info['speed']}")
        print(f"  Compression: {info['compression']}")
        print(f"  Compatibility: {info['compatibility']}")
        
        # Test if command is available
        if method == 'gzip':
            cmd = ['gzip', '--version']
        elif method == 'bzip2':
            cmd = ['bzip2', '--version']
        elif method == 'xz':
            cmd = ['xz', '--version']
        elif method == 'lz4':
            cmd = ['lz4', '--version']
        elif method == 'zstd':
            cmd = ['zstd', '--version']
        
        try:
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
            if result.returncode == 0:
                print(f"  Status: ✓ Available")
            else:
                print(f"  Status: ✗ Not available")
        except (subprocess.TimeoutExpired, FileNotFoundError):
            print(f"  Status: ✗ Not available")
    
    # Clean up
    os.remove(test_file)
    print(f"\nTest completed!")

if __name__ == "__main__":
    test_compression_methods()
