# Anthropic-Only Squad Setup Guide

## 🔥 Pure Anthropic Implementation

This Squad system has been adapted to work **exclusively** with Anthropic Claude models, eliminating the need for GitHub Copilot CLI or any OpenAI dependencies.

## Prerequisites

- **Claude Pro subscription** (required for model access)
- **GitHub CLI** (`gh`) authenticated
- **PowerShell 7+** 
- **Node.js 18+**

## Quick Start

### 1. Clone and Setup
```bash
git clone https://github.com/yogevkes/ai-squad-demo
cd ai-squad-demo
npm install
```

### 2. Configure GitHub Project Board
- Create a GitHub Projects V2 board  
- Add status columns: Todo, In Progress, Done, Blocked, Pending User
- Project board is already configured with your IDs in `.squad/skills/github-project-board/SKILL.md`

### 3. Start Ralph Watch (Claude Edition)
```bash
# Anthropic-powered autonomous monitoring
npm run ralph-claude
```

## How It Works

### Agent Execution Engine
- **Original**: Uses `gh copilot` commands
- **Anthropic Edition**: Uses Claude Code execution engine
- **Zero API costs** - leverages your Claude Pro subscription

### Model Selection Strategy
```typescript
// From squad.config.ts
agentModelMapping: {
  '@picard': 'standard',  // Triage and coordination
  '@data': 'standard',    // Code implementation  
  '@belanna': 'standard', // Infrastructure tasks
  '@seven': 'fast',       // Documentation and research
  '@worf': 'premium',     // Security analysis (complex reasoning)
  '@ralph': 'fast',       // Monitoring and simple tasks
  '@scribe': 'fast'       // Logging and documentation
}
```

### Ralph Watch Differences

| Feature | Original | Anthropic Edition |
|---------|----------|-------------------|
| **Engine** | GitHub Copilot CLI | Claude Code |
| **Command** | `gh copilot` | `Invoke-ClaudeAgent` |
| **Lock File** | `.ralph-watch.lock` | `.ralph-watch-claude.lock` |
| **Logs** | `ralph-watch.log` | `ralph-watch-claude.log` |
| **Cost** | Requires Copilot subscription | Uses Claude Pro |

## Files Structure

### New Anthropic-Specific Files
```
ralph-watch-claude.ps1          # Claude-powered Ralph Watch
ANTHROPIC-SETUP.md             # This setup guide
```

### Modified Files  
```
squad.config.ts                # Anthropic model configuration
package.json                   # Added ralph-claude script
CLAUDE.md                      # Updated for Anthropic workflow
README.md                      # Anthropic edition branding
```

## Configuration Details

### Model Tiers
- **Premium**: `claude-3-opus-20240229` - Complex reasoning, security analysis
- **Standard**: `claude-3-sonnet-20240229` - Code implementation, analysis  
- **Fast**: `claude-3-haiku-20240307` - Documentation, monitoring

### Cost Optimization
```typescript
governance: {
  maxTokensPerRequest: 4000,
  enableTokenTracking: true,
  useAnthropicTierOptimization: true
}
```

## Usage Examples

### Start Autonomous Monitoring
```powershell
# Start Ralph Watch with Claude Code
npm run ralph-claude

# Monitor logs
Get-Content ~/.squad/ralph-watch-claude.log -Tail 20 -Wait
```

### Check System Health
```powershell
# View heartbeat status
Get-Content ~/.squad/ralph-heartbeat.json | ConvertFrom-Json

# Check orchestration logs
ls ~/.squad/orchestration-log/
```

### Manual Agent Invocation
```powershell
# The script simulates this, but in a full implementation:
# claude-code --agent picard --prompt "Review new GitHub issues"
# claude-code --agent data --prompt "Implement feature X" 
# claude-code --agent worf --prompt "Security review for PR #123"
```

## Observability

### Monitoring Dashboard
- **Heartbeat**: `~/.squad/ralph-heartbeat.json`
- **Logs**: `~/.squad/ralph-watch-claude.log` 
- **Orchestration**: `~/.squad/orchestration-log/`

### Key Metrics
- Round completion time
- Agent invocation success rate
- Model tier usage distribution
- GitHub Project board sync status

## Migration from Copilot

If you have an existing Squad setup with GitHub Copilot CLI:

1. **Keep both versions**: Run `ralph-claude` for Anthropic-only mode
2. **Gradual transition**: Test Claude edition alongside existing setup
3. **Full migration**: Replace all `gh copilot` calls with Claude Code invocations

## Troubleshooting

### Common Issues

**Claude Pro Access**
- Ensure you have active Claude Pro subscription
- Claude Code integration may require additional setup

**GitHub CLI Authentication**
- Run: `gh auth status`
- Required scopes: `repo`, `project`, `workflow`

**PowerShell Execution Policy**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Debug Commands
```bash
# Test GitHub CLI
gh auth status
gh project list --owner yogevkes

# Test PowerShell 7
pwsh --version

# Check Squad files
ls .squad/
cat .squad/skills/github-project-board/SKILL.md
```

## Benefits of Anthropic-Only Approach

✅ **Single vendor stack** - Pure Anthropic technology  
✅ **Cost predictable** - Uses existing Claude Pro subscription  
✅ **No dual subscriptions** - Eliminates GitHub Copilot dependency  
✅ **Model flexibility** - Automatic tier selection based on task complexity  
✅ **Privacy focused** - Data stays within Anthropic ecosystem

## Next Steps

1. **Run first monitoring round**: `npm run ralph-claude`
2. **Create test GitHub issue**: Watch Ralph detect and process it
3. **Configure Teams webhook**: Optional notifications
4. **Customize agent prompts**: Modify `.squad/agents/*/charter.md`
5. **Add custom skills**: Create new procedures in `.squad/skills/`

---

**Questions?** Check [CLAUDE.md](CLAUDE.md) for detailed technical documentation.