#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Only the root fill varies. Keep the black outline and pink hat intact.
tint() {
    local color=$1 source=$2
    sed -E "1,/<title>/s/fill=\"#[[:xdigit:]]{6}\"/fill=\"#$color\"/" "$source"
}

generate() {
    local variant=$1 size=$2 x=$3 y=$4
    local icon="icons/$variant.svg"
    local name color

    mkdir -p "icons/$variant" "profiles/$variant"

    jq -er --arg variant "$variant" \
        '.[$variant][] as $name | [$name, .colors[$name]] | @tsv' palette.json |
    while read -r name color; do
        if [[ ! $name =~ ^[a-zA-Z0-9_-]+$ || ! $color =~ ^[[:xdigit:]]{6}$ ]]; then
            echo "Invalid palette entry for $variant: $name" >&2
            exit 1
        fi

        tint "$color" "$icon" |
            magick -background none svg:- -depth 8 -strip \
                -write "PNG32:icons/$variant/$name.png" \
                -gravity northwest -extent "${size}x${size}-$x-$y" \
                "PNG32:profiles/$variant/$name.png"

        if [[ $variant == rawberth ]]; then
            magick -size 128x64 "xc:#$color" -strip \
                "PNG24:backgrounds/$name.png"
        fi
    done
}

mkdir -p backgrounds

generate rawberth 300 22 22
generate halloween 300 22 22
generate christmas 350 16 11
