param(
    [switch]$Enable
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourcePlugin = Join-Path $ScriptDir "plugin\codex-orchestrator"
$TargetRoot = Join-Path $env:USERPROFILE ".gemini\config\plugins"
$TargetPlugin = Join-Path $TargetRoot "codex-orchestrator"

if (-not (Test-Path $SourcePlugin)) {
    Write-Error "Source plugin directory not found: $SourcePlugin"
}

if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
    Write-Warning "'codex' CLI not found in PATH. Install it first: npm install -g @openai/codex"
}

$AuthFile = Join-Path $env:USERPROFILE ".codex\auth.json"
if (-not (Test-Path $AuthFile) -and -not $env:OPENAI_API_KEY) {
    Write-Warning "Neither '$AuthFile' nor OPENAI_API_KEY was detected. Run 'codex login' before enabling."
}

New-Item -ItemType Directory -Force -Path $TargetRoot | Out-Null
if (Test-Path $TargetPlugin) {
    Remove-Item -Recurse -Force $TargetPlugin
}
Copy-Item -Recurse -Force $SourcePlugin $TargetPlugin

# On Windows, npm-installed codex CLI runs via codex.cmd
$McpConfigPath = Join-Path $TargetPlugin "mcp_config.json"
$McpConfig = Get-Content -Raw -Path $McpConfigPath | ConvertFrom-Json
$McpConfig.mcpServers.codex.command = "codex.cmd"
$McpConfig | ConvertTo-Json -Depth 5 | Set-Content -Path $McpConfigPath -Encoding UTF8

if ($Enable) {
    $PluginJsonPath = Join-Path $TargetPlugin "plugin.json"
    $PluginJson = Get-Content -Raw -Path $PluginJsonPath | ConvertFrom-Json
    $PluginJson.disabled = $false
    $PluginJson | ConvertTo-Json -Depth 5 | Set-Content -Path $PluginJsonPath -Encoding UTF8
}

Write-Host "Installed codex-orchestrator plugin to: $TargetPlugin" -ForegroundColor Green
if ($Enable) {
    Write-Host "Status: ENABLED (restart Antigravity session to load MCP & Skill)." -ForegroundColor Cyan
} else {
    Write-Host "Status: DISABLED by default." -ForegroundColor Yellow
    Write-Host "To enable, set `"disabled`": false in $TargetPlugin\plugin.json"
}
