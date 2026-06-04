

## Overview

**Dell Command Configure (DCC)** is available for installation through Install-dellcommandconfigure.ps1

Dell Command Configure allows administrators to view and modify BIOS settings from within Windows, making it an effective tool for preparing systems for Windows 11 upgrades.

# Dell Command Configure Location

All commands in this document reference the Dell Command Configure executable located at:

```
C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe
```

---

# 10 Example Use Cases

## 1. View All Available BIOS Settings

**Query Only**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" -H
```

**Use Case**

- Discover supported settings on a model
- Verify exact command names
- Troubleshoot unsupported commands

---

## 2. Check Current Boot Mode

**Query Only**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" BootOrder --ActiveBootList
```

**Typical Output**

```
ActiveBootList=Legacy
```

or

```
ActiveBootList=Uefi
```

**Use Case**

- Windows 11 readiness audits
- Verify device state before MBR2GPT conversion

---

## 3. Switch to UEFI Boot

**Changes Configuration**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" BootOrder --ActiveBootList=uefi
```

**Use Case**

- Windows 11 preparation
- Standardizing BIOS settings

---

## 4. Check Secure Boot Status

**Query Only**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --SecureBoot
```

**Typical Output**

```
SecureBoot=Enabled
```

or

```
SecureBoot=Disabled
```

---

## 5. Enable Secure Boot

**Changes Configuration**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --SecureBoot=Enable
```

**Use Case**

- Windows 11 compliance
- Security hardening

---

## 6. Check TPM Status

**Query Only**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --TpmSecurity
```

**Use Case**

- Verify TPM before deployment
- Audit Windows 11 requirements

Also verify from Windows:

```
Get-Tpm
```

---

## 7. Enable TPM

**Changes Configuration**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --TpmSecurity=Enabled
```

**Use Case**

- Windows 11 readiness
- Security compliance

**Note**

Many models require physical approval during the next reboot.

---

## 8. Configure Wake-on-LAN

**Changes Configuration**

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --WakeOnLan=LanOnly
```

**Use Case**

- Remote management
- Patch deployment
- After-hours maintenance

To check:

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --WakeOnLan
```

---

## 9. Set BIOS Admin Password

**Changes Configuration**

Set a BIOS Setup Password:

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --SetupPwd=NewPassword123
```

If a password already exists:

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --ValSetupPwd=CurrentPassword --SetupPwd=NewPassword123
```

**Use Case**

- Protect BIOS settings
- Prevent unauthorized boot changes

### Verify Password Exists

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --SetupPwd
```

Typical output:

```
SetupPwd=Installed
```

---

## 10. Save and Deploy a Standard BIOS Configuration

### Export Current Configuration

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --SaveConfig=C:\Temp\DellBIOS.ini
```

### Apply Configuration

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --RestoreBIOSSettings --infile=C:\Temp\DellBIOS.ini
```

**Use Case**

- New PC deployments
- Standardized BIOS baselines
- Large-scale remote management

# How to use DCC for remote Windows 11 readiness

## Step 1 – Verify Current Boot Mode

Check whether the system is currently configured for Legacy BIOS or UEFI.

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" BootOrder --ActiveBootList
```

Expected output will show either:

- `legacy`
- `uefi`

Document the current setting before proceeding.

---

## Step 2 – Configure Wake-on-LAN

Set Wake-on-LAN to LAN Only.

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --WakeOnLan=LanOnly
```

---

## Step 3 – Verify BitLocker Status

Review current BitLocker protection status.

```
Get-BitLockerVolume
```

Confirm the OS drive is protected before suspending protection.

---

## Step 4 – Suspend BitLocker

Suspend BitLocker prior to making boot configuration changes.

```
Suspend-BitLocker -MountPoint "C:" -RebootCount 2
```

Verify BitLocker is suspended:

```
Get-BitLockerVolume
```

---

## Step 5 – Validate MBR to GPT Conversion

Validate that the disk can be converted.

```
mbr2gpt /validate /allowFullOS
```

### Expected Result

You should receive a successful validation message similar to:

```
Validation completed successfully
```

If validation fails, resolve any reported disk layout issues before proceeding.

---

## Step 6 – Switch System to UEFI

Configure the system to use UEFI boot mode.

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" BootOrder --ActiveBootList=uefi
```

---

## Step 7 – Disable Legacy Option ROMs

Disable Legacy Option ROM support.

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --LegacyOrom=Disabled
```

---

## Step 8 – Convert Disk to GPT

Perform the disk conversion.

```
mbr2gpt /convert /allowFullOS
```

#### Expected Result

```
Conversion completed successfully
```

---

## Step 9 – Enable Secure Boot

Enable Secure Boot to meet Windows 11 requirements.

```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --secureboot=enable
```

---

## Step 10 – Verify GPT Partitions

Confirm that the disk is now GPT formatted.

```
Get-Partition | Select DiskNumber,PartitionNumber,DriveLetter,GptType,Size
```

Review the output for GPT partition types and EFI System Partition presence.

---

## Step 11 – Reboot the System

A reboot is required after enabling UEFI, Secure Boot, and converting the disk.

```
REBOOT REQUIRED
```

After rebooting, continue with TPM verification.

---

## Step 12 – Check TPM Status

Verify current TPM status.

```
Get-Tpm
```

Review:

- TpmPresent
- TpmReady
- TpmEnabled

---

## Step 13 – Enable TPM in BIOS

If TPM is disabled, enable it using Dell Command Configure.


```
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --TpmPpiPo=Enabled
& "C:\Program Files (x86)\Dell\Command Configure\X86_64\cctk.exe" --TpmSecurity=Enabled
```

---

## Step 14 – Reboot the System

```
REBOOT REQUIRED
```

---

## Step 15 – Enable TPM in Windows


After reboot is completed, verify TPM  is present. Sometimes you will need to restart twice before the device  TPM ownership changes.

```
Get-Tpm
Enable-TpmAutoProvisioning
Initialize-Tpm -AllowClear -AllowPhysicalPresence
```


## Step 16 – Last System Reboot - Hopefully

```
REBOOT REQUIRED
```

---

## Step 17 - Final Check

run

```
Get-Tpm
```


Confirm:

```
TpmPresent : TrueTpmReady   : TrueTpmEnabled : True
```

---

