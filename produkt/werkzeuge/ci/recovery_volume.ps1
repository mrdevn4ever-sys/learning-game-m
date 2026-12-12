# Ausschliesslich fuer den wegwerfbaren GitHub-Windows-Runner.
# Kein SUBST, kein Hyper-V-Modul und keine Auswahl eines vorhandenen Datentraegers.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][ValidateSet('Prepare', 'Cleanup')][string]$Mode,
    [string]$OwnerToken = '',
    [string]$DiskId = ''
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Schutz vor versehentlichen lokalen Aufrufen, keine Sicherheitsgrenze gegen
# einen privilegierten Prozess, der Runnerumgebung oder Storage austauscht.
function Assert-HostedRunner {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or
        -not [Environment]::Is64BitProcess -or
        $env:RUNNER_ARCH -cne 'X64' -or
        $env:RUNNER_TEMP -notmatch '^[A-EG-Za-eg-z]:[\\/]' -or
        $env:GITHUB_ACTIONS -cne 'true' -or $env:RUNNER_ENVIRONMENT -cne 'github-hosted' -or
        $env:RUNNER_OS -cne 'Windows' -or $env:GITHUB_JOB -cne 'recovery-drill' -or
        ($env:ImageOS -notmatch '^win[0-9]{2,4}$' -and $env:ImageOS -cnotmatch '\Awin25-vs2026\z') -or
        $env:GITHUB_RUN_ID -notmatch '^[1-9][0-9]*$' -or
        $env:GITHUB_RUN_ATTEMPT -notmatch '^[1-9][0-9]*$') {
        # Nur Wahrheitswerte der unveraenderten Teilbedingungen, keine Rohumgebung.
        Write-Output ('Recovery host predicates: Win32NT={0}; Is64BitProcess={1}; RUNNER_ARCH={2}; RUNNER_TEMP={3}; GITHUB_ACTIONS={4}; RUNNER_ENVIRONMENT={5}; RUNNER_OS={6}; GITHUB_JOB={7}; ImageOS={8}; GITHUB_RUN_ID={9}; GITHUB_RUN_ATTEMPT={10}' -f
            ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT),
            [Environment]::Is64BitProcess,
            ($env:RUNNER_ARCH -ceq 'X64'),
            ($env:RUNNER_TEMP -match '^[A-EG-Za-eg-z]:[\\/]'),
            ($env:GITHUB_ACTIONS -ceq 'true'), ($env:RUNNER_ENVIRONMENT -ceq 'github-hosted'),
            ($env:RUNNER_OS -ceq 'Windows'), ($env:GITHUB_JOB -ceq 'recovery-drill'),
            (($env:ImageOS -match '^win[0-9]{2,4}$') -or $env:ImageOS -cmatch '\Awin25-vs2026\z'),
            ($env:GITHUB_RUN_ID -match '^[1-9][0-9]*$'),
            ($env:GITHUB_RUN_ATTEMPT -match '^[1-9][0-9]*$'))
        throw 'Nur ein echter wegwerfbarer GitHub-Windows-Recovery-Job ist erlaubt.'
    }
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Runner hat keine administrativen Rechte; keine Einrichtung.'
    }
}

function Initialize-NativeSupport {
    if ('ChnobelRecovery.Native' -as [type]) { return }
    # Win32-VHD-API; Version-1-Strukturen fuer x64, keine physischen Quell-/Elterndisks.
    # https://learn.microsoft.com/windows/win32/api/virtdisk/nf-virtdisk-createvirtualdisk
    Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Win32.SafeHandles;
namespace ChnobelRecovery {
    public static class Native {
        [StructLayout(LayoutKind.Sequential)]
        public struct StorageType { public uint DeviceId; public Guid VendorId; }
        [StructLayout(LayoutKind.Sequential)]
        public struct CreateV1 {
            public Guid UniqueId; public ulong MaximumSize;
            public uint BlockSize; public uint SectorSize;
            public IntPtr ParentPath; public IntPtr SourcePath;
        }
        [StructLayout(LayoutKind.Sequential)]
        public struct CreateParameters { public uint Version; public CreateV1 V1; }
        [StructLayout(LayoutKind.Sequential)]
        public struct OpenParameters { public uint Version; public uint RWDepth; }
        public sealed class Identity {
            public Guid Id; public ulong Size; public uint Subtype;
        }
        [DllImport("virtdisk.dll", CharSet = CharSet.Unicode)]
        private static extern uint CreateVirtualDisk(ref StorageType type, string path, uint access,
            IntPtr security, uint flags, uint providerFlags, ref CreateParameters parameters,
            IntPtr overlapped, out SafeFileHandle handle);
        [DllImport("virtdisk.dll", CharSet = CharSet.Unicode)]
        private static extern uint OpenVirtualDisk(ref StorageType type, string path, uint access,
            uint flags, ref OpenParameters parameters, out SafeFileHandle handle);
        [DllImport("virtdisk.dll")]
        private static extern uint GetVirtualDiskInformation(SafeFileHandle handle, ref uint size,
            IntPtr info, out uint used);
        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern uint QueryDosDevice(string name, StringBuilder target, int length);
        private static StorageType VhdType() {
            return new StorageType { DeviceId = 2, VendorId = new Guid("ec984aec-a0f9-47e9-901f-71415a66345b") };
        }
        private static void Check(uint code) { if (code != 0) throw new Win32Exception((int)code); }
        // Reine ABI-Pruefung: keine Win32-Aufrufe, auch fuer lokale Selbsttests.
        public static void ValidateLayout() {
            if (IntPtr.Size != 8 || Marshal.SizeOf(typeof(StorageType)) != 20 ||
                Marshal.OffsetOf(typeof(StorageType), "VendorId").ToInt32() != 4 ||
                Marshal.SizeOf(typeof(CreateV1)) != 48 ||
                Marshal.OffsetOf(typeof(CreateV1), "MaximumSize").ToInt32() != 16 ||
                Marshal.OffsetOf(typeof(CreateV1), "ParentPath").ToInt32() != 32 ||
                Marshal.OffsetOf(typeof(CreateV1), "SourcePath").ToInt32() != 40 ||
                Marshal.SizeOf(typeof(CreateParameters)) != 56 ||
                Marshal.OffsetOf(typeof(CreateParameters), "V1").ToInt32() != 8 ||
                Marshal.SizeOf(typeof(OpenParameters)) != 8)
                throw new InvalidOperationException("Unerwartetes x64-VHD-ABI.");
        }
        public static void CreateNew(string path, Guid id) {
            ValidateLayout();
            if (id == Guid.Empty) throw new InvalidOperationException("VHD-Parameter ungueltig.");
            StorageType type = VhdType();
            CreateParameters p = new CreateParameters { Version = 1,
                V1 = new CreateV1 { UniqueId = id, MaximumSize = 512UL * 1024 * 1024,
                    BlockSize = 0, SectorSize = 512, ParentPath = IntPtr.Zero, SourcePath = IntPtr.Zero } };
            SafeFileHandle handle;
            // Flags 0: dynamisch, nicht voralloziert. Create scheitert bei vorhandener Datei.
            uint code = CreateVirtualDisk(ref type, path, 0x003f0000, IntPtr.Zero, 0, 0,
                ref p, IntPtr.Zero, out handle);
            using (handle) { Check(code); }
        }
        private static void ReadInfo(SafeFileHandle handle, IntPtr buffer, int version, uint minimumUsed) {
            for (int i = 0; i < 256; i++) Marshal.WriteByte(buffer, i, 0);
            Marshal.WriteInt32(buffer, version);
            uint size = 256, used;
            Check(GetVirtualDiskInformation(handle, ref size, buffer, out used));
            if (used < minimumUsed || used > 256)
                throw new InvalidOperationException("Unvollstaendige VHD-Identitaet.");
        }
        public static Identity ReadIdentity(string path) {
            ValidateLayout();
            StorageType type = VhdType();
            OpenParameters p = new OpenParameters { Version = 1, RWDepth = 0 };
            SafeFileHandle handle;
            // GET_INFO | DETACH: letzteres ist zum Oeffnen permanent angehaengter Images erforderlich.
            uint code = OpenVirtualDisk(ref type, path, 0x000c0000, 0, ref p, out handle);
            using (handle) {
                Check(code);
                IntPtr buffer = Marshal.AllocHGlobal(256);
                try {
                    Identity result = new Identity();
                    ReadInfo(handle, buffer, 2, 24); // IDENTIFIER
                    result.Id = (Guid)Marshal.PtrToStructure(IntPtr.Add(buffer, 8), typeof(Guid));
                    ReadInfo(handle, buffer, 1, 32); // SIZE.VirtualSize
                    result.Size = (ulong)Marshal.ReadInt64(buffer, 8);
                    ReadInfo(handle, buffer, 7, 12); // PROVIDER_SUBTYPE: 3 = dynamisches VHD
                    result.Subtype = (uint)Marshal.ReadInt32(buffer, 8);
                    return result;
                } finally { Marshal.FreeHGlobal(buffer); }
            }
        }
        public static string DosDevice(string name) {
            StringBuilder target = new StringBuilder(32768);
            if (QueryDosDevice(name, target, target.Capacity) != 0) return target.ToString();
            int error = Marshal.GetLastWin32Error();
            if (error == 2) return null; // ERROR_FILE_NOT_FOUND, kein Laufwerksalias
            throw new Win32Exception(error);
        }
    }
}
'@
    [ChnobelRecovery.Native]::ValidateLayout()
}

function Assert-NoReparsePath([string]$Path) {
    $current = [IO.Path]::GetFullPath($Path)
    while ($current) {
        $item = Get-Item -LiteralPath $current -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw 'Reparse-Pfad verweigert.'
        }
        $parent = [IO.Directory]::GetParent($current)
        if ($null -eq $parent) { break }
        $current = $parent.FullName
    }
}

function Get-VolumeContext([string]$Token) {
    if ($Token -cnotmatch '^[0-9a-f]{32}$' -or [guid]$Token -eq [guid]::Empty) {
        throw 'Ungueltige Eigentumskennung.'
    }
    if ($env:RUNNER_TEMP -notmatch '^[A-Za-z]:[\\/]' -or $env:RUNNER_TEMP -match '[\r\n]') {
        throw 'Kein lokales Runner-Tempverzeichnis.'
    }
    $temp = [IO.Path]::GetFullPath($env:RUNNER_TEMP).TrimEnd('\', '/')
    if ($temp.Length -le 3) { throw 'Runner-Temp darf keine Laufwerkswurzel sein.' }
    Assert-NoReparsePath $temp
    $root = Join-Path $temp ("chnobel-recovery-$env:GITHUB_RUN_ID-$env:GITHUB_RUN_ATTEMPT-$Token")
    return [pscustomobject]@{ Root = $root; Image = (Join-Path $root 'recovery.vhd'); Token = $Token }
}

function Get-RecoveryDosDevice { return [ChnobelRecovery.Native]::DosDevice('F:') }
function New-RecoveryImage($Context) { [ChnobelRecovery.Native]::CreateNew($Context.Image, [guid]$Context.Token) }
function Read-RecoveryIdentity($Context) { return [ChnobelRecovery.Native]::ReadIdentity($Context.Image) }

function Assert-FreeLetter {
    if ((Get-RecoveryDosDevice) -or ([Environment]::GetLogicalDrives() -contains 'F:\') -or
        (Get-PSDrive -Name F -ErrorAction SilentlyContinue) -or
        (Test-Path -LiteralPath 'F:\') -or (Get-Partition | Where-Object DriveLetter -EQ 'F')) {
        throw 'F: ist bereits belegt und wird nicht veraendert.'
    }
}

function Assert-OwnedImage($Context) {
    Assert-NoReparsePath $Context.Image
    $identity = Read-RecoveryIdentity $Context
    if ($identity.Id -ne [guid]$Context.Token -or $identity.Size -ne 512MB -or $identity.Subtype -ne 3) {
        throw 'Image-ID, Groesse oder dynamischer VHD-Typ abweichend.'
    }
}

function Get-OwnedDisk($Context, [string]$ExpectedId = '') {
    Assert-OwnedImage $Context
    $images = @(Get-DiskImage -ImagePath $Context.Image)
    if ($images.Count -ne 1 -or -not $images[0].Attached -or $images[0].ImagePath -ine $Context.Image) {
        throw 'Eigenes Image ist nicht eindeutig angehaengt.'
    }
    $disks = @($images[0] | Get-Disk)
    if ($disks.Count -ne 1) { throw 'Image muss genau einen Datentraeger besitzen.' }
    $disk = $disks[0]
    if ($images[0].DevicePath -ine "\\.\PhysicalDrive$($disk.Number)" -or
        $disk.Number -lt 0 -or $disk.BusType -ne 'File Backed Virtual' -or $disk.Size -ne 512MB -or
        $disk.IsBoot -or $disk.IsSystem -or $disk.IsReadOnly -or $disk.IsOffline) {
        throw 'Datentraeger ist nicht das eigene kleine beschreibbare VHD.'
    }
    if ($ExpectedId -and ($disk.PartitionStyle -ne 'GPT' -or [string]$disk.Guid -ine $ExpectedId)) {
        throw 'GPT-Disk-ID abweichend; keine Mutation.'
    }
    return $disk
}

function Assert-RecoveryLetterOwner($Disk) {
    # Keine unterdrueckten Storagefehler und keine Diskwahl anhand von F:.
    $assigned = @(Get-Partition | Where-Object DriveLetter -EQ 'F')
    $dos = Get-RecoveryDosDevice
    if ($assigned.Count -eq 0) {
        Assert-FreeLetter
        return
    }
    if ($assigned.Count -ne 1 -or $assigned[0].DiskNumber -ne $Disk.Number -or
        $assigned[0].IsBoot -or $assigned[0].IsSystem -or
        $dos -notmatch '^\\Device\\HarddiskVolume[0-9]+$') {
        throw 'F: ist kein eindeutiges Volume des eigenen Images.'
    }
}

function Get-OwnedPartition($Context, [string]$ExpectedId, $ExpectedPartition) {
    $disk = Get-OwnedDisk $Context $ExpectedId
    $parts = @(Get-Partition -DiskNumber $disk.Number -PartitionNumber $ExpectedPartition.PartitionNumber)
    if ($parts.Count -ne 1 -or $parts[0].DiskNumber -ne $disk.Number -or
        $parts[0].PartitionNumber -ne $ExpectedPartition.PartitionNumber -or
        -not $ExpectedPartition.Guid -or [guid]$ExpectedPartition.Guid -eq [guid]::Empty -or
        $parts[0].Guid -ine $ExpectedPartition.Guid -or
        [guid]$parts[0].GptType -ne [guid]'ebd0a0a2-b9e5-4433-87c0-68b6b72699c7' -or
        $parts[0].IsBoot -or $parts[0].IsSystem) {
        throw 'Partitionsidentitaet abweichend.'
    }
    return $parts[0]
}

function Prepare-RecoveryVolume {
    Assert-FreeLetter
    $context = Get-VolumeContext ([guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $context.Root | Out-Null
    # Vor der ersten Imageoperation publizieren: Cleanup greift auch nach Teilausfall.
    "owner=$($context.Token)" | Out-File -FilePath $env:GITHUB_OUTPUT -Encoding utf8 -Append
    $id = ''
    try {
        New-RecoveryImage $context
        Assert-OwnedImage $context
        Mount-DiskImage -ImagePath $context.Image -StorageType VHD -Access ReadWrite -NoDriveLetter | Out-Null
        $disk = Get-OwnedDisk $context
        if ($disk.PartitionStyle -ne 'RAW' -or $disk.NumberOfPartitions -ne 0) {
            throw 'Nur das neue leere Image darf initialisiert werden.'
        }
        Initialize-Disk -InputObject $disk -PartitionStyle GPT -Confirm:$false | Out-Null
        $disk = Get-OwnedDisk $context
        if ($disk.PartitionStyle -ne 'GPT' -or -not $disk.Guid -or [guid]$disk.Guid -eq [guid]::Empty) {
            throw 'Keine eindeutige GPT-Disk-ID nach Initialisierung.'
        }
        $id = [string]$disk.Guid
        "disk-id=$id" | Out-File -FilePath $env:GITHUB_OUTPUT -Encoding utf8 -Append
        $disk = Get-OwnedDisk $context $id
        $part = New-Partition -InputObject $disk -UseMaximumSize -AssignDriveLetter:$false `
            -GptType '{EBD0A0A2-B9E5-4433-87C0-68B6B72699C7}'
        $part = Get-OwnedPartition $context $id $part
        if ($part.DriveLetter) { throw 'Neue Partition hat unerwartet einen Laufwerksbuchstaben.' }
        # Nie Format-Volume -DriveLetter: nur die eben erzeugte, erneut gebundene Partition.
        Format-Volume -Partition $part -FileSystem NTFS -NewFileSystemLabel 'ChnobelRecovery' -Confirm:$false | Out-Null
        Assert-FreeLetter
        $part = Get-OwnedPartition $context $id $part
        Set-Partition -InputObject $part -NewDriveLetter F -Confirm:$false
        $part = Get-OwnedPartition $context $id $part
        Assert-RecoveryLetterOwner (Get-OwnedDisk $context $id)
        $assigned = @(Get-Partition -DriveLetter F)
        $volumes = @(Get-Volume -Partition $part)
        if ($assigned.Count -ne 1 -or $assigned[0].DiskNumber -ne $part.DiskNumber -or
            $assigned[0].Guid -ine $part.Guid -or $part.DriveLetter -ne 'F' -or
            $volumes.Count -ne 1 -or $volumes[0].FileSystem -ne 'NTFS' -or
            $volumes[0].FileSystemLabel -cne 'ChnobelRecovery') {
            throw 'F:-Volume stimmt nicht mit dem eigenen NTFS-Image ueberein.'
        }
        foreach ($path in @('F:\ChnobelRuntime\steuerung', 'F:\ChnobelRuntime\temp',
                            'F:\ChnobelRuntime\cache\pyc', 'F:\ChnobelRuntime\cache\pip')) {
            New-Item -ItemType Directory -Path $path -Force | Out-Null
        }
        @('TEMP=F:\ChnobelRuntime\temp', 'TMP=F:\ChnobelRuntime\temp', 'TMPDIR=F:\ChnobelRuntime\temp',
          'PYTHONPYCACHEPREFIX=F:\ChnobelRuntime\cache\pyc', 'PIP_CACHE_DIR=F:\ChnobelRuntime\cache\pip') |
            Out-File -FilePath $env:GITHUB_ENV -Encoding utf8 -Append
        Write-Output "Eigenes dynamisches 512-MiB-NTFS-Volume: Image-ID=$($context.Token), Disk-ID=$id, F:."
    } catch {
        $prepareError = $_
        # Auch vor der Weitergabe von Step-Outputs sicher aufraeumen. Keine
        # Ersatzdisk bei unvollstaendiger Identitaet; solche Reste bleiben liegen.
        try { Clear-RecoveryVolume $context.Token $id }
        catch { Write-Warning "Eigene Bereinigung verweigert/fehlgeschlagen: $_" }
        throw $prepareError
    }
}

function Clear-RecoveryVolume([string]$Token, [string]$ExpectedId) {
    $context = Get-VolumeContext $Token
    if ($ExpectedId -and [guid]$ExpectedId -eq [guid]::Empty) { throw 'Leere GPT-ID.' }
    if (-not (Test-Path -LiteralPath $context.Image)) {
        Write-Output 'Kein eigenes Image angelegt; keine Volume-Bereinigung.'
        return
    }
    Assert-OwnedImage $context
    $images = @(Get-DiskImage -ImagePath $context.Image)
    if ($images.Count -ne 1 -or $images[0].ImagePath -ine $context.Image) {
        throw 'Imagepfad abweichend; keine Bereinigung.'
    }
    if ($images[0].Attached) {
        $disk = Get-OwnedDisk $context $ExpectedId
        Assert-RecoveryLetterOwner $disk
        $null = Get-OwnedDisk $context $ExpectedId
        # Nur das Image aus eigener Neuanlage; nie ein Laufwerk/Datentraeger nach Nummer entfernen.
        Dismount-DiskImage -ImagePath $context.Image
        $remaining = @(Get-DiskImage -ImagePath $context.Image)
        if ($remaining.Count -ne 1 -or $remaining[0].Attached -or $remaining[0].ImagePath -ine $context.Image) {
            throw 'Eigenes Image wurde nicht ausgehaengt.'
        }
    }
    Assert-OwnedImage $context
    $images = @(Get-DiskImage -ImagePath $context.Image)
    if ($images.Count -ne 1 -or $images[0].Attached -or $images[0].ImagePath -ine $context.Image) {
        throw 'Nur das eigene nachweislich ausgehaengte Image darf entfernt werden.'
    }
    Remove-Item -LiteralPath $context.Image -Force
    if (Test-Path -LiteralPath $context.Image) { throw 'Eigenes Image wurde nicht entfernt.' }
    Write-Output 'Eigenes Image ausgehaengt und entfernt; keine fremden Volumes veraendert.'
}

# Kein dot-source-/Test-/Force-Schalter, mit dem die Runnergrenze umgangen werden kann.
Assert-HostedRunner
if ($Mode -eq 'Cleanup') {
    # Der aufzuloesende F:-Datentraeger darf nicht den Compiler-Tempordner der Bereinigung tragen.
    $env:TEMP = $env:RUNNER_TEMP
    $env:TMP = $env:RUNNER_TEMP
    $env:TMPDIR = $env:RUNNER_TEMP
}
Initialize-NativeSupport
if ($Mode -eq 'Prepare') { Prepare-RecoveryVolume }
else { Clear-RecoveryVolume $OwnerToken $DiskId }
