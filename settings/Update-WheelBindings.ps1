param(
    [Parameter(Mandatory)][string]$ProfilePath,
    [Parameter(Mandatory)][ValidateSet('Glances', 'Preset', 'Remove')][string]$Mode
)

$ErrorActionPreference = 'Stop'
$presetPath = Join-Path $PSScriptRoot 'inputmaps\0004346e.diff'
$fullBackup = "$ProfilePath.backup"
$glanceBackup = "$ProfilePath.glances.bak"
$buttons = @('button20', 'button33')
$actions = @('wheel_glance_left', 'wheel_glance_right')

function Read-Profile([string]$Path) {
    $data = Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -eq $data.bindings) { throw "Missing bindings in $Path" }
    return $data
}

function Set-Entries($Profile, [string]$Name, [array]$Entries) {
    $Profile | Add-Member -Force -NotePropertyName $Name -NotePropertyValue $Entries
}

$exists = [IO.File]::Exists($ProfilePath)
if (!$exists -and $Mode -eq 'Remove') {
    if ([IO.File]::Exists($fullBackup)) { [IO.File]::Move($fullBackup, $ProfilePath) }
    elseif ([IO.File]::Exists($glanceBackup)) { [IO.File]::Move($glanceBackup, $ProfilePath) }
    return
}
$preset = Read-Profile $presetPath
$wheel = if ($exists) { Read-Profile $ProfilePath } else { $preset }
$before = if ($exists) { ConvertTo-Json $wheel -Depth 80 -Compress }
$presetButtons = @($preset.bindings | Where-Object { $_.control -in $buttons })
$stock = @($preset.removed | Where-Object { $_.control -in $buttons })
$stockPairs = @($stock | ForEach-Object { "$($_.control)/$($_.action)" })

if ($Mode -eq 'Glances') {
    $keep = @($wheel.bindings | Where-Object {
        $_.control -notin $buttons -and !($_.control -eq 'button16' -and $_.action -eq 'wheel_glance_left')
    })
    Set-Entries $wheel 'bindings' ($keep + $presetButtons)
    $keep = @($wheel.removed | Where-Object {
        $_ -and "$($_.control)/$($_.action)" -notin $stockPairs -and !($_.control -in $buttons -and $_.action -in $actions)
    })
    Set-Entries $wheel 'removed' ($keep + $stock)
    $backup = $glanceBackup
} elseif ($Mode -eq 'Preset') {
    # Carry third-party actions (including radio controls) through a full preset install.
    $presetActions = @($preset.bindings.action) + @($preset.removed.action)
    $custom = @($wheel.bindings | Where-Object { $_.control -notin $buttons -and $_.action -notin $presetActions })
    $customRemoved = @($wheel.removed | Where-Object { $_ -and $_.action -notin $presetActions })
    Set-Entries $preset 'bindings' (@($preset.bindings) + $custom)
    Set-Entries $preset 'removed' (@($preset.removed) + $customRemoved)
    $wheel = $preset
    $backup = $fullBackup
} else {
    $hasBackup = [IO.File]::Exists($fullBackup) -or [IO.File]::Exists($glanceBackup)
    $hasGlances = $wheel.bindings | Where-Object { $_.action -in $actions }
    if (!$hasBackup -and !$hasGlances) { return }
    if ([IO.File]::Exists($fullBackup)) { $wheel = Read-Profile $fullBackup }
    $restore = @($wheel.bindings | Where-Object { $_.control -in $buttons -and $_.action -in $actions } |
        Select-Object -ExpandProperty control -Unique)
    if ([IO.File]::Exists($glanceBackup)) { $previous = Read-Profile $glanceBackup }
    $keep = @($wheel.bindings | Where-Object { $_.action -notin $actions })
    $prior = @($previous.bindings | Where-Object { $_ -and $_.control -in $restore -and $_.action -notin $actions })
    Set-Entries $wheel 'bindings' ($keep + $prior)
    $keep = @($wheel.removed | Where-Object { $_ -and !($_.control -in $restore -and "$($_.control)/$($_.action)" -in $stockPairs) })
    $prior = @($previous.removed | Where-Object { $_ -and $_.control -in $restore -and "$($_.control)/$($_.action)" -in $stockPairs })
    Set-Entries $wheel 'removed' ($keep + $prior)
}

if ((ConvertTo-Json $wheel -Depth 80 -Compress) -cne $before) {
    $folder = [IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($ProfilePath))
    [void][IO.Directory]::CreateDirectory($folder)
    if ($backup -and $exists -and ![IO.File]::Exists($backup)) {
        [IO.File]::Copy($ProfilePath, $backup)
    }
    $temp = Join-Path $folder ([IO.Path]::GetRandomFileName())
    try {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        [IO.File]::WriteAllText($temp, (ConvertTo-Json $wheel -Depth 80) + [Environment]::NewLine, $utf8)
        if ($exists) { [IO.File]::Replace($temp, $ProfilePath, [NullString]::Value) }
        else { [IO.File]::Move($temp, $ProfilePath) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
if ($Mode -eq 'Remove') {
    foreach ($saved in @($glanceBackup, $fullBackup)) {
        if ([IO.File]::Exists($saved)) { [IO.File]::Delete($saved) }
    }
}
