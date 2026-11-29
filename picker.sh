#!/bin/sh
# Popup: pick a workspace, move every pane of MOVE_TAB_ID there as one new tab.
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
H="${HERDR_BIN_PATH:-herdr}"
TAB="$MOVE_TAB_ID"
SRC_WS="${TAB%%:*}"
[ -n "$TAB" ] || { echo "no tab given"; sleep 2; exit 1; }

LABEL=$("$H" tab get "$TAB" | jq -r '.result.tab.label // "tab"')
PICK=$("$H" workspace list | jq -r --arg s "$SRC_WS" \
  '.result.workspaces[] | select(.workspace_id != $s) | "\(.workspace_id)\t\(.label)  (\(.tab_count) tabs)"' \
  | fzf --prompt="Move \"$LABEL\" to > " --with-nth=2.. --delimiter='\t' --height=100% --reverse) || exit 0
WS="${PICK%%	*}"

PANES=$("$H" pane list | jq -r --arg t "$TAB" '.result.panes[] | select(.tab_id==$t) | .pane_id')
FIRST=1
NEWTAB=""
for P in $PANES; do
  if [ -n "$FIRST" ]; then
    OUT=$("$H" pane move "$P" --workspace "$WS" --new-tab --label "$LABEL" --focus) || { echo "$OUT"; sleep 3; exit 1; }
    NEWTAB=$(echo "$OUT" | jq -r '.result.move_result.pane.tab_id')
    NEWPANE=$(echo "$OUT" | jq -r '.result.move_result.pane.pane_id')
    FIRST=""
  else
    OUT=$("$H" pane move "$P" --tab "$NEWTAB" --split right --target-pane "$NEWPANE" --no-focus) || { echo "$OUT"; sleep 3; exit 1; }
  fi
done
