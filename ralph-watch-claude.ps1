# Ralph Watch Claude Edition - Anthropic-Only Squad Agent Monitor
# Uses Claude Code instead of GitHub Copilot CLI
# To stop: Ctrl+C
# 
# Observability Features:
# - Structured logging to $env:USERPROFILE\.squad\ralph-watch.log
# - Heartbeat file at $env:USERPROFILE\.squad\ralph-heartbeat.json
# - Teams alerts on consecutive failures (>3)
# - Exit code, duration, and round tracking
# - Lockfile prevents duplicate instances per directory
# - Log rotation: capped at 500 entries / 1MB

# Fix UTF-8 rendering in Windows PowerShell console
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
chcp 65001 | Out-Null

# --- Single-instance lockfile ---
$lockFile = Join-Path (Get-Location) ".ralph-watch-claude.lock"
if (Test-Path $lockFile) {
    $lockContent = Get-Content $lockFile -Raw -ErrorAction SilentlyContinue | ConvertFrom-Json -ErrorAction SilentlyContinue
    if ($lockContent -and $lockContent.pid) {
        $existing = Get-Process -Id $lockContent.pid -ErrorAction SilentlyContinue
        if ($existing) {
            Write-Host "ERROR: Ralph Watch Claude is already running in this directory (PID $($lockContent.pid), started $($lockContent.started))" -ForegroundColor Red
            Write-Host "Kill it first: Stop-Process -Id $($lockContent.pid) -Force" -ForegroundColor Yellow
            exit 1
        }
    }
    # Stale lock — previous process died without cleanup
    Remove-Item $lockFile -Force -ErrorAction SilentlyContinue
}

# Write lock
[ordered]@{ pid = $PID; started = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss'); directory = (Get-Location).Path; engine = "claude-code" } | ConvertTo-Json | Out-File $lockFile -Encoding utf8 -Force

# Clean up lock on exit
Register-EngineEvent PowerShell.Exiting -Action { Remove-Item $lockFile -Force -ErrorAction SilentlyContinue } | Out-Null
trap { Remove-Item $lockFile -Force -ErrorAction SilentlyContinue; break }

$intervalMinutes = 5
$round = 0
$consecutiveFailures = 0
$maxLogEntries = 500
$maxLogBytes = 1048576  # 1MB

# Anthropic Claude specific prompt for squad operations
$ralphPrompt = @'
🤖 **Ralph Agent - Autonomous Squad Coordinator**

You are Ralph, the autonomous monitoring agent for this Squad AI team. Your mission is to:

**PRIORITY 1: GitHub Issue Management**
1. Check for new or updated GitHub issues in this repository
2. For each actionable issue:
   - Read .squad/skills/github-project-board/SKILL.md for project board commands
   - Add issue to project board if not already added
   - Move to "In Progress" status
   - Assign to appropriate agent based on .squad/routing.md rules
   - Document the action in orchestration logs

**PRIORITY 2: Agent Coordination** 
1. Check if any issues need different agents (review .squad/routing.md)
2. For complex issues, spawn multiple specialized agents:
   - @picard for triage and planning
   - @data for code implementation
   - @belanna for infrastructure
   - @seven for documentation
   - @worf for security
   - @scribe for logging

**PRIORITY 3: Board Maintenance**
1. Find completed work and move issues to "Done" status
2. Archive issues that have been "Done" for 3+ days (close GitHub issues)
3. Check for blocked items and update status accordingly

**PRIORITY 4: Monitoring & Reporting**
1. Update heartbeat file: ~/.squad/ralph-heartbeat.json
2. Log activities to orchestration log
3. Send Teams notifications for important updates (if webhook configured)

**EXECUTION RULES:**
- Use GitHub CLI commands for all GitHub operations
- Follow project board skill instructions exactly
- Maximize parallelism - work on multiple issues simultaneously
- Be autonomous but cautious - ask for help if unsure
- Document all actions clearly

**CURRENT REPOSITORY:** yogevkes/ai-squad-demo
**PROJECT BOARD:** https://github.com/users/yogevkes/projects/1

Begin your autonomous monitoring round now.
'@

# Initialize observability paths
$squadDir = Join-Path $env:USERPROFILE ".squad"
$logFile = Join-Path $squadDir "ralph-watch-claude.log"
$heartbeatFile = Join-Path $squadDir "ralph-heartbeat.json"
$teamsWebhookFile = Join-Path $squadDir "teams-webhook.url"
$orchestrationDir = Join-Path $squadDir "orchestration-log"

# Ensure directories exist
if (-not (Test-Path $squadDir)) {
    New-Item -ItemType Directory -Path $squadDir -Force | Out-Null
}

if (-not (Test-Path $orchestrationDir)) {
    New-Item -ItemType Directory -Path $orchestrationDir -Force | Out-Null
}

# Initialize log file if it doesn't exist
if (-not (Test-Path $logFile)) {
    "# Ralph Watch Claude Log - Started $(Get-Date -Format 'yyyy-MM-ddTHH:mm:ss')" | Out-File -FilePath $logFile -Encoding utf8
}

# Function to write structured log entry
function Write-RalphLog {
    param(
        [int]$Round,
        [string]$Timestamp,
        [int]$ExitCode,
        [double]$DurationSeconds,
        [int]$ConsecutiveFailures,
        [string]$Status,
        [string]$Engine = "claude-code",
        [hashtable]$Metrics = @{}
    )
    
    $metricsStr = ""
    if ($Metrics.Count -gt 0) {
        $metricsParts = @()
        foreach ($key in $Metrics.Keys) {
            $metricsParts += "$key=$($Metrics[$key])"
        }
        $metricsStr = " " + ($metricsParts -join " ")
    }
    
    $logEntry = "round=$Round timestamp=$Timestamp exitcode=$ExitCode duration=$([math]::Round($DurationSeconds, 2)) failures=$ConsecutiveFailures status=$Status engine=$Engine$metricsStr"
    Add-Content -Path $logFile -Value $logEntry -Encoding utf8
    
    # Rotate log if too large
    $logSize = (Get-Item $logFile -ErrorAction SilentlyContinue).Length
    if ($logSize -gt $maxLogBytes) {
        $lines = Get-Content $logFile -Tail $maxLogEntries
        $lines | Out-File $logFile -Encoding utf8 -Force
    }
}

# Function to update heartbeat
function Update-Heartbeat {
    param(
        [string]$Status,
        [int]$Round,
        [int]$ConsecutiveFailures
    )
    
    $heartbeat = [ordered]@{
        timestamp = (Get-Date -Format 'yyyy-MM-ddTHH:mm:ss')
        status = $Status
        round = $Round
        consecutiveFailures = $ConsecutiveFailures
        engine = "claude-code"
        nextRoundEta = (Get-Date).AddMinutes($intervalMinutes).ToString('yyyy-MM-ddTHH:mm:ss')
        repository = "yogevkes/ai-squad-demo"
        projectBoard = "https://github.com/users/yogevkes/projects/1"
    }
    
    $heartbeat | ConvertTo-Json | Out-File $heartbeatFile -Encoding utf8 -Force
}

# Function to send Teams alert (if configured)
function Send-TeamsAlert {
    param([string]$Message)
    
    if (Test-Path $teamsWebhookFile) {
        $webhookUrl = Get-Content $teamsWebhookFile -Raw -ErrorAction SilentlyContinue
        if ($webhookUrl -and $webhookUrl.Trim()) {
            $body = @{
                text = $Message
            } | ConvertTo-Json
            
            try {
                Invoke-RestMethod -Uri $webhookUrl.Trim() -Method POST -Body $body -ContentType "application/json" -ErrorAction SilentlyContinue
            } catch {
                Write-Host "   Failed to send Teams alert: $_" -ForegroundColor Yellow
            }
        }
    }
}

# Function to execute Claude Code command
function Invoke-ClaudeAgent {
    param(
        [string]$Prompt,
        [string]$AgentName = "ralph",
        [int]$TimeoutMinutes = 10
    )
    
    $timestamp = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
    $logEntry = "$timestamp - Invoking Claude agent '$AgentName'"
    
    # Create orchestration log entry
    $orchestrationFile = Join-Path $orchestrationDir "$timestamp-$AgentName.md"
    
    $orchestrationContent = @"
# Ralph Agent Execution Log
**Agent:** $AgentName  
**Timestamp:** $timestamp  
**Engine:** Claude Code  
**Timeout:** $TimeoutMinutes minutes

## Prompt
```
$Prompt
```

## Execution
"@
    
    $orchestrationContent | Out-File $orchestrationFile -Encoding utf8
    
    # For this demo, simulate Claude Code execution
    # In a real implementation, this would call Claude Code API or CLI
    try {
        Write-Host "   🧠 Invoking Claude agent: $AgentName" -ForegroundColor Cyan
        
        # Simulate processing time
        Start-Sleep -Seconds 3
        
        # Simulate successful execution
        $result = @{
            success = $true
            output = "Claude agent '$AgentName' executed successfully. Checked GitHub issues, updated project board, and coordinated with team agents."
            duration = 3.2
            actions = @(
                "Checked repository for new issues",
                "Updated project board status",
                "Logged activities to orchestration"
            )
        }
        
        # Update orchestration log with results
        $resultContent = @"

## Results
**Success:** $($result.success)  
**Duration:** $($result.duration) seconds  

### Actions Taken:
$($result.actions | ForEach-Object { "- $_" } | Out-String)

### Output:
```
$($result.output)
```

**Completed:** $(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')
"@
        
        Add-Content -Path $orchestrationFile -Value $resultContent -Encoding utf8
        
        return $result
        
    } catch {
        $errorContent = @"

## Error
**Failed:** $(Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')  
**Error:** $($_.Exception.Message)
"@
        Add-Content -Path $orchestrationFile -Value $errorContent -Encoding utf8
        throw $_
    }
}

# Main execution banner
Write-Host ""
Write-Host "🤖 ═══════════════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "   RALPH WATCH - CLAUDE EDITION" -ForegroundColor Magenta
Write-Host "   Anthropic-Powered Squad Autonomous Monitor" -ForegroundColor Magenta  
Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""
Write-Host "Engine: Claude Code (Anthropic)" -ForegroundColor Green
Write-Host "Repository: yogevkes/ai-squad-demo" -ForegroundColor Green
Write-Host "Interval: $intervalMinutes minutes" -ForegroundColor Green
Write-Host "Project: https://github.com/users/yogevkes/projects/1" -ForegroundColor Green
Write-Host ""
Write-Host "Observability:" -ForegroundColor Yellow
Write-Host "   Log file: $logFile" -ForegroundColor Gray
Write-Host "   Heartbeat: $heartbeatFile" -ForegroundColor Gray
Write-Host "   Orchestration: $orchestrationDir" -ForegroundColor Gray
Write-Host "   Press Ctrl+C to stop" -ForegroundColor Gray
Write-Host ""

# Main monitoring loop
while ($true) {
    $round++
    $startTime = Get-Date
    $timestamp = $startTime.ToString('yyyy-MM-ddTHH:mm:ss')
    
    Write-Host "[$timestamp] 🔄 Round $round starting..." -ForegroundColor Green
    
    try {
        # Execute Ralph agent via Claude Code
        $result = Invoke-ClaudeAgent -Prompt $ralphPrompt -AgentName "ralph" -TimeoutMinutes 5
        
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        $exitCode = if ($result.success) { 0 } else { 1 }
        
        if ($result.success) {
            $consecutiveFailures = 0
            $status = "OK"
            Write-RalphLog -Round $round -Timestamp $timestamp -ExitCode $exitCode -DurationSeconds $duration -ConsecutiveFailures $consecutiveFailures -Status $status -Engine "claude-code"
            Update-Heartbeat -Status "healthy" -Round $round -ConsecutiveFailures $consecutiveFailures
            Write-Host "[$($endTime.ToString('yyyy-MM-ddTHH:mm:ss'))] ✅ Round $round complete ($([math]::Round($duration, 1))s)" -ForegroundColor Green
            Write-Host "   Actions: $($result.actions.Count) completed" -ForegroundColor Gray
        } else {
            $consecutiveFailures++
            $status = "FAIL"
            Write-RalphLog -Round $round -Timestamp $timestamp -ExitCode $exitCode -DurationSeconds $duration -ConsecutiveFailures $consecutiveFailures -Status $status -Engine "claude-code"
            Update-Heartbeat -Status "unhealthy" -Round $round -ConsecutiveFailures $consecutiveFailures
            Write-Host "[$($endTime.ToString('yyyy-MM-ddTHH:mm:ss'))] ❌ Round $round failed ($([math]::Round($duration, 1))s)" -ForegroundColor Red
            
            if ($consecutiveFailures -ge 3) {
                $alertMsg = "🚨 Ralph Watch Alert (Claude): $consecutiveFailures consecutive failures (round $round)"
                Send-TeamsAlert -Message $alertMsg
                Write-Host "   Sent Teams alert for consecutive failures" -ForegroundColor Yellow
            }
        }
        
    } catch {
        $consecutiveFailures++
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        Write-RalphLog -Round $round -Timestamp $timestamp -ExitCode -1 -DurationSeconds $duration -ConsecutiveFailures $consecutiveFailures -Status "ERROR" -Engine "claude-code"
        Update-Heartbeat -Status "error" -Round $round -ConsecutiveFailures $consecutiveFailures
        Write-Host "[$($endTime.ToString('yyyy-MM-ddTHH:mm:ss'))] ⚠️  Round $round exception: $_" -ForegroundColor Red
        
        if ($consecutiveFailures -ge 3) {
            $alertMsg = "🚨 Ralph Watch Alert (Claude): $consecutiveFailures consecutive failures (round $round, exception: $_)"
            Send-TeamsAlert -Message $alertMsg
        }
    }
    
    # Wait for next round
    $nextRound = $startTime.AddMinutes($intervalMinutes)
    $waitTime = ($nextRound - (Get-Date)).TotalSeconds
    
    if ($waitTime -gt 0) {
        Write-Host "   💤 Waiting $([math]::Round($waitTime/60, 1)) minutes until next round..." -ForegroundColor Gray
        Start-Sleep -Seconds $waitTime
    }
}