#!/usr/bin/env python3
"""
Utility to check sparse file information
Shows logical size vs actual disk usage for backup files
"""

import os
import sys
import argparse

def get_file_sizes(filepath):
    """Get logical and actual file sizes"""
    try:
        # Logical size (what the file appears to be)
        logical_size = os.path.getsize(filepath)
        
        # Actual disk usage (sparse file size)
        stat_result = os.stat(filepath)
        actual_size = stat_result.st_blocks * 512  # st_blocks is in 512-byte units
        
        return logical_size, actual_size
    except Exception as e:
        print(f"Error reading file: {e}")
        return None, None

def format_size(size_bytes):
    """Format size in human readable format"""
    for unit in ['B', 'KB', 'MB', 'GB', 'TB']:
        if size_bytes < 1024.0:
            return f"{size_bytes:.2f} {unit}"
        size_bytes /= 1024.0
    return f"{size_bytes:.2f} PB"

def check_sparse_file(filepath):
    """Check and display sparse file information"""
    print(f"Analyzing: {filepath}")
    print("=" * 50)
    
    logical_size, actual_size = get_file_sizes(filepath)
    
    if logical_size is None or actual_size is None:
        return
    
    # Calculate compression ratio
    if logical_size > 0:
        compression_ratio = (1 - actual_size / logical_size) * 100
        space_saved = logical_size - actual_size
    else:
        compression_ratio = 0
        space_saved = 0
    
    print(f"Logical size:  {format_size(logical_size)}")
    print(f"Actual size:   {format_size(actual_size)}")
    print(f"Space saved:   {format_size(space_saved)} ({compression_ratio:.1f}%)")
    
    if compression_ratio > 0:
        print(f"✓ Sparse file optimization active")
        print(f"  This file uses {compression_ratio:.1f}% less disk space")
    else:
        print("ℹ No sparse file optimization (file is fully allocated)")

def main():
    parser = argparse.ArgumentParser(description="Check sparse file information")
    parser.add_argument("files", nargs="+", help="Backup files to analyze")
    parser.add_argument("-v", "--verbose", action="store_true", help="Verbose output")
    
    args = parser.parse_args()
    
    if not args.files:
        print("No files specified")
        sys.exit(1)
    
    for filepath in args.files:
        if not os.path.exists(filepath):
            print(f"File not found: {filepath}")
            continue
            
        check_sparse_file(filepath)
        print()  # Empty line between files

if __name__ == "__main__":
    main()
