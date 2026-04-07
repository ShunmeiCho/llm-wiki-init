# Linking Rules

Wikilink conventions for the HRM research wiki.

## Wikilink Format

Use vault-relative paths with directory prefix to avoid basename ambiguity:

```
[[wiki/concepts/fourth-path]]
[[wiki/entities/hrm-model]]
[[corpus/legacy/design/FOURTH_PATH_OVERVIEW]]
```

Do NOT use bare names like `[[fourth-path]]`.

## Cross-Layer References

- wiki -> corpus: `[[corpus/legacy/design/FILE_NAME]]`
- corpus -> wiki: NEVER. Corpus is immutable.
- wiki -> wiki: `[[wiki/concepts/page-name]]`

## Source Citation

In wiki body text, cite corpus sources using blockquote format:

```markdown
> Source: [[corpus/legacy/experiments/LAYER_4_ACT_ANALYSIS]]
```

## Alias Linking

First mention of a concept uses the full form with display text:

```markdown
[[wiki/concepts/adaptive-computation-time|ACT]]
```

Subsequent mentions can use the bare term `ACT` without a wikilink.

## Red Links

Creating wikilinks to pages that don't exist yet is allowed and encouraged.
This signals "this concept needs its own page" and will be detected by lint.

## File Naming

- ASCII kebab-case slugs: `adaptive-computation-time.md`
- Chinese titles go in frontmatter `aliases` field, never in filename
- Source summary pages: `sources/<corpus-slug>.md` where slug is derived from the corpus filename
