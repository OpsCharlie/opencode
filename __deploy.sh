#!/bin/bash

ADD_ALACRITTY_CONFIG=true
PROFILE=""

while [[ $# -gt 0 ]]; do
  case $1 in
  --no-alacritty-config)
    ADD_ALACRITTY_CONFIG=false
    shift
    ;;
  --profile)
    [[ $# -ge 2 ]] || {
      echo "Error: --profile requires a value"
      exit 1
    }
    PROFILE="$2"
    shift 2
    ;;
  *)
    echo "Unknown option $1"
    exit 1
    ;;
  esac
done

case "$PROFILE" in
home | copilot | claude) ;;
*)
  echo "Error: --profile home|copilot|claude is required"
  exit 1
  ;;
esac

DIR=$(dirname "$(readlink -f "$0")")
OPENCODE_BIN="$HOME/.opencode/bin/opencode"
CONFIG_DIR="$HOME/.config/opencode"
COMMANDS_DIR="$CONFIG_DIR/commands"
AGENTS_DIR="$CONFIG_DIR/agents"
SKILLS_DIR="$CONFIG_DIR/skills"

[[ -d "$CONFIG_DIR" ]] || mkdir -p "$CONFIG_DIR"
[[ -d "$COMMANDS_DIR" ]] || mkdir -p "$COMMANDS_DIR"
[[ -d "$AGENTS_DIR" ]] || mkdir -p "$AGENTS_DIR"
[[ -d "$SKILLS_DIR" ]] || mkdir -p "$SKILLS_DIR"

for f in tui.json AGENTS.md; do
  [[ -f "$CONFIG_DIR/$f" ]] && cp "$CONFIG_DIR/$f" "$CONFIG_DIR/$f.bak"
  cp "$DIR/$f" "$CONFIG_DIR/$f"
done

# Install the README for the active profile as a single canonical file the
# /model command can always reference, so only the active profile's models are present.
case "$PROFILE" in
home) PROFILE_README="README_opencode_models.md" ;;
copilot) PROFILE_README="README_copilot_models.md" ;;
claude) PROFILE_README="README_anthropic_models.md" ;;
esac
[[ -f "$CONFIG_DIR/README_models.md" ]] && cp "$CONFIG_DIR/README_models.md" "$CONFIG_DIR/README_models.md.bak"
cp "$DIR/$PROFILE_README" "$CONFIG_DIR/README_models.md"

# Drop per-provider README copies left by older deploys.
rm -f "$CONFIG_DIR/README_copilot_models.md" \
  "$CONFIG_DIR/README_anthropic_models.md" \
  "$CONFIG_DIR/README_opencode_models.md"

command -v jq >/dev/null 2>&1 || {
  echo "Error: jq is required"
  exit 1
}
jq -s --arg home "$HOME" '
  .[0] * .[1]
  | walk(if type == "string" then gsub("HOME/"; $home + "/") else . end)
' "$DIR/opencode_template.json" "$DIR/models.$PROFILE.json" > "$CONFIG_DIR/opencode.json"

cp -a "$DIR/commands/"*.md "$COMMANDS_DIR"
cp -a "$DIR/agents/"*.md "$AGENTS_DIR"

for f in "$COMMANDS_DIR"/*.md; do
  [[ -f "$DIR/commands/$(basename "$f")" ]] || rm -f "$f"
done
for f in "$AGENTS_DIR"/*.md; do
  [[ -f "$DIR/agents/$(basename "$f")" ]] || rm -f "$f"
done

for skill_dir in "$DIR/skills/"*/; do
  [[ -d "$skill_dir" ]] || continue
  name=$(basename "$skill_dir")
  [[ -f "$skill_dir/SKILL.md" ]] || continue
  [[ -d "$SKILLS_DIR/$name" ]] || mkdir -p "$SKILLS_DIR/$name"
  cp -a "$skill_dir/SKILL.md" "$SKILLS_DIR/$name/SKILL.md"
done

for d in "$SKILLS_DIR"/*/; do
  [[ -d "$d" ]] || continue
  name=$(basename "$d")
  [[ -d "$DIR/skills/$name" ]] || rm -rf "$d"
done

ICON_DIR="$HOME/.local/share/icons"
ICON_THEME_DIR="$ICON_DIR/hicolor/scalable/apps"
[[ -d "$ICON_DIR" ]] || mkdir -p "$ICON_DIR"
[[ -d "$ICON_THEME_DIR" ]] || mkdir -p "$ICON_THEME_DIR"
cp "$DIR/opencode.svg" "$ICON_DIR/opencode.svg"
cp "$DIR/opencode.svg" "$ICON_THEME_DIR/opencode.svg"
gtk-update-icon-cache -f -t "$ICON_DIR/hicolor" >/dev/null 2>&1 || true

if command -v alacritty >/dev/null 2>&1; then
  if "$ADD_ALACRITTY_CONFIG"; then
    ALACRITTY_CONFIG_DIR="$HOME/.config/alacritty"
    mkdir -p "$ALACRITTY_CONFIG_DIR"
    ALACRITTY_CONFIG_FILE="$ALACRITTY_CONFIG_DIR/alacritty.toml"
    cat >"$ALACRITTY_CONFIG_FILE" <<-EOF
			[keyboard]
			bindings = [
			  { key = "Enter", mods = "Shift", chars = "\n" },
			]
		EOF
  fi
fi

ALACRITTY_PATH=$(command -v alacritty || echo "/usr/bin/alacritty")
CHROME_PATH=$(command -v google-chrome || echo "/usr/bin/google-chrome")
WEB_PORT=4096
DESKTOP_DIR="$HOME/.local/share/applications"
[[ -d "$DESKTOP_DIR" ]] || mkdir -p "$DESKTOP_DIR"
cat >"$DESKTOP_DIR/opencode.desktop" <<-EOF
	[Desktop Entry]
	Name=OpenCode
	Exec=$ALACRITTY_PATH --class opencode --command "$OPENCODE_BIN"
	Icon=opencode
	Type=Application
	Categories=Development;
	StartupWMClass=opencode
EOF

cat >"$DESKTOP_DIR/opencode-web.desktop" <<-EOF
	[Desktop Entry]
	Name=OpenCode Web
	Exec=zsh -c "$OPENCODE_BIN serve --port $WEB_PORT & sleep 1; $CHROME_PATH --app=http://127.0.0.1:$WEB_PORT --class=opencode-web --ozone-platform=x11; kill %%1"
	Icon=opencode
	Type=Application
	Categories=Development;
	StartupWMClass=opencode-web
EOF
