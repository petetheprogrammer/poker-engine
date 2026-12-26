#!/usr/bin/env bash
# Train the 6-max 12-bucket NoRegrets blueprint to 10B iterations on Muse's
# machine, in 50M-iteration invocations that resume from the checkpoint
# (internal streaming checkpoints every 250k iterations), so a
# crash, OOM, or VM replacement only loses the current partial chunk.
set -u
cd "$HOME/workspace/poker"
BIN=./target/release/pluribus
BP="$HOME/workspace/poker/blueprint-6max-10b-muse.bin"
CKPT="$HOME/workspace/poker/checkpoint-6max-10b.bin"
LOG="$HOME/workspace/poker/train-10b-muse.log"
TARGET=10000000000
CHUNK=50000000

total_done() {
  if [ -f "$BP" ]; then
    "$BIN" inspect --blueprint "$BP" 2>/dev/null | awk '/trained iterations:/{print $3}'
  else
    echo 0
  fi
}

while true; do
  done_iters=$(total_done)
  [ -z "$done_iters" ] && done_iters=0
  if [ "$done_iters" -ge "$TARGET" ]; then
    echo "$(date -Is) DONE: $done_iters iterations" >> "$LOG"
    touch "$HOME/workspace/poker/train-10b-done"
    exit 0
  fi
  remaining=$((TARGET - done_iters))
  this=$CHUNK
  [ "$remaining" -lt "$CHUNK" ] && this=$remaining
  echo "$(date -Is) starting chunk: total=$done_iters, this=$this" >> "$LOG"
  if [ -f "$CKPT" ]; then
    "$BIN" train --iters "$this" --players 6 --buckets 12 --threads 4 \
      --resume "$CKPT" --checkpoint "$CKPT" --out "$BP" >> "$LOG" 2>&1
  else
    "$BIN" train --iters "$this" --players 6 --buckets 12 --threads 4 \
      --checkpoint "$CKPT" --out "$BP" >> "$LOG" 2>&1
  fi
  rc=$?
  echo "$(date -Is) chunk exited rc=$rc" >> "$LOG"
  [ $rc -ne 0 ] && sleep 60
done
