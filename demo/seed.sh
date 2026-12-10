#!/usr/bin/env bash
# Reset the demo to a known state: a small project with real money-rounding
# bugs, and the task lease directory the orchestrator will work in.
set -euo pipefail

PROJECT=/tmp/herdr-orch-demo
TASK=task-parallel-review
DIR="$HOME/.herdr-orch/herdr-orch-demo/$TASK"

rm -rf "$PROJECT" "$HOME/.herdr-orch/herdr-orch-demo"
mkdir -p "$PROJECT" "$DIR"

cat > "$PROJECT/price.py" <<'PY'
"""Tiny cart price helper."""


def total(items, discount_percent=0):
    """Sum item prices, then apply a discount percentage."""
    subtotal = 0
    for item in items:
        subtotal += item["price"]
    return subtotal - (subtotal * discount_percent / 100)
PY

cat > "$PROJECT/test_price.py" <<'PY'
from price import total


def test_total():
    assert total([{"price": 100}], 10) == 90
PY

git -C "$PROJECT" init -q -b main
git -C "$PROJECT" add -A
git -C "$PROJECT" -c user.name=demo -c user.email=demo@local commit -qm "feat: cart price helper"

cat > "$DIR/task.md" <<'MD'
# task-parallel-review

Make `total()` return money without float noise, and have a second agent
review the change.

Acceptance criteria:
1. `total([{"price": 0.1}, {"price": 0.2}])` returns `0.3`.
2. Normal input keeps working: `total([{"price": 100}], 10) == 90`.
3. Review verdict recorded in `review.md`.
MD

echo "seeded $PROJECT and $DIR"
