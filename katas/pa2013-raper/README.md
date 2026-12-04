# Raper (Potyczki Algorytmiczne 2013, runda 5, dywizja A)

**Źródło:** [treść na Szkopule](https://szkopul.edu.pl/problemset/problem/2Q4wc5jhMb-fzBtvv15yxBkk/site/?key=statement) ·
[omówienie wideo „Raper” (5A)](https://www.youtube.com/watch?v=EAiomO9iXfk)
**Tagi:** zachłan z „żalem” (regret greedy), wypukłość, Aliens trick / WQS binary search, przepływy
**Status:** zrobione (C++, Python), sprawdzone stress testem

> Ten tutorial powstał na podstawie treści zadania i znanych technik.
> Wideo może iść inną drogą (np. przez drzewo przedziałowe, zob. sekcję 7),
> więc warto oglądać je z tym tekstem obok.

---

## 1. Zadanie w skrócie

Mamy `n` dni. Dnia `i` tłocznia bierze `A[i]` za wytłoczenie płyty,
a firma od brokatu bierze `B[i]` za pokrycie płyty. Każda firma robi najwyżej
**jedną płytę dziennie**. Płytę trzeba najpierw wytłoczyć, potem pokryć, ale
może to być ten sam dzień. Wytłoczone płyty leżą w magazynie za darmo.

Trzeba zrobić `k` płyt jak najtaniej.

Formalnie: wybierz `k` par `(i, j)`, gdzie `i ≤ j`. Każdy dzień może być
użyty najwyżej raz jako `i` i najwyżej raz jako `j`. Minimalizuj `Σ A[i] + B[j]`.

Przykład (`n = 8, k = 4`):

```
dzień: 1 2 3 4 5 6 7 8
A:     3 8 7 9 9 4 6 8
B:     2 5 9 4 3 8 9 1
```

Optimum to **32**: pary (1,1), (2,4), (3,5), (6,8), czyli 5 + 12 + 10 + 5.

Ograniczenia (PA 2013): `n` do ok. 5·10⁵, koszty do 10⁹. Wynik nie mieści
się w `int`, więc używamy `long long`.

---

## 2. Pierwsza obserwacja: to są nawiasy

Zapisz wybrane tłoczenie jako `(` a wybrany brokat jako `)` i ułóż je w
kolejności dni (w jednym dniu najpierw `(`, potem `)`).

Zbiór wybranych dni da się sparować wtedy i tylko wtedy, gdy na **każdym
prefiksie** liczba `(` jest ≥ liczbie `)`. To zwykły warunek poprawnego
nawiasowania. Nie musimy pamiętać, *która* płyta idzie z którą: liczy się
tylko liczba płyt w magazynie.

Stąd wprost wynika DP.

---

## 3. Brut: DP w O(n·k²)

`dp[o][c]` to minimalny koszt, gdy w magazynie leży `o` płyt bez brokatu,
a `c` płyt jest gotowych. Każdego dnia:

1. możemy wytłoczyć płytę: `o → o+1`, koszt `A[i]`,
2. potem możemy pokryć płytę: `o → o-1`, `c → c+1`, koszt `B[i]`.

Odpowiedź to `dp[0][k]`. Kod: [`solutions/cpp/brute.cpp`](solutions/cpp/brute.cpp).

Wolne, ale **na pewno poprawne**. Służy do sprawdzania szybkiego rozwiązania
(`scripts/stress.sh`).

---

## 4. Krok pośredni: zapomnij o `k`

Najtrudniejsze w zadaniu jest „dokładnie `k` par”. Najpierw rozwiążmy
prostszą wersję: każda para dostaje premię `λ`, czyli kosztuje
`A[i] + B[j] − λ`, a my bierzemy **dowolnie wiele** par, byle suma była
jak najmniejsza.

To rozwiązuje zachłan z „żalem” (*regret greedy*) na kopcu:

```
dla j = 1..n:
    wrzuć (A[j] − λ) do kopca              // dzień j może tłoczyć
    t = minimum kopca
    jeśli t + B[j] ≤ 0:                    // opłaca się użyć brokatu w dniu j
        zdejmij t, koszt += t + B[j]
        wrzuć (−B[j]) do kopca             // „żal”: może później oddamy B[j]
```

Po co wrzucamy `−B[j]`? Jeśli w dniu `j' > j` zdejmiemy z kopca `−B[j]`,
zysk wynosi `B[j'] − B[j]`. To znaczy: płyta, która miała brokat w dniu `j`,
dostaje go w dniu `j'`. Zachłan może więc **cofnąć** wcześniejszą decyzję,
gdy pojawi się lepsza okazja. Bez tego elementu zachłan byłby błędny.

Uwaga na licznik par:
- zdjęcie świeżego `A[i] − λ` tworzy **nową parę** (`cnt += 1`),
- zdjęcie `−B[j]` tylko **podmienia brokat** (`cnt` bez zmian).

Dlatego kopiec trzyma pary `(wartość, typ)`.

To jest klasyczny trik, ten sam co w zadaniu „kup tanio, sprzedaj drogo”
(Codeforces 865D *Buy Low Sell High*). Formalnie to symulacja przepływu o
minimalnym koszcie: zdjęcie `−B[j]` odpowiada puszczeniu przepływu krawędzią
wsteczną.

---

## 5. Wypukłość

Niech `f(k)` będzie odpowiedzią dla `k` płyt. Dla przykładu (brute):

| k    | 0 | 1 | 2  | 3  | 4  | 5  | 6  | 7  | 8  |
|------|---|---|----|----|----|----|----|----|----|
| f(k) | 0 | 4 | 10 | 20 | 32 | 46 | 60 | 77 | 95 |
| Δ    |   | 4 | 6  | 10 | 12 | 14 | 14 | 17 | 18 |

Przyrosty `Δ` rosną, czyli `f` jest **wypukła**: każda kolejna płyta kosztuje
co najmniej tyle, co poprzednia. To nie przypadek. Zadanie jest przepływem
o minimalnym koszcie (źródło → dzień `i` z kosztem `A[i]`, dzień `i` →
dzień `i+1` za darmo, dzień `j` → ujście z kosztem `B[j]`), a koszt
przepływu wielkości `k` zawsze jest wypukły w `k`. Kolejne ścieżki
powiększające są coraz droższe.

---

## 6. Aliens trick (WQS binary search)

Z sekcji 4 umiemy policzyć

```
g(λ) = min po m  [ f(m) − λ·m ]
```

i dostać `m`, które to minimum osiąga. Geometrycznie: przykładamy do wykresu
`f` prostą o nachyleniu `λ` i patrzymy, w którym punkcie go dotyka.

Ponieważ `f` jest wypukła, im większe `λ`, tym dalej w prawo jest punkt
styczności. Zatem:

1. szukamy binarnie **najmniejszego** `λ`, dla którego zachłan bierze `≥ k`
   par (przy remisach liczymy **maksymalną** możliwą liczbę par),
2. dla tego `λ` prosta dotyka wykresu także w punkcie `k`, więc
   **`f(k) = g(λ) + λ·k`**.

Remisy są ważne. Gdy kilka kolejnych `Δ` jest równych (w przykładzie
`Δ₅ = Δ₆ = 14`), dla `λ = 14` prosta dotyka całego odcinka `m ∈ [4, 6]`.
Zachłan musi wtedy konsekwentnie zwracać jeden koniec tego odcinka. U nas
jest to prawy koniec: warunek `t + B[j] ≤ 0` (a nie `< 0`) i przy równej
wartości kopiec woli świeże `A` od „żalu”. Wtedy wzór `g(λ) + λ·k` daje
dobry wynik dla każdego `k` z odcinka, nawet jeśli zachłan wziął więcej par.

`λ` przeszukujemy na `[0, 2·10⁹ + 2]`. Para nigdy nie kosztuje więcej niż
`2·10⁹`, więc dla górnej granicy zachłan bierze wszystkie `n` par.

**Złożoność:** `O(n log n · log V)`, gdzie `V ≈ 2·10⁹`. Dla `n = 5·10⁵`
w C++ to ok. 1,1 s (pomiar lokalny).

Kod: [`solutions/cpp/solution.cpp`](solutions/cpp/solution.cpp),
[`solutions/python/solution.py`](solutions/python/solution.py).

---

## 7. Inne podejście: drzewo przedziałowe w O(k log n)

Opis z [bloga Clarisa (rozwiązania PA 2013)](https://www.cnblogs.com/clrs97/p/15765238.html):
wracamy do nawiasów i `k` razy bierzemy najtańszą parę, która zachowuje
poprawność.

- Niech `s[x]` będzie sumą prefiksową nawiasów (`(` = +1, `)` = −1).
- Para `(` w `i`, `)` w `j ≥ i` dodaje `+1` do `s` na `[i, j−1]`. Zawsze wolno.
- Para `)` w `j`, `(` w `i > j` dodaje `−1` na `[j, i−1]`. Wolno tylko, gdy
  `min s` na tym przedziale jest `> 0`. To jest właśnie „cofanie” decyzji.
- Drzewo przedziałowe z leniwą propagacją trzyma w węzłach najlepsze
  kandydujące pary obu typów i minimum `s`.

Szybsze asymptotycznie, ale dużo trudniejsze do napisania. Dobre jako
kolejne ćwiczenie.

---

## 8. Jak to przećwiczyć

1. Napisz brute (sekcja 3) i porównaj go z wynikami z tabeli w sekcji 5.
2. Napisz zachłan z sekcji 4 dla stałego `λ`. Sprawdź ręcznie na
   przykładzie dla `λ = 13`: powinny wyjść 4 pary.
3. Dodaj wyszukiwanie binarne po `λ` (sekcja 6) i uruchom stress test.
4. Przepisz rozwiązanie w kolejnym języku do `solutions/<język>/solution.*`.
5. Dla chętnych: wersja z drzewem przedziałowym (sekcja 7).

```bash
scripts/test.sh katas/pa2013-raper            # testy przykładowe, wszystkie języki
scripts/stress.sh katas/pa2013-raper cpp 2000 # porównanie z brute
scripts/stress.sh katas/pa2013-raper python 300
```

## Rozwiązania

| Język  | Plik | Uwagi |
|--------|------|-------|
| C++    | [`solutions/cpp/solution.cpp`](solutions/cpp/solution.cpp) | Aliens + kopiec, ok. 1,1 s dla n = 5·10⁵ |
| C++    | [`solutions/cpp/brute.cpp`](solutions/cpp/brute.cpp) | DP O(n·k²), wzorzec do stress testów |
| Python | [`solutions/python/solution.py`](solutions/python/solution.py) | ta sama idea; za wolne dla maksymalnych testów |
