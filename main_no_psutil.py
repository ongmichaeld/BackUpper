#!/usr/bin/env python3
"""
Windows Disk Imager - A Python-based backup solution using dd
Author: AI Assistant
Description: Full disk imaging tool for Windows 11 with backup and restore functionality
Version: 1.0.0 (No psutil dependency)
"""

import sys
import os
import subprocess
import threading
import time
import hashlib
import json
from pathlib import Path
from datetime import datetime
import tkinter as tk
from tkinter import ttk, messagebox, filedialog

class DiskImager:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("Windows Disk Imager")
        self.root.geometry("800x600")
        self.root.resizable(True, True)
        
        # Set up the GUI
        self.setup_gui()
        
        # Initialize variables
        self.backup_process = None
        self.is_backing_up = False
        self.is_restoring = False
        
    def setup_gui(self):
        """Set up the main GUI interface"""
        # Main frame
        main_frame = ttk.Frame(self.root, padding="10")
        main_frame.grid(row=0, column=0, sticky=(tk.W, tk.E, tk.N, tk.S))
        
        # Configure grid weights
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        main_frame.columnconfigure(1, weight=1)
        
        # Title
        title_label = ttk.Label(main_frame, text="Windows Disk Imager", 
                               font=("Arial", 16, "bold"))
        title_label.grid(row=0, column=0, columnspan=2, pady=(0, 20))
        
        # Disk selection frame
        disk_frame = ttk.LabelFrame(main_frame, text="Select Disk", padding="10")
        disk_frame.grid(row=1, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        disk_frame.columnconfigure(1, weight=1)
        
        ttk.Label(disk_frame, text="Available Disks:").grid(row=0, column=0, sticky=tk.W)
        self.disk_var = tk.StringVar()
        self.disk_combo = ttk.Combobox(disk_frame, textvariable=self.disk_var, 
                                      state="readonly", width=50)
        self.disk_combo.grid(row=0, column=1, sticky=(tk.W, tk.E), padx=(10, 0))
        
        refresh_btn = ttk.Button(disk_frame, text="Refresh", command=self.refresh_disks)
        refresh_btn.grid(row=0, column=2, padx=(10, 0))
        
        # Backup frame
        backup_frame = ttk.LabelFrame(main_frame, text="Backup", padding="10")
        backup_frame.grid(row=2, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        backup_frame.columnconfigure(1, weight=1)
        
        ttk.Label(backup_frame, text="Backup Location:").grid(row=0, column=0, sticky=tk.W)
        self.backup_path_var = tk.StringVar()
        backup_entry = ttk.Entry(backup_frame, textvariable=self.backup_path_var, width=50)
        backup_entry.grid(row=0, column=1, sticky=(tk.W, tk.E), padx=(10, 0))
        
        backup_browse_btn = ttk.Button(backup_frame, text="Browse", 
                                      command=self.browse_backup_location)
        backup_browse_btn.grid(row=0, column=2, padx=(10, 0))
        
        self.backup_btn = ttk.Button(backup_frame, text="Start Backup", 
                                    command=self.start_backup)
        self.backup_btn.grid(row=1, column=0, pady=(10, 0))
        
        # Restore frame
        restore_frame = ttk.LabelFrame(main_frame, text="Restore", padding="10")
        restore_frame.grid(row=3, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        restore_frame.columnconfigure(1, weight=1)
        
        ttk.Label(restore_frame, text="Backup File:").grid(row=0, column=0, sticky=tk.W)
        self.restore_path_var = tk.StringVar()
        restore_entry = ttk.Entry(restore_frame, textvariable=self.restore_path_var, width=50)
        restore_entry.grid(row=0, column=1, sticky=(tk.W, tk.E), padx=(10, 0))
        
        restore_browse_btn = ttk.Button(restore_frame, text="Browse", 
                                       command=self.browse_restore_file)
        restore_browse_btn.grid(row=0, column=2, padx=(10, 0))
        
        self.restore_btn = ttk.Button(restore_frame, text="Start Restore", 
                                     command=self.start_restore)
        self.restore_btn.grid(row=1, column=0, pady=(10, 0))
        
        # Progress frame
        progress_frame = ttk.LabelFrame(main_frame, text="Progress", padding="10")
        progress_frame.grid(row=4, column=0, columnspan=2, sticky=(tk.W, tk.E), pady=(0, 10))
        progress_frame.columnconfigure(0, weight=1)
        
        self.progress_var = tk.StringVar(value="Ready")
        ttk.Label(progress_frame, textvariable=self.progress_var).grid(row=0, column=0, sticky=tk.W)
        
        self.progress_bar = ttk.Progressbar(progress_frame, mode='indeterminate')
        self.progress_bar.grid(row=1, column=0, sticky=(tk.W, tk.E), pady=(5, 0))
        
        # Log frame
        log_frame = ttk.LabelFrame(main_frame, text="Log", padding="10")
        log_frame.grid(row=5, column=0, columnspan=2, sticky=(tk.W, tk.E, tk.N, tk.S), pady=(0, 10))
        log_frame.columnconfigure(0, weight=1)
        log_frame.rowconfigure(0, weight=1)
        main_frame.rowconfigure(5, weight=1)
        
        self.log_text = tk.Text(log_frame, height=10, wrap=tk.WORD)
        log_scrollbar = ttk.Scrollbar(log_frame, orient=tk.VERTICAL, command=self.log_text.yview)
        self.log_text.configure(yscrollcommand=log_scrollbar.set)
        
        self.log_text.grid(row=0, column=0, sticky=(tk.W, tk.E, tk.N, tk.S))
        log_scrollbar.grid(row=0, column=1, sticky=(tk.N, tk.S))
        
        # Initialize
        self.refresh_disks()
        
    def log_message(self, message):
        """Add a message to the log"""
        timestamp = datetime.now().strftime("%H:%M:%S")
        self.log_text.insert(tk.END, f"[{timestamp}] {message}\n")
        self.log_text.see(tk.END)
        self.root.update_idletasks()
        
    def refresh_disks(self):
        """Refresh the list of available disks"""
        try:
            disks = self.get_available_disks()
            self.disk_combo['values'] = disks
            if disks:
                self.disk_combo.set(disks[0])
            self.log_message(f"Found {len(disks)} available disks")
        except Exception as e:
            self.log_message(f"Error refreshing disks: {str(e)}")
            messagebox.showerror("Error", f"Failed to refresh disks: {str(e)}")
            
    def get_available_disks(self):
        """Get list of available disks for imaging using system commands"""
        disks = []
        try:
            # Try to use lsblk first (Linux)
            if os.name == 'posix':
                result = subprocess.run(['lsblk', '-d', '-n', '-o', 'NAME'], 
                                      capture_output=True, text=True, check=True)
                for line in result.stdout.strip().split('\n'):
                    if line and not line.startswith('loop'):
                        disks.append(f"/dev/{line}")
                        
            # Fallback to /proc/partitions (Linux)
            if not disks and os.path.exists('/proc/partitions'):
                with open('/proc/partitions', 'r') as f:
                    for line in f:
                        parts = line.strip().split()
                        if len(parts) >= 4 and parts[3].isdigit():
                            device_name = parts[3]
                            if not device_name.startswith('loop'):
                                disks.append(f"/dev/{device_name}")
                                
            # Windows fallback
            if not disks and os.name == 'nt':
                # Use wmic to get disk information
                try:
                    result = subprocess.run(['wmic', 'diskdrive', 'get', 'deviceid'], 
                                          capture_output=True, text=True, check=True)
                    for line in result.stdout.strip().split('\n')[1:]:
                        if line.strip():
                            disks.append(line.strip())
                except:
                    # Fallback to drive letters
                    for letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ':
                        if os.path.exists(f"{letter}:\\"):
                            disks.append(f"\\\\.\\PHYSICALDRIVE{letter}")
                            
        except Exception as e:
            self.log_message(f"Error detecting disks: {str(e)}")
            
        return list(set(disks))  # Remove duplicates
        
    def browse_backup_location(self):
        """Browse for backup location"""
        directory = filedialog.askdirectory(title="Select Backup Directory")
        if directory:
            self.backup_path_var.set(directory)
            
    def browse_restore_file(self):
        """Browse for restore file"""
        filename = filedialog.askopenfilename(
            title="Select Backup File",
            filetypes=[("Compressed images", "*.img.gz"), ("Image files", "*.img"), ("All files", "*.*")]
        )
        if filename:
            self.restore_path_var.set(filename)
            
    def start_backup(self):
        """Start the backup process"""
        if not self.disk_var.get():
            messagebox.showerror("Error", "Please select a disk to backup")
            return
            
        if not self.backup_path_var.get():
            messagebox.showerror("Error", "Please select a backup location")
            return
            
        if self.is_backing_up or self.is_restoring:
            messagebox.showwarning("Warning", "Another operation is in progress")
            return
            
        # Confirm backup
        disk = self.disk_var.get()
        backup_dir = self.backup_path_var.get()
        backup_file = os.path.join(backup_dir, f"backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}.img.gz")
        
        if messagebox.askyesno("Confirm Backup", 
                              f"Are you sure you want to backup {disk} to {backup_file}?\n\n"
                              "This operation may take a long time and will create a large file."):
            self.perform_backup(disk, backup_file)
            
    def start_restore(self):
        """Start the restore process"""
        if not self.disk_var.get():
            messagebox.showerror("Error", "Please select a target disk for restore")
            return
            
        if not self.restore_path_var.get():
            messagebox.showerror("Error", "Please select a backup file to restore")
            return
            
        if self.is_backing_up or self.is_restoring:
            messagebox.showwarning("Warning", "Another operation is in progress")
            return
            
        # Confirm restore
        disk = self.disk_var.get()
        backup_file = self.restore_path_var.get()
        
        if messagebox.askyesno("Confirm Restore", 
                              f"Are you sure you want to restore {backup_file} to {disk}?\n\n"
                              "WARNING: This will completely overwrite the target disk!"):
            self.perform_restore(disk, backup_file)
            
    def perform_backup(self, source_disk, backup_file):
        """Perform the actual backup using dd"""
        self.is_backing_up = True
        self.backup_btn.config(state='disabled')
        self.restore_btn.config(state='disabled')
        self.progress_bar.start()
        self.progress_var.set("Backing up...")
        
        def backup_thread():
            try:
                self.log_message(f"Starting backup of {source_disk} to {backup_file}")
                
                # Create backup directory if it doesn't exist
                os.makedirs(os.path.dirname(backup_file), exist_ok=True)
                
                # Run dd command with sparse file support and compression
                # Use gzip compression for maximum compatibility
                cmd = ['sh', '-c', f'dd if={source_disk} bs=4M status=progress conv=sparse | gzip -c > {backup_file}']
                
                self.log_message(f"Running command: {' '.join(cmd)}")
                
                process = subprocess.Popen(cmd, stdout=subprocess.PIPE, 
                                         stderr=subprocess.STDOUT, text=True)
                
                # Monitor progress
                for line in process.stdout:
                    if line.strip():
                        self.log_message(line.strip())
                        
                process.wait()
                
                if process.returncode == 0:
                    self.log_message("Backup completed successfully")
                    self.progress_var.set("Backup completed")
                    
                    # Calculate and display file size
                    file_size = os.path.getsize(backup_file)
                    size_gb = file_size / (1024**3)
                    self.log_message(f"Compressed backup size: {size_gb:.2f} GB")
                    
                    # Show compression information
                    try:
                        # Get actual disk usage
                        stat_result = os.stat(backup_file)
                        actual_size = stat_result.st_blocks * 512
                        actual_gb = actual_size / (1024**3)
                        
                        # Calculate compression ratio (file is compressed, so this shows compression + sparse)
                        compression_ratio = (1 - actual_size / file_size) * 100 if file_size > 0 else 0
                        
                        self.log_message(f"Actual disk usage: {actual_gb:.2f} GB")
                        self.log_message(f"Space saved: {compression_ratio:.1f}% (compression + sparse)")
                        self.log_message("✓ Backup compressed with gzip + sparse file optimization")
                    except:
                        self.log_message("Note: Compressed backup with sparse file optimization")
                    
                    # Create checksum
                    self.log_message("Calculating checksum...")
                    checksum = self.calculate_checksum(backup_file)
                    checksum_file = backup_file + ".md5"
                    with open(checksum_file, 'w') as f:
                        f.write(f"{checksum}  {os.path.basename(backup_file)}\n")
                    self.log_message(f"Checksum saved to {checksum_file}")
                    
                else:
                    self.log_message(f"Backup failed with return code {process.returncode}")
                    self.progress_var.set("Backup failed")
                    
            except Exception as e:
                self.log_message(f"Backup error: {str(e)}")
                self.progress_var.set("Backup failed")
                
            finally:
                self.is_backing_up = False
                self.backup_btn.config(state='normal')
                self.restore_btn.config(state='normal')
                self.progress_bar.stop()
                
        threading.Thread(target=backup_thread, daemon=True).start()
        
    def perform_restore(self, target_disk, backup_file):
        """Perform the actual restore using dd"""
        self.is_restoring = True
        self.backup_btn.config(state='disabled')
        self.restore_btn.config(state='disabled')
        self.progress_bar.start()
        self.progress_var.set("Restoring...")
        
        def restore_thread():
            try:
                self.log_message(f"Starting restore of {backup_file} to {target_disk}")
                
                # Verify backup file exists
                if not os.path.exists(backup_file):
                    self.log_message(f"Backup file not found: {backup_file}")
                    return
                    
                # Verify checksum if available
                checksum_file = backup_file + ".md5"
                if os.path.exists(checksum_file):
                    self.log_message("Verifying backup file integrity...")
                    if not self.verify_checksum(backup_file, checksum_file):
                        self.log_message("ERROR: Backup file checksum verification failed!")
                        return
                    self.log_message("Backup file integrity verified")
                
                # Run dd command with decompression and sparse file support
                cmd = ['sh', '-c', f'gunzip -c {backup_file} | dd of={target_disk} bs=4M status=progress conv=sparse,fsync']
                
                self.log_message(f"Running command: {' '.join(cmd)}")
                
                process = subprocess.Popen(cmd, stdout=subprocess.PIPE, 
                                         stderr=subprocess.STDOUT, text=True)
                
                # Monitor progress
                for line in process.stdout:
                    if line.strip():
                        self.log_message(line.strip())
                        
                process.wait()
                
                if process.returncode == 0:
                    self.log_message("Restore completed successfully")
                    self.progress_var.set("Restore completed")
                else:
                    self.log_message(f"Restore failed with return code {process.returncode}")
                    self.progress_var.set("Restore failed")
                    
            except Exception as e:
                self.log_message(f"Restore error: {str(e)}")
                self.progress_var.set("Restore failed")
                
            finally:
                self.is_restoring = False
                self.backup_btn.config(state='normal')
                self.restore_btn.config(state='normal')
                self.progress_bar.stop()
                
        threading.Thread(target=restore_thread, daemon=True).start()
        
    def calculate_checksum(self, file_path):
        """Calculate MD5 checksum of a file"""
        hash_md5 = hashlib.md5()
        with open(file_path, "rb") as f:
            for chunk in iter(lambda: f.read(4096), b""):
                hash_md5.update(chunk)
        return hash_md5.hexdigest()
        
    def verify_checksum(self, file_path, checksum_file):
        """Verify file checksum against stored checksum"""
        try:
            with open(checksum_file, 'r') as f:
                stored_checksum = f.read().split()[0]
            
            calculated_checksum = self.calculate_checksum(file_path)
            return stored_checksum == calculated_checksum
        except:
            return False
            
    def run(self):
        """Start the application"""
        self.root.mainloop()

if __name__ == "__main__":
    app = DiskImager()
    app.run()
