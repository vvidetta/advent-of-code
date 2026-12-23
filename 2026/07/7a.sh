#!/usr/bin/env bash

lines=( )
if [[ -z "$1" ]]; then
    printf "must enter filename (or - for stdin)" >&2
    exit 1
elif [[ "$1" == '-' ]]; then
    while IFS= read -r line; do
        lines+=( "$line" )
    done
else
    while IFS= read -r line; do
        lines+=( "$line" )
    done < "$1"
fi

declare -a nodes
parse_line() {
    IFS=' ' read -ra tokens < <(printf "%s" "$1")
    nodes+=(${tokens[0]})
    declare -p nodes
}

for line in "${lines[@]}"; do
    parse_line "$line"
done
