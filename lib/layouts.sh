# shellcheck shell=bash
# Layout discovery and JSON parsing for tmux-up.

layout_root() {
  printf '%s\n' "${TMUX_LAYOUT_ROOT:-${repo_root}/layouts}"
}

list_layouts() {
  local dir file
  dir=$(layout_root)
  [[ -d "$dir" ]] || return 1
  find "$dir" -maxdepth 1 -type f -name '*.json' -print |
    LC_ALL=C sort |
    while IFS= read -r file; do
      basename "$file" .json
    done
}

resolve_layout() {
  local name=$1 dir file
  [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || {
    printf 'invalid layout name: %s\n' "$name" >&2
    return 2
  }
  dir=$(layout_root)
  file="${dir}/${name}.json"
  if [[ ! -f "$file" ]]; then
    printf 'layout not found: %s\n' "$name" >&2
    return 2
  fi
  printf '%s\n' "$file"
}

layout_session() {
  local file=$1
  python3 - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
session = data.get("session")
if not isinstance(session, str) or not session.strip():
    raise SystemExit("layout: missing session")
print(session.strip())
PY
}

parse_layout() {
  local file=$1
  python3 - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
session = data.get("session")
if not isinstance(session, str) or not session.strip():
    raise SystemExit("layout: missing session")
windows = data.get("windows")
if not isinstance(windows, list) or not windows:
    raise SystemExit("layout: missing windows")
for index, window in enumerate(windows):
    if not isinstance(window, dict):
        raise SystemExit(f"layout: window {index} is not an object")
    name = window.get("name")
    layout = window.get("layout", "tiled")
    commands = window.get("commands")
    if not isinstance(name, str) or not name.strip():
        raise SystemExit(f"layout: window {index} has no name")
    if not isinstance(layout, str) or not layout.strip():
        raise SystemExit(f"layout: window {index} has no layout")
    if not isinstance(commands, list) or not commands:
        raise SystemExit(f"layout: window {index} has no commands")
    print("W\t{}\t{}\t{}".format(index, name.strip(), layout.strip()))
    for command in commands:
        if not isinstance(command, str) or not command.strip():
            raise SystemExit(f"layout: window {index} has an empty command")
        print("P\t{}\t{}".format(index, command.strip()))
PY
}

validate_layout() {
  local file=$1
  parse_layout "$file" >/dev/null
}
