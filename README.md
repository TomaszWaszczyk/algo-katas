# algo-katas

Zadania algorytmiczne (Potyczki Algorytmiczne, OI, Codeforces…) rozwiązywane
w kilku językach, każde z tutorialem i testami.

## Struktura

```
katas/
  <źródło><rok>-<nazwa>/          np. pa2013-raper
    README.md                     tutorial: treść, obserwacje, rozwiązanie, złożoność
    gen.py                        generator losowych testów (dla stress testów)
    tests/
      *.in / *.out                testy wspólne dla wszystkich języków
    solutions/
      cpp/solution.cpp            jedno rozwiązanie na język…
      cpp/brute.cpp               …i opcjonalnie wolny, pewny brute
      python/solution.py
      go/solution.go
      rust/solution.rs
      …
templates/kata/                   szablon nowego kata
scripts/
  new-kata.sh                     nowe kata z szablonu
  test.sh                         testy przykładowe (wszystkie kata / języki)
  stress.sh                       losowe porównanie rozwiązania z brute
  lang.sh                         jak zbudować i uruchomić dany język
```

Wszystkie rozwiązania czytają ze **stdin** i piszą na **stdout**, więc te same
testy działają dla każdego języka. Język rozpoznawany jest po rozszerzeniu
pliku `solution.*`. Obsługiwane: C++, C, Python, Go, Rust, JavaScript,
TypeScript, Java (klasa `Main`). Nowy język dodajesz jedną gałęzią `case`
w `scripts/lang.sh`.

## Użycie

```bash
scripts/new-kata.sh oi2020-cukierki cpp python go   # nowe kata
scripts/test.sh                                     # wszystko
scripts/test.sh katas/pa2013-raper python           # jedno kata, jeden język
scripts/stress.sh katas/pa2013-raper cpp 2000       # stress test vs brute
```

## Kata

| Kata | Temat | Języki |
|------|-------|--------|
| [PA 2013 — Raper](katas/pa2013-raper/) | zachłan z żalem, Aliens trick | C++, Python |
