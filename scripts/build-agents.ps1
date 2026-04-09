# build-agents.ps1 — Gera subagentes Claude, skills Codex e regras Cursor no home.
# Fontes: shared/agents/<id>.md + shared/agents/platforms.json
# Uso: .\build-agents.ps1 -RepoRoot <path> -ClaudeAgents <path> -CodexSkills <path> -CursorRules <path>

param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$ClaudeAgents,
    [Parameter(Mandatory = $true)][string]$CodexSkills,
    [Parameter(Mandatory = $true)][string]$CursorRules
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false

function Format-YamlScalar {
    param($Value)
    if ($null -eq $Value) { return "null" }
    if ($Value -is [bool]) { return ($(if ($Value) { "true" } else { "false" })) }
    if ($Value -is [int] -or $Value -is [long] -or $Value -is [double]) { return "$Value" }
    $s = [string]$Value
    if ($s -match "[\r\n]") {
        $norm = $s -replace "`r`n", "`n" -replace "`r", "`n"
        $lines = $norm -split "`n" | ForEach-Object { "  $_" }
        return "|`n" + ($lines -join "`n")
    }
    return ($s | ConvertTo-Json -Compress -Depth 3)
}

function ConvertTo-YamlFrontmatter {
    param([object]$Data)
    $lines = @("---")
    foreach ($p in $Data.PSObject.Properties) {
        if ($null -eq $p.Value) { continue }
        $lines += "$($p.Name): $(Format-YamlScalar $p.Value)"
    }
    $lines += "---"
    return ($lines -join "`n") + "`n"
}

$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path
$SharedAgents = Join-Path $RepoRoot "shared\agents"
$MetaPath = Join-Path $SharedAgents "platforms.json"

if (-not (Test-Path -LiteralPath $MetaPath)) {
    Write-Host "ERRO: falta $MetaPath" -ForegroundColor Red
    exit 1
}

$jsonText = Get-Content -LiteralPath $MetaPath -Raw -Encoding UTF8
$meta = $jsonText | ConvertFrom-Json

foreach ($prop in $meta.PSObject.Properties) {
    $agentId = $prop.Name
    if ($agentId.StartsWith("_")) { continue }
    $plat = $prop.Value
    if ($null -eq $plat -or $plat -isnot [pscustomobject]) { continue }

    $bodyPath = Join-Path $SharedAgents "$agentId.md"
    if (-not (Test-Path -LiteralPath $bodyPath)) {
        Write-Host "ERRO: falta corpo $bodyPath" -ForegroundColor Red
        exit 1
    }
    $body = (Get-Content -LiteralPath $bodyPath -Raw -Encoding UTF8).Trim()

    if ($null -ne $plat.claude) {
        $fm = ConvertTo-YamlFrontmatter $plat.claude
        $out = Join-Path $ClaudeAgents "$agentId.md"
        $dir = Split-Path -Parent $out
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
        $full = $fm + "`n" + $body + "`n"
        [System.IO.File]::WriteAllText($out, $full, $Utf8NoBom)
        Write-Host "[ok] $out"
    }

    if ($null -ne $plat.codex) {
        $cx = $plat.codex
        $hdr = [pscustomobject]@{ name = $cx.name; description = $cx.description }
        $fm = ConvertTo-YamlFrontmatter $hdr
        $skillDir = Join-Path $CodexSkills $agentId
        if (-not (Test-Path -LiteralPath $skillDir)) { New-Item -ItemType Directory -Path $skillDir -Force | Out-Null }
        $out = Join-Path $skillDir "SKILL.md"
        $full = $fm + "`n" + $body + "`n"
        [System.IO.File]::WriteAllText($out, $full, $Utf8NoBom)
        Write-Host "[ok] $out"
    }

    if ($null -ne $plat.cursor) {
        $cr = $plat.cursor
        $hdr = [pscustomobject]@{
            description  = $cr.description
            alwaysApply  = $cr.alwaysApply
        }
        $fm = ConvertTo-YamlFrontmatter $hdr
        $preamble = ""
        if ($null -ne $cr.preamble -and "$($cr.preamble)" -ne "") { $preamble = [string]$cr.preamble }
        if (-not (Test-Path -LiteralPath $CursorRules)) { New-Item -ItemType Directory -Path $CursorRules -Force | Out-Null }
        $out = Join-Path $CursorRules "agent-$agentId.mdc"
        $full = $fm + "`n" + $preamble + $body + "`n"
        [System.IO.File]::WriteAllText($out, $full, $Utf8NoBom)
        Write-Host "[ok] $out"
    }
}

Write-Host "build-agents: concluido."
# Nao usar exit 0 aqui: ao ser chamado com & desde install.ps1, exit encerraria o install inteiro.
