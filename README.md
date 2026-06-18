<p align="center">
  <strong>File Memory Skill</strong>
</p>

<p align="center">
  <em>Persistent, auditable project state for AI agents.<br/>
  Track multi-step tasks across sessions via <code>doc/工作进度.md</code> and <code>doc/notes/</code>.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-Windows%20First-0078D4?logo=windows11" alt="Windows First" />
  <img src="https://img.shields.io/badge/type-Agent%20Skill-8B5CF6" alt="Agent Skill" />
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License" />
</p>

---

## Quick Start

### For AI Agents

Install the skill by cloning it into your shared skills directory, then load it in any agent that supports Markdown skills (Pi, Claude Code, Codex, etc.):

```bash
git clone https://github.com/BingWuJ/file-memory.git ~/.agents/skills/file-memory
```

If your agent only looks in its own directory, link it with a Junction (Windows) or a symlink:

```powershell
# Claude Code on Windows (no admin rights needed)
New-Item -ItemType Junction -Path "$HOME\.claude\skills\file-memory" `
  -Target "$HOME\.agents\skills\file-memory" -Force
```

After installation, the skill activates automatically when a task involves multi-step work, cross-session continuity, context-compression recovery, or when the user mentions "file memory", "工作进度", or resuming a previous task.

### For Humans

You can also run the helper scripts directly from any project:

```powershell
# Initialize progress tracking in a project
& "$HOME/.agents/skills/file-memory/scripts/Initialize-FileMemory.ps1" `
  -ProjectRoot "C:\path\to\project" -Task "My task"
```

---

## What is this?

**File Memory Skill** gives AI agents a durable, human-readable project memory so that long-running and cross-session work does not get lost on context compression, agent restart, or model switching.

It writes state into the **project itself** (not into client-specific memory stores), so the record is auditable, version-controllable, and portable across agents.

| Store | Holds |
|:---|:---|
| `doc/工作进度.md` | Current status, completed steps, verification results, blockers, todos, bugs, tech debt, key decisions |
| `doc/notes/*.md` | Research findings, architecture analysis, reusable project knowledge |
| Client native Memory | Stable user preferences, cross-project habits (not this skill's concern) |
| `AGENTS.md` / `CLAUDE.md` | Mandatory rules that must always run |

Key design decisions:

- **Project-local, not global.** State lives under the project root, so it travels with the code and survives agent resets.
- **Layered boundaries.** Current task state, durable knowledge, and enforced rules each live in their own place; one never substitutes for another.
- **Truthful status.** Status must reflect reality. The skill never marks a task complete just because of a context or quota limit.
- **No secrets.** API keys, tokens, passwords, and personal data are never written to progress files.
- **Real timestamps.** Scripts always use `Get-Date -Format "yyyy-MM-dd HH:mm:ss"`; no fabricated times.
- **Incremental updates.** Every independently verifiable step is logged immediately, not batched at the end.

### Provided scripts

| Script | Purpose |
|:---|:---|
| `scripts/Initialize-FileMemory.ps1` | Create `doc/工作进度.md` from the template (never overwrites an existing file) |
| `scripts/Add-FileMemoryEntry.ps1` | Append a timestamped update-log entry |
| `scripts/Get-FileMemoryStatus.ps1` | Print the current status summary |
| `scripts/Test-FileMemory.ps1` | Validate structure; use `-RequireComplete` at task close |

---

## Usage Examples

Initialize progress tracking for a new task:

```powershell
& "<skill-dir>\scripts\Initialize-FileMemory.ps1" `
  -ProjectRoot "<project-root>" -Task "Refactor auth module"
```

Append a verification result after a step:

```powershell
& "<skill-dir>\scripts\Add-FileMemoryEntry.ps1" `
  -ProjectRoot "<project-root>" -Type "验证" -Message "All tests passed"
```

Print the current status:

```powershell
& "<skill-dir>\scripts\Get-FileMemoryStatus.ps1" `
  -ProjectRoot "<project-root>"
```

Validate at task close:

```powershell
& "<skill-dir>\scripts\Test-FileMemory.ps1" `
  -ProjectRoot "<project-root>" -RequireComplete
```

---

## Requirements

- Windows 10/11 (scripts use PowerShell)
- An agent that loads Markdown skills (Pi, Claude Code, Codex, etc.), or manual use of the PowerShell scripts

---

## Directory Structure

```
file-memory/
├── SKILL.md                          # Skill definition (read by agents)
├── README.md                         # This file
├── LICENSE                           # MIT
├── .gitignore
├── agents/
│   └── openai.yaml                   # OpenAI-style agent manifest
├── assets/
│   └── 工作进度.template.md           # Progress file template
├── references/
│   └── protocol.md                   # File memory protocol & boundaries
└── scripts/
    ├── Initialize-FileMemory.ps1     # Create progress file from template
    ├── Add-FileMemoryEntry.ps1       # Append timestamped log entry
    ├── Get-FileMemoryStatus.ps1      # Print status summary
    └── Test-FileMemory.ps1           # Validate structure / completion
```

---

## License

[MIT](./LICENSE) © [BingWuJ](https://github.com/BingWuJ)
