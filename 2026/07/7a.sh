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
            nodes[${tokens[0]}]="> ${tokens[2]} ${tokens[4]}"
        ;;
        6)
            nodes[${tokens[0]}]=": ${tokens[3]} ${tokens[5]}"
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

declare -ga stack=( "SHOVEL" )

push() {
    local -n _stack=$1
    _stack+=( "${@:2}" )
}

peek() {
    local -n _stack=$1
    printf "%s" "${_stack[-1]}"
}

pop() {
    local -n _stack=$1
    unset _stack[-1]
}

expand_node() {
    local tokens=( )
    IFS=' ' read -ra tokens < <(printf "%s" "${nodes[$1]}")
    push stack "${tokens[@]}"
}

translate() {
    local _point=$1
    local _delta=$2
    IFS=',' read -r x y < <(printf "%s" "$_point")
    IFS=',' read -r dx dy < <(printf "%s" "$_delta")
    nx=$(( x + dx ))
    ny=$(( y + dy ))
    push arg_stack "$nx,$ny"
}

between() {
    local _p1=$1
    local _p2=$2
    IFS=',' read -r x1 y1 < <(printf "%s" "$_p1")
    IFS=',' read -r x2 y2 < <(printf "%s" "$_p2")
    nx=$(( (x1 + x2)/2 ))
    ny=$(( (y1 + y2)/2 ))
    push arg_stack "$nx,$ny"
}

arg_stack=( )
while [[ ${#stack[@]} -ne 0 ]]; do
    # declare -p stack
    # declare -p arg_stack
    top=$(peek stack)
    pop stack
    if [[ -v nodes[$top]  ]]; then
        expand_node "$top"
    elif [[ "$top" == '>' ]]; then
        delta=$(peek arg_stack)
        pop arg_stack
        point=$(peek arg_stack)
        pop arg_stack
        translate "$point" "$delta"
    elif [[ "$top" == ':' ]]; then
        p1=$(peek arg_stack)
        pop arg_stack
        p2=$(peek arg_stack)
        pop arg_stack
        between "$p1" "$p2"
    else
        push arg_stack "$top"
    fi
done

# declare -p stack
# declare -p arg_stack

printf "%s\n" "$(peek arg_stack)"
