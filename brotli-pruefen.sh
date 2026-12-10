#!/usr/bin/env bash

HOSTS_FILE="static-hosts"
MISSING_FILE="brotli-fehlt.txt"
TARGET_VERSION="1.0.6-5"

if [[ ! -r "$HOSTS_FILE" ]]; then
    echo "Fehler: $HOSTS_FILE ist nicht lesbar oder existiert nicht." >&2
    exit 1
fi

: > "$MISSING_FILE" || exit 1

for host in $(cat "$HOSTS_FILE"); do
    printf '\n=== %s ===\n' "$host"
    installed=$(ssh -q "$host" 'rpm -q --qf "%{VERSION}-%{RELEASE}" brotli 2>/dev/null || exit 10')
    status=$?

    if [[ $status -eq 10 ]]; then
        echo "brotli ist nicht installiert"
        echo "$host" >> "$MISSING_FILE"
    elif [[ $status -ne 0 ]]; then
        echo "SSH- oder Pruefungsfehler (Exit-Code $status)"
    elif [[ "$(printf '%s\n' "$installed" "$TARGET_VERSION" | sort -V | head -n 1)" == "$installed" && "$installed" != "$TARGET_VERSION" ]]; then
        echo "brotli-$installed ist kleiner als brotli-$TARGET_VERSION; Host wird eingetragen"
        echo "$host" >> "$MISSING_FILE"
    else
        echo "brotli-$installed ist auf Zielstand oder neuer"
    fi
done

printf '\nHosts unter Zielstand stehen in %s\n' "$MISSING_FILE"
