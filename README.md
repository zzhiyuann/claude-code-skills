# Claude Code Academic & Shipping Skills

Custom slash commands for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) that orchestrate multi-agent workflows for academic paper writing, peer review simulation, and shipping projects publicly.

## Skills

### `/write-paper` — Expert Panel-Guided Academic Paper Writing

A 6-phase pipeline that assembles a panel of 10 real-world researchers, runs a framing workshop via agent-to-agent (A2A) discussion, elects a lead author, and produces a complete paper with verified citations.

**Phases:** Deep Context Scan → Expert Panel Formation → Framing Workshop (A2A) → Lead Author Election → Detailed Outline + Ammunition + Citation Research → Lead Author Writes → Citation Audit → Panel Review

**Key features:**
- 10 real researchers (WebSearch-verified) as expert collaborators
- A2A panel discussion for framing consensus
- Democratic lead author election — one writer, one voice
- Dedicated Citation Researcher + Citation Secretary for verified bibliographies
- Venue-adaptive: asks for your target venue and fetches submission guidelines automatically
- User approves at every phase gate

### `/review-panel` — Expert-Grounded Peer Review Simulation

Simulates a blind peer review panel of 10 real researchers. Available in two modes:

- **Full review mode:** 10 independent blind reviews → meta-review with score distribution, consensus strengths/weaknesses, priority revision list
- **Section-by-section mode:** Per-section review → A2A panel discussion (multi-round) → consensus-driven revisions → blind validation round

**Key features:**
- Each reviewer is a separate independent agent (true blind independence)
- Multi-round A2A discussion with real disagreement and consensus building
- Venue-adaptive scoring system
- Post-revision blind validation with before/after comparison

### `/shipit` — Turn a Project into a Public-Ready Repo

A staged transformation pipeline for taking private, author-dependent projects and making them public-safe, reproducible, stranger-friendly, and launch-ready.

**Phases:** Audit → Decouple → Demo → Test → Docs → Launch

## Installation

### Quick install (recommended)

```bash
# Clone and symlink into your Claude Code commands directory
git clone https://github.com/zzhiyuann/claude-code-skills.git ~/.claude-code-skills
mkdir -p ~/.claude/commands
ln -sf ~/.claude-code-skills/commands/write-paper.md ~/.claude/commands/write-paper.md
ln -sf ~/.claude-code-skills/commands/review-panel.md ~/.claude/commands/review-panel.md
ln -sf ~/.claude-code-skills/commands/shipit.md ~/.claude/commands/shipit.md
```

### Manual install

1. Download the `.md` files from `commands/`
2. Copy them to `~/.claude/commands/`
3. Restart Claude Code

### Verify installation

In Claude Code, type `/` and you should see `write-paper`, `review-panel`, and `shipit` in the autocomplete.

## Usage

```
# Write a paper for a specific venue
/write-paper /path/to/project NeurIPS

# Resume from last checkpoint
/write-paper /path/to/project ICML --resume

# Full blind review
/review-panel /path/to/paper.tex

# Section-by-section review + revision cycle
/review-panel /path/to/paper.tex section-by-section

# Ship a project publicly
/shipit
```

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI
- Claude Pro/Team/Enterprise plan (these skills spawn multiple parallel agents)
- WebSearch-capable Claude Code session (for expert discovery and citation verification)

## How It Works

These skills leverage Claude Code's agent orchestration capabilities:

- **Parallel agent dispatch:** 10 independent reviewer/expert agents run simultaneously
- **Agent-to-Agent (A2A) communication:** Agents receive compiled summaries of other agents' outputs and respond with agreements, disagreements, and final positions
- **Multi-round discussion:** Up to 3 rounds per section to resolve contested points
- **SendMessage for continuity:** Agents stay alive across discussion rounds, maintaining full context

## Tips

- **Token usage:** These are heavy workflows. `write-paper` full pipeline can use significant tokens across all phases. Consider running individual phases if needed.
- **Venue guidelines:** When prompted, providing a direct URL to the venue's author guidelines/CFP produces the best results.
- **Existing drafts:** Both `write-paper` and `review-panel` detect existing `.tex` files automatically.
- **Checkpoints:** `write-paper` saves checkpoints after each phase. Use `--resume` to continue after interruption.

## License

MIT
