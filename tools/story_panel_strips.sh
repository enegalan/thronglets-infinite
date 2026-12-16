#!/usr/bin/env bash
# Build reference filmstrips for story panels from thronglets_playthrough.mp4.
# Usage: tools/story_panel_strips.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VIDEO="$ROOT/references/video-src/thronglets_playthrough.mp4"
OUT="$ROOT/references/video-frames/story-panels/strips"
STILLS="$ROOT/references/video-frames/story-panels"
# Private scratch dir (mktemp creates exclusively; trap cleans on exit/fail).
TMP="$(mktemp -d "${TMPDIR:-/tmp}/story_panel_strips.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
# Stage completed strips here, then publish atomically to OUT.
STAGE="$TMP/out"
# Panel crop in the 640×360 playthrough (matches existing stills).
CROP="366:248:4:69"
FPS=3
mkdir -p "$OUT" "$STAGE"

tile_strip() {
  local name="$1"
  shift
  local files=("$@")
  if [[ ${#files[@]} -eq 0 ]]; then
    echo "skip empty $name" >&2
    return
  fi
  local inputs=()
  local filter=""
  local i=0
  for f in "${files[@]}"; do
    inputs+=(-i "$f")
    filter+="[$i:v]"
    i=$((i + 1))
  done
  filter+="hstack=inputs=${#files[@]}[v]"
  ffmpeg -y "${inputs[@]}" -filter_complex "$filter" -map "[v]" "$STAGE/${name}.jpg" >/dev/null 2>&1
  echo "staged $STAGE/${name}.jpg (${#files[@]} cells)"
}

# Sample a short window into equally spaced frames, crop to the panel, tile.
anim_strip() {
  local name="$1"
  local start_sec="$2"
  local duration="$3"
  local n="$4"
  local dir="$TMP/$name"
  rm -rf "$dir"
  mkdir -p "$dir"
  local step
  step="$(python3 -c "print($duration / max($n, 1))")"
  local i=0
  while [[ $i -lt $n ]]; do
    local t
    t="$(python3 -c "print($start_sec + $i * $step)")"
    ffmpeg -y -ss "$t" -i "$VIDEO" -frames:v 1 -vf "crop=$CROP" "$dir/$(printf '%02d' "$i").png" >/dev/null 2>&1
    i=$((i + 1))
  done
  tile_strip "$name" "$dir"/*.png
}

# --- Animated beats (times from references/story-panels.md) ---
anim_strip "open_line" 2257 1.2 6          # 37:37
anim_strip "ram_bars" 2045 2.5 8           # 34:05
anim_strip "chain_hammer_ore_gem" 2089 3.0 8  # 34:49
anim_strip "flying_swarm" 4443 2.5 8       # 74:03
anim_strip "bones_dark" 3210 2.0 6         # 53:30

# --- Master strip of static kinds (existing stills, story order) ---
STATIC=(
  p033-00_welcome
  p034-05_ram_bars
  p034-24_gem
  p034-53_hammer_rock_ore_gem
  p034-59_ball
  p035-12_dwelling
  p037-37_open_line
  p039-20_ore
  p041-33_dead_blood
  p043-56_gem_down
  p044-27_axe_cross
  p046-15_close_up
  p046-41_replace_building
  p047-53_portrait
  p047-58_tuckersoft
  p051-45_bones
  p054-02_hello_world
  p059-21_stumps
  p060-09_flower
  p062-09_theatre
  p062-43_log_bone
  p065-38_statue
  p073-51_epiphany
  p074-03_flying_swarm
)
static_files=()
for s in "${STATIC[@]}"; do
  static_files+=("$STILLS/${s}.jpg")
done
tile_strip "ref_kinds" "${static_files[@]}"

# Publish only after every strip succeeded (set -e aborts before this on failure).
shopt -s nullglob
for staged in "$STAGE"/*.jpg; do
  mv -f "$staged" "$OUT/$(basename "$staged")"
done
echo "done → $OUT"
