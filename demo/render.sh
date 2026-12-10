#!/usr/bin/env bash
# Turn the raw VHS capture into the two assets the README ships.
#   demo/demo-raw.mp4  ->  assets/demo.mp4  (full workflow, 1.5x, h264)
#                      ->  assets/demo.gif  (full workflow, 2.5x, palette-optimised)
# Both keep every step; demo/compress.sh already dropped the long idle waits.
# Usage: demo/render.sh [width] [gif_fps] [gif_speed]
set -euo pipefail
cd "$(dirname "$0")/.."

WIDTH=${1:-1200}
GIF_FPS=${2:-7}
GIF_SPEED=${3:-2.5}
MP4_SPEED=${MP4_SPEED:-1.5}
RAW=demo/demo-raw.mp4
OUT_GIF=assets/demo.gif
OUT_MP4=assets/demo.mp4

[ -f "$RAW" ] || { echo "missing $RAW — run: vhs demo/demo.tape" >&2; exit 1; }
mkdir -p assets

ffmpeg -loglevel error -y -i "$RAW" \
  -vf "setpts=PTS/$MP4_SPEED,fps=30,scale=1400:-2:flags=lanczos" \
  -c:v libx264 -pix_fmt yuv420p -crf 26 -movflags +faststart "$OUT_MP4"

ffmpeg -loglevel error -y -i "$RAW" \
  -filter_complex "[0:v]setpts=PTS/$GIF_SPEED,fps=$GIF_FPS,scale=$WIDTH:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=40:stats_mode=diff[p];[b][p]paletteuse=dither=none" \
  -loop 0 "$OUT_GIF"

ls -lh "$OUT_GIF" "$OUT_MP4"
