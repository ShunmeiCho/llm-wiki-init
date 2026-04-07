# Page Schema

YAML frontmatter specification for all wiki pages.

## Required Fields

| Field | Type | Description |
|-------|------|-------------|
| title | string | English canonical name |
| type | enum | `concept \| entity \| experiment \| source \| comparison \| timeline` |
| status | enum | `draft \| active \| pending_review \| stale \| archived` |
| source_paths | list of strings | Corpus file paths (provenance). Required for all types except timeline. |
| created | date (YYYY-MM-DD) | Page creation date |
| updated | date (YYYY-MM-DD) | Last modification date |

## Optional Fields

| Field | Type | Description |
|-------|------|-------------|
| aliases | list of strings | Alternative names (Chinese translations, abbreviations) |
| related | list of strings | Explicit cross-reference wikilinks |
| lang | string | Body text language. Default: `zh-CN` |
| superseded_by | string | Wikilink to replacement page (for stale pages) |
| source_pages | list of strings | Wiki pages this page synthesizes from (for wiki-derived pages) |

## Status Lifecycle

```
draft -> active -> stale -> archived
                -> pending_review -> active
```

- `draft`: New page in `wiki/drafts/`, not yet reviewed
- `active`: Canonical, appears in query results
- `pending_review`: Canonical page modified during ingest, awaiting review
- `stale`: Superseded by newer information
- `archived`: No longer relevant

## Scale Migration

When corpus exceeds 200 sources, migrate from `source_paths` (path-based) to `source_ids` (ID-based) with `_meta/manifest.md` providing the mapping.
