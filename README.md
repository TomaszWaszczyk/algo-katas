# algo-katas

Algorithmic problems (Potyczki Algorytmiczne, Polish OI, Codeforces…) solved
in several languages, each with a tutorial and tests. Problem statements stay
in their original language; everything else is in English.

## Layout

```
katas/
  <source><year>-<name>/          e.g. pa2013-raper
    README.md                     statement (original language) + tutorial
    gen.py                        random test generator (for stress tests)
    tests/
      *.in / *.out                tests shared by all languages
    solutions/
      cpp/solution.cpp            one solution per language…
      cpp/brute.cpp               …plus an optional slow, trusted brute
      python/solution.py
      go/solution.go
      rust/solution.rs
      …
templates/kata/                   template for a new kata
scripts/
  new-kata.sh                     new kata from the template
  test.sh                         sample tests (all katas / languages)
  stress.sh                       random comparison of a solution against brute
  lang.sh                         how to build and run each language
```

Every solution reads **stdin** and writes **stdout**, so the same tests work
for every language. The language is detected from the `solution.*` file
extension. Supported: C++, C, Python, Go, Rust, JavaScript, TypeScript, Java
(class `Main`). To add a language, add one `case` branch in `scripts/lang.sh`.

## Usage

```bash
scripts/new-kata.sh oi2020-candies cpp python go    # new kata
scripts/test.sh                                     # everything
scripts/test.sh katas/pa2013-raper python           # one kata, one language
scripts/stress.sh katas/pa2013-raper cpp 2000       # stress test vs brute
```

## Katas

| Kata | Topic | Languages |
|------|-------|-----------|
| [PA 2013 — Raper](katas/pa2013-raper/) | regret greedy, Aliens trick | C++, Python |
