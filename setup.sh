#!/usr/bin/env bash

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

should_ignore() {
  local file="$1"
  if [[ -f ".installignore" ]]; then
    while IFS= read -r pattern || [[ -n "$pattern" ]]; do
      [[ -z "$pattern" || "$pattern" =~ ^# ]] && continue
      if [[ "$file" == "$pattern" ]]; then
        return 0
      fi
    done <.installignore
  fi
  return 1
}

git -C "$SCRIPT_DIR" submodule update --init

git -C "$SCRIPT_DIR" ls-files | while read -r file; do
  should_ignore "$file" && continue

  target="$HOME/.$file"
  [[ $file == .* ]] && target="$HOME/$file"

  if [[ -d "$target" ]]; then
    continue
  fi
  mkdir -p "$(dirname "$target")"
  ln -sf "$SCRIPT_DIR/$file" "$target"
done

codex_home="${CODEX_HOME:-$HOME/.codex}"
codex_instructions="$codex_home/AGENTS.md"
if [[ ! -e "$codex_instructions" && ! -L "$codex_instructions" ]]; then
  mkdir -p "$codex_home" &&
    ln -s "$SCRIPT_DIR/claude/CLAUDE.md" "$codex_instructions"
fi
