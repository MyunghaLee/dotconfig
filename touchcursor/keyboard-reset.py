#!/usr/bin/env python3
"""Restart Touchcursor at idle, or repair a stuck Meta in the running session."""

import fcntl
import os
from pathlib import Path
import struct
import subprocess
import sys
import time


VIRTUAL_NAME = "Virtual TouchCursor Keyboard"
MODIFIER_KEYS = (125, 126, 56)  # KEY_LEFTMETA, KEY_RIGHTMETA, KEY_LEFTALT
KEY_BYTES = 0x300 // 8  # KEY_CNT from linux/input-event-codes.h
EVENT = struct.Struct("@llHHi")  # Linux struct input_event


def key_bits(device, request):
    # EVIOCGKEY or EVIOCGBIT(EV_KEY), respectively, with a KEY_CNT-sized buffer.
    bitmap = bytearray(KEY_BYTES)
    fcntl.ioctl(device, 0x80004500 | (KEY_BYTES << 16) | request, bitmap)
    return int.from_bytes(bitmap, "little")


def keyboards():
    physical = []
    virtual = []
    for event in Path("/sys/class/input").glob("event*"):
        try:
            device = Path("/dev/input") / event.name
            if (event / "device/name").read_text().strip() == VIRTUAL_NAME:
                virtual.append(device)
            elif "/devices/virtual/" not in str(event.resolve()):
                number = (event / "dev").read_text().strip()
                properties = Path(f"/run/udev/data/c{number}").read_text().splitlines()
                if "E:ID_INPUT_KEYBOARD=1" in properties:
                    physical.append(device)
        except FileNotFoundError:
            # The kernel and udev publish/remove input devices independently.
            continue
    return physical, virtual


def wait_for_idle(include_virtual):
    deadline = time.monotonic() + 8
    idle_since = None
    while (now := time.monotonic()) < deadline:
        physical, virtual = keyboards()
        devices = physical + virtual if include_virtual else physical
        try:
            pressed = False
            for device in devices:
                with device.open("rb", buffering=0) as keyboard:
                    pressed |= bool(key_bits(keyboard, 0x18))
            if pressed:
                idle_since = None
            elif idle_since is None:
                idle_since = now
            elif now - idle_since >= 0.25:
                return
        except FileNotFoundError:
            idle_since = None
        time.sleep(0.05)
    raise RuntimeError("키에서 손을 뗀 뒤 다시 실행하세요.")


def send_key_events(keyboard, events):
    data = b"".join(
        EVENT.pack(0, 0, 1, code, value) + EVENT.pack(0, 0, 0, 0, 0)
        for code, value in events
    )
    if keyboard.write(data) != len(data):
        raise OSError("Incomplete write to the input device")


def service(action):
    subprocess.run(
        ["systemctl", "--user", action, "touchcursor.service"], check=True
    )


def recover():
    wait_for_idle(include_virtual=False)
    _, virtual = keyboards()
    for device in virtual:
        with device.open("r+b", buffering=0) as keyboard:
            held = key_bits(keyboard, 0x18)
            releases = [
                (code, 0) for code in range(held.bit_length()) if held & (1 << code)
            ]
            if releases:
                send_key_events(keyboard, releases)
                # Give libinput time to consume the releases before uinput teardown.
                time.sleep(0.05)

    service("stop")
    try:
        wait_for_idle(include_virtual=False)
        # A missing release on the physical device must be repaired on that
        # device. Touchcursor's grab would otherwise divert it to its uinput device.
        physical, _ = keyboards()
        for device in physical:
            with device.open("r+b", buffering=0) as keyboard:
                supported = key_bits(keyboard, 0x21)
                for code in MODIFIER_KEYS:
                    if supported & (1 << code):
                        send_key_events(keyboard, [(code, 1), (code, 0)])
    finally:
        try:
            wait_for_idle(include_virtual=False)
        except (OSError, RuntimeError) as error:
            raise RuntimeError(
                "Touchcursor가 중지된 상태입니다. 키를 뗀 뒤 Touchcursor Reboot를 실행하세요."
            ) from error
        service("start")


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in {"restart", "recover"}:
        sys.exit("Usage: keyboard-reset.py restart|recover")

    mode = sys.argv[1]
    try:
        lock_path = Path(os.environ["XDG_RUNTIME_DIR"]) / "touchcursor-keyboard-reset.lock"
        with lock_path.open("a") as lock:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                return
            if mode == "recover":
                recover()
            else:
                wait_for_idle(include_virtual=True)
                service("restart")
    except (OSError, RuntimeError, subprocess.CalledProcessError) as error:
        print(f"Touchcursor {mode}: {error}", file=sys.stderr)
        subprocess.run(
            ["notify-send", "Touchcursor", f"{error}\nMeta가 계속 눌린 상태라면 복구 단축키를 사용하세요."],
            check=False,
        )
        sys.exit(1)

    if mode == "recover":
        subprocess.run(
            ["notify-send", "Touchcursor", "키 상태 복구를 실행했습니다."], check=False
        )


if __name__ == "__main__":
    main()
