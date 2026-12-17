# Code size history

Results of [`code_size.dart`](code_size.dart), newest first. Each entry is
the `--markdown` output of a run, pasted as printed, with a short note on
what it measures. Sizes are only comparable between entries with the same
Dart SDK. See [README.md](README.md#code_sizedart).

A commit marked `(modified)` was run from a working tree with uncommitted
changes on top of that commit.

## Entries

### 2026-12-17 — 17fa21c

- **Dart:** 3.14.0
- **Classes:** 40

| Target | Fixed (runtime) | Per class | Total, 40 classes |
|---|--:|--:|--:|
| native | 753.5 KB | 11.5 KB | 1202.3 KB |
| JS | 215.6 KB | 5.4 KB | 425.0 KB |
| Wasm | 172.6 KB | 4.5 KB | 346.8 KB |

2.15.0 as released: a typed getter and setter per field
(`FieldReflection.direct`) instead of the `switch` per class of the entry
below, which made reading a field ~3x slower (see
[HISTORY.md](HISTORY.md)). Against the 2.14.1 baseline: total −33.6%
native, −21.9% JS, −25.3% Wasm; per class −55%, −29%, −27%. (The fixed
native cost measures 32 KB more than the entry below, with 1 class; the
totals with 40 classes are what an app sees.)

On `menu_ici_api` (251 reflected classes, 126 enums) and its web client
`menu_ici_ui`, against 2.14.1: the `backend_server` executable 45,821,472
→ 41,898,048 bytes (−8.6%); `web/main.dart` JS 7,180,113 → 6,739,751
(−6.1%; brotli −3.6%), Wasm 8,210,444 → 7,743,089 (−5.7%; brotli −4.4%).

### 2026-12-17 — 5f5c9d1

- **Dart:** 3.14.0
- **Classes:** 40

| Target | Fixed (runtime) | Per class | Total, 40 classes |
|---|--:|--:|--:|
| native | 721.4 KB | 13.2 KB | 1234.4 KB |
| JS | 215.0 KB | 4.5 KB | 389.9 KB |
| Wasm | 171.9 KB | 3.3 KB | 298.7 KB |

The first design (a `switch` per class), against the 2.14.1 baseline: total −31.9% native,
−28.3% JS, −35.7% Wasm; per class −48%, −41%, −47%. The default MIME table
now detects all of `package:mime`'s formats by their first bytes (review of
#65): +2.6 KB JS, +3.7 KB Wasm, none native (`const` data) since the entry
below.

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
