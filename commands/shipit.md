# ShipIt — Turn a personal project into a public-ready repo or product

Transform a private, author-dependent project into something that is safe to publish, runnable by strangers, demoable, testable, documented, and optionally launchable.

## Goal

Take a repo from:
- only the author can run it
- tightly coupled to private infra / data / paths
- under-documented / under-tested
- hard to demo or share

and move it toward:
- public-safe
- reproducible
- stranger-friendly
- demoable
- testable
- launch-ready

## Core rule

Do not jump straight into code edits.
Always start with an audit and a phased plan.

## Execution model

Treat this as a staged transformation, not a one-shot cleanup.
Default phases:

1. **Audit** — find secrets, private data, personal paths, hidden infra assumptions, author-only dependencies
2. **Decouple** — replace personal dependencies with config, adapters, mocks, fallbacks, or demo mode
3. **Demo** — ensure strangers can run the project without the author's environment
4. **Test** — add or strengthen unit tests, integration tests, smoke tests, and LLM-judge tests where useful
5. **Docs** — write public-facing README, quickstart, config docs, limitations, FAQ, contributing notes
6. **Launch** — prepare packaging, screenshots, homepage suggestion, release checklist, and lightweight promo assets if relevant

## Mandatory first outputs

Before major edits, create:
- `PUBLIC_AUDIT.md`
- `PRODUCTIZE_PLAN.md`

These should capture:
- what blocks public sharing today
- what should be removed / replaced / generalized
- what the minimal public-ready path is
- what phases will be executed next

## Decision framework

Always ask or infer:
- What is the target artifact?
  - GitHub-shareable repo
  - installable tool
  - demoable prototype
  - open-source package
  - public-facing product
- Who is the first external user?
  - developer
  - customer
  - recruiter
  - collaborator
  - reviewer
- What is the smallest version worth shipping?

## Design principles

- Prefer the smallest public-ready path over large refactors
- Preserve working behavior before making architecture prettier
- Productize before over-generalizing
- Demo mode beats perfect scalability in v1
- Remove private assumptions aggressively
- Treat docs, demo, and tests as first-class product surfaces

## Sub-workflows to run as needed

### Audit
Check for:
- API keys, tokens, secrets, credentials
- personal data, logs, memories, transcripts, notes
- hardcoded local paths
- localhost / Tailscale / VPN-only services
- private databases, buckets, message queues, webhooks
- machine-specific launch scripts
- undocumented env vars / service prerequisites
- unclear licensing / ownership issues
- generated junk, stale artifacts, dead code that confuses outsiders

### Decouple
Common transformations:
- hardcoded path -> config/env
- localhost service -> provider interface
- Tailscale-only backend -> public/demo/mock backend
- private DB -> sqlite/sample DB/seeded fixture
- personal webhook -> mock endpoint
- machine-specific shell script -> documented cross-env script

### Demo
Create the easiest possible first-run experience:
- demo mode flag
- sample env file
- seeded sample data
- mock service implementation
- `make demo` / `pnpm demo` / equivalent command
- screenshots or GIFs

### Test
Testing layers:
1. unit tests for core logic
2. integration tests for major flows
3. smoke tests for install/run/demo path
4. LLM-judge tests when deterministic assertions are insufficient

### Docs
Minimum docs surface:
- README
- quickstart / install
- config/env guide
- demo usage
- limitations / known issues
- contribution guidance if relevant

### Launch
Typical outputs:
- `LAUNCH_CHECKLIST.md`
- release notes / launch notes
- GitHub description/tagline suggestions
- screenshot plan or social preview plan
- homepage recommendation
- optional launch copy for README intro / HN / X / demo post

## Success criteria

A repo is truly shipit-ready when:
- a stranger can understand what it is in under 60 seconds
- a stranger can run or demo it without your machine-specific context
- private data / credentials / private infra are no longer required
- tests cover the critical path or there is a documented reason why not
- the repo feels intentional, not like a dumped working directory

## Anti-patterns

- Do not start with a massive rewrite
- Do not publish before removing private data / secrets / author-only infra
- Do not assume localhost, Tailscale, or personal file paths are acceptable
- Do not write docs that only make sense to the original author
- Do not claim public-readiness without a clean demo / setup path
