#!/bin/bash
# llm-wiki-init installer
# Installs the /wiki-init skill and global wiki workflow rule

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILL_DIR="${HOME}/.claude/skills/wiki-init"
RULES_DIR="${HOME}/.claude/rules/common"

echo "Installing llm-wiki-init..."

# Install skill
mkdir -p "$SKILL_DIR"
cp "$SCRIPT_DIR/skill/SKILL.md" "$SKILL_DIR/SKILL.md"
echo "  Skill installed: $SKILL_DIR/SKILL.md"

# Install global rule
mkdir -p "$RULES_DIR"
cp "$SCRIPT_DIR/rules/wiki-workflow.md" "$RULES_DIR/wiki-workflow.md"
echo "  Rule installed: $RULES_DIR/wiki-workflow.md"

echo ""
echo "Done! Usage: run /wiki-init in any project with Claude Code."
echo ""
echo "Templates available at: $SCRIPT_DIR/templates/"
echo "  schema/       - Default schema files (taxonomy, page-schema, linking-rules, wiki-rules)"
echo "  wiki-templates/ - Default page templates (concept, entity, experiment, etc.)"
