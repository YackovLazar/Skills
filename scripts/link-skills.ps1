<#
.SYNOPSIS
Links the skills in this repo into ~/.claude/skills so Claude Code can use them.

.DESCRIPTION
Each skill becomes a directory junction, which needs no admin rights, so edits in
the repo show up straight away. Re-run after adding, renaming or removing a skill.
Real folders, and links that point outside this repo, are never touched.

.PARAMETER IncludeMisc
Also link the skills in skills/misc.

.PARAMETER Uninstall
Remove every link that points into this repo, and add none.

.PARAMETER Destination
Where to create the links. Defaults to ~/.claude/skills.

.EXAMPLE
powershell -ExecutionPolicy Bypass -File scripts\link-skills.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$IncludeMisc,
    [switch]$Uninstall,
    [string]$Destination = (Join-Path $HOME '.claude\skills')
)

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$skillsRoot = Join-Path $repo 'skills'

# In a linked worktree .git is a file, not a folder. Links made from one would
# break when the worktree is deleted.
if (-not $Uninstall -and (Test-Path -LiteralPath (Join-Path $repo '.git') -PathType Leaf)) {
    throw "This is a git worktree ($repo). Run the script from the main checkout instead."
}

# Skill name -> source folder
$wanted = @{}
if (-not $Uninstall) {
    foreach ($file in Get-ChildItem -LiteralPath $skillsRoot -Recurse -File -Filter 'SKILL.md') {
        $source = $file.Directory.FullName
        $bucket = $source.Substring($skillsRoot.Length + 1).Split('\')[0]
        if ($bucket -eq 'misc' -and -not $IncludeMisc) { continue }

        $name = $file.Directory.Name
        if ($wanted.ContainsKey($name)) {
            throw "Two skills are both named '$name': $($wanted[$name]) and $source"
        }
        $wanted[$name] = $source
    }
}

if (-not (Test-Path -LiteralPath $Destination)) {
    if ($Uninstall) { Write-Host 'Nothing to remove.'; return }
    New-Item -ItemType Directory -Path $Destination | Out-Null
}

# Remove our own links that are no longer wanted.
$removed = 0
$stale = @{}
foreach ($entry in Get-ChildItem -LiteralPath $Destination -Directory -Force) {
    if (-not $entry.LinkType) { continue }
    $target = [string]($entry.Target | Select-Object -First 1)
    if (-not $target.StartsWith("$skillsRoot\", [StringComparison]::OrdinalIgnoreCase)) { continue }
    if ($wanted[$entry.Name] -eq $target) { continue }
    $stale[$entry.Name] = $true

    if ($PSCmdlet.ShouldProcess($entry.FullName, 'Remove link')) {
        # Deletes only the link. Remove-Item -Recurse could delete the skill itself.
        [IO.Directory]::Delete($entry.FullName)
        Write-Host "removed  $($entry.Name)"
        $removed++
    }
}

$linked = 0
$current = 0
$skipped = 0
foreach ($name in $wanted.Keys | Sort-Object) {
    $link = Join-Path $Destination $name
    $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
    # Under -WhatIf a stale link is still there, but it would have been removed.
    if ($existing -and -not $stale[$name]) {
        if ($existing.LinkType -and [string]($existing.Target | Select-Object -First 1) -eq $wanted[$name]) {
            $current++
        }
        else {
            Write-Warning "Skipped '$name': $link already exists and isn't ours."
            $skipped++
        }
        continue
    }

    if ($PSCmdlet.ShouldProcess($link, "Link to $($wanted[$name])")) {
        New-Item -ItemType Junction -Path $link -Target $wanted[$name] | Out-Null
        Write-Host "linked   $name"
        $linked++
    }
}

Write-Host "Done: $linked linked, $current already linked, $removed removed, $skipped skipped."
