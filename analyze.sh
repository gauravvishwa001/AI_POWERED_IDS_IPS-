#!/bin/bash
LOG="$HOME/ai-ids/logs/eve.json"
REPORT="$HOME/ai-ids/report.txt"
MODEL="llama3.2:1b"
BLOCK_TIME=300
GATEWAY=$(ip route | awk '/default/ {print $3; exit}')
WHITELIST="127.0.0.1 $GATEWAY $(hostname -I)"
declare -A SEEN

block_ip() {
    local IP=$1
    [[ $IP =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return
    [[ " $WHITELIST " == *" $IP "* ]] && return
    local RULE="rule family=\"ipv4\" source address=\"$IP\" drop"
    firewall-cmd --query-rich-rule="$RULE" >/dev/null && return
    firewall-cmd --add-rich-rule="$RULE" --timeout=$BLOCK_TIME >/dev/null &&
    echo "BLOCKED: $IP for $BLOCK_TIME sec" | tee -a "$REPORT"
}

echo "Waiting for alerts... Whitelist: $WHITELIST"

tail -n 0 -F "$LOG" |
jq --unbuffered -Rr 'fromjson? | select(.event_type=="alert")
  | [.src_ip, .dest_ip, .alert.signature] | @tsv' |
while IFS=$'\t' read -r SRC DEST MSG
do
    [[ $MSG == "Port scan detected" ]] && block_ip "$SRC"

    KEY="$SRC|$MSG"
    [[ -n "${SEEN[$KEY]}" ]] && continue
    SEEN[$KEY]=1

    echo "ALERT: $MSG | $SRC -> $DEST"
    PROMPT="You are a SOC analyst. Alert: $MSG. Source: $SRC. Destination: $DEST. In 3 short lines give: meaning, risk (Low/Medium/High), action."
    BODY=$(jq -n --arg m "$MODEL" --arg p "$PROMPT" '{model:$m, prompt:$p, stream:false}')
    ANSWER=$(curl -s http://localhost:11434/api/generate -d "$BODY" | jq -r '.response')

    echo "$ANSWER"
    printf '%s | %s -> %s | %s\n%s\n\n' "$(date)" "$SRC" "$DEST" "$MSG" "$ANSWER" >> "$REPORT"
done
