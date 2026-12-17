# Popup agent picker for herdr: type to search, enter focuses, esc closes.
herdr="${HERDR_BIN_PATH:-herdr}"

ws=$("$herdr" workspace list)
tabs=$("$herdr" tab list)

# herdr reports no timestamps, so last activity comes from Claude Code's session registry.
touched=$(jq -s 'map(select(.sessionId) | {(.sessionId): (.statusUpdatedAt // .updatedAt // 0)}) | add // {}' \
  "$HOME"/.claude/sessions/*.json 2>/dev/null || echo '{}')

# shellcheck disable=SC2016
agents='
  def age: if . == 0 then "-" else ((now - . / 1000) | if . < 90 then "now" elif . < 5400 then "\(. / 60 | round)m" elif . < 129600 then "\(. / 3600 | round)h" else "\(. / 86400 | round)d" end) end;
  ($ws.result.workspaces | map({(.workspace_id): .}) | add) as $w
  | ($tabs.result.tabs | map({(.tab_id): .label}) | add) as $t
  | .result.agents
  | map(. + {touched: ($touched[.agent_session.value // ""] // 0)})
  | sort_by(({done: 0, blocked: 1, working: 2, idle: 3}[.agent_status] // 4), -.touched)
  | .[]
  | [.pane_id, .agent_status, (.touched | age), $w[.workspace_id].label, $t[.tab_id], (.terminal_title_stripped // .name // .agent)]
  | @tsv'

choice=$("$herdr" agent list |
  jq -r --argjson ws "$ws" --argjson tabs "$tabs" --argjson touched "$touched" "$agents" |
  column -t -s "$(printf '\t')" |
  fzf --reverse --no-sort --cycle --prompt 'agent> ' \
    --header 'type to search   up/down or ctrl-n/ctrl-p move   enter focus   esc close') || true

if [ -n "$choice" ]; then
  "$herdr" agent focus "${choice%% *}" >/dev/null
fi
