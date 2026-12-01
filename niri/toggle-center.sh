#!/bin/sh
# Toggle layout center-focused-column between always and never.
# shortcut: only flips always/never; on-overflow is left untouched, extend if needed.
cfg="$HOME/.config/niri/config.kdl"
if grep -q 'center-focused-column "always"' "$cfg"; then
    sed -i 's/center-focused-column "always"/center-focused-column "never"/' "$cfg"
else
    sed -i 's/center-focused-column "never"/center-focused-column "always"/' "$cfg"
fi
niri msg action load-config-file
