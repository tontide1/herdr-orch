#!/usr/bin/env bash
# Compress the long idle stretches of a VHS capture (agent thinking, waits) so the
# demo stays watchable, without cutting any workflow step.
#   demo/demo-raw.mp4 -> demo/demo-cut.mp4
# Usage: demo/compress.sh [min_freeze_seconds] [keep_seconds]
set -euo pipefail
cd "$(dirname "$0")/.."

MIN_FREEZE=${1:-4}
KEEP=${2:-1.2}
RAW=demo/demo-raw.mp4
OUT=demo/demo-cut.mp4
[ -f "$RAW" ] || { echo "missing $RAW — run: vhs demo/demo.tape" >&2; exit 1; }

python3 - "$RAW" "$OUT" "$MIN_FREEZE" "$KEEP" <<'PY'
import re, subprocess, sys

raw, out, min_freeze, keep = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
log = subprocess.run(
    ["ffmpeg", "-hide_banner", "-i", raw, "-vf", f"freezedetect=n=0.0005:d={min_freeze}", "-f", "null", "-"],
    capture_output=True, text=True).stderr
starts = sorted(float(m) for m in re.findall(r"freeze_start: ([0-9.]+)", log))
ends = sorted(float(m) for m in re.findall(r"freeze_end: ([0-9.]+)", log))
total = float(subprocess.run(
    ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", raw],
    capture_output=True, text=True).stdout.strip())

segs, cur = [], 0.0
for start, end in zip(starts, ends):
    if start > cur:
        segs.append((cur, min(start + keep, end)))
    cur = max(cur, end - 0.2)
if cur < total:
    segs.append((cur, total))
segs = [(a, b) for a, b in segs if b - a > 0.15]
kept = sum(b - a for a, b in segs)
print(f"{len(segs)} segments, {kept:.1f}s kept of {total:.1f}s", file=sys.stderr)

parts = [f"[0:v]trim={a}:{b},setpts=PTS-STARTPTS[v{i}]" for i, (a, b) in enumerate(segs)]
concat = "".join(f"[v{i}]" for i in range(len(segs))) + f"concat=n={len(segs)}:v=1:a=0[out]"
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-filter_complex", ";".join(parts + [concat]),
                "-map", "[out]", "-c:v", "libx264", "-crf", "23", "-pix_fmt", "yuv420p", out], check=True)
PY

ls -lh "$OUT"
