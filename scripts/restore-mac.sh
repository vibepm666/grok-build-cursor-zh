#!/usr/bin/env bash
# 取消 Grok Build 汉化（macOS / Linux）
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
TOOL_DIR="${PROJECT_DIR}/core"
HANHUA_SCRIPT="${TOOL_DIR}/Cursor_Localization_Tool.py"
INJECTION_MARKER_NEW="CURSOR_LOCALIZATION_INJECTION"
INJECTION_MARKER_OLD="CURSOR_HANHUA_INJECTION"
PLATFORM="$(uname -s)"

export PYTHONIOENCODING=utf-8
export PYTHONUTF8=1
export PYTHONUNBUFFERED=1

ESC=$'\033'
RESET="${ESC}[0m"
DIM="${ESC}[90m"
CYAN="${ESC}[96m"
GREEN="${ESC}[32m"
YELLOW="${ESC}[33m"
RED="${ESC}[31m"
BOLD="${ESC}[1m"

write_box_bar() {
  printf '  %s+----------------------------------------------------+%s\n' "$CYAN" "$RESET"
}

write_box_row() {
  local colored="$1" spaces="$2"
  printf '  %s|%s  %s%s%s|%s\n' "$CYAN" "$RESET" "$colored" "$spaces" "$CYAN" "$RESET"
}

write_header() {
  local esc=$'\033'
  local link_open="${esc}]8;;https://www.vibepm.net${esc}\\"
  local link_close="${esc}]8;;${esc}\\"
  printf '\n'
  write_box_bar
  write_box_row "${BOLD}取消 Grok Build 汉化${RESET}" "                              "
  write_box_row "${DIM}恢复工作台文件与相关文件为原始英文状态${RESET}" "            "
  write_box_bar
  write_box_row "本工具由 ${link_open}www.VibePM.net${link_close} 发布" "                      "
  write_box_bar
  printf '\n'
}

write_tag() {
  local tag="$1" text="$2" color="${3:-cyan}"
  local code="$CYAN"
  case "$color" in
    cyan) code="$CYAN" ;;
    green) code="$GREEN" ;;
    yellow) code="$YELLOW" ;;
    red) code="$RED" ;;
    dim) code="$DIM" ;;
  esac
  printf '  %s[%s]%s %s\n' "$code" "$tag" "$RESET" "$text"
}

write_plain() {
  printf '  %s\n' "$1"
}

read_confirm() {
  local prompt="$1" answer t
  printf '  %s' "$prompt"
  IFS= read -r answer || return 1
  t="$(printf '%s' "$answer" | tr '[:upper:]' '[:lower:]')"
  t="${t#"${t%%[![:space:]]*}"}"
  t="${t%"${t##*[![:space:]]}"}"
  [[ "$t" == "y" || "$t" == "yes" || "$t" == "是" ]]
}

wait_exit() {
  local code="${1:-0}"
  printf '\n  %s按任意键退出...%s' "$DIM" "$RESET"
  if [[ -t 0 ]]; then
    IFS= read -r -n 1 _ || true
  fi
  printf '\n'
  exit "$code"
}

find_python() {
  local cmd
  for cmd in python3 python; do
    if command -v "$cmd" >/dev/null 2>&1; then
      PYTHON_CMD="$cmd"
      return 0
    fi
  done
  PYTHON_CMD=""
  return 1
}

show_python_tip() {
  printf '\n'
  write_tag '原因' '系统未安装或无法调用 Python 3，不能运行汉化脚本。' 'yellow'
  write_tag '排查' '在终端运行：python3 --version' 'cyan'
  write_plain '       若提示 command not found，表示尚未安装 Python 3。'
  write_tag '安装' '任选其一：' 'cyan'
  write_plain '       1. 官网 https://www.python.org/downloads/'
  write_plain '       2. 命令行执行：brew install python'
  write_tag '验证' '安装后重新打开终端，运行 python3 --version 应显示 Python 3.x。' 'cyan'
}

test_python_ready() {
  local action="$1"
  if ! find_python; then
    write_tag '错误' "未找到 python3 命令，${action}需要 Python 3 环境。" 'red'
    show_python_tip
    return 1
  fi
  if ! "$PYTHON_CMD" --version >/dev/null 2>&1; then
    write_tag '错误' "$PYTHON_CMD 无法正常运行，${action}需要 Python 3 环境。" 'red'
    show_python_tip
    return 1
  fi
  return 0
}

clean_dir_input() {
  local s="${1:-}"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  if [[ "$s" == \"*\" ]]; then
    s="${s#\"}"
    s="${s%\"}"
  elif [[ "$s" == \'*\' ]]; then
    s="${s#\'}"
    s="${s%\'}"
  fi
  s="${s//\\ / }"
  case "$s" in
    "~") s="$HOME" ;;
    "~/"*) s="$HOME/${s#\~/}" ;;
  esac
  while [[ "$s" == */ && "$s" != "/" ]]; do s="${s%/}"; done
  printf '%s' "$s"
}

workbench_of() {
  if [[ "$PLATFORM" == "Darwin" ]]; then
    printf '%s' "$1/Contents/Resources/app/out/vs/code/electron-sandbox/workbench/workbench.html"
  else
    printf '%s' "$1/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html"
  fi
}

is_install_dir() {
  local d="$1" wb
  [[ -n "$d" && -d "$d" ]] || return 1
  wb="$(workbench_of "$d")"
  [[ -f "$wb" ]] || return 1
  if [[ "$PLATFORM" == "Darwin" ]]; then
    [[ "$d" == *.app && -d "$d/Contents/MacOS" ]] || return 1
  else
    [[ -d "$d/resources/app" ]] || return 1
  fi
  return 0
}

RESOLVED_DIR=""
RESOLVE_PATH=""
RESOLVE_REASON=""

resolve_install_dir() {
  local raw dir parent i
  raw="$(clean_dir_input "${1:-}")"
  RESOLVED_DIR=""
  RESOLVE_PATH="$raw"
  RESOLVE_REASON=""
  if [[ -z "$raw" ]]; then RESOLVE_REASON="empty"; return 1; fi
  if [[ ! -e "$raw" ]]; then RESOLVE_REASON="missing"; return 1; fi
  if [[ -f "$raw" ]]; then dir="$(dirname "$raw")"; else dir="$raw"; fi
  for (( i = 0; i < 12; i++ )); do
    if is_install_dir "$dir"; then
      RESOLVED_DIR="$dir"
      return 0
    fi
    parent="$(dirname "$dir")"
    if [[ -z "$parent" || "$parent" == "$dir" ]]; then break; fi
    dir="$parent"
  done
  RESOLVE_REASON="notcursor"
  return 1
}

read_install_dir() {
  local reason="${1:-未找到 Grok Build 安装目录。}" answer
  printf '\n'
  write_tag '提示' "$reason" 'yellow'
  write_tag '输入' '可直接把 Grok Build 安装文件夹拖入本窗口，或粘贴目录路径后按回车。' 'cyan'
  write_plain '       例如：/Applications/Cursor.app'
  printf '\n'
  while true; do
    printf '  %s请输入或拖入 Grok Build 安装目录（直接回车退出）：%s' "$BOLD" "$RESET"
    if ! IFS= read -r answer; then return 1; fi
    if [[ -z "$(clean_dir_input "$answer")" ]]; then return 1; fi
    if resolve_install_dir "$answer"; then
      printf '\n'
      write_tag '目录' "已选择安装目录：$RESOLVED_DIR" 'green'
      INSTALL_DIR="$RESOLVED_DIR"
      return 0
    fi
    printf '\n'
    if [[ "$RESOLVE_REASON" == "missing" ]]; then
      write_tag '重试' "路径不存在：$RESOLVE_PATH" 'red'
    elif [[ "$PLATFORM" == "Darwin" ]]; then
      write_tag '重试' '不是有效的 Grok Build 安装目录（需为包含 Contents/Resources/app 的 Cursor.app）。' 'red'
    else
      write_tag '重试' '不是有效的 Grok Build 安装目录（需包含 resources/app 下的 workbench.html）。' 'red'
    fi
    write_plain '       请重新拖入或输入目录，直接回车退出。'
    printf '\n'
  done
}

INSTALL_DIR=""

locate_install_dir() {
  local arg_text="${1:-}" env_dir candidate
  INSTALL_DIR=""
  if [[ -n "$arg_text" ]]; then
    if resolve_install_dir "$arg_text"; then
      INSTALL_DIR="$RESOLVED_DIR"
    else
      write_tag '警告' "传入的目录不是有效的 Grok Build 安装目录：$arg_text" 'yellow'
    fi
  fi
  if [[ -z "$INSTALL_DIR" ]]; then
    for env_dir in "${CURSOR_INSTALL_DIR:-}" "${CURSOR_ROOT:-}"; do
      if [[ -n "$env_dir" ]] && resolve_install_dir "$env_dir"; then INSTALL_DIR="$RESOLVED_DIR"; break; fi
    done
  fi
  if [[ -z "$INSTALL_DIR" ]]; then
    for candidate in "/Applications/Cursor.app" "$HOME/Applications/Cursor.app"; do
      if resolve_install_dir "$candidate"; then INSTALL_DIR="$RESOLVED_DIR"; break; fi
    done
  fi
  if [[ -z "$INSTALL_DIR" ]]; then
    if ! read_install_dir '未找到 Grok Build 安装目录。'; then
      printf '\n'
      write_tag '取消' '未选择安装目录，已退出，未做任何更改。' 'yellow'
      wait_exit 1
    fi
  fi
  INSTALL_DIR="$RESOLVED_DIR"
  export CURSOR_INSTALL_DIR="$INSTALL_DIR"
}

enter_tool_dir() {
  if [[ ! -d "$TOOL_DIR" ]]; then
    write_tag '错误' "未找到工具目录：$TOOL_DIR（请保持 core、scripts 与启动脚本在同一项目目录）" 'red'
    wait_exit 1
  fi
  if ! cd "$TOOL_DIR"; then
    write_tag '错误' "无法进入工具目录：$TOOL_DIR" 'red'
    wait_exit 1
  fi
}

main() {
  enter_tool_dir
  write_header
  locate_install_dir "${1:-}"

  if [[ ! -f "$HANHUA_SCRIPT" ]]; then
    write_tag '错误' "未找到汉化脚本：$HANHUA_SCRIPT" 'red'
    wait_exit 1
  fi

  local workbench code
  workbench="$(workbench_of "$INSTALL_DIR")"
  if [[ ! -f "$workbench" ]]; then
    write_tag '错误' "未找到工作台文件 workbench.html：$workbench" 'red'
    write_tag '提示' '请确认所选目录为完整的 Grok Build 安装目录。' 'yellow'
    wait_exit 1
  fi

  test_python_ready '恢复脚本' || wait_exit 1

  if ! grep -qE "$INJECTION_MARKER_NEW|$INJECTION_MARKER_OLD" "$workbench" 2>/dev/null; then
    write_tag '检查' '当前未检测到汉化注入，无需恢复。' 'cyan'
    write_tag '信息' "安装目录：$INSTALL_DIR" 'cyan'
    wait_exit 0
  fi

  write_tag '提示' '请先完全退出 Grok Build，再执行恢复。' 'yellow'
  write_tag '信息' "安装目录：$INSTALL_DIR" 'cyan'
  printf '\n'
  write_tag '说明' '即将恢复工作台及相关文件为原始英文状态。' 'cyan'
  printf '\n'
  if ! read_confirm '确认取消汉化并恢复原始文件？输入 Y 后回车确认，直接回车取消：'; then
    printf '\n'
    write_tag '取消' '未做任何更改。' 'yellow'
    wait_exit 0
  fi
  printf '\n'

  write_tag '执行' '正在恢复原始文件...' 'cyan'
  code=0
  "$PYTHON_CMD" -u "$HANHUA_SCRIPT" --restore || code=$?
  if [[ $code -ne 0 ]]; then
    printf '\n'
    write_tag '错误' '恢复失败，请查看上方输出。' 'red'
    wait_exit 1
  fi

  printf '\n'
  write_tag '完成' '已取消汉化。请重新启动 Grok Build 以生效。' 'green'
  wait_exit 0
}

main "${1:-}"
