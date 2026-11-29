#!/bin/sh
# Action entry: open the popup picker, handing it the tab to move.
H="${HERDR_BIN_PATH:-herdr}"
TAB="${HERDR_TAB_ID:-}"
[ -n "$TAB" ] || { echo "no tab in context" >&2; exit 1; }
exec "$H" plugin pane open --plugin "$HERDR_PLUGIN_ID" --entrypoint picker --env "MOVE_TAB_ID=$TAB"
