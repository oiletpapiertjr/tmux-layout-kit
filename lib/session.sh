# shellcheck shell=bash
# Session creation for parsed layouts.

session_exists() {
  local name=$1
  tmux has-session -t "$name" 2>/dev/null
}

bootstrap_session() {
  local file=$1 session_name=$2
  local kind win name layout command first_window=1
  declare -A pane_count=()
  while IFS=$'\t' read -r kind win name layout command; do
    case "$kind" in
      W)
        if [[ "$first_window" -eq 1 ]]; then
          tmux new-session -d -s "$session_name" -n "$name"
          first_window=0
        else
          tmux new-window -t "$session_name" -n "$name"
        fi
        pane_count["$win"]=0
        tmux select-layout -t "${session_name}:${win}" "$layout" 2>/dev/null || true
        ;;
      P)
        if [[ "${pane_count[$win]:-0}" -eq 0 ]]; then
          tmux send-keys -t "${session_name}:${win}.0" "$command" C-m
        else
          tmux split-window -t "${session_name}:${win}"
          tmux send-keys -t "${session_name}:${win}" "$command" C-m
        fi
        pane_count["$win"]=$(( ${pane_count[$win]:-0} + 1 ))
        ;;
    esac
  done < <(parse_layout "$file")
  tmux select-window -t "${session_name}:0"
}
