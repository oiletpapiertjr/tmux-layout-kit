#!/usr/bin/env bash
set -euo pipefail
repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
# shellcheck source=../lib/layouts.sh
. "$repo_root/lib/layouts.sh"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

layouts=$(list_layouts)
printf '%s\n' "$layouts" | grep -qx 'ssh-ops' || fail 'ssh-ops missing'
printf '%s\n' "$layouts" | grep -qx 'review' || fail 'review missing'

ssh_file=$(resolve_layout ssh-ops)
[[ "$(layout_session "$ssh_file")" == 'ssh-ops' ]] || fail 'session mismatch'
parse_layout "$ssh_file" > "$tmp_dir/ssh.tsv"
grep -q $'^W\t0\tinventory\teven-horizontal$' "$tmp_dir/ssh.tsv" || fail 'inventory window'
grep -q $'^P\t0\tssh bastion-1$' "$tmp_dir/ssh.tsv" || fail 'inventory pane'
grep -q $'^W\t1\tlogs\tmain-vertical$' "$tmp_dir/ssh.tsv" || fail 'logs window'

cat > "$tmp_dir/bad.json" <<'JSON'
{"session":"bad","windows":[]}
JSON
if validate_layout "$tmp_dir/bad.json" 2>/dev/null; then
  fail 'empty windows accepted'
fi

TMUX_LAYOUT_ROOT="$repo_root/layouts" "$repo_root/bin/tmux-up" --dry-run ssh-ops > "$tmp_dir/dry.txt"
grep -q 'window 0 inventory \[even-horizontal\]' "$tmp_dir/dry.txt" || fail 'dry-run window'
grep -q 'pane: ssh bastion-2' "$tmp_dir/dry.txt" || fail 'dry-run pane'
grep -q 'window 2 notes \[tiled\]' "$tmp_dir/dry.txt" || fail 'dry-run notes window'
grep -q "pane: echo 'session notes'" "$tmp_dir/dry.txt" || fail 'dry-run notes pane'

printf 'ok\n'
