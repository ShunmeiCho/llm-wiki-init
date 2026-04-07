# Wiki Workflow (LLM Wiki Pattern)

> Based on [Karpathy's LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f).
> This file defines cross-project universal wiki operations.
> Project-specific config (taxonomy, language, bootstrap) belongs in each project's CLAUDE.md.

## Three Layers

1. **Corpus** (`docs/corpus/`): Immutable source documents. LLM reads, never modifies.
2. **Wiki** (`docs/wiki/`): LLM-generated and maintained synthesis pages.
3. **Schema** (`docs/schema/` + CLAUDE.md): Human-defined rules and conventions.

## Directory Structure (Standard)

```
docs/
├── corpus/              # Immutable sources (LLM read-only)
│   └── legacy/          # Frozen historical documents
├── wiki/
│   ├── _meta/           # Operational metadata (LLM-maintained)
│   │   ├── index.md     # Content catalog
│   │   ├── log.md       # Append-only timeline
│   │   └── manifest.md  # Source inventory + provenance
│   ├── _templates/      # Page format definitions
│   ├── drafts/          # New page staging (review before promotion)
│   └── <categories>/    # Project-defined taxonomy directories
└── schema/              # Human-defined conventions
    ├── wiki-rules.md    # Local copy of workflow rules
    ├── page-schema.md   # Frontmatter specification
    ├── linking-rules.md # Wikilink conventions
    └── taxonomy.md      # Page type definitions
```

## Ingest Workflow (9 steps)

1. **Place source** in `docs/corpus/` (appropriate subdirectory)
2. **Read source** and extract key findings
3. **Discuss takeaways** with user for validation
4. **Canonicalize**: Check `wiki/_meta/index.md` — new page or update existing? Prevent duplicates.
5. **Create/Update pages**: New pages -> `wiki/drafts/` using templates. Existing pages -> modify in-place, set `status: pending_review`
6. **Add cross-references**: `[[wikilinks]]` between related pages
7. **Update _meta**: Append `log.md`, update `manifest.md`
8. **Git commit**: One ingest = one atomic commit. Record commit hash in log.
9. **User review**: Promote drafts -> canonical dir (`status: active`). Clear `pending_review` -> `active` after review.

Notes:
- Single source typically touches 5-15 wiki pages
- Prefer one source at a time with supervision
- Batch processing acceptable for familiar content

## Query Workflow (6 steps)

1. **Read index** (`wiki/_meta/index.md`) to locate relevant pages
2. **Retrieve pages** (canonical only; skip `drafts/` and `status: draft/pending_review`)
3. **Synthesize answer** with `[[page]]` citations
4. **Format output** as markdown, table, or structured format
5. **File valuable results**: Novel synthesis -> `wiki/drafts/` as new page
6. **Maintain provenance**: Every claim traces to a source or wiki page

## Lint Workflow (6 checks)

Trigger: after every 5 ingests, or manually.

1. **Contradictions**: Claims conflicting across pages
2. **Stale claims**: Pages not updated after newer sources ingested
3. **Orphan pages**: No inbound `[[wikilinks]]`
4. **Missing pages**: Red links to non-existent pages
5. **Missing cross-references**: Related pages not linked
6. **Provenance gaps**: No `source_paths` in frontmatter (except timeline type)

Output: Issue list with severity (HIGH/MEDIUM/LOW) and suggested fixes.

## Schema Flywheel

Every correction to wiki behavior gets filed back into the project's `docs/schema/wiki-rules.md` or CLAUDE.md. The schema evolves with usage. Mistakes become rules so they never repeat.

## Page Frontmatter (Required Fields)

| Field | Type | Description |
|-------|------|-------------|
| title | string | English canonical name |
| type | enum | From project taxonomy |
| status | enum | `draft \| active \| pending_review \| stale \| archived` |
| source_paths | list | Corpus file provenance (required except for timeline type) |
| created | date | YYYY-MM-DD |
| updated | date | YYYY-MM-DD |

## Wikilink Conventions

- Use vault-relative paths with directory prefix: `[[wiki/concepts/page-name]]`
- wiki -> corpus: `[[corpus/legacy/path/FILE]]`
- corpus -> wiki: NEVER (corpus is immutable)
- Red links allowed (signals "needs a page")
- File names: ASCII kebab-case slugs

## Drafts Mechanism

- **New pages**: Always go to `wiki/drafts/` first, never directly to canonical dirs
- **Existing page updates**: Modify in-place, set `status: pending_review`
- **Promotion**: After user review, move from `drafts/` to canonical dir, set `status: active`
- **Query exclusion**: Query workflow skips `drafts/` and `pending_review` pages

## Wiki Page Creation Rules

When creating any new `.md` file in `docs/wiki/`:

1. **Use the template**: Read `docs/wiki/_templates/<type>.md`, replace `{{placeholders}}`
2. **Frontmatter required**: Every page MUST have: `title`, `type`, `status`, `source_paths` (except timeline), `created`, `updated`
3. **Destination**: New pages -> `wiki/drafts/`, NEVER directly to canonical dirs
4. **Canonicalize first**: Check `wiki/_meta/index.md` to avoid duplicates
5. **Cross-reference**: Add `[[wikilinks]]` in both `related:` frontmatter and body text
6. **Provenance**: Every claim traces to corpus via `source_paths` or `> Source: [[corpus/...]]`
7. **After creation**: Update `wiki/_meta/log.md` and `wiki/_meta/manifest.md`

## Corpus Rules

- `docs/corpus/` is **READ-ONLY**. Never modify, rename, or delete corpus files.
- New external sources go to `docs/corpus/` in appropriate subdirectory
- Frozen legacy content stays in `corpus/legacy/`

## Obsidian Integration

- Single symlink from Obsidian vault to `docs/`
- Auto-sync via PostToolUse hook + `sync-wiki.sh`
- Mac side: Obsidian Git plugin (auto pull every 5 min)
