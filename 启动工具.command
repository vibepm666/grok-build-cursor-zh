#!/bin/zsh
# Grok Build 深度汉化工具启动菜单（macOS）：输入数字选择 scripts 目录中的对应脚本。

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR" || exit 1
SCRIPTS_DIR="$ROOT_DIR/scripts"

RESET=$'\033[0m'
DIM=$'\033[90m'
CYAN=$'\033[96m'
YELLOW=$'\033[33m'
RED=$'\033[31m'
BOLD=$'\033[1m'
BOX_INNER=50

AV_FILES=()
AV_NAMES=()
AV_DESCS=()

ENT_FILES=("localize-mac.sh" "restore-mac.sh" "repair-mac.sh")
ENT_NAMES=("启动汉化" "取消汉化" "修复校验")
ENT_DESCS=("注入并更新汉化脚本，可选启动 Grok Build" "恢复工作台文件为原始英文状态" "修复 product.json 校验，解决「安装已损坏」提示")

for (( i = 1; i <= ${#ENT_FILES}; i++ )); do
  if [[ -f "$SCRIPTS_DIR/${ENT_FILES[$i]}" ]]; then
    AV_FILES+=("${ENT_FILES[$i]}")
    AV_NAMES+=("${ENT_NAMES[$i]}")
    AV_DESCS+=("${ENT_DESCS[$i]}")
  fi
done

display_width() {
  local text="$1" i char
  integer width=0
  for (( i = 1; i <= ${#text}; i++ )); do
    char="${text[i]}"
    case "$char" in
      [[:ascii:]]) (( width += 1 )) ;;
      "·") (( width += 1 )) ;;
      *) (( width += 2 )) ;;
    esac
  done
  print -r -- "$width"
}

print_box_bar() {
  local bar
  bar="$(printf '%*s' $(( BOX_INNER + 2 )) '' | tr ' ' '-')"
  printf '  %b+%s+%b\n' "$CYAN" "$bar" "$RESET"
}

print_box_row() {
  local plain="$1" colored="$2" width pad spaces
  width="$(display_width "$plain")"
  pad=$(( BOX_INNER - width ))
  (( pad < 0 )) && pad=0
  spaces="$(printf '%*s' "$pad" '')"
  printf '  %b|%b  %s%s%b|%b\n' "$CYAN" "$RESET" "$colored" "$spaces" "$CYAN" "$RESET"
}

print_menu() {
  local esc=$'\033'
  local link_open="${esc}]8;;https://www.vibepm.net${esc}\\"
  local link_close="${esc}]8;;${esc}\\"
  printf '\033]0;Grok Build 汉化工具 - VibePM\007'
  printf '\n'
  print_box_bar
  print_box_row 'Grok Build 汉化工具' "${BOLD}Grok Build 汉化工具${RESET}"
  print_box_row '深度汉化 · 启动菜单' "${DIM}深度汉化 · 启动菜单${RESET}"
  print_box_bar
  print_box_row '请选择要执行的操作' "${YELLOW}请选择要执行的操作${RESET}"
  print_box_bar
  print_box_row '本工具由 www.VibePM.net 发布' "本工具由 ${link_open}www.VibePM.net${link_close} 发布"
  print_box_bar
  printf '\n'
  printf '  %b请选择要执行的操作：%b\n' "$CYAN" "$RESET"
  if (( ${#AV_FILES} == 0 )); then
    printf '  %b未找到可用脚本（请检查 scripts 目录中的 .sh 文件）。%b\n' "$YELLOW" "$RESET"
  else
    for (( i = 1; i <= ${#AV_FILES}; i++ )); do
      printf '  [%d] %s  %b-%b  %s\n' "$i" "${AV_NAMES[$i]}" "$DIM" "$RESET" "${AV_DESCS[$i]}"
    done
  fi
  printf '  [Q] 退出\n'
  printf '\n'
}

launch_script() {
  local idx="$1"
  local entry="$SCRIPTS_DIR/${AV_FILES[$idx]}"
  if [[ ! -f "$entry" ]]; then
    printf '\n  %bx 未找到脚本：%s%b\n' "$RED" "$entry" "$RESET"
    sleep 1.2
    return 0
  fi
  bash "$entry"
}

menu_hint() {
  if (( ${#AV_FILES} > 0 )); then
    local nums="" i
    for (( i = 1; i <= ${#AV_FILES}; i++ )); do
      if [[ -n "$nums" ]]; then nums="$nums / $i"; else nums="$i"; fi
    done
    print -r -- "$nums / Q"
  else
    print -r -- "Q"
  fi
}

while true; do
  clear
  print_menu
  hint="$(menu_hint)"
  while true; do
    printf '  请输入 %s：' "$hint"
    if ! IFS= read -r choice; then
      printf '\n  %b已退出。%b\n\n' "$DIM" "$RESET"
      exit 0
    fi
    choice="${(U)choice//[[:space:]]/}"
    if [[ "$choice" == "Q" ]]; then
      printf '\n  %b已退出。%b\n\n' "$DIM" "$RESET"
      exit 0
    fi
    if [[ "$choice" == <-> ]] && (( choice >= 1 && choice <= ${#AV_FILES} )); then
      clear
      launch_script "$choice"
      break
    fi
    printf '  %b请输入 %s。%b\n' "$YELLOW" "$hint" "$RESET"
  done
done