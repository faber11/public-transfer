#!/usr/bin/env bash

HOSTS_FILE="static-hosts"
MISSING_FILE="brotli-fehlt.txt"
TARGET_VERSION="brotli-1.0.6-5.*"

if [[ ! -r "$HOSTS_FILE" ]]; then
    echo "Fehler: $HOSTS_FILE ist nicht lesbar oder existiert nicht." >&2
    exit 1
fi

: > "$MISSING_FILE" || exit 1

for host in $(cat "$HOSTS_FILE"); do
    printf '\n=== %s ===\n' "$host"
    installed=$(ssh -q "$host" 'rpm -q --qf "%{NAME}-%{VERSION}-%{RELEASE}.%{ARCH}" brotli 2>/dev/null || echo NOT_INSTALLED')
    status=$?

    if [[ $status -ne 0 ]]; then
        echo "SSH- oder Pruefungsfehler (Exit-Code $status)"
    elif [[ "$installed" == $TARGET_VERSION ]]; then
        echo "$installed entspricht dem Zielstand"
    else
        echo "$installed weicht vom Zielstand ab; Host wird eingetragen"
        echo "$host" >> "$MISSING_FILE"
    fi
done

printf '\nHosts unter Zielstand stehen in %s\n' "$MISSING_FILE"
