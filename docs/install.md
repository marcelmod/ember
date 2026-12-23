# Install Ember

## VirtualBox

Turn on Intel Virtualization Technology (VT-x) in the BIOS first.

1. Create a VM with type **Linux** and version **Fedora (64-bit)**. Do not use unattended installation.
2. Use 7 GB of memory, 4 processors and a new 80 GB dynamically allocated disk.
3. Store the VM on a drive with at least 60 GB free.
4. In **System**, turn on **UEFI**.
5. In **Display**, choose **VMSVGA** with 128 MB of video memory. Turn on 3D acceleration, which Monolith needs.
6. Attach `ember-live-amd64.iso` as the optical disc and start the VM.
7. Choose **Launch Ember Installer**. If the screen stays black, restart and choose **Basic Graphics Mode**.
8. Open the installer, select the virtual disk, and choose to use the entire disk. This erases only the virtual disk.
9. Shut down, remove the ISO, and start the VM.
10. Take a snapshot named `clean install`.

## Dual boot with Windows

Do this only after the VM test passes.

1. Back up your files and save your BitLocker recovery key if BitLocker is on.
2. In Windows Disk Management, shrink a partition to leave at least 100 GB unallocated.
3. Turn off Windows Fast Startup.
4. Boot the ISO in UEFI mode.
5. In the installer, choose the option that uses **free space**. Do not choose **Use entire disk**.
6. On the review page, confirm that no Windows partition is listed for deletion. Stop if one is.

A separate drive for Ember is safer than sharing the Windows drive.
