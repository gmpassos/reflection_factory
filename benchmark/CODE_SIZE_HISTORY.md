# Code size history

Results of [`code_size.dart`](code_size.dart), newest first. Each entry is
the `--markdown` output of a run, pasted as printed, with a short note on
what it measures. Sizes are only comparable between entries with the same
Dart SDK. See [README.md](README.md#code_sizedart).

A commit marked `(modified)` was run from a working tree with uncommitted
changes on top of that commit.

## Entries

### 2026-12-16 — a7a729a (modified)

- **Dart:** 3.14.0
- **Classes:** 40

| Target | Fixed (runtime) | Per class | Total, 40 classes |
|---|--:|--:|--:|
| native | 817.6 KB | 25.5 KB | 1811.5 KB |
| JS | 247.2 KB | 7.6 KB | 543.9 KB |
| Wasm | 222.4 KB | 6.2 KB | 464.5 KB |

Baseline: v2.14.1 (`a7a729a`; the modification is only the new benchmark).
