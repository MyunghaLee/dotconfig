# -------------- PC ---------------
# dux settings
dms-greeter sync
dms-greeter enable

# for monitor mirroring 
dms plugins install displayMirror
dms ipc call plugins enable displayMirror

# Gnome Online Account Login
# Do Yourself With GUI!

# Touchcursor
# go Dropbox/xdg-data/touchcursor and install

# Convey
# change font and resolve core spinning issue

# ---------FOR PERSONAL SERVER---------
# Dropbox
nohup "$HOME/.dropbox-dist/dropboxd" >"/dev/null" 2>&1 </dev/null &

# XDG style ssh config import
mkdir -p ~/.ssh
cat <<'EOF' >> ~/.ssh/config
Include ${XDG_CONFIG_HOME}/ssh/config
EOF
chmod 600 ~/.ssh/config

# inside dotconfig directory
key_path="${XDG_DATA_HOME:-$HOME/.local/share}/git-crypt/dotconfig.key"
install -d -m 700 "$(dirname "$key_path")"
(
  umask 077
  set -o pipefail
  bw get notes "dotconfig git-crypt key" |
    base64 --decode > "$key_path"
) && git-crypt unlock "$key_path"
rm "$key_path"

# ------------FOR PAPER WORK-----------
# dict
sudo systemctl enable --now dictd

# --------------FOR SERVER-------------
# remove flyline-added lines of bashrc
sed -i.bak '/flyline/Id' ~/.bashrc

# XDG style config to bash
cat <<'EOF' >> ~/.bashrc
bash_config_file="${XDG_CONFIG_HOME:-$HOME/.config}/bash/config"
if [[ -r $bash_config_file ]]; then
  source -- "$bash_config_file"
fi
unset bash_config_file
EOF

# atuin
atuin login
atuin sync

# codex
codex plugin marketplace add DietrichGebert/ponytail
codex plugin add ponytail@ponytail
# # add below to $CODEX_HOME/config.toml
# [model_providers.opencode-go]
# name = "OpenCode Go"
# base_url = "https://opencode.ai/inference/go/openai/v1"
# env_key = "OPENCODE_API_KEY"
# wire_api = "responses"
# # add below to $CODEX_HOME/deepseek.config.toml
# model = "deepseek-v4.1-flash"
# model_provider = "opencode-go"
# model_context_window = 1048576
# model_reasoning_effort = "max"
# # AGENTS.md for projects which need deepseek workers.
codex remote-control start
codex remote-control pair


