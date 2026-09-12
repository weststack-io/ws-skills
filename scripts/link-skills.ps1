<#
.SYNOPSIS
  Link every skill in this checkout into your agent skills directories (Windows, no admin needed).

.DESCRIPTION
  Creates a directory junction <base>\<name> -> <repo>\skills\<name> for every skill, so a `git pull`
  updates the live skill. Junctions need neither admin rights nor Developer Mode.

  Bases: $HOME\.claude\skills (Claude Code) always; $HOME\.agents\skills (Codex, Cursor, Cline, OpenCode)
  with -IncludeAgentsDir.

  Existing entries at <base>\<name>:
    junction or symlink to the repo copy    left alone
    junction or symlink to somewhere else   refused (use -Force to replace)
    plain folder whose files all match     replaced by a junction (the repo may carry extra files)
    plain folder that differs               refused, differences listed (use -Force to back it up and link)

.PARAMETER Unlink
  Remove the junctions this script created and put a plain copy of each skill back.
.PARAMETER Force
  Replace links that point elsewhere, and back up differing plain folders to
  <base>-backup<name>.bak-yyyyMMdd-HHmmss (outside the skills folder, so the backup is not loaded as a skill).
.PARAMETER IncludeAgentsDir
  Also link into $HOME\.agents\skills.

.EXAMPLE
  .\scripts\link-skills.ps1
.EXAMPLE
  .\scripts\link-skills.ps1 -IncludeAgentsDir
.EXAMPLE
  .\scripts\link-skills.ps1 -Unlink
#>
[CmdletBinding()]
param(
  [switch]$Unlink,
  [switch]$Force,
  [switch]$IncludeAgentsDir
)

$ErrorActionPreference = 'Stop'

$repoSkills = (Resolve-Path (Join-Path $PSScriptRoot '..\skills')).Path
$bases = @((Join-Path $HOME '.claude\skills'))
if ($IncludeAgentsDir) { $bases += (Join-Path $HOME '.agents\skills') }

$skills = @(Get-ChildItem -Path $repoSkills -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') })
if ($skills.Count -eq 0) { Write-Error "No skills found under $repoSkills"; exit 1 }

function Get-LinkTarget([System.IO.FileSystemInfo]$item) {
  # Returns $null for a plain folder, otherwise the link target (possibly '' if unreadable).
  if (-not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $null }
  $t = $item.Target
  if ($t -is [array]) { $t = $t[0] }
  if (-not $t) { return '' }
  return ($t -replace '^\\\?\', '')
}

function Remove-Link([string]$path) {
  # Deletes only the reparse point. Never Remove-Item -Recurse a junction: Windows PowerShell 5.1
  # follows it and deletes the target's contents.
  [System.IO.Directory]::Delete($path)
}

function New-Link([string]$path, [string]$target) {
  New-Item -ItemType Junction -Path $path -Target $target | Out-Null
}

function Get-TreeHashes([string]$dir) {
  $map = @{}
  Get-ChildItem -Path $dir -Recurse -File | ForEach-Object {
    $relPath = $_.FullName.Substring($dir.Length).TrimStart('\', '/')
    $map[$relPath] = (Get-FileHash -Path $_.FullName -Algorithm SHA256).Hash
  }
  return $map
}

function Compare-Trees([string]$repoCopy, [string]$other) {
  $ha = Get-TreeHashes $repoCopy
  $hb = Get-TreeHashes $other
  # Files that exist only in the repo copy are fine: nothing is lost by replacing the folder.
  $diffs = @()
  foreach ($k in (@($hb.Keys) | Sort-Object)) {
    if (-not $ha.ContainsKey($k)) { $diffs += "only in existing folder: $k" }
    elseif ($ha[$k] -ne $hb[$k]) { $diffs += "differs: $k" }
  }
  return $diffs
}

$failures = 0
$rows = @()

foreach ($base in $bases) {
  if (-not (Test-Path $base)) { New-Item -ItemType Directory -Path $base | Out-Null }
  foreach ($skill in $skills) {
    $name = $skill.Name
    $target = $skill.FullName
    $link = Join-Path $base $name
    $status = ''

    if ($Unlink) {
      if (Test-Path $link) {
        $t = Get-LinkTarget (Get-Item $link -Force)
        if ($null -ne $t) {
          Remove-Link $link
          Copy-Item -Path $target -Destination $link -Recurse
          $status = 'unlinked, plain copy restored'
        } else { $status = 'not a link, left alone' }
      } else { $status = 'absent' }
      $rows += [pscustomobject]@{ Base = $base; Skill = $name; Result = $status }
      continue
    }

    if (-not (Test-Path $link)) {
      New-Link $link $target
      $status = 'linked'
    } else {
      $t = Get-LinkTarget (Get-Item $link -Force)
      if ($null -ne $t) {
        if ($t.TrimEnd('\') -ieq $target.TrimEnd('\')) {
          $status = 'already linked'
        } elseif ($Force) {
          Remove-Link $link; New-Link $link $target
          $status = "relinked (was -> $t)"
        } else {
          $status = "REFUSED: links elsewhere ($t); rerun with -Force"; $failures++
        }
      } else {
        $diffs = Compare-Trees $target $link
        if ($diffs.Count -eq 0) {
          Remove-Item -Path $link -Recurse -Force   # plain folder (not a reparse point); every file in it matches the repo copy
          New-Link $link $target
          $status = 'replaced matching copy'
        } elseif ($Force) {
          $backupBase = Join-Path (Split-Path $base -Parent) ((Split-Path $base -Leaf) + '-backup')
          if (-not (Test-Path $backupBase)) { New-Item -ItemType Directory -Path $backupBase | Out-Null }
          $bak = Join-Path $backupBase "$name.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
          Move-Item -Path $link -Destination $bak
          New-Link $link $target
          $status = "backed up to $bak, linked"
        } else {
          $status = "REFUSED: plain folder differs ($($diffs -join '; ')); copy your changes into the repo first, or rerun with -Force"
          $failures++
        }
      }
    }
    $rows += [pscustomobject]@{ Base = $base; Skill = $name; Result = $status }
  }
}

$rows | Format-Table -AutoSize -Wrap | Out-String -Width 200 | Write-Host
if (-not $Unlink) {
  foreach ($base in $bases) {
    Get-ChildItem -Path $base -Force |
      Where-Object { $_.Attributes -band [IO.FileAttributes]::ReparsePoint } |
      Select-Object Name, LinkType, @{ n = 'Target'; e = { Get-LinkTarget $_ } } |
      Format-Table -AutoSize | Out-String -Width 200 | Write-Host
  }
}
if ($failures -gt 0) { exit 1 }
