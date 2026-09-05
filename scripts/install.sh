#!/usr/bin/env bash
#
# install.sh
# 在 Windows Git Bash 中安装全局规则与技能的符号链接。
#
# 说明:
#   - [proj] 即项目根目录。
#   - 创建符号链接前,若目标位置已存在同名文件、目录或符号链接,会先删除再创建。
#   - 在 Windows 下强制创建原生符号链接(需要已启用"开发者模式",或使用管理员权限运行)。
#   - 安装成功的技能目录名会写入 [proj]/skills/installed.txt。

set -euo pipefail

# 项目根目录：本脚本所在目录的绝对路径
PROJ_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 在 Windows(Git Bash/MSYS/Cygwin)下,让 ln -s 创建真正的符号链接而非复制文件
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    export MSYS=winsymlinks:nativestrict
    ;;
esac

# 创建符号链接;若目标位置已存在同名条目(文件/目录/符号链接),先删除
# 参数:
#   $1 链接要指向的绝对路径(target)
#   $2 要创建的链接路径(link)
create_link() {
  local target="$1"
  local link="$2"

  mkdir -p "$(dirname "$link")"

  # 检查是否已存在同名条目(含指向不存在目标的损坏符号链接)
  if [ -e "$link" ] || [ -L "$link" ]; then
    rm -rf "$link"
  fi

  ln -s "$target" "$link"
  printf '已创建符号链接: %s -> %s\n' "$link" "$target"
}

"$PROJ_DIR/scripts/uninstall.sh"

# 1. ~/.codex 与 ~/.dsh 下的 AGENTS.md
create_link "$PROJ_DIR/global-rules/_AGENTS.md" "$HOME/.codex/AGENTS.md"
create_link "$PROJ_DIR/global-rules/_AGENTS.md" "$HOME/.dsh/AGENTS.md"

# 2. ~/.claude 下的 CLAUDE.md
create_link "$PROJ_DIR/global-rules/_CLAUDE.md" "$HOME/.claude/CLAUDE.md"

# 3. 读取 [proj]/skills 下所有一级子目录的名称
shopt -s nullglob
skill_dirs=("$PROJ_DIR"/skills/*/)
shopt -u nullglob

# 4. 为每个子目录分别在 ~/.agents/skills 与 ~/.claude/skills 下建立符号链接
installed=()
for dir in "${skill_dirs[@]}"; do
  [ -d "$dir" ] || continue
  name="$(basename "$dir")"
  create_link "$PROJ_DIR/skills/$name" "$HOME/.agents/skills/$name"
  create_link "$PROJ_DIR/skills/$name" "$HOME/.claude/skills/$name"
  installed+=("$name")
done

# 5. 将上一步创建成功的目录名列表写入 installed.txt
{
  for name in "${installed[@]}"; do
    printf '%s\n' "$name"
  done
} > "$PROJ_DIR/skills/installed.txt"

printf '安装完成。\n'
