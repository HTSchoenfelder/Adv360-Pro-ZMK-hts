#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

left=firmware/adv360pro_left.uf2
right=firmware/adv360pro_right.uf2
for image in "$left" "$right"; do
    if [[ ! -r $image || ! -s $image ]]; then
        printf 'Firmware file is missing or empty (%s). Run ./build.sh first.\n' "$image" >&2
        exit 1
    fi
done

bootloader_devices() {
    lsblk --noheadings --raw --output PATH,LABEL |
        awk 'toupper($2) == "ADV360PRO" || toupper($2) == "ADV360\\X20PRO" { print $1 }'
}

flash_half() {
    local half=$1 image=$2 device mount_dir
    local deadline=$((SECONDS + 90))

    printf '\nConnect the %s half via USB and put only that half into bootloader mode.\n' "$half"
    printf 'Quickly press its reset button twice.\n'

    while :; do
        device=$(bootloader_devices)
        if [[ $device == *$'\n'* ]]; then
            printf 'Multiple ADV360PRO drives detected. Connect only one half in bootloader mode.\n' >&2
            return 1
        fi
        [[ -n $device ]] && break
        if (( SECONDS >= deadline )); then
            printf 'Timed out after 90 seconds waiting for an ADV360PRO drive.\n' >&2
            return 1
        fi
        sleep 1
    done

    if ! mount_dir=$(findmnt --first-only --noheadings --raw --source "$device" --output TARGET); then
        udisksctl mount --block-device "$device" || true
        if ! mount_dir=$(findmnt --first-only --noheadings --raw --source "$device" --output TARGET); then
            printf 'Could not mount drive %s.\n' "$device" >&2
            return 1
        fi
    fi
    printf -v mount_dir '%b' "$mount_dir"
    if [[ ! -f $mount_dir/INFO_UF2.TXT ]]; then
        printf 'Could not find a UF2 bootloader on drive %s.\n' "$mount_dir" >&2
        return 1
    fi

    printf 'Copying %s to %s. Wait for the drive to disconnect.\n' "${image##*/}" "$mount_dir"
    cp -- "$image" "$mount_dir/"
    sync

    deadline=$((SECONDS + 60))
    while :; do
        device=$(bootloader_devices)
        [[ -z $device ]] && break
        if (( SECONDS >= deadline )); then
            printf 'The bootloader drive did not disconnect.\n' >&2
            return 1
        fi
        sleep 1
    done
}

devices=$(bootloader_devices)
if [[ -n $devices ]]; then
    printf 'Disconnect all ADV360PRO bootloader drives and run ./flash.sh again.\n' >&2
    exit 1
fi

flash_half left "$left"
flash_half right "$right"
printf '\nBoth UF2 files were transferred.\n'
