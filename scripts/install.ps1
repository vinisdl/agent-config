# install.ps1 - Instala configuracoes globais do agent-config (Windows/PowerShell)
# Destino: %USERPROFILE%\.claude, .codex, .agents\skills e .cursor\agent-config
# Nao sobrescreve arquivos existentes.

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot  = Split-Path -Parent $ScriptDir

$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$CodexDir  = Join-Path $env:USERPROFILE ".codex"
$CursorAgentDir = Join-Path $env:USERPROFILE ".cursor\agent-config"
$AgentsSkillsDir = Join-Path $env:USERPROFILE ".agents\skills"

# ---------------------------------------------
# Funcoes de output
# ---------------------------------------------
function Write-Ok   { param($msg) Write-Host "  [OK] $msg" -ForegroundColor Green }
function Write-Warn { param($msg) Write-Host "  [!]  $msg" -ForegroundColor Yellow }
function Write-Info { param($msg) Write-Host "       $msg" }

# ---------------------------------------------
# Funcao: copiar arquivo se nao existir
# ---------------------------------------------
function Install-File {
    param([string]$Src, [string]$Dst)

    if (Test-Path $Dst) {
        Write-Warn "Ja existe, pulando: $Dst"
    } else {
        $DstDir = Split-Path -Parent $Dst
        if (-not (Test-Path $DstDir)) {
            New-Item -ItemType Directory -Path $DstDir -Force | Out-Null
        }
        Copy-Item -Path $Src -Destination $Dst
        Write-Ok "Copiado: $Dst"
    }
}

# ---------------------------------------------
# Funcao: copiar pasta recursivamente
# ---------------------------------------------
function Install-DirRecursive {
    param([string]$SrcDir, [string]$DstDir)

    if (-not (Test-Path $SrcDir)) { return }

    Get-ChildItem -Path $SrcDir -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($SrcDir.Length + 1)
        Install-File $_.FullName (Join-Path $DstDir $relative)
    }
}

# ---------------------------------------------
# Header
# ---------------------------------------------
Write-Host ""
Write-Host "+======================================+"
Write-Host "|    agent-config -- Instalacao        |"
Write-Host "+======================================+"
Write-Host ""
Write-Host "  Claude : $ClaudeDir"
Write-Host "  Codex  : $CodexDir"
Write-Host "  Cursor : $CursorAgentDir"
Write-Host "  Skills (Codex): $AgentsSkillsDir"
Write-Host ""

# ---------------------------------------------
# Claude (~/.claude)
# ---------------------------------------------
Write-Host "-- Claude Code --"
Install-File         "$RepoRoot\claude\settings.json"               "$ClaudeDir\settings.json"
Install-File         "$RepoRoot\claude\settings.local.example.json" "$ClaudeDir\settings.local.example.json"
Install-File         "$RepoRoot\claude\CLAUDE.md"                   "$ClaudeDir\CLAUDE.md"
Install-DirRecursive "$RepoRoot\claude\skills"                     "$ClaudeDir\commands"
Install-DirRecursive "$RepoRoot\claude\hooks"                     "$ClaudeDir\hooks"
Install-DirRecursive "$RepoRoot\shared\prompts"                     "$ClaudeDir\prompts"
Install-DirRecursive "$RepoRoot\shared\templates"                   "$ClaudeDir\templates"
Install-DirRecursive "$RepoRoot\shared\docs"                        "$ClaudeDir\docs"
Write-Host ""

# ---------------------------------------------
# Codex (~/.codex)
# ---------------------------------------------
Write-Host "-- Codex --"
Install-File         "$RepoRoot\codex\config.toml"               "$CodexDir\config.toml"
Install-File         "$RepoRoot\codex\config.local.example.toml" "$CodexDir\config.local.example.toml"
Install-File         "$RepoRoot\codex\AGENTS.md"                 "$CodexDir\AGENTS.md"
Install-File         "$RepoRoot\codex\hooks.json"                "$CodexDir\hooks.json"
Install-DirRecursive "$RepoRoot\codex\profiles"                  "$CodexDir\profiles"
Install-DirRecursive "$RepoRoot\shared\prompts"                  "$CodexDir\prompts"
Install-DirRecursive "$RepoRoot\shared\templates"                "$CodexDir\templates"
Install-DirRecursive "$RepoRoot\shared\docs"                     "$CodexDir\docs"
Write-Host ""

# ---------------------------------------------
# Cursor (~/.cursor/agent-config)
# ---------------------------------------------
Write-Host "-- Cursor --"
Install-File         "$RepoRoot\cursor\AGENTS.md"                "$CursorAgentDir\AGENTS.md"
Install-DirRecursive "$RepoRoot\cursor\rules"                    "$CursorAgentDir\rules"
Install-DirRecursive "$RepoRoot\cursor\skills"                   "$CursorAgentDir\skills"
Install-DirRecursive "$RepoRoot\cursor\hooks"                    "$CursorAgentDir\hooks"
Install-DirRecursive "$RepoRoot\cursor\docs"                     "$CursorAgentDir\docs"
Write-Host ""

# ---------------------------------------------
# Agentes: gera em ~/.claude/agents, ~/.agents/skills, ~/.cursor/.../rules (nao fica no repo)
# ---------------------------------------------
Write-Host "-- Agentes (gerados no home) --"
$BuildAgentsPs1 = Join-Path $ScriptDir "build-agents.ps1"
$ClaudeAgentsDst = Join-Path $ClaudeDir "agents"
$CursorRulesDst = Join-Path $CursorAgentDir "rules"
& $BuildAgentsPs1 `
    -RepoRoot $RepoRoot `
    -ClaudeAgents $ClaudeAgentsDst `
    -CodexSkills $AgentsSkillsDir `
    -CursorRules $CursorRulesDst
if (-not $?) {
    Write-Host "ERRO: build-agents.ps1 falhou." -ForegroundColor Red
    exit 1
}
Write-Host ""

# ---------------------------------------------
# Proximos passos
# ---------------------------------------------
Write-Host "-- Proximos passos --"
Write-Info "1. Crie seu override local do Claude e preencha os valores:"
Write-Info "   Copy-Item '$ClaudeDir\settings.local.example.json' '$ClaudeDir\settings.local.json'"
Write-Host ""
Write-Info "2. Crie seu override local do Codex e preencha os valores:"
Write-Info "   Copy-Item '$CodexDir\config.local.example.toml' '$CodexDir\config.local.toml'"
Write-Host ""
Write-Warn "NUNCA commite os arquivos .local.* -- eles podem conter segredos."
Write-Host ""
Write-Ok "Instalacao concluida."
Write-Host ""
