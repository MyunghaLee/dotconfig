#!/bin/sh
# Mod+P: 확장 -> 복제 -> 내장만 -> 외장만 -> 확장.
# niri는 출력 복제를 지원하지 않아 wl-mirror 전체화면 창으로 흉내낸다.
set -eu

json=${NIRI_OUTPUTS_JSON:-$(niri msg --json outputs)}
all=$(printf '%s' "$json" | jq -r 'keys[]')
on=$(printf '%s' "$json" | jq -r 'to_entries[] | select(.value.logical != null) | .key')
primary=$(printf '%s' "$json" | jq -r 'keys[] | select(test("^(eDP|LVDS|DSI)"))' | head -n 1)
[ -n "$primary" ] || primary=$(printf '%s\n' "$all" | head -n 1)
external=$(printf '%s\n' "$all" | grep -vxF -- "$primary" | head -n 1 || true)
n_on=$(printf '%s\n' "$on" | grep -c . || true)

mirroring() {
    [ "${MIRRORING:-}" = 1 ] && return 0
    pgrep -x wl-mirror >/dev/null 2>&1
}

run() {
    if [ -n "${DRY_RUN:-}" ]; then
        echo "niri msg output $*"
    else
        niri msg output "$@"
    fi
}

stop_mirror() {
    if [ -n "${DRY_RUN:-}" ]; then
        echo "pkill -x wl-mirror"
    else
        pkill -x wl-mirror >/dev/null 2>&1 || true
    fi
}

start_mirror() {
    if [ -n "${DRY_RUN:-}" ]; then
        echo "wl-mirror --fullscreen-output $external --title Mirror-${primary} $primary &"
    else
        nohup wl-mirror --fullscreen-output "$external" --title "Mirror-$primary" "$primary" >/dev/null 2>&1 &
    fi
}

if printf '%s\n' "$on" | grep -qxF -- "$primary" && [ "$n_on" -ge 2 ]; then
    if mirroring; then
        stop_mirror
        for n in $on; do [ "$n" = "$primary" ] || run "$n" off; done
    elif [ -n "$external" ] && command -v wl-mirror >/dev/null 2>&1; then
        start_mirror
    else
        for n in $on; do [ "$n" = "$primary" ] || run "$n" off; done
    fi
elif printf '%s\n' "$on" | grep -qxF -- "$primary"; then
    stop_mirror
    # 외장이 없으면 내장만 끄고 화면이 전부 꺼지므로 아무것도 하지 않는다
    [ -n "$external" ] || exit 0
    for n in $all; do [ "$n" = "$primary" ] || run "$n" on; done
    run "$primary" off
else
    stop_mirror
    for n in $all; do run "$n" on; done
fi
