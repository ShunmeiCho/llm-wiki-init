# llm-wiki-init

A Claude Code skill for one-click LLM Wiki initialization, based on [Karpathy's LLM Wiki pattern](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).

Instead of RAG's "rediscover from scratch every query", the LLM incrementally builds and maintains a persistent wiki — a structured, interlinked collection of markdown files that compounds knowledge with each addition.

## What it does

`/wiki-init` transforms any project's `docs/` directory into a three-layer knowledge management system:

```
docs/
├── corpus/          # Immutable source documents (LLM read-only)
├── wiki/            # LLM-maintained synthesis pages
│   ├── _meta/       # index, log, manifest
│   ├── _templates/  # page format definitions
│   ├── drafts/      # review staging area
│   └── <categories> # taxonomy-based directories
└── schema/          # Human-defined conventions and rules
```

## Features

- **Interactive setup**: 5 questions to configure scope, language, taxonomy, Obsidian, GitHub sync
- **3 taxonomy presets**: Research, Engineering, Product (or custom)
- **Auto-migration**: Existing `docs/` files are archived to `corpus/legacy/`
- **Schema generation**: 4 rule files (taxonomy, page-schema, linking-rules, wiki-rules)
- **Template generation**: One page template per taxonomy category
- **CLAUDE.md integration**: Adds Wiki Operations section with Ingest/Query/Lint workflows
- **Obsidian integration**: Reverse symlink + sync script
- **GitHub sync**: Private repo + PostToolUse hook for auto-push

## Install

```bash
# Copy skill to Claude Code skills directory
cp -r skill ~/.claude/skills/wiki-init

# Copy global rule (optional, for cross-project workflow definitions)
cp rules/wiki-workflow.md ~/.claude/rules/common/wiki-workflow.md
```

## Usage

In any project directory with Claude Code:

```
/wiki-init
```

Or with arguments:

```
/wiki-init --scope "Backend API knowledge base" --lang en
```

### Arguments

| Flag | Description | Default |
|------|-------------|---------|
| `--scope "<text>"` | Wiki knowledge scope | (interactive) |
| `--lang <code>` | Body language: `zh-CN`, `en`, `ja` | `zh-CN` |
| `--no-obsidian` | Skip Obsidian setup | false |
| `--no-sync` | Skip GitHub sync setup | false |

## Taxonomy Presets

### Research
```
concepts/     — Theory, hypotheses, mechanisms
entities/     — Models, datasets, tools, people
experiments/  — Experiment design + results + lessons
sources/      — Single-source summaries
comparisons/  — Side-by-side analysis
timelines/    — Research progress narratives
```

### Engineering
```
components/   — System components and services
apis/         — API endpoints and contracts
patterns/     — Design patterns and conventions
decisions/    — Architecture Decision Records (ADRs)
migrations/   — Schema and data migrations
runbooks/     — Operational procedures
```

### Product
```
features/     — Feature specs and status
users/        — User personas and research
metrics/      — KPIs and measurement
decisions/    — Product decisions and rationale
competitors/  — Competitive analysis
roadmap/      — Planning and prioritization
```

## Three Workflows

### Ingest (9 steps)
Place source -> Read -> Discuss takeaways -> Canonicalize -> Create/Update pages in drafts -> Cross-reference -> Update _meta -> Git commit -> User review

### Query (6 steps)
Read index -> Retrieve canonical pages -> Synthesize with citations -> Format output -> File valuable results -> Maintain provenance

### Lint (6 checks)
Contradictions -> Stale claims -> Orphan pages -> Missing pages (red links) -> Missing cross-references -> Provenance gaps

## Page Frontmatter

Every wiki page uses YAML frontmatter:

```yaml
---
title: "Page Title"
aliases: ["Abbreviation", "Alternative Name"]
type: concept
status: active
source_paths:
  - corpus/legacy/path/to/source.md
related:
  - "[[wiki/concepts/related-page]]"
created: 2026-04-07
updated: 2026-04-07
lang: zh-CN
---
```

## Obsidian Integration

The skill sets up a reverse symlink so Obsidian owns the files and `docs/` in the project points to the vault:

```
~/Obsidian/Vault/Project-Wiki/  ← real files (git repo)
project/docs                    → symlink to vault
```

Recommended Obsidian plugins:
- **Git** (auto pull/push)
- **Dataview** (frontmatter queries)
- **Omnisearch** (full-text search)

## Based on

- [Karpathy's LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) — the original pattern
- Reviewed through 4 rounds of cross-model audit (Claude + OpenAI Codex)

## License

MIT
