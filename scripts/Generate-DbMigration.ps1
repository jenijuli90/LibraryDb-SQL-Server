<#
.SYNOPSIS
    Generates changed_objects.txt, migration/migration.sql and migration/backout.sql
    for all .sql files changed in your current branch vs origin/main.
    Supports top-level Tables/Views and Programmability objects.
#>

[CmdletBinding()]
param(
    [string]$RepoPath              = (Get-Location).Path,
    [string]$BaseBranch            = "origin/main"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────

function Write-Header([string]$Text) {
    Write-Host ""
    Write-Host ("-" * 60) -ForegroundColor DarkGray
    Write-Host "  $Text"  -ForegroundColor Cyan
    Write-Host ("-" * 60) -ForegroundColor DarkGray
}

function Invoke-Git([string[]]$GitArgs) {
    $out = & git -C $RepoPath @GitArgs 2>&1
    if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' ') failed:`n$out" }
    return $out
}

function Get-DropStatement {
    param ($type, $name)
    switch ($type) {
        "StoredProcedures" { return "IF OBJECT_ID(N'dbo.$name', N'P') IS NOT NULL DROP PROCEDURE dbo.[$name];" }
        "Functions"        { return "IF OBJECT_ID(N'dbo.$name', N'FN') IS NOT NULL DROP FUNCTION dbo.[$name];" }
        "Views"            { return "IF OBJECT_ID(N'dbo.$name', N'V') IS NOT NULL DROP VIEW dbo.[$name];" }
        "Triggers"         { return "IF OBJECT_ID(N'dbo.$name', N'TR') IS NOT NULL DROP TRIGGER dbo.[$name];" }
        "Tables"           { return "DROP TABLE [$name];" }
        default             { return "-- Unknown object type: $type" }
    }
}

# Deployment order
$order = @("Tables","Views","Functions","StoredProcedures","Triggers")

# ─────────────────────────────────────────────────────────────────────────────
# Step 1 - Validate repo
# ─────────────────────────────────────────────────────────────────────────────

Write-Header "Step 1 - Validating repository"

if (-not (Test-Path (Join-Path $RepoPath ".git"))) {
    throw "Not a git repository: $RepoPath"
}

Write-Host "  Repo        : $RepoPath"   -ForegroundColor Gray
Write-Host "  Base branch : $BaseBranch" -ForegroundColor Gray

Invoke-Git "fetch", "--quiet" | Out-Null

# ─────────────────────────────────────────────────────────────────────────────
# Step 2 - Detect changed .sql files (Tables/Views top-level + Programmability)
# ─────────────────────────────────────────────────────────────────────────────

Write-Header "Step 2 - Detecting changed objects"

$diffLines = Invoke-Git "diff", "--name-status", $BaseBranch

$changedFiles = @()

foreach ($line in $diffLines) {
    if (-not $line) { continue }
    $parts = $line -split "`t"
    $status = $parts[0]
    $filePath = $parts[1]
    if ($filePath -notlike "*.sql") { continue }

    # Normalize path separators
    $filePathNorm = $filePath -replace "/", [IO.Path]::DirectorySeparatorChar

    # Determine object type
    $segments = $filePath -split "[\\/]"

    $topFolder = $segments[0]
    switch ($topFolder) {
        "Tables"            { $objectType = "Tables" }
        "Views"             { $objectType = "Views" }
        "Programmability"   {
            if ($segments.Count -ge 2) { $objectType = $segments[1] }
            else { $objectType = "Unknown" }
        }
        default { $objectType = "Unknown" }
    }

    $name = [IO.Path]::GetFileNameWithoutExtension($segments[-1])

    $changedFiles += [PSCustomObject]@{
        Status     = $status
        FilePath   = $filePathNorm
        ObjectType = $objectType
        Name       = $name
    }
}

if ($changedFiles.Count -eq 0) {
    Write-Host "  No changed .sql files found." -ForegroundColor Yellow
    exit 0
}

# ─────────────────────────────────────────────────────────────────────────────
# Step 2b - Sort by deployment order
# ─────────────────────────────────────────────────────────────────────────────

# High-level deployment order
$objectOrder = @("Tables","Views","Functions","StoredProcedures","Triggers")

# Table-specific order (parents first)
$tableOrder = @("Users","UserRoles","UserDetails")  # adjust for your schema

$changedFiles = $changedFiles | Sort-Object {
    if ($_.ObjectType -eq "Tables") {
        $idx = $tableOrder.IndexOf($_.Name)
        if ($idx -lt 0) { [int]::MaxValue } else { $idx }  # put unknown tables last
    }
    else { $objectOrder.IndexOf($_.ObjectType) }
}

Write-Host "  $($changedFiles.Count) changed object(s) detected:" -ForegroundColor Green
foreach ($f in $changedFiles) { Write-Host "    - $($f.ObjectType): $($f.Name)" -ForegroundColor Gray }

# ─────────────────────────────────────────────────────────────────────────────
# Step 3 - Write changed_objects.txt
# ─────────────────────────────────────────────────────────────────────────────

$changedObjectsPath = Join-Path $RepoPath "changed_objects.txt"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$currentUser = $env:USERNAME
$currentBranch = (Invoke-Git "rev-parse", "--abbrev-ref", "HEAD") -join ""

$lines = @()
$lines += "Generated    : $timestamp"
$lines += "Generated by : $currentUser"
$lines += "Branch       : $currentBranch"
$lines += "Base branch  : $BaseBranch"
$lines += ""
$lines += "Changed Objects ($($changedFiles.Count) total)"
$lines += ("-" * 55)
$lines += ("{0,-25}  {1}" -f "Object Type", "Object Name")
$lines += ("-" * 55)

foreach ($f in $changedFiles) {
    $lines += ("{0,-25}  {1}" -f $f.ObjectType, $f.Name)
}

$lines += ("-" * 55)
Set-Content -Path $changedObjectsPath -Value $lines -Encoding UTF8
Write-Host "  Created : changed_objects.txt" -ForegroundColor Green

# ─────────────────────────────────────────────────────────────────────────────
# Step 4 - Prepare migration folder and files
# ─────────────────────────────────────────────────────────────────────────────

$migrationFolder = Join-Path $RepoPath "migration"
if (Test-Path $migrationFolder) { Remove-Item $migrationFolder -Recurse -Force }
New-Item -ItemType Directory -Path $migrationFolder | Out-Null

$migrationFile = Join-Path $migrationFolder "migration.sql"
$backoutFile   = Join-Path $migrationFolder "backout.sql"

Set-Content $migrationFile "-- Migration Script ($timestamp)" -Encoding UTF8
Set-Content $backoutFile   "-- Backout Script ($timestamp)" -Encoding UTF8

# ─────────────────────────────────────────────────────────────────────────────
# Step 5 - Build migration.sql and backout.sql
# ─────────────────────────────────────────────────────────────────────────────

foreach ($obj in $changedFiles) {

    Write-Host "`nProcessing $($obj.ObjectType): $($obj.Name)" -ForegroundColor White

    # ── Migration: current version
    Add-Content $migrationFile "`n-- $($obj.ObjectType): $($obj.Name)"
    if (Test-Path (Join-Path $RepoPath $obj.FilePath)) {
        Get-Content (Join-Path $RepoPath $obj.FilePath) -Raw | Add-Content $migrationFile
        Add-Content $migrationFile "`nGO`n"
    }

    # ── Backout: previous version
    Add-Content $backoutFile "`n-- $($obj.ObjectType): $($obj.Name)"
    try {
        $previous = Invoke-Git "show", "${BaseBranch}:$($obj.FilePath.Replace('\','/'))"
        if ($previous) {
            $previous -join "`n" | Add-Content $backoutFile
            Add-Content $backoutFile "`nGO`n"
        } else {
            # New object → drop statement
            Add-Content $backoutFile (Get-DropStatement $obj.ObjectType $obj.Name)
            Add-Content $backoutFile "`nGO`n"
        }
    }
    catch {
        # New object → drop statement
        Add-Content $backoutFile (Get-DropStatement $obj.ObjectType $obj.Name)
        Add-Content $backoutFile "`nGO`n"
    }
}

Write-Header "Done"
Write-Host "Migration scripts generated in $migrationFolder" -ForegroundColor Green