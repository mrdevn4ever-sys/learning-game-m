# Nur Parser, C#-Kompilation und isolierte Testdoubles. Kein Helfer-Einstieg.
[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$Source)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$tokens = $null; $errors = $null
$ast = [Management.Automation.Language.Parser]::ParseFile($Source, [ref]$tokens, [ref]$errors)
if ($errors.Count) { throw ($errors | Out-String) }
$text = [IO.File]::ReadAllText($Source)
$caseIds = New-Object 'System.Collections.Generic.List[string]'
function Check([bool]$Condition, [string]$Message) { if (-not $Condition) { throw $Message } }
function Case([string]$Id, [scriptblock]$Body) {
    & $Body
    $caseIds.Add($Id)
}
function Must-Throw([scriptblock]$Body) {
    $thrown = $false
    try { & $Body | Out-Null } catch { $thrown = $true }
    Check $thrown 'Erwartete Sperre blieb aus.'
}
Case 'parser' { Check ($errors.Count -eq 0) 'Parserfehler' }
# Nur das C#-Literal kompilieren, niemals Initialize-NativeSupport ausfuehren.
$cs = [regex]::Match($text, "(?s)Add-Type -TypeDefinition @'\r?\n(.*?)\r?\n'@").Groups[1].Value
Check ($cs.StartsWith('using System;')) 'Kein eindeutiger C#-Block.'
Case 'csharp-layout' {
    Add-Type -TypeDefinition $cs
    [ChnobelRecovery.Native]::ValidateLayout()
    Check ([Runtime.InteropServices.Marshal]::OffsetOf([ChnobelRecovery.Native+CreateV1], 'SectorSize').ToInt32() -eq 28) 'SectorSize-Offset'
    Check ([Runtime.InteropServices.Marshal]::OffsetOf([ChnobelRecovery.Native+OpenParameters], 'RWDepth').ToInt32() -eq 4) 'RWDepth-Offset'
}
Case 'storage-command-metadata' {
    # Ausschliesslich Metadaten lesen, kein Storage-Cmdlet aufrufen.
    $requirements = @{
        'Mount-DiskImage' = @('ImagePath', 'StorageType', 'Access', 'NoDriveLetter')
        'Initialize-Disk' = @('InputObject', 'PartitionStyle', 'Confirm')
        'New-Partition' = @('InputObject', 'UseMaximumSize', 'AssignDriveLetter', 'GptType')
        'Format-Volume' = @('Partition', 'FileSystem', 'NewFileSystemLabel', 'Confirm')
        'Set-Partition' = @('InputObject', 'NewDriveLetter', 'Confirm')
        'Get-Volume' = @('Partition')
        'Dismount-DiskImage' = @('ImagePath')
    }
    foreach ($name in $requirements.Keys) {
        $command = Get-Command $name -Module Storage
        $matching = @($command.ParameterSets | Where-Object {
            $set = $_.Parameters.Name
            @($requirements[$name] | Where-Object { $_ -notin $set }).Count -eq 0
        })
        Check ($matching.Count -gt 0) "Kein passender Storage-Parametersatz: $name"
    }
}
# Ausschliesslich diese Funktionen extrahieren; Entry-Point und alle nativen
# Wrapper bleiben unberuehrt. Mutationen/IO werden unten vollstaendig ersetzt.
$names = @('Assert-HostedRunner', 'Assert-FreeLetter', 'Assert-OwnedImage', 'Get-OwnedDisk',
    'Get-OwnedPartition', 'Assert-RecoveryLetterOwner', 'Prepare-RecoveryVolume', 'Clear-RecoveryVolume')
$allowedCommands = @('New-Object', 'Get-RecoveryDosDevice', 'Get-PSDrive', 'Test-Path', 'Get-Partition',
    'Where-Object', 'Assert-NoReparsePath', 'Read-RecoveryIdentity', 'Assert-OwnedImage', 'Get-DiskImage',
    'Get-Disk', 'Assert-FreeLetter', 'Get-OwnedDisk', 'Get-VolumeContext', 'Join-Path', 'New-Item',
    'Out-Null', 'Out-File', 'New-RecoveryImage', 'Mount-DiskImage', 'Initialize-Disk', 'New-Partition',
    'Get-OwnedPartition', 'Format-Volume', 'Set-Partition', 'Assert-RecoveryLetterOwner', 'Get-Volume',
    'Write-Output', 'Clear-RecoveryVolume', 'Write-Warning', 'Dismount-DiskImage', 'Remove-Item')
foreach ($name in $names) {
    $defs = @($ast.FindAll({ param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }, $true))
    Check ($defs.Count -eq 1) "Funktion fehlt/mehrdeutig: $name"
    $def = $defs[0]
    Check (-not $def.Extent.Text.Contains('ChnobelRecovery.Native')) 'Native Funktion im Mockraum verboten.'
    foreach ($cmd in $def.FindAll({ param($n) $n -is [Management.Automation.Language.CommandAst] }, $true)) {
        Check ($cmd.GetCommandName() -in $allowedCommands) "Nicht isolierter Befehl: $($cmd.Extent.Text)"
    }
    # Nur bereits gepruefte Funktionsdefinitionen, nie der ganze Skripttext.
    Invoke-Expression $def.Extent.Text
}
$realFreeLetter = ${function:Assert-FreeLetter}
# Keine Runner-Simulation: fuer den reinen Guard ausschliesslich ablehnende Werte.
Case 'hosted-guard-rejects' {
    $old = $env:GITHUB_ACTIONS
    try { $env:GITHUB_ACTIONS = 'false'; Must-Throw { Assert-HostedRunner } }
    finally { $env:GITHUB_ACTIONS = $old }
}
$owner = '11111111111111111111111111111111'
$diskId = '22222222-2222-2222-2222-222222222222'
$partId = '33333333-3333-3333-3333-333333333333'
$context = [pscustomobject]@{ Root = 'X:\mock-only'; Image = 'X:\mock-only\recovery.vhd'; Token = $owner }
function Reset-Mocks {
    $script:events = New-Object 'System.Collections.Generic.List[string]'
    $script:failAt = ''; $script:letterBusy = $false; $script:alias = ''
    $script:exists = $false; $script:reparse = $false
    $script:identity = [pscustomobject]@{ Id = [guid]$owner; Size = 512MB; Subtype = 3 }
    $script:image = [pscustomobject]@{ ImagePath = $context.Image; Attached = $false; DevicePath = '\\.\PhysicalDrive9' }
    $script:disk = [pscustomobject]@{ Number = 9; Size = 512MB; BusType = 'File Backed Virtual';
        IsBoot = $false; IsSystem = $false; IsOffline = $false; IsReadOnly = $false;
        PartitionStyle = 'RAW'; Guid = ''; NumberOfPartitions = 0 }
    $script:parts = @(); $script:diskCopies = 1
}
function Event([string]$Name) {
    $script:events.Add($Name)
    if ($script:failAt -eq $Name) { throw "Simulierter Teilfehler: $Name" }
}
function Get-VolumeContext($Token) { Check ($Token -match '^[0-9a-f]{32}$') 'Token'; return $context }
function Assert-NoReparsePath($Path) { if ($script:reparse) { throw 'Mock-Reparse' } }
function Read-RecoveryIdentity($Context) { Event 'identity'; return $script:identity }
function Get-RecoveryDosDevice {
    if ($script:alias) { return $script:alias }
    if (@($script:parts | Where-Object DriveLetter -EQ 'F').Count) { return '\Device\HarddiskVolume9' }
    return $null
}
function Assert-FreeLetter {
    Event 'free'
    if ($script:letterBusy -or (Get-RecoveryDosDevice)) { throw 'Mock-F belegt' }
}
function New-Item { param($ItemType, $Path, [switch]$Force) Event 'mkdir' }
function Out-File { param([Parameter(ValueFromPipeline = $true)]$InputObject, $FilePath, $Encoding, [switch]$Append)
    process { if ($InputObject -like 'owner=*') { Event 'owner' } elseif ($InputObject -like 'disk-id=*') { Event 'disk-id' } else { Event 'env' } }
}
function New-RecoveryImage($Context) { $script:exists = $true; Event 'create' }
function Mount-DiskImage { param($ImagePath, $StorageType, $Access, [switch]$NoDriveLetter)
    Check ($ImagePath -eq $context.Image -and $StorageType -eq 'VHD' -and $Access -eq 'ReadWrite' -and $NoDriveLetter) 'Mountbindung'
    $script:image.Attached = $true; Event 'mount'
}
function Get-DiskImage($ImagePath) { Check ($ImagePath -eq $context.Image) 'Imagepfad'; return $script:image }
function Get-Disk { param([Parameter(ValueFromPipeline = $true)]$InputObject)
    process { Check ($InputObject -eq $script:image) 'Fremde Diskwahl'; for ($i = 0; $i -lt $script:diskCopies; $i++) { $script:disk } }
}
function Initialize-Disk { param($InputObject, $PartitionStyle, $Confirm)
    Check ($InputObject -eq $script:disk -and $PartitionStyle -eq 'GPT') 'Initialisierungsbindung'
    $script:disk.PartitionStyle = 'GPT'; $script:disk.Guid = $diskId; Event 'initialize'
}
function New-Partition { param($InputObject, [switch]$UseMaximumSize, [switch]$AssignDriveLetter, $GptType)
    Check ($InputObject -eq $script:disk -and $UseMaximumSize -and -not $AssignDriveLetter) 'Partitionsbindung'
    $script:parts = @([pscustomobject]@{ DiskNumber = 9; PartitionNumber = 2; Guid = $partId;
        GptType = $GptType; IsBoot = $false; IsSystem = $false; DriveLetter = '' })
    Event 'partition'; return $script:parts[0]
}
function Get-Partition { param($DiskNumber, $PartitionNumber, $DriveLetter)
    $script:parts | Where-Object { (-not $PSBoundParameters.ContainsKey('DriveLetter') -or $_.DriveLetter -eq $DriveLetter) }
}
function Format-Volume { param($Partition, $FileSystem, $NewFileSystemLabel, $Confirm)
    Check ($Partition -eq $script:parts[0] -and $FileSystem -eq 'NTFS' -and $NewFileSystemLabel -eq 'ChnobelRecovery') 'Formatbindung'
    Event 'format'
}
function Set-Partition { param($InputObject, $NewDriveLetter, $Confirm)
    Check ($InputObject -eq $script:parts[0] -and $NewDriveLetter -eq 'F') 'Buchstabenbindung'
    $script:parts[0].DriveLetter = 'F'; Event 'assign'
}
function Get-Volume($Partition) { return [pscustomobject]@{ FileSystem = 'NTFS'; FileSystemLabel = 'ChnobelRecovery' } }
function Test-Path { param($LiteralPath) Check ($LiteralPath -eq $context.Image) 'Nur Mockimage abfragen'; return $script:exists }
function Dismount-DiskImage($ImagePath) {
    Check ($ImagePath -eq $context.Image) 'Fremdes Dismount'
    $script:image.Attached = $false; $script:parts = @(); Event 'dismount'
}
function Remove-Item { param($LiteralPath, [switch]$Force)
    Check ($LiteralPath -eq $context.Image -and -not $script:image.Attached) 'Fremdes Remove'
    $script:exists = $false; Event 'remove'
}
# Alle Mutationen laufen nur gegen die obigen Objekte; X: wird nie angesprochen.
Case 'mock-prepare-cleanup' {
    Reset-Mocks
    Prepare-RecoveryVolume | Out-Null
    Check ($script:parts[0].DriveLetter -eq 'F') 'Keine simulierte Zuweisung'
    Check ($script:events.IndexOf('owner') -lt $script:events.IndexOf('create')) 'Owner zu spaet'
    Clear-RecoveryVolume $owner $diskId | Out-Null
    Check (-not $script:exists -and -not $script:image.Attached) 'Mockrest'
    Clear-RecoveryVolume $owner $diskId | Out-Null
}
Case 'mock-existing-f' {
    Reset-Mocks; $script:letterBusy = $true
    Must-Throw { Prepare-RecoveryVolume }
    Check (($script:events -join ',') -eq 'free') 'Mutation trotz fremdem F'
}
Case 'dos-alias-rejected' {
    Reset-Mocks; $script:alias = '\??\C:\foreign'
    Must-Throw { & $realFreeLetter }
    Must-Throw { Assert-RecoveryLetterOwner $script:disk }
}
foreach ($field in @('Id', 'Size', 'Subtype')) {
    Case "image-$field-rejected" {
        Reset-Mocks
        if ($field -eq 'Id') { $script:identity.Id = [guid]::Empty }
        elseif ($field -eq 'Size') { $script:identity.Size = 1MB }
        else { $script:identity.Subtype = 4 }
        Must-Throw { Assert-OwnedImage $context }
    }
}
Case 'reparse-rejected' { Reset-Mocks; $script:reparse = $true; Must-Throw { Assert-OwnedImage $context } }
foreach ($field in @('DevicePath', 'ImagePath', 'Attached', 'BusType', 'Size', 'IsBoot', 'IsSystem', 'IsOffline', 'IsReadOnly', 'Guid', 'diskCopies')) {
    Case "disk-$field-rejected" {
        Reset-Mocks; $script:image.Attached = $true; $script:disk.PartitionStyle = 'GPT'; $script:disk.Guid = $diskId
        switch ($field) {
            'DevicePath' { $script:image.DevicePath = '\\.\PhysicalDrive0' }
            'ImagePath' { $script:image.ImagePath = 'X:\foreign.vhd' }
            'Attached' { $script:image.Attached = $false }
            'BusType' { $script:disk.BusType = 'SATA' }
            'Size' { $script:disk.Size = 1TB }
            'Guid' { $script:disk.Guid = $partId }
            'diskCopies' { $script:diskCopies = 2 }
            default { $script:disk.$field = $true }
        }
        Must-Throw { Get-OwnedDisk $context $diskId }
        Check (-not ($script:events -contains 'dismount')) 'Mutation bei fremder Disk'
    }
}
foreach ($stage in @('create', 'mount', 'initialize', 'partition', 'format', 'assign')) {
    Case "partial-$stage" {
        Reset-Mocks; $script:failAt = $stage
        Must-Throw { Prepare-RecoveryVolume }
        Check (-not $script:exists -and -not $script:image.Attached) "Teilrest: $stage"
        Check ($script:events.Contains('remove')) 'Keine eigene Bereinigung'
    }
}
Case 'cleanup-foreign-f' {
    Reset-Mocks; Prepare-RecoveryVolume | Out-Null
    $script:parts[0].DiskNumber = 0
    Must-Throw { Clear-RecoveryVolume $owner $diskId }
    Check ($script:exists -and $script:image.Attached) 'Fremdes F nicht gesperrt'
}
Case 'cleanup-dismount-failure' {
    Reset-Mocks; Prepare-RecoveryVolume | Out-Null; $script:failAt = 'dismount'
    Must-Throw { Clear-RecoveryVolume $owner $diskId }
    Check ($script:exists -and -not $script:events.Contains('remove')) 'Trotz Dismountfehler entfernt'
    $script:failAt = ''; Clear-RecoveryVolume $owner $diskId | Out-Null
}
Case 'cleanup-invalid-identity' {
    Reset-Mocks; Prepare-RecoveryVolume | Out-Null; $script:identity.Id = [guid]::Empty
    Must-Throw { Clear-RecoveryVolume $owner $diskId }
    Check ($script:exists -and $script:image.Attached) 'Unbekanntes Image veraendert'
}
Case 'partition-guid-rejected' {
    Reset-Mocks; Prepare-RecoveryVolume | Out-Null
    $expected = [pscustomobject]@{ PartitionNumber = 2; Guid = $partId }
    $script:parts[0].Guid = $diskId
    Must-Throw { Get-OwnedPartition $context $diskId $expected }
}
Case 'partition-type-rejected' {
    Reset-Mocks; Prepare-RecoveryVolume | Out-Null
    $script:parts[0].GptType = '{00000000-0000-0000-0000-000000000000}'
    Must-Throw { Get-OwnedPartition $context $diskId $script:parts[0] }
}
[pscustomobject]@{ scope = 'PARSER_CSHARP_AND_MOCKS_ONLY'; executed = $caseIds.Count; ids = @($caseIds) } | ConvertTo-Json -Depth 4 -Compress
