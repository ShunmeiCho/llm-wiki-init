# Wiki Taxonomy

Page type definitions and relationship constraints for the HRM research wiki.

## Page Types

| Type | Directory | Content | Allowed References |
|------|-----------|---------|-------------------|
| concept | `wiki/concepts/` | Theory, hypotheses, mechanisms. One abstract concept per page. | sources, other concepts, entities |
| entity | `wiki/entities/` | Concrete things: models, datasets, tools, people. | sources, concepts |
| experiment | `wiki/experiments/` | Experiment design + results + lessons. One experiment per page. | sources, concepts, entities |
| source | `wiki/sources/` | Single corpus file summary. One source, one page. No cross-source conclusions. | corpus files only |
| comparison | `wiki/comparisons/` | Side-by-side analysis of two or more things. | any wiki page |
| timeline | `wiki/timelines/` | Chronological progress narrative. Does NOT overlap with experiments. | any wiki page |

## Relationship Constraints

1. `sources/` does single-source summaries only. Cross-source conclusions go to `concepts/` or `comparisons/`.
2. `experiments/` covers experiment synthesis. `timelines/` covers progress narrative. No overlap.
3. All pages must have `source_paths` in frontmatter, except `timelines/` (may use `source_pages` only).
4. `comparisons/` and wiki-derived pages may use both `source_paths` and `source_pages`.

## Ownership Boundaries

- If "X evolved over time" -> `timelines/`
- If "X had these results" -> `experiments/`
- If "X vs Y" -> `comparisons/`
- If "X is a mechanism/theory" -> `concepts/`
- If "X is a concrete thing" -> `entities/`
