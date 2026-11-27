#!/usr/bin/env bash
set -eu

cache_volume=adv360pro-zmk-v0.3.0-build
if [[ $# -eq 1 && ${1:-} == --clean ]]; then
    if docker volume inspect "$cache_volume" >/dev/null 2>&1; then
        docker volume rm "$cache_volume" >/dev/null
    fi
elif [[ $# -ne 0 ]]; then
    printf 'Verwendung %s [--clean]\n' "$0" >&2
    exit 2
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
mkdir -p firmware

docker run --rm --volume "$cache_volume:/work" \
    --volume "$PWD/config:/config:ro" \
    --volume "$PWD/firmware:/firmware" --workdir /work \
    zmkfirmware/zmk-dev-arm:3.5 bash -euc '
    exec 9>.build.lock
    flock 9

    if [ ! -f .west/config ]; then
        west init -m https://github.com/zmkfirmware/zmk --mr v0.3.0 --mf app/west.yml .
    fi
    west update --fetch-opt=--filter=tree:0
    west zephyr-export

    west build -s zmk/app -d left-studio -b adv360pro_left -S studio-rpc-usb-uart -- \
        -DZMK_CONFIG=/config -DKEYMAP_FILE=/config/adv360pro.keymap \
        -DCONFIG_ZMK_STUDIO=y -DCONFIG_KERNEL_BIN_NAME=\"adv360pro_left\"
    west build -s zmk/app -d right -b adv360pro_right -- \
        -DZMK_CONFIG=/config -DKEYMAP_FILE=/config/adv360pro.keymap \
        -DCONFIG_KERNEL_BIN_NAME=\"adv360pro_right\"

    # Copy the UF2 files to the host directory and set their owner and group.
    install -m 0644 -o "$1" -g "$2" \
        left-studio/zephyr/adv360pro_left.uf2 \
        right/zephyr/adv360pro_right.uf2 \
        /firmware/
' _ "$(id -u)" "$(id -g)"

printf '\nUF2-Dateien liegen in %s\n' "$PWD/firmware"
