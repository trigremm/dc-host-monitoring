#!/bin/sh
# alertmanager/entrypoint.sh
# Builds the runtime config: with ALERT_TELEGRAM_CHAT_ID set and the bot token in
# /etc/alertmanager/secrets/telegram_bot_token, alerts go to Telegram; otherwise the
# committed alertmanager.yml (no receiver) is used, as before. The token never enters
# git or the environment: alertmanager reads it from the file (bot_token_file).
set -eu
CONFIG=/etc/alertmanager/alertmanager.yml
TOKEN_FILE=/etc/alertmanager/secrets/telegram_bot_token
# The container runs as nobody (uid 65534): the token file must be readable by it.
if [ -n "${ALERT_TELEGRAM_CHAT_ID:-}" ] && [ -e "$TOKEN_FILE" ] && ! [ -r "$TOKEN_FILE" ]; then
    echo "alertmanager: ERROR $TOKEN_FILE exists but uid $(id -u) cannot read it;" \
        "run: sudo chown 65534:65534 <file> && sudo chmod 400 <file>. Starting WITHOUT the Telegram receiver." >&2
elif [ -n "${ALERT_TELEGRAM_CHAT_ID:-}" ] && [ -s "$TOKEN_FILE" ]; then
    sed -e "s/__CHAT_ID__/${ALERT_TELEGRAM_CHAT_ID}/" \
        -e "s/__HOST__/${ALERT_HOST_NAME:-host}/" \
        /etc/alertmanager/alertmanager.telegram.yml > /tmp/alertmanager.yml
    CONFIG=/tmp/alertmanager.yml
    echo "alertmanager: Telegram receiver on"
else
    echo "alertmanager: no Telegram receiver (ALERT_TELEGRAM_CHAT_ID or bot token file missing)"
fi
exec /bin/alertmanager --config.file="$CONFIG" --storage.path=/alertmanager
