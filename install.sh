#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_SRC="$REPO_DIR/skills"

if [ ! -d "$SKILLS_SRC" ]; then
  echo "Error: skills directory not found at $SKILLS_SRC" >&2
  exit 1
fi

MODE="install"
FORCE_ALL="false"
for arg in "$@"; do
  case "$arg" in
    --uninstall) MODE="uninstall" ;;
    --all) FORCE_ALL="true" ;;
    -h|--help)
      echo "Usage: ./install.sh [--all] [--uninstall]"
      echo "  default     Symlink all skills into ~/.agents/skills and every detected agent dir (~/.claude, ~/.codex, ~/.cursor, ~/.gemini/config)"
      echo "  --all       Create and link into all known agent directories even if not yet present"
      echo "  --uninstall Remove symlinks created from this repository"
      exit 0
      ;;
  esac
done

# 通用标准目录（始终启用）+ 各主流 Agent 全局目录
TARGETS=("$HOME/.agents/skills")
OPTIONAL_PARENTS=(
  "$HOME/.claude:$HOME/.claude/skills"
  "$HOME/.codex:$HOME/.codex/skills"
  "$HOME/.cursor:$HOME/.cursor/skills"
  "$HOME/.gemini/config:$HOME/.gemini/config/skills"
)

for entry in "${OPTIONAL_PARENTS[@]}"; do
  parent="${entry%%:*}"
  target="${entry#*:}"
  if [ "$FORCE_ALL" = "true" ] || [ -d "$parent" ]; then
    TARGETS+=("$target")
  fi
done

for target_dir in "${TARGETS[@]}"; do
  if [ "$MODE" = "install" ]; then
    mkdir -p "$target_dir"
  fi
  [ -d "$target_dir" ] || continue

  for skill_path in "$SKILLS_SRC"/*; do
    [ -d "$skill_path" ] && [ -f "$skill_path/SKILL.md" ] || continue
    skill_name="$(basename "$skill_path")"
    dest="$target_dir/$skill_name"

    if [ "$MODE" = "uninstall" ]; then
      if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$skill_path" ]; then
        rm "$dest"
        echo "Removed: $dest"
      fi
    else
      if [ -L "$dest" ] || [ ! -e "$dest" ]; then
        ln -sfn "$skill_path" "$dest"
        echo "Linked:  $dest -> $skill_path"
      else
        echo "Skipped (non-symlink exists): $dest"
      fi
    fi
  done
done

echo "Done ($MODE)."
