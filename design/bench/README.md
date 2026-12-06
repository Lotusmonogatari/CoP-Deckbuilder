# Benchmark results

Saved by `tools/bench.sh <label>` (see `tools/benchmark.gd` for what each number means).
`tools/bench.sh --compare baseline <label>` prints a before/after table.

- `baseline.json`: 2026-10-11, before any performance work.

Each file has two modes: `headless` (no display) and `display` (virtual display, so texture memory is real).
Timings on this shared build machine wander 20-70% between identical runs; memory is steady. Trust memory, and only large timing changes.
- `balance_logs_2026-10.tar.gz`: the raw logs of the 2026-10-18 balance audit (`tar xzf` to read them); `tools/balance_audit.sh` writes new ones to `balance*/` here.
- `now_2026-12-06.json`: 2026-12-06 run (5 runs per measurement). Data loading is about 10 times slower than the baseline (about 1.0 s: 0.37 s read and parse, the rest checking and lookups), start-up memory about 190 MB against 53 MB; screen times are noise on a shared machine. `python3 tools/texture_report.py` estimates video memory per folder; `texture_trial_VI71_2026-12-06.png` shows the original (left) beside VRAM compression (right) for the one portrait tried.
