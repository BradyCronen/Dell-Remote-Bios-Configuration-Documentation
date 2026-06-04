function Install-dellcommandconfigure {
    $DisplayName = "Dell Command Configure"
    $Url = "https://dl.dell.com/FOLDER14333137M/1/Dell-Command-Configure-Application_F2V9N_WIN64_5.2.2.292_A00.EXE"

    $WorkDir = Join-Path $WorkRoot "DellCommandConfigure"
    $ExtractDir = Join-Path $WorkDir "Extract"
    $InstallerPath = Join-Path $WorkDir "DellCommandConfigure.exe"
    $MsiPath = Join-Path $ExtractDir "Command_Configure.msi"
    $LogPath = Join-Path $WorkDir "DellCommandConfigure-install.log"

    $DeviceName = $env:COMPUTERNAME

    # Silently install VC++ 2015-2022 Redistributable x64 if missing
    $VcRedistKey = "HKLM:\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\X64"
    $VcRedistUrl = "https://aka.ms/vs/17/release/vc_redist.x64.exe"
    $VcRedistPath = Join-Path $WorkDir "vc_redist.x64.exe"
    
    $VcRedistInstalled = $false
    
    try {
        $VcRedist = Get-ItemProperty -Path $VcRedistKey -ErrorAction Stop
    
        if ($VcRedist.Installed -eq 1) {
            $VcRedistInstalled = $true
            Write-Log "VC++ 2015-2022 Redistributable x64 detected."
        }
    }
    catch {
        Write-Log "VC++ 2015-2022 Redistributable x64 not detected."
    }
    
    if (-not $VcRedistInstalled) {
        Write-Log "Installing VC++ 2015-2022 Redistributable x64 dependency."
    
        Invoke-DownloadWithProgress `
            -Url $VcRedistUrl `
            -OutFile $VcRedistPath `
            -DisplayName "Microsoft Visual C++ Redistributable x64" | Out-Null
    
        $VcProcess = Start-Process `
            -FilePath $VcRedistPath `
            -ArgumentList "/install /quiet /norestart" `
            -Wait `
            -PassThru
    
        Write-Log "VC++ Redistributable installer exit code: $($VcProcess.ExitCode)"
    
        if ($VcProcess.ExitCode -notin @(0, 3010, 1638)) {
            throw "VC++ Redistributable install failed with exit code $($VcProcess.ExitCode)"
        }
    }

    try {
        Write-Status "Preparing $DisplayName install..."

        if (Test-Path $WorkDir) {
            Remove-Item $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
        }

        New-Item -ItemType Directory -Path $WorkDir -Force | Out-Null
        New-Item -ItemType Directory -Path $ExtractDir -Force | Out-Null

        Invoke-DownloadWithProgress `
            -Url $Url `
            -OutFile $InstallerPath `
            -DisplayName $DisplayName | Out-Null

        Write-Status "Extracting $DisplayName installer..."
        $ExtractProcess = Start-Process `
            -FilePath $InstallerPath `
            -ArgumentList "/s /e=`"$ExtractDir`"" `
            -Wait `
            -PassThru

        Write-Log "$DisplayName extraction exit code: $($ExtractProcess.ExitCode)"

        if (-not (Test-Path $MsiPath)) {
            throw "Command_Configure.msi was not found after extraction: $MsiPath"
        }

        Write-Status "Installing $DisplayName with device name $DeviceName..."

        $MsiArgs = @(
            "/i `"$MsiPath`""
            "/qn"
            "/norestart"
            "ALLUSERS=1"
            "ADDLOCAL=DTK,DTKGUI"
            "USERNAME=`"$DeviceName`""
            'COMPANYNAME="Riverview LLP"'
            "/l*v `"$LogPath`""
        ) -join " "

        Write-Log "Running msiexec.exe $MsiArgs"

        $InstallProcess = Start-Process `
            -FilePath "msiexec.exe" `
            -ArgumentList $MsiArgs `
            -Wait `
            -PassThru

        Write-Status "$DisplayName install completed with exit code $($InstallProcess.ExitCode)."
        Write-Log "$DisplayName install exit code: $($InstallProcess.ExitCode)"


        if ($InstallProcess.ExitCode -in @(0, 3010, 1641)) {
            $ShortcutPath = "C:\Users\Public\Desktop\Dell Command Configure Wizard.lnk"
        
            Write-Status "Removing Dell Command Configure desktop shortcut..."
        
            try {
                if (Test-Path -LiteralPath $ShortcutPath) {
                    Remove-Item -LiteralPath $ShortcutPath -Force -ErrorAction Stop
                    Write-Log "Removed shortcut: $ShortcutPath"
                }
                else {
                    Write-Log "Shortcut not found: $ShortcutPath"
                }
            }
            catch {
                Write-Log "Could not remove shortcut $ShortcutPath`: $_"
            }
        }
        
        else {
            Write-Status "$DisplayName install failed with exit code $($InstallProcess.ExitCode)."
            Write-Log "$DisplayName install failed with exit code $($InstallProcess.ExitCode). See log: $LogPath"
        }

    }
    catch {
        Write-Status "$DisplayName install failed."
        Write-Log "$DisplayName install failed: $_"
    }
}

Install-dellcommandconfigure