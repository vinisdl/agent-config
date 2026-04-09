# sync.ps1 - Sincroniza configuracoes globais do agent-config (Windows/PowerShell)
# Destino: %USERPROFILE%\.claude, .codex, .agents\skills e .cursor\agent-config
# Atualiza arquivos base sem sobrescrever overrides locais (.local.*).
# Seguro para reexecucao.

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
function Write-Ok      { param($msg) Write-Host "  [OK] $msg" -ForegroundColor Green }
function Write-Warn    { param($msg) Write-Host "  [!]  $msg" -ForegroundColor Yellow }
function Write-Info    { param($msg) Write-Host "       $msg" }
function Write-Section { param($msg) Write-Host "`n-- $msg " -ForegroundColor Cyan }

# ---------------------------------------------
# Funcao: sincronizar arquivo (nao toca .local.*)
# ---------------------------------------------
function Sync-File {
    param([string]$Src, [string]$Dst)

    if ($Dst -match "\.local\.") {
        Write-Warn "Ignorando arquivo local: $Dst"
        return
    }

    $DstDir = Split-Path -Parent $Dst
    if (-not (Test-Path $DstDir)) {
        New-Item -ItemType Directory -Path $DstDir -Force | Out-Null
    }

    if (Test-Path $Dst) {
        $srcHash = (Get-FileHash $Src -Algorithm SHA256).Hash
        $dstHash = (Get-FileHash $Dst -Algorithm SHA256).Hash
        if ($srcHash -eq $dstHash) {
            Write-Info "Sem mudancas: $Dst"
        } else {
            Copy-Item -Path $Src -Destination $Dst -Force
            Write-Ok "Atualizado: $Dst"
        }
    } else {
        Copy-Item -Path $Src -Destination $Dst
        Write-Ok "Criado: $Dst"
    }
}

# ---------------------------------------------
# Funcao: sincronizar pasta recursivamente
# ---------------------------------------------
function Sync-DirRecursive {
    param([string]$SrcDir, [string]$DstDir)

    if (-not (Test-Path $SrcDir)) { return }

    Get-ChildItem -Path $SrcDir -Recurse -File | ForEach-Object {
        $relative = $_.FullName.Substring($SrcDir.Length + 1)
        Sync-File $_.FullName (Join-Path $DstDir $relative)
    }
}

# ---------------------------------------------
# Header
# ---------------------------------------------
Write-Host ""
Write-Host "+======================================+"
Write-Host "|   agent-config -- Sincronizacao      |"
Write-Host "+======================================+"
Write-Host ""
Write-Host "  Claude : $ClaudeDir"
Write-Host "  Codex  : $CodexDir"
Write-Host "  Cursor : $CursorAgentDir"
Write-Host "  Skills (Codex): $AgentsSkillsDir"

# ---------------------------------------------
# Claude (~/.claude)
# ---------------------------------------------
Write-Section "Claude Code"
Sync-File         "$RepoRoot\claude\settings.json"               "$ClaudeDir\settings.json"
Sync-File         "$RepoRoot\claude\settings.local.example.json" "$ClaudeDir\settings.local.example.json"
Sync-File         "$RepoRoot\claude\CLAUDE.md"                   "$ClaudeDir\CLAUDE.md"
Sync-DirRecursive "$RepoRoot\claude\skills"                    "$ClaudeDir\commands"
Sync-DirRecursive "$RepoRoot\claude\hooks"                     "$ClaudeDir\hooks"
Sync-DirRecursive "$RepoRoot\shared\prompts"                   "$ClaudeDir\prompts"
Sync-DirRecursive "$RepoRoot\shared\templates"                   "$ClaudeDir\templates"
Sync-DirRecursive "$RepoRoot\shared\docs"                        "$ClaudeDir\docs"

# ---------------------------------------------
# Codex (~/.codex)
# ---------------------------------------------
Write-Section "Codex"
Sync-File         "$RepoRoot\codex\config.toml"               "$CodexDir\config.toml"
Sync-File         "$RepoRoot\codex\config.local.example.toml" "$CodexDir\config.local.example.toml"
Sync-File         "$RepoRoot\codex\AGENTS.md"                 "$CodexDir\AGENTS.md"
Sync-File         "$RepoRoot\codex\hooks.json"                "$CodexDir\hooks.json"
Sync-DirRecursive "$RepoRoot\codex\profiles"                  "$CodexDir\profiles"
Sync-DirRecursive "$RepoRoot\shared\prompts"                  "$CodexDir\prompts"
Sync-DirRecursive "$RepoRoot\shared\templates"                "$CodexDir\templates"
Sync-DirRecursive "$RepoRoot\shared\docs"                     "$CodexDir\docs"

# ---------------------------------------------
# Cursor (~/.cursor/agent-config)
# ---------------------------------------------
Write-Section "Cursor"
Sync-File         "$RepoRoot\cursor\AGENTS.md"                 "$CursorAgentDir\AGENTS.md"
Sync-DirRecursive "$RepoRoot\cursor\rules"                    "$CursorAgentDir\rules"
Sync-DirRecursive "$RepoRoot\cursor\skills"                   "$CursorAgentDir\skills"
Sync-DirRecursive "$RepoRoot\cursor\hooks"                    "$CursorAgentDir\hooks"
Sync-DirRecursive "$RepoRoot\cursor\docs"                     "$CursorAgentDir\docs"

Write-Section "Agentes (gerados no home)"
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
Write-Ok "Sincronizacao concluida."
Write-Warn "Overrides locais (.local.*) nao foram alterados."
Write-Host ""
