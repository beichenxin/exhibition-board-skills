#!/usr/bin/env bash
set -euo pipefail

# Render local 1000 × 1414 CSS pixel A3 portrait boards on macOS.
if (( $# < 2 || $# % 2 != 0 )); then
    printf 'Usage: bash %s board.html output.png [board.html output.png ...]\n' "${0##*/}" >&2
    exit 2
fi

# Check the entire batch before writing anything, including aliases to an input.
paths=("$@")
for ((i=0; i<${#paths[@]}; i+=2)); do
    input=${paths[i]}
    output=${paths[i+1]}
    if [[ ! -f "$input" || ! -r "$input" || ! -s "$input" ]]; then
        printf 'Missing, unreadable, or empty input: %s\n' "$input" >&2
        exit 2
    fi
    if [[ -z "$output" || -d "$output" || ! -d "$(dirname -- "$output")" ]]; then
        printf 'Invalid output path: %s\n' "$output" >&2
        exit 2
    fi
    for ((j=0; j<${#paths[@]}; j+=2)); do
        if [[ "$output" -ef "${paths[j]}" ]]; then
            printf 'Refusing to overwrite an input file: %s\n' "$output" >&2
            exit 2
        fi
    done
done

script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/exhibition-board.XXXXXX")"
trap 'rm -rf -- "$scratch"' EXIT

/usr/bin/swiftc -parse-as-library -module-cache-path "$scratch/modules" \
    "$script_dir/render_a3.swift" -o "$scratch/board-snapshot"

while (( $# )); do
    "$scratch/board-snapshot" "$1" "$2"
    shift 2
done
