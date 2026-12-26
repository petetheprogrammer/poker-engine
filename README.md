# Poker Engine

A Rust research engine for no-limit Texas Hold’em with two to six players, focused on six-max play. The `pluribus` command-line tool trains a baseline strategy through self-play and can refine postflop decisions with time-limited subgame solving.

## What’s included

- **Hand engine.** Models betting rounds, blinds, legal raises, all-ins, and side pots. A seven-card evaluator ranks hands at showdown.
- **Blueprint training.** Runs parallel, external-sampling Monte Carlo counterfactual regret minimization (MCCFR) with linear weighting. Training supports configurable card buckets, bet sizes, checkpoints, and resume.
- **Local play and evaluation.** Play against the trained strategy in the terminal or measure performance against baseline opponents. Evaluation supports duplicate deals and AIVAT variance reduction.
- **Research tools.** Precompute card buckets, inspect trained strategies, compare policies, and replay hands from external datasets supplied by the user.

## Quick start

Use a current stable Rust toolchain with Cargo and a native linker.

```sh
git clone https://github.com/petetheprogrammer/poker-engine.git
cd poker-engine
cargo build --release --locked
cargo test --locked
```

### Train a small example

This two-player example uses raw equity buckets and a small traversal budget. The resulting blueprint is useful for exercising the workflow.

```sh
cargo run --release --locked -- train --players 2 --iters 2000 --raw-buckets --rollouts 32 --runouts 8 --threads 2 --out blueprint.bin --checkpoint checkpoint.bin
```

A blueprint stores the strategy used by play and evaluation. Keep the checkpoint if you plan to resume training.

### Run a local evaluation

Use the same seat count as the training run. The output reports a win rate in milli-big-blinds per hand and a 95% confidence interval.

```sh
cargo run --release --locked -- eval --players 2 --blueprint blueprint.bin --baseline random --hands 1000 --seed 42
```

### Play interactively

```sh
cargo run --release --locked -- play --players 2 --blueprint blueprint.bin --no-search
```

The example uses the blueprint directly. Omit `--no-search` to enable the default postflop resolving behavior.

## Command reference

| Command | Purpose |
| --- | --- |
| `train` | Train or resume a blueprint strategy. |
| `bucket-table` | Precompute flop and turn buckets for the default abstraction. |
| `play` | Play a local game against the bot. |
| `eval` | Evaluate a strategy against baseline opponents. |
| `crossplay` | Compare strategies against a shared field. |
| `inspect` | View blueprint statistics. |
| `benchmark` | Compare blueprint decisions with an external hand-history dataset. |

Run `cargo run --release --locked -- --help` for all commands or append `--help` to a subcommand to see its options.

## Source layout

| Files | Role |
| --- | --- |
| [`src/engine.rs`](src/engine.rs), [`src/cards.rs`](src/cards.rs), [`src/eval.rs`](src/eval.rs) | Game rules, cards, and showdown scoring. |
| [`src/cfr.rs`](src/cfr.rs), [`src/abstraction.rs`](src/abstraction.rs) | Blueprint training and the abstractions used to represent cards and actions. |
| [`src/bot.rs`](src/bot.rs), [`src/search.rs`](src/search.rs), [`src/river.rs`](src/river.rs) | Policy execution and postflop solving. |
| [`src/table.rs`](src/table.rs), [`src/aivat.rs`](src/aivat.rs), [`src/benchmark.rs`](src/benchmark.rs) | Simulation, variance reduction, and benchmark replay. |
| [`src/main.rs`](src/main.rs) | CLI definitions and command wiring. |

## Reproducibility

Record the commit, player count, stack size, abstraction settings, training seed, and evaluation seed when comparing runs. Training costs grow with the number of players, abstraction settings, and traversal budget. Generate blueprint and checkpoint files locally, and supply any replay dataset separately. Git ignores default checkpoint files and generated run logs.

The Cargo package metadata declares the MIT license. See [`Cargo.toml`](Cargo.toml).
