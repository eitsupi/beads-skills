#!/usr/bin/env bash
# Send one message to an agent's Tern block and wait for its turn to end, or
# only wait. Prints one word: the state or event that ended the wait, or why
# nothing was sent.
#
# With --result, idle requires a nonempty regular file. Otherwise report
# no_result. Send accepts only a missing path or an empty regular file.
#
# usage: handoff.sh send [--result FILE] BLOCK MESSAGE [SECONDS]
#        handoff.sh wait [--result FILE] BLOCK [SECONDS]
set -u

usage() {
  sed -n 's/^# usage: /usage: /p; s/^#        handoff/       handoff/p' "$0" >&2
  exit 2
}

mode=${1-} result= message=
if [[ ${2-} == --result ]]; then
  result=${3-}
  [[ -n $result ]] || usage
  set -- "$mode" "${@:4}"
fi
block=${2-}
id='^[1-9][0-9]*$'
[[ $block =~ $id ]] || usage
case $mode in
  send) message=${3-}; limit=${4-600}; [[ -n $message ]] || usage ;;
  wait) limit=${3-600} ;;
  *) usage ;;
esac

finish() {
  if [[ $1 == idle && -n $result && ( ! -f $result || ! -s $result || -L $result ) ]]; then
    set -- no_result 1
  fi
  echo "$1"
  exit "$2"
}

if [[ $mode == send ]]; then
  [[ ${TERN_PANE-} =~ $id ]] || finish not_sent:own_block_unknown 1
  [[ $block != "$TERN_PANE" ]] || finish not_sent:own_block 1
  if [[ -L $result || ( -e $result && ( ! -f $result || -s $result ) ) ]]; then
    finish not_sent:result_exists 1
  fi
  tern inspect --json | jq -e --argjson b "$block" 'any(.panes[];
    .pane == $b and has("exited") and .exited == null and .working == false)' \
    >/dev/null || finish not_sent:unavailable 1
fi

# The first event for a block is its current state, and later changes follow
# without a gap. A change between reading that event and sending can still slip
# through.
exec 3< <(exec timeout "$limit" tern events \
  --filter status_changed,pane_exited,pane_closed,pane_hibernated)
events_pid=$!
trap 'kill "$events_pid" 2>/dev/null' EXIT

sent= worked=
while IFS= read -r line; do
  state=$(jq -r --argjson b "$block" \
    'select(.pane == $b) | .state // .event' <<<"$line")
  [[ -n $state ]] || continue
  if [[ $mode == send && -z $sent ]]; then
    [[ $state == idle ]] || finish "not_sent:$state" 1
    sent=1
    tern send "$block" paste "$message" >/dev/null || finish paste_failed 1
    tern send "$block" keys enter >/dev/null || finish enter_failed 1
  elif [[ $state == working ]]; then
    worked=1
  elif [[ $mode == wait || $state != idle || -n $worked ]]; then
    finish "$state" 0
  fi
done <&3

[[ $mode == wait || -n $sent ]] || finish not_sent:no_state 1
finish timeout 124
