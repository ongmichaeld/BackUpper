#!/usr/bin/env python3
"""
Test script for standalone psutil functionality
"""

import sys
import os

def test_psutil_import():
    """Test if psutil can be imported"""
    try:
        import psutil
        print("✓ psutil imported successfully")
        print(f"  Version: {getattr(psutil, '__version__', 'Unknown')}")
        return True
    except ImportError as e:
        print(f"✗ psutil import failed: {e}")
        return False

def test_psutil_functions():
    """Test basic psutil functions"""
    try:
        import psutil
        
        # Test disk partitions
        partitions = psutil.disk_partitions()
        print(f"✓ Found {len(partitions)} disk partitions")
        
        # Test disk usage for current directory
        usage = psutil.disk_usage('.')
        print(f"✓ Disk usage: {usage.total // (1024**3)} GB total, {usage.free // (1024**3)} GB free")
        
        return True
    except Exception as e:
        print(f"✗ psutil functions failed: {e}")
        return False

def test_fallback():
    """Test fallback implementation"""
    print("\nTesting fallback implementation...")
    
    # Try to import the fallback
    try:
        sys.path.insert(0, 'psutil_standalone')
        import psutil_fallback
        print("✓ Fallback module imported")
        
        # Test fallback functions
        partitions = psutil_fallback._FallbackPsutil().disk_partitions()
        print(f"✓ Fallback found {len(partitions)} partitions")
        
        return True
    except Exception as e:
        print(f"✗ Fallback test failed: {e}")
        return False

def main():
    """Run all tests"""
    print("Testing psutil functionality...")
    print("=" * 40)
    
    # Test 1: Import psutil
    import_success = test_psutil_import()
    
    # Test 2: Test psutil functions
    if import_success:
        function_success = test_psutil_functions()
    else:
        function_success = False
    
    # Test 3: Test fallback
    fallback_success = test_fallback()
    
    print("\n" + "=" * 40)
    print("Test Results:")
    print(f"  psutil import: {'PASS' if import_success else 'FAIL'}")
    print(f"  psutil functions: {'PASS' if function_success else 'FAIL'}")
    print(f"  fallback: {'PASS' if fallback_success else 'FAIL'}")
    
    if import_success and function_success:
        print("\n✓ psutil is working correctly!")
        return 0
    elif fallback_success:
        print("\n✓ Fallback implementation is working!")
        return 0
    else:
        print("\n✗ All tests failed!")
        return 1

if __name__ == "__main__":
    sys.exit(main())
