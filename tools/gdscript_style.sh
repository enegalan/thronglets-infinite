#!/usr/bin/env bash
# Format and/or lint GDScript with gdtoolkit (gdformat + gdlint).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PATHS=(scripts/ tools/ asset_frames.gd)

usage() {
	cat <<'EOF'
Usage: tools/gdscript_style.sh [format|check|lint|all]

  format  Rewrite .gd files in place (gdformat)
  check   Fail if any file would be reformatted (CI)
  lint    Run gdlint
  all     format then lint (default)
EOF
}

need_gdtoolkit() {
	if ! command -v gdformat >/dev/null 2>&1 || ! command -v gdlint >/dev/null 2>&1; then
		echo "gdtoolkit not found. Install with:" >&2
		echo "  pip3 install 'gdtoolkit==4.*'" >&2
		exit 1
	fi
}

cmd="${1:-all}"
need_gdtoolkit

case "$cmd" in
	format)
		gdformat "${PATHS[@]}"
		;;
	check)
		gdformat --check "${PATHS[@]}"
		;;
	lint)
		gdlint "${PATHS[@]}"
		;;
	all)
		gdformat "${PATHS[@]}"
		gdlint "${PATHS[@]}"
		;;
	-h|--help|help)
		usage
		;;
	*)
		usage >&2
		exit 2
		;;
esac
