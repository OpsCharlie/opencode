#!/bin/bash
set -euo pipefail
umask 077

PROFILE=""

usage() {
	echo "Usage: $0 --profile opencode|openrouter|copilot|claude"
}

fail() {
	echo "Error: $*" >&2
	exit 1
}

while [[ $# -gt 0 ]]; do
	case "$1" in
	--profile)
		[[ $# -ge 2 ]] || fail "--profile requires a value"
		PROFILE="$2"
		shift 2
		;;
	--help | -h)
		usage
		exit 0
		;;
	*) fail "Unknown option: $1" ;;
	esac
done

case "$PROFILE" in
opencode) PROFILE_README="README_opencode_models.md" ;;
openrouter) PROFILE_README="README_openrouter_models.md" ;;
copilot) PROFILE_README="README_copilot_models.md" ;;
claude) PROFILE_README="README_anthropic_models.md" ;;
*)
	usage >&2
	fail "Select an explicit profile; home is no longer supported"
	;;
esac

for dependency in jq rsync opencode; do
	command -v "$dependency" >/dev/null 2>&1 || fail "$dependency is required"
done
DIR=$(dirname "$(readlink -f "$0")")
OPENCODE_BIN=$(command -v opencode)
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
CONFIG_DIR="$CONFIG_HOME/opencode"

for source in opencode_template.json "models.$PROFILE.json" cli.json AGENTS.md "$PROFILE_README" opencode.svg; do
	[[ -r "$DIR/$source" ]] || fail "Missing source file: $source"
done
for tree in commands agents skills; do
	[[ -d "$DIR/$tree" ]] || fail "Missing source directory: $tree"
	[[ ! -L "$CONFIG_DIR/$tree" ]] || fail "Managed directory must not be a symlink: $CONFIG_DIR/$tree"
	[[ ! -e "$CONFIG_DIR/$tree" || -d "$CONFIG_DIR/$tree" ]] || fail "Managed path must be a directory: $CONFIG_DIR/$tree"
done
if [[ -e "$CONFIG_DIR/opencode.jsonc" || -L "$CONFIG_DIR/opencode.jsonc" ]]; then
	[[ -f "$CONFIG_DIR/opencode.jsonc" ]] || fail "Competing opencode.jsonc must be a regular file"
	[[ ! -e "$CONFIG_DIR/opencode.jsonc.bak" || -f "$CONFIG_DIR/opencode.jsonc.bak" || -L "$CONFIG_DIR/opencode.jsonc.bak" ]] || fail "Cannot replace opencode.jsonc.bak: not a file"
fi
# Stage on the target filesystem so each final rename is atomic.
mkdir -p "$CONFIG_DIR"
STAGE=$(mktemp -d "$CONFIG_DIR/.deploy.XXXXXXXX")
trap 'rm -rf -- "$STAGE"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

jq -e -s --arg home "$HOME" '
  if length == 2 and all(.[]; type == "object") then
    .[0] as $template | .[1] as $profile
    | (($template.plugins // []) + ($profile.plugins // [])
       | reduce .[] as $plugin ([]; if any(.[]; . == $plugin) then . else . + [$plugin] end)) as $plugins
    | ($template * $profile)
    | if ($plugins | length) > 0 then .plugins = $plugins else del(.plugins) end
  else error("Expected two configuration objects") end
  | walk(if type == "string" then gsub("HOME/"; $home + "/") else . end)
  | if (.model | type == "string") and (.agents | type == "object")
       and all(.agents[]; type == "object" and (.model == null or (.model | type == "string")))
       and (.permissions | type == "array") and (.mcp.servers | type == "object")
       and (.plugins == null or (.plugins | type == "array"))
    then . else error("Invalid V2 configuration structure") end
' "$DIR/opencode_template.json" "$DIR/models.$PROFILE.json" >"$STAGE/opencode.json"
jq -e 'type == "object" and (.theme.name | type == "string") and (.keybinds | type == "object")' \
	"$DIR/cli.json" >/dev/null
cp "$DIR/cli.json" "$STAGE/cli.json"
cp "$DIR/AGENTS.md" "$STAGE/AGENTS.md"
cp "$DIR/$PROFILE_README" "$STAGE/README_models.md"

# Use the authenticated V2 API, not a hard-coded or stale provider catalog.
jq -r '[.model, (.agents[] | .model // empty)] | unique[]' "$STAGE/opencode.json" >"$STAGE/models.txt"
opencode api get /api/model >"$STAGE/catalog.json"
jq -e '.data | type == "array"' "$STAGE/catalog.json" >/dev/null || fail "Invalid model catalog response"
while IFS= read -r model; do
	jq -e --arg ref "$model" --arg profile "$PROFILE" '
    [.data[] | select((.providerID + "/" + .id) == $ref and .enabled == true
      and (.type == "chat" or .type == null))
      | select($profile != "opencode" or
          (.providerID == "opencode" and (.cost | length) > 0
           and all(.cost[]; .input == 0 and .output == 0
             and (.cache.read // 0) == 0 and (.cache.write // 0) == 0)))] | length > 0
  ' "$STAGE/catalog.json" >/dev/null || fail "Selected model unavailable (or not free for opencode): $model. Connect the provider and check /models."
done <"$STAGE/models.txt"

# Pre-copy every managed tree before changing installed files.
for tree in commands agents skills; do
	mkdir "$STAGE/$tree"
	rsync -a -- "$DIR/$tree/" "$STAGE/$tree/"
done

# Abort if retiring a competing config fails, before replacing managed files.
if [[ -e "$CONFIG_DIR/opencode.jsonc" || -L "$CONFIG_DIR/opencode.jsonc" ]]; then
	mv -fT -- "$CONFIG_DIR/opencode.jsonc" "$CONFIG_DIR/opencode.jsonc.bak"
fi

for name in opencode.json cli.json AGENTS.md README_models.md; do
	if [[ -f "$CONFIG_DIR/$name" ]]; then
		cp -- "$CONFIG_DIR/$name" "$STAGE/$name.bak"
		mv -fT -- "$STAGE/$name.bak" "$CONFIG_DIR/$name.bak"
	fi
	chmod 600 "$STAGE/$name"
	mv -fT -- "$STAGE/$name" "$CONFIG_DIR/$name"
done
for tree in commands agents skills; do
	mkdir -p "$CONFIG_DIR/$tree"
	rsync -a --delete -- "$STAGE/$tree/" "$CONFIG_DIR/$tree/"
done

# Retire old managed UI and model-guide files; leave runtime state alone.
rm -f -- "$CONFIG_DIR/tui.json" "$CONFIG_DIR/tui.jsonc" \
	"$CONFIG_DIR/README_copilot_models.md" "$CONFIG_DIR/README_anthropic_models.md" \
	"$CONFIG_DIR/README_opencode_models.md" "$CONFIG_DIR/README_openrouter_models.md"

CHROME_PATH=$(command -v google-chrome || echo "/usr/bin/google-chrome")
WEB_PORT=4096
ICON_DIR="$DATA_HOME/icons"
ICON_THEME_DIR="$ICON_DIR/hicolor/scalable/apps"
DESKTOP_DIR="$DATA_HOME/applications"
mkdir -p "$ICON_THEME_DIR" "$DESKTOP_DIR"
cp "$DIR/opencode.svg" "$ICON_DIR/opencode.svg"
cp "$DIR/opencode.svg" "$ICON_THEME_DIR/opencode.svg"
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
	gtk-update-icon-cache -f -t "$ICON_DIR/hicolor" >/dev/null 2>&1 || true
fi

if KITTY_PATH=$(command -v kitty); then
	cat >"$DESKTOP_DIR/opencode.desktop" <<-EOF
		    [Desktop Entry]
		    Name=OpenCode
		    Exec="$KITTY_PATH" --class opencode -o hide_window_decorations=no -o remember_window_size=yes -o placement_strategy=top-left -o window_border_width=2 "$OPENCODE_BIN"
		    Icon=opencode
		    Type=Application
		    Categories=Development;
		    StartupWMClass=opencode
	EOF
	cat >"$DESKTOP_DIR/opencode-web.desktop" <<-EOF
		    [Desktop Entry]
		    Name=OpenCode Web Pairing
		    Exec=zsh -c "$OPENCODE_BIN serve --port $WEB_PORT & sleep 1; $CHROME_PATH --app=http://127.0.0.1:$WEB_PORT --class=opencode-web --ozone-platform=x11; kill %%1"
		    Icon=opencode
		    Type=Application
		    Categories=Development;
		    StartupWMClass=opencode-web
	EOF
else
	rm -f -- "$DESKTOP_DIR/opencode.desktop" "$DESKTOP_DIR/opencode-web.desktop"
	echo "Kitty not found; desktop launchers were not installed."
fi
if command -v update-desktop-database >/dev/null 2>&1; then
	update-desktop-database "$DESKTOP_DIR"
fi

echo "Deployed OpenCode V2 profile: $PROFILE"
