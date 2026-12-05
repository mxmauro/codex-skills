[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [string[]] $RepositoryRoot,
    [string] $GlobalSkillsPath,
    [switch] $SkipGlobal,
    [switch] $NonInteractive,
    [switch] $Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$script:CatalogRoot = Split-Path -Parent $PSScriptRoot
$script:ExcludedDirectoryNames = @(
    '.git', '.vs', '.stversions', 'bin', 'build', 'dist', 'managed_components', 'node_modules', 'not_used', 'NOT_USED',
    'obj', 'out', 'vendor', 'vcpkg_installed'
)
$script:Summary = [ordered]@{
    Unchanged = 0
    Updated = 0
    Skipped = 0
    Failed = 0
}

function Get-NormalizedPath {
    param([Parameter(Mandatory)] [string] $Path)

    return [System.IO.Path]::GetFullPath($Path).TrimEnd([System.IO.Path]::DirectorySeparatorChar)
}

function Test-PathContainedBy {
    param(
        [Parameter(Mandatory)] [string] $Child,
        [Parameter(Mandatory)] [string] $Parent
    )

    $childPath = Get-NormalizedPath $Child
    $parentPath = Get-NormalizedPath $Parent
    $separator = [System.IO.Path]::DirectorySeparatorChar
    return $childPath.Equals($parentPath, [System.StringComparison]::OrdinalIgnoreCase) -or
        $childPath.StartsWith("$parentPath$separator", [System.StringComparison]::OrdinalIgnoreCase)
}

function Get-CatalogSkills {
    $skills = @(
        Get-ChildItem -LiteralPath $script:CatalogRoot -Directory | Where-Object {
            Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md')
        } | Sort-Object Name
    )

    if ($skills.Count -eq 0) {
        throw "No catalog skill directories were found under $script:CatalogRoot."
    }

    foreach ($skill in $skills) {
        $skillFile = Join-Path $skill.FullName 'SKILL.md'
        $nameLine = Get-Content -LiteralPath $skillFile -TotalCount 8 | Where-Object { $_ -match '^name:\s*(.+?)\s*$' } |
            Select-Object -First 1

        if ($null -eq $nameLine) {
            throw "Catalog skill is missing a name field: $skillFile"
        }

        $declaredName = ($nameLine -replace '^name:\s*', '').Trim('"', "'")
        if ($declaredName -ne $skill.Name) {
            throw "Catalog skill name does not match its directory: $skillFile"
        }
    }

    return $skills
}

function Get-DirectorySignature {
    param([Parameter(Mandatory)] [string] $Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
        return $null
    }

    $root = Get-NormalizedPath $Path
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -Force -File | Sort-Object FullName)
    $entries = foreach ($file in $files) {
        $relative = $file.FullName.Substring($root.Length).TrimStart([System.IO.Path]::DirectorySeparatorChar)
        $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
        "$relative|$hash"
    }

    return $entries -join "`n"
}

function Test-DirectoryContentEqual {
    param(
        [Parameter(Mandatory)] [string] $Source,
        [Parameter(Mandatory)] [string] $Destination
    )

    $sourceSignature = Get-DirectorySignature $Source
    $destinationSignature = Get-DirectorySignature $Destination
    return $null -ne $destinationSignature -and $sourceSignature -ceq $destinationSignature
}

function Confirm-LocalOverwrite {
    param([Parameter(Mandatory)] [string] $Destination)

    if ($Force) {
        return $true
    }

    if ($NonInteractive) {
        Write-Warning "Skipped differing local skill without -Force: $Destination"
        return $false
    }

    $answer = Read-Host "Replace differing local canonical skill '$Destination'? [y/N]"
    return $answer -match '^(y|yes)$'
}

function Sync-SkillFolder {
    param(
        [Parameter(Mandatory)] [System.IO.DirectoryInfo] $Skill,
        [Parameter(Mandatory)] [string] $Destination,
        [Parameter(Mandatory)] [ValidateSet('Global', 'Local')] [string] $TargetKind
    )

    $source = $Skill.FullName
    if (Test-DirectoryContentEqual -Source $source -Destination $Destination) {
        $script:Summary.Unchanged++
        Write-Output "Unchanged $TargetKind skill: $Destination"
        return
    }

    if ($TargetKind -eq 'Local' -and (Test-Path -LiteralPath $Destination) -and -not (Confirm-LocalOverwrite -Destination $Destination)) {
        $script:Summary.Skipped++
        return
    }

    if (-not $PSCmdlet.ShouldProcess($Destination, "replace with catalog skill '$($Skill.Name)'")) {
        $script:Summary.Skipped++
        return
    }

    $parent = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
        throw "Destination parent does not exist: $parent"
    }

    if (Test-Path -LiteralPath $Destination) {
        Remove-Item -LiteralPath $Destination -Recurse -Force -ErrorAction Stop
    }

    Copy-Item -LiteralPath $source -Destination $Destination -Recurse -ErrorAction Stop
    $script:Summary.Updated++
    Write-Output "Updated $TargetKind skill: $Destination"
}

function Get-LocalSkillDirectories {
    param([Parameter(Mandatory)] [string] $Root)

    $rootPath = Get-NormalizedPath $Root
    if (-not (Test-Path -LiteralPath $rootPath -PathType Container)) {
        throw "Repository root does not exist: $Root"
    }

    $result = [System.Collections.Generic.List[string]]::new()
    $queue = [System.Collections.Generic.Queue[System.IO.DirectoryInfo]]::new()
    $queue.Enqueue((Get-Item -LiteralPath $rootPath))

    while ($queue.Count -gt 0) {
        $directory = $queue.Dequeue()
        $skillsPath = Join-Path $directory.FullName '.codex\skills'
        if (Test-Path -LiteralPath $skillsPath -PathType Container) {
            $result.Add($skillsPath)
        }

        foreach ($child in Get-ChildItem -LiteralPath $directory.FullName -Directory -Force -ErrorAction SilentlyContinue) {
            if ($child.Name -eq '.codex' -or $script:ExcludedDirectoryNames -contains $child.Name -or
                ($child.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
                continue
            }

            $queue.Enqueue($child)
        }
    }

    return $result | Sort-Object -Unique
}

function Read-RepositoryRoots {
    $roots = [System.Collections.Generic.List[string]]::new()
    if ($null -ne $RepositoryRoot) {
        foreach ($root in $RepositoryRoot) {
            $roots.Add($root)
        }

        return $roots
    }

    if ($NonInteractive) {
        return $roots
    }

    while ($true) {
        $root = Read-Host 'Repository root to scan for existing local skills (blank to finish)'
        if ([string]::IsNullOrWhiteSpace($root)) {
            break
        }

        $roots.Add($root)
    }

    return $roots
}

$catalogSkills = Get-CatalogSkills
$catalogByName = @{}
foreach ($skill in $catalogSkills) {
    $catalogByName[$skill.Name] = $skill
}

if ([string]::IsNullOrWhiteSpace($GlobalSkillsPath)) {
    if (-not [string]::IsNullOrWhiteSpace($env:CODEX_HOME)) {
        $GlobalSkillsPath = Join-Path $env:CODEX_HOME 'skills'
    }
    else {
        $GlobalSkillsPath = Join-Path $env:USERPROFILE '.codex\skills'
    }
}

if (-not $SkipGlobal) {
    $globalParent = Split-Path -Parent $GlobalSkillsPath
    if (-not (Test-Path -LiteralPath $globalParent -PathType Container)) {
        throw "Global skills parent does not exist: $globalParent"
    }

    if (-not (Test-Path -LiteralPath $GlobalSkillsPath -PathType Container)) {
        if ($PSCmdlet.ShouldProcess($GlobalSkillsPath, 'create global skills directory')) {
            New-Item -ItemType Directory -Path $GlobalSkillsPath -ErrorAction Stop | Out-Null
        }
        else {
            $script:Summary.Skipped++
        }
    }

    foreach ($skill in $catalogSkills) {
        Sync-SkillFolder -Skill $skill -Destination (Join-Path $GlobalSkillsPath $skill.Name) -TargetKind Global
    }
}

foreach ($root in Read-RepositoryRoots) {
    $rootPath = Get-NormalizedPath $root
    if ((Test-PathContainedBy -Child $script:CatalogRoot -Parent $rootPath) -or
        (Test-PathContainedBy -Child $rootPath -Parent $script:CatalogRoot)) {
        throw "Repository root overlaps the catalog source: $rootPath"
    }

    foreach ($skillsPath in Get-LocalSkillDirectories -Root $rootPath) {
        foreach ($localSkill in Get-ChildItem -LiteralPath $skillsPath -Directory -Force) {
            if (-not $catalogByName.ContainsKey($localSkill.Name)) {
                continue
            }

            Sync-SkillFolder -Skill $catalogByName[$localSkill.Name] -Destination $localSkill.FullName -TargetKind Local
        }
    }
}

Write-Output "Summary: updated=$($script:Summary.Updated); unchanged=$($script:Summary.Unchanged); skipped=$($script:Summary.Skipped); failed=$($script:Summary.Failed)"
