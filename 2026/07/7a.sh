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

declare -A nodes
parse_line() {
    IFS=' ' read -ra tokens < <(printf "%s" "$1")
    case ${#tokens[@]} in
        4)
            nodes[${tokens[0]}]=${tokens[3]}
        ;;
        5)
            nodes[${tokens[0]}]="${tokens[2]} ${tokens[4]} F"
        ;;
        6)
            nodes[${tokens[0]}]="${tokens[3]} ${tokens[5]} B"
        ;;
        *)
            printf "Error: found illegal line %s" "$1">&2
            exit 1
        ;;
    esac
}

for line in "${lines[@]}"; do
    parse_line "$line"
done

stack=( )

push() {
    stack+=( "$1" )
}

peek() {
    printf "%s" "${stack[-1]}"
}

pop() {
    peek
    unset stack[-1]
}

line="${nodes["SHOVEL"]}"
declare -p line

unset tokens
IFS=' ' read -ra tokens < <(printf "%s" "$line")

declare -p tokens
declare -p stack

case "${tokens[-1]}" in
    'F')
        echo 'Displacement'
    ;;
    'B')
        echo 'Between'
    ;;
    *)
        echo "${tokens[-1]}"
    ;;
esac
