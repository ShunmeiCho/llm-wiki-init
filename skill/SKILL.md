# Wiki Init

Initialize an LLM Wiki for any project following Karpathy's pattern.

**Trigger:** `/wiki-init` or when user asks to set up a knowledge base / wiki for a project.

**Reference:** [Karpathy's LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f)

## Arguments

- `--scope "<description>"` — Wiki scope (optional, will ask interactively if omitted)
- `--lang <code>` — Body language: `zh-CN` (default), `en`, `ja`
- `--no-obsidian` — Skip Obsidian symlink setup
- `--no-sync` — Skip GitHub repo + sync hook setup

## Process

### Step 1: Scan project state

```bash
echo "=== Project scan ==="
echo "Project: $(basename $(pwd))"
echo "CLAUDE.md: $([ -f CLAUDE.md ] && echo 'exists' || echo 'missing')"
echo "docs/ files: $(find docs -type f -name '*.md' 2>/dev/null | wc -l)"
echo "Existing wiki: $([ -d docs/wiki ] && echo 'YES — abort or migrate' || echo 'no')"
echo "Git: $(git rev-parse --is-inside-work-tree 2>/dev/null || echo 'not a repo')"
```

If `docs/wiki/` already exists, ask user:
- A) Abort (wiki already initialized)
- B) Reset (delete existing wiki and reinitialize)

If CLAUDE.md is missing, warn that it will be created.

### Step 2: Gather configuration (interactive)

Ask these questions one at a time (skip if provided via arguments):

**Q1: Wiki scope**
> What knowledge does this wiki cover? (e.g., "HRM research + financial pivot experiments", "Backend API architecture", "Product design decisions")

**Q2: Language**
> What language for wiki body text?
> A) Chinese (中文) — EN titles, CN body (default)
> B) English — all English
> C) Japanese — EN titles, JP body
> D) Custom

**Q3: Taxonomy**
> What page categories do you need? Choose a preset or customize:
> A) Research — concepts, entities, experiments, sources, comparisons, timelines
> B) Engineering — components, apis, patterns, decisions, migrations, runbooks
> C) Product — features, users, metrics, decisions, competitors, roadmap
> D) Custom — specify your own categories

**Q4: Obsidian integration**
> Set up Obsidian sync? (requires Obsidian vault path)
> A) Yes — I'll provide my vault path
> B) No — skip for now

If yes, ask for vault path (e.g., `~/Obsidian/Research/`).

**Q5: GitHub sync**
> Set up GitHub auto-sync for Obsidian?
> A) Yes — create private repo + sync hook
> B) No — manual sync only

### Step 3: Create directory structure

```bash
# Create corpus (migrate existing docs if any)
mkdir -p docs/corpus/legacy/root_legacy
mkdir -p docs/wiki/{_meta,_templates,drafts}
mkdir -p docs/schema

# Create taxonomy directories from Q3 answer
# For Research preset:
for d in concepts entities experiments sources comparisons timelines; do
    mkdir -p "docs/wiki/$d"
done
```

If `docs/` has existing files, migrate them:
```bash
# Move subdirectories
for d in $(find docs -maxdepth 1 -mindepth 1 -type d ! -name corpus ! -name wiki ! -name schema ! -name superpowers ! -name .git); do
    mv "$d" "docs/corpus/legacy/$(basename $d)"
done

# Move root-level .md files
for f in $(find docs -maxdepth 1 -type f -name '*.md'); do
    mv "$f" docs/corpus/legacy/root_legacy/
done
```

### Step 4: Write schema files

Create 4 files in `docs/schema/`:

**taxonomy.md** — Generate based on Q3 answer. For each category, define:
- Type name, directory, content description, allowed references

**page-schema.md** — Standard frontmatter spec (same for all projects):
- Required: title, type, status, source_paths (except timeline), created, updated
- Optional: aliases, related, lang, superseded_by, source_pages
- Status lifecycle: draft -> active -> stale -> archived, pending_review -> active

**linking-rules.md** — Standard wikilink conventions:
- Vault-relative paths with directory: `[[wiki/concepts/page-name]]`
- Cross-layer: wiki -> corpus OK, corpus -> wiki NEVER
- Red links allowed, source citations as blockquote

**wiki-rules.md** — Copy from `~/.claude/rules/common/wiki-workflow.md`, adjust language conventions based on Q2 answer.

### Step 5: Write page templates

Create one template per taxonomy category in `docs/wiki/_templates/`.

Each template includes:
- YAML frontmatter with `{{PLACEHOLDER}}` fields
- Section headings appropriate for the category
- `> Source: [[{{SOURCE_PATH}}]]` at the bottom

### Step 6: Initialize _meta files

**index.md** — Empty catalog with section per taxonomy category.

**log.md** — Init entry with timestamp:
```markdown
# Wiki Log

Format: `## [YYYY-MM-DD] type | Details | commit-hash`

## [YYYY-MM-DD] init | Wiki structure created
Initialized corpus/legacy/ (N files), wiki/, schema/ directories.
```

**manifest.md** — Generate from corpus files:
```markdown
# Source Manifest

| Source Path | Slug | Ingested | Status | Wiki Pages |
|-------------|------|----------|--------|------------|
```
Scan `docs/corpus/` and add one row per file with status `pending`.

### Step 7: Update CLAUDE.md

If CLAUDE.md exists, add Wiki Operations section before `## Troubleshooting` (or at the end).
If CLAUDE.md doesn't exist, create it with Wiki Operations section.

The section includes:
- Wiki scope (from Q1)
- Quick Reference (Ingest/Query/Lint summaries)
- Wiki Conventions (language from Q2, naming, wikilinks)
- Wiki Page Creation Rules (7 rules)
- Corpus Rules (read-only policy)

Also scan and fix any `doc/` -> `docs/corpus/legacy/` path references.

### Step 8: Obsidian integration (if Q4 = Yes)

```bash
VAULT_PATH="<user-provided path>"
WIKI_NAME="$(basename $(pwd))-Wiki"

# Reverse symlink: move docs to vault, symlink back
rm -f "$VAULT_PATH/$WIKI_NAME" 2>/dev/null
mv docs "$VAULT_PATH/$WIKI_NAME"
ln -s "$VAULT_PATH/$WIKI_NAME" docs

# Verify
ls docs/wiki/_meta/
```

### Step 9: GitHub sync (if Q5 = Yes)

```bash
cd "$VAULT_PATH"

# Init git if needed
[ -d .git ] || git init

# Config
git config user.name "$(git config --global user.name 2>/dev/null || echo 'Wiki User')"
git config user.email "$(git config --global user.email 2>/dev/null || echo 'wiki@local')"

# .gitignore
cat >> .gitignore << 'EOF'
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/graph.json
.trash/
.DS_Store
EOF

# Create sync script
cat > sync-wiki.sh << 'SCRIPT'
#!/bin/bash
cd "$(dirname "$0")" || exit 1
git pull --rebase origin master 2>/dev/null
if git diff --quiet && git diff --cached --quiet && [ -z "$(git ls-files --others --exclude-standard)" ]; then
    exit 0
fi
git add -A
git commit -m "auto: sync wiki $(date +%Y-%m-%d_%H:%M)"
git push 2>/dev/null || {
    git pull --rebase origin master 2>/dev/null
    git push
}
SCRIPT
chmod +x sync-wiki.sh

# Create GitHub repo
REPO_NAME="$(basename "$VAULT_PATH")"
gh repo create "$REPO_NAME" --private --source=. --push

# Initial commit
git add -A
git commit -m "feat: initialize wiki vault"
git push -u origin master
```

Then add PostToolUse hook to project `.claude/settings.local.json`:
```json
{
    "type": "command",
    "command": "bash -c 'read -r INPUT; FILE=$(echo \"$INPUT\" | python3 -c \"import sys,json; print(json.load(sys.stdin).get(\\\"tool_input\\\",{}).get(\\\"file_path\\\",\\\"\\\"))\"); case \"$FILE\" in */docs/*|docs/*) <VAULT_PATH>/sync-wiki.sh 2>/dev/null && echo \"wiki: synced to GitHub\";; esac'"
}
```

### Step 10: Commit and verify

```bash
git add -A
git commit -m "feat: initialize LLM Wiki (Karpathy pattern)

Three-layer structure: corpus/ (N frozen files), wiki/, schema/
Taxonomy: <categories>
Obsidian: <status>
GitHub sync: <status>"
```

Run a quick lint:
- Check all dirs exist
- Check schema files exist (4)
- Check templates exist (matches taxonomy count)
- Check _meta files exist (3)
- Check CLAUDE.md has Wiki Operations section
- Report result

### Step 11: Summary

Print:
```
Wiki initialized successfully!

Structure:
  docs/corpus/legacy/  — N frozen files
  docs/wiki/           — empty (ready for bootstrap)
  docs/schema/         — 4 rule files
  docs/wiki/_templates — M templates
  docs/wiki/_meta      — index, log, manifest

Next steps:
  1. Bootstrap: Tell Claude Code to "ingest the top 10 most important corpus files"
  2. Browse: Open <vault-path> in Obsidian on your Mac
  3. Obsidian Git: Install plugin, set auto pull to 5 min, merge strategy to Rebase
```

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
