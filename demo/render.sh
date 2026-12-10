#!/usr/bin/env bash
# Turn the raw VHS capture into the two assets the README ships.
#   demo/demo-raw.mp4  ->  assets/demo.mp4  (full workflow, 1.5x, small h264)
#                      ->  assets/demo.gif  (full workflow, 2x, palette-optimised)
# Nothing is cut: every step of the run-demo.sh workflow stays in both files.
# Usage: demo/render.sh [width] [gif_fps]
set -euo pipefail
cd "$(dirname "$0")/.."

WIDTH=${1:-1300}
GIF_FPS=${2:-10}
MP4_SPEED=${MP4_SPEED:-1.5}
GIF_SPEED=${GIF_SPEED:-2}
RAW=demo/demo-raw.mp4
OUT_GIF=assets/demo.gif
OUT_MP4=assets/demo.mp4

[ -f "$RAW" ] || { echo "missing $RAW — run: vhs demo/demo.tape" >&2; exit 1; }
mkdir -p assets

ffmpeg -loglevel error -y -i "$RAW" \
  -vf "setpts=PTS/$MP4_SPEED,fps=30,scale=$WIDTH:-2:flags=lanczos" \
  -c:v libx264 -pix_fmt yuv420p -crf 26 -movflags +faststart "$OUT_MP4"

ffmpeg -loglevel error -y -i "$RAW" \
  -filter_complex "[0:v]setpts=PTS/$GIF_SPEED,fps=$GIF_FPS,scale=$WIDTH:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=64:stats_mode=diff[p];[b][p]paletteuse=dither=none" \
  -loop 0 "$OUT_GIF"

ls -lh "$OUT_GIF" "$OUT_MP4"
