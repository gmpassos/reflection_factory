# Code size history

Results of [`code_size.dart`](code_size.dart), newest first. Each entry is
the `--markdown` output of a run, pasted as printed, with a short note on
what it measures. Sizes are only comparable between entries with the same
Dart SDK. See [README.md](README.md#code_sizedart).

A commit marked `(modified)` was run from a working tree with uncommitted
changes on top of that commit.

## Entries

### 2026-12-17 — 614f839

- **Dart:** 3.14.0
- **Classes:** 40

| Target | Fixed (runtime) | Per class | Total, 40 classes |
|---|--:|--:|--:|
| native | 721.4 KB | 13.2 KB | 1234.4 KB |
| JS | 212.4 KB | 4.5 KB | 387.2 KB |
| Wasm | 168.2 KB | 3.2 KB | 294.9 KB |

2.15.0, against the baseline below: total −31.9% native, −28.8% JS, −36.5%
Wasm; per class −48%, −41%, −48%. Measured step by step: the lookups and
caches moved into `ClassReflection` (with one base class per library instead
of a mixin application per class) took the per class cost to 17.3 / 6.7 /
5.7 KB; one getter/setter `switch` per class instead of four closures per
field, to 13.2 / 4.5 / 3.3 KB; the small default MIME table took the fixed
cost from 801.6 / 246.4 / 220.0 KB to 721.4 / 212.4 / 168.2 KB.

### 2026-12-16 — a7a729a (modified)

- **Dart:** 3.14.0
- **Classes:** 40

| Target | Fixed (runtime) | Per class | Total, 40 classes |
|---|--:|--:|--:|
| native | 817.6 KB | 25.5 KB | 1811.5 KB |
| JS | 247.2 KB | 7.6 KB | 543.9 KB |
| Wasm | 222.4 KB | 6.2 KB | 464.5 KB |

Baseline: v2.14.1 (`a7a729a`; the modification is only the new benchmark).
