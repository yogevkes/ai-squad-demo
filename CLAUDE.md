# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a Squad demo repository showcasing an AI-powered team of specialized agents for software development. Squad is an advanced AI agent orchestration framework that runs autonomous teams of specialized agents to handle software development tasks.

## Key Commands

### Squad Operations (Anthropic-Only)
```bash
# Start Ralph Watch with Claude Code engine (Anthropic-only)
npm run ralph-claude
# Alternative: 
pwsh -File ralph-watch-claude.ps1

# Original Ralph Watch (requires GitHub Copilot CLI)
npm run ralph
pwsh -File ralph-watch.ps1
```

### Anthropic Claude Integration ⚡
This Squad system is configured **exclusively** for Anthropic products:
- **Engine**: Claude Code (instead of GitHub Copilot CLI)
- **Premium tasks** (security, complex reasoning): Claude 3 Opus  
- **Standard tasks** (code, infrastructure): Claude 3 Sonnet  
- **Fast tasks** (documentation, monitoring): Claude 3 Haiku
- **Zero additional costs** - uses your Claude Pro subscription
- **Automatic model selection** based on agent specialization and task complexity
- **No GitHub Copilot dependency** - pure Anthropic stack

### Squad Monitor Dashboard
```bash
# Build and run the C# monitoring dashboard
cd squad-monitor-standalone/src/SquadMonitor
dotnet build
dotnet run

# Publish standalone executable
dotnet publish -c Release -r win-x64 --self-contained
```

### Script Utilities
```bash
# Run daily briefing (PowerShell)
pwsh -File scripts/daily-rp-briefing.ps1

# Set up Teams integration
pwsh -File scripts/setup-github-teams.ps1

# Generate podcasts from documentation
python scripts/podcaster-prototype.py          # Single-voice
python scripts/podcaster-conversational.py    # Two-voice dialogue

# Upload podcasts to cloud storage
pwsh -File scripts/upload-podcast.ps1
python scripts/upload-podcast.py
```

## Architecture Overview

### Core Squad Framework
- **Agents**: 7 specialized AI agents in `.squad/agents/` (picard, data, belanna, seven, worf, ralph, scribe)
- **Team Configuration**: `.squad/team.md` defines roles and responsibilities
- **Routing Rules**: `.squad/routing.md` determines work assignment
- **Decisions**: `.squad/decisions.md` contains team-wide architectural decisions
- **Skills**: `.squad/skills/` houses reusable patterns and procedures

### Autonomous Operations
- **Ralph Watch**: `ralph-watch.ps1` provides continuous monitoring and task dispatch
- **GitHub Integration**: Full integration with Issues, PRs, Projects V2, and workflows
- **Teams Bridge**: Scripts and skills for Microsoft Teams integration

### Monitoring & Observability
- **Squad Monitor**: Real-time C#/.NET dashboard in `squad-monitor-standalone/`
- **Heartbeat System**: Health monitoring via `~/.squad/automation-heartbeat.json`
- **Structured Logging**: Comprehensive logging to `~/.squad/ralph-watch.log`

### Content Generation
- **Podcaster System**: Converts documentation to audio using Microsoft Edge TTS
- **Two Modes**: Single-voice narration or conversational dialogue
- **Cloud Integration**: Upload scripts for OneDrive/Azure Blob Storage

## Agent Specializations

Each agent has specific expertise areas defined in their charter files:

- **@picard** (Lead): Triage, planning, cross-functional coordination
- **@data** (Code Expert): Implementation, testing, code changes  
- **@belanna** (Infrastructure): DevOps, cloud architecture, deployment
- **@seven** (Research & Docs): Documentation, research, analysis
- **@worf** (Security): Security review, compliance, threat modeling
- **@ralph** (Work Monitor): Autonomous queue monitoring and task dispatch
- **@scribe** (Session Logger): Documentation and activity logging

## Work Routing

The system automatically routes work based on:
- Work type (feature-dev, bug-fix, docs, security, infrastructure)
- Keywords and labels
- Agent expertise and availability
- Dependencies and blocked status

See `.squad/routing.md` and `squad.config.ts` for routing configuration.

## GitHub Integration

### Project Boards
- Configured for GitHub Projects V2 integration
- Auto-movement between Todo → In Progress → Done → Blocked columns
- Project board management via `.squad/skills/github-project-board/SKILL.md`

### Issue Templates
- Custom Squad task template in `.github/ISSUE_TEMPLATE/squad-task.yml`
- Standardized issue creation for Squad tasks

### Workflows
The `.github/workflows/` directory contains automation for:
- Squad triage (`squad-triage.yml`)
- Heartbeat monitoring (`squad-heartbeat.yml`) 
- Daily digest (`squad-daily-digest.yml`)
- Documentation updates (`squad-docs.yml`)
- Configuration drift detection (`drift-detection.yml`)
- Issue archiving (`squad-archive-done.yml`)

## Skills System

Reusable procedures are documented in `.squad/skills/`:
- **github-project-board**: GitHub Projects V2 automation
- **teams-monitor**: Teams message bridging to GitHub issues
- **tts-conversion**: Text-to-speech for podcasting
- **cli-tunnel**: Remote terminal access for demos
- **image-generation**: AI-generated diagrams and screenshots

## Configuration Files

- `squad.config.ts`: Squad framework configuration
- `schedule.json`: Scheduled task definitions
- `package.json`: Node.js dependencies and scripts
- `.squad/upstream.json`: Multi-repo inheritance configuration

## Development Workflow

1. **Issues**: Create Squad tasks using the issue template
2. **Routing**: System automatically assigns to appropriate agent
3. **Execution**: Ralph Watch monitors and spawns agents as needed
4. **Tracking**: Squad Monitor provides real-time visibility
5. **Documentation**: Agents extract reusable patterns as Skills

## Teams Integration

- **Setup**: Use `scripts/setup-github-teams.ps1` for configuration
- **Webhooks**: Save Teams webhook URL to `~/.squad/teams-webhook.url`
- **WorkIQ**: Integration with Microsoft 365 Copilot WorkIQ skill
- **Bridge**: Automatic issue creation from Teams messages

## Dependencies

- **Node.js 18+** and npm
- **GitHub CLI** (`gh`) authenticated  
- **PowerShell 7+** for Ralph Watch and scripts
- **GitHub Copilot CLI** access
- **.NET 8+** for Squad Monitor dashboard
- **Python 3.8+** for Podcaster scripts

## Important Notes

- This is a demo repository with sanitized data
- No sensitive information (API keys, webhooks) are included
- Scripts and configurations use placeholder values
- Designed to showcase Squad capabilities and patterns
- Real deployment requires customization of IDs, URLs, and credentials