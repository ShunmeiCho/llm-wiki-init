# Wiki Rules

Core operation rules for the HRM research wiki. This file serves as the
local copy of the LLM Wiki workflow, accessible to any agent.

## Three Layers

1. **Corpus** (`docs/corpus/`): Immutable source documents. LLM reads, never modifies.
2. **Wiki** (`docs/wiki/`): LLM-generated and maintained synthesis pages.
3. **Schema** (`docs/schema/` + CLAUDE.md): Human-defined rules and conventions.

## Ingest Workflow (9 steps)

1. **Place source** in `docs/corpus/` (appropriate subdirectory)
2. **Read source** and extract key findings
3. **Discuss takeaways** with user for validation
4. **Canonicalize**: Check `wiki/_meta/index.md` -- new page or update existing? Prevent duplicates.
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
6. **Provenance gaps**: No `source_paths` (except `type: timeline`)

Output: Issue list with severity (HIGH/MEDIUM/LOW) and suggested fixes.

## Schema Flywheel

Every correction to wiki behavior gets filed back into this file or CLAUDE.md.
The schema evolves with usage. Mistakes become rules.

## Language Conventions

| Element | Language |
|---------|----------|
| Frontmatter keys | English |
| H1 page title | English |
| H2/H3 subheadings | Chinese |
| Body text | Chinese |
| Technical terms | First use: `English（中文解释）`, then English |
| File names | ASCII kebab-case |
