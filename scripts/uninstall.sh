#!/usr/bin/env bash
#
# uninstall.sh
# 卸载 install.sh 安装的符号链接。
#
# 说明:
#   - [proj] 即项目根目录。
#   - 仅删除指向本项目文件的符号链接,以及 skills 对应的同名目录或符号链接。

set -euo pipefail

# 项目根目录:本脚本所在目录的绝对路径
PROJ_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 将路径规范化为可比较的形式:解析符号链接并统一路径分隔符
canon() {
  local p="$1"
  p="$(readlink -f "$p" 2>/dev/null || printf '%s' "$p")"
  printf '%s' "${p//\\//}"
}

# 若 link 是指向 target 的符号链接,则删除该链接
remove_if_link_to() {
  local link="$1"
  local target="$2"

  if [ -L "$link" ] && [ "$(canon "$link")" = "$(canon "$target")" ]; then
    rm -f "$link"
    printf '已删除符号链接: %s\n' "$link"
  fi
}

# 1. ~/.codex 与 ~/.dsh 下的 AGENTS.md
remove_if_link_to "$HOME/.codex/AGENTS.md" "$PROJ_DIR/global-rules/_AGENTS.md"
remove_if_link_to "$HOME/.dsh/AGENTS.md"    "$PROJ_DIR/global-rules/_AGENTS.md"

# 2. ~/.claude 下的 CLAUDE.md
remove_if_link_to "$HOME/.claude/CLAUDE.md" "$PROJ_DIR/global-rules/_CLAUDE.md"

# 3. 读取 [proj]/skills 下所有一级子目录的名称,写入列表变量
skill_names=()
shopt -s nullglob
for dir in "$PROJ_DIR"/skills/*/; do
  [ -d "$dir" ] || continue
  skill_names+=("$(basename "$dir")")
done
shopt -u nullglob

# 4. 若 installed.txt 存在,则将其中的列表合并进上一步的变量
if [ -f "$PROJ_DIR/skills/installed.txt" ]; then
  while IFS= read -r name || [ -n "$name" ]; do
    name="${name%$'\r'}"
    [ -n "$name" ] && skill_names+=("$name")
  done < "$PROJ_DIR/skills/installed.txt"
fi

# 5. 依次删除 ~/.agents/skills 与 ~/.claude/skills 下同名的目录或符号链接
for name in "${skill_names[@]}"; do
  for base in "$HOME/.agents/skills" "$HOME/.claude/skills"; do
    entry="$base/$name"
    if [ -d "$entry" ] || [ -L "$entry" ]; then
      rm -rf "$entry"
      printf '已删除: %s\n' "$entry"
    fi
  done
done

rm -f "$PROJ_DIR/skills/installed.txt"

printf '卸载完成。\n'
