# Raper (Potyczki Algorytmiczne 2013, round 5, division A)

**Source:** [statement on Szkopuł](https://szkopul.edu.pl/problemset/problem/2Q4wc5jhMb-fzBtvv15yxBkk/site/?key=statement) ·
[video editorial "Raper" (5A)](https://www.youtube.com/watch?v=EAiomO9iXfk) (in Polish)
**Tags:** regret greedy, convexity, Aliens trick / WQS binary search, min-cost flow
**Status:** done (C++, Python), verified by stress test

> This tutorial is based on the problem statement and well-known techniques.
> The video may take a different route (e.g. a segment tree, see section 7),
> so it is worth watching it alongside this text.

---

## Treść zadania (oryginał po polsku)

> Streszczenie. Pełna, oryginalna treść:
> [Szkopuł — Raper [A] (rap)](https://szkopul.edu.pl/problemset/problem/2Q4wc5jhMb-fzBtvv15yxBkk/site/?key=statement).

Bitbot, znany bajtocki raper, wydaje specjalną edycję albumu „Bajty z głośnika”
na płytach winylowych pokrytych brokatem. Tłocznia płyt i firma brokatowa
przyjmą zlecenie, ale każda z nich obsłuży najwyżej **jedną płytę dziennie**.
Płytę trzeba najpierw wytłoczyć, a potem pokryć brokatem. Oba etapy mogą
odbyć się tego samego dnia. Wytłoczone, a jeszcze niepokryte płyty można
przechowywać dowolnie długo za darmo.

Bitbot zna cenniki obu firm na najbliższe `n` dni. Pomóż mu wybrać dni
tłoczenia i pokrywania tak, by wyprodukować `k` płyt jak najtaniej.

**Wejście:** w pierwszym wierszu liczby `n` i `k`. W drugim `n` dodatnich
liczb całkowitych: koszty tłoczenia w kolejnych dniach. W trzecim `n`
dodatnich liczb całkowitych: koszty pokrycia brokatem w kolejnych dniach.

**Wyjście:** jedna liczba całkowita, minimalny łączny koszt.

**Przykład:**

```
8 4
3 8 7 9 9 4 6 8
2 5 9 4 3 8 9 1
```

Wynik: `32`. Płyty tłoczymy w dniach 1, 2, 3, 6, a pokrywamy w dniach
1, 4, 5, 8: 5 + 12 + 10 + 5 = 32.

---

## 1. The problem in short

There are `n` days. On day `i` pressing a record costs `A[i]` and glittering
a record costs `B[i]`. Each company handles at most **one record per day**.
A record must be pressed before it is glittered (same day is fine), and
pressed records can wait in storage for free.

Produce `k` records as cheaply as possible.

Formally: choose `k` pairs `(i, j)` with `i ≤ j`. Every day can be used at
most once as an `i` and at most once as a `j`. Minimise `Σ A[i] + B[j]`.

Example (`n = 8, k = 4`):

```
day: 1 2 3 4 5 6 7 8
A:   3 8 7 9 9 4 6 8
B:   2 5 9 4 3 8 9 1
```

The optimum is **32**: pairs (1,1), (2,4), (3,5), (6,8), i.e. 5 + 12 + 10 + 5.

Constraints (PA 2013): `n` up to about 5·10⁵, costs up to 10⁹. The exact
bounds are images on the statement page, so treat these as approximate.
The answer does not fit in a 32-bit `int`, so use `long long`.

---

## 2. First observation: it's brackets

Write each chosen pressing day as `(` and each chosen glitter day as `)`,
in day order (within one day, `(` comes before `)`).

The chosen days can be paired up if and only if **every prefix** has at
least as many `(` as `)`. That is the usual balanced-brackets condition.
We don't need to remember *which* record goes with which, only how many
records are in storage.

This gives a DP directly.

---

## 3. Brute force: DP in O(n·k²)

`dp[o][c]` is the minimum cost with `o` records pressed but not glittered,
and `c` records finished. On each day:

1. we may press a record: `o → o+1`, cost `A[i]`,
2. then we may glitter one: `o → o-1`, `c → c+1`, cost `B[i]`.

The answer is `dp[0][k]`. Code: [`solutions/cpp/brute.cpp`](solutions/cpp/brute.cpp).

Slow, but **certainly correct**. It is the reference for checking the fast
solution (`scripts/stress.sh`).

---

## 4. Intermediate step: forget about `k`

The hard part is "exactly `k` pairs". First solve an easier version: each
pair gets a bonus `λ`, so it costs `A[i] + B[j] − λ`, and we take **any
number** of pairs to make the sum as small as possible.

A regret greedy on a heap solves this:

```
for j = 1..n:
    push (A[j] − λ) onto the heap          // day j can press
    t = heap minimum
    if t + B[j] ≤ 0:                        // glittering on day j pays off
        pop t, cost += t + B[j]
        push (−B[j]) onto the heap          // "regret": we may give B[j] back later
```

Why push `−B[j]`? If on a later day `j' > j` we pop `−B[j]`, the gain is
`B[j'] − B[j]`. That means the record glittered on day `j` is glittered on
day `j'` instead. The greedy can **undo** an earlier decision when a better
option shows up. Without this element the greedy would be wrong.

Counting pairs needs care:
- popping a fresh `A[i] − λ` creates a **new pair** (`cnt += 1`),
- popping `−B[j]` only **swaps the glitter day** (`cnt` unchanged).

So the heap stores `(value, type)` pairs.

This is the classic trick from "buy low, sell high" (Codeforces 865D
*Buy Low Sell High*). Formally it simulates min-cost flow: popping `−B[j]`
corresponds to pushing flow along a residual (back) edge.

---

## 5. Convexity

Let `f(k)` be the answer for `k` records. For the example (from the brute):

| k    | 0 | 1 | 2  | 3  | 4  | 5  | 6  | 7  | 8  |
|------|---|---|----|----|----|----|----|----|----|
| f(k) | 0 | 4 | 10 | 20 | 32 | 46 | 60 | 77 | 95 |
| Δ    |   | 4 | 6  | 10 | 12 | 14 | 14 | 17 | 18 |

The increments `Δ` never decrease, so `f` is **convex**: each extra record
costs at least as much as the previous one. This is no accident. The
problem is a min-cost flow (source → day `i` with cost `A[i]`, day `i` →
day `i+1` for free, day `j` → sink with cost `B[j]`), and the cost of a
flow of size `k` is always convex in `k`. Successive augmenting paths get
more expensive.

---

## 6. Aliens trick (WQS binary search)

Section 4 lets us compute

```
g(λ) = min over m  [ f(m) − λ·m ]
```

together with an `m` that attains the minimum. Geometrically: lay a line
with slope `λ` against the graph of `f` and see where it touches.

Because `f` is convex, the larger `λ` is, the further right the touching
point. So:

1. binary search for the **smallest** `λ` for which the greedy takes `≥ k`
   pairs (on ties, counting the **maximum** possible number of pairs),
2. for that `λ` the line also touches the graph at `k`, so
   **`f(k) = g(λ) + λ·k`**.

Ties matter. When several consecutive `Δ` are equal (in the example
`Δ₅ = Δ₆ = 14`), for `λ = 14` the line touches the whole segment
`m ∈ [4, 6]`. The greedy must then always return the same end of that
segment. Here it is the right end: the condition is `t + B[j] ≤ 0` (not
`< 0`), and on equal values the heap prefers a fresh `A` over a regret.
Then `g(λ) + λ·k` is correct for every `k` in the segment, even if the
greedy took more pairs.

We search `λ` over `[0, 2·10⁹ + 2]`. A pair never costs more than
`2·10⁹`, so at the upper bound the greedy takes all `n` pairs.

**Complexity:** `O(n log n · log V)`, where `V ≈ 2·10⁹`. For `n = 5·10⁵`
the C++ version runs in about 1.1 s (local measurement).

Code: [`solutions/cpp/solution.cpp`](solutions/cpp/solution.cpp),
[`solutions/python/solution.py`](solutions/python/solution.py).

---

## 7. Another approach: segment tree in O(k log n)

From [Claris's blog (PA 2013 solutions)](https://www.cnblogs.com/clrs97/p/15765238.html):
go back to brackets and take, `k` times, the cheapest pair that keeps the
sequence balanced.

- Let `s[x]` be the prefix sum of the brackets (`(` = +1, `)` = −1).
- A pair `(` at `i`, `)` at `j ≥ i` adds `+1` to `s` on `[i, j−1]`. Always allowed.
- A pair `)` at `j`, `(` at `i > j` adds `−1` on `[j, i−1]`. Allowed only
  if `min s` on that range is `> 0`. This is exactly the "undo" move.
- A segment tree with lazy propagation keeps, per node, the best candidate
  pairs of both kinds and the minimum of `s`.

Asymptotically faster, but much harder to write. A good next exercise.

---

## 8. How to practise

1. Write the brute (section 3) and compare it with the table in section 5.
2. Write the greedy from section 4 for a fixed `λ`. Check by hand on the
   example with `λ = 13`: you should get 4 pairs.
3. Add the binary search over `λ` (section 6) and run the stress test.
4. Rewrite the solution in another language under `solutions/<lang>/solution.*`.
5. Bonus: the segment-tree version (section 7).

```bash
scripts/test.sh katas/pa2013-raper            # sample tests, all languages
scripts/stress.sh katas/pa2013-raper cpp 2000 # compare against brute
scripts/stress.sh katas/pa2013-raper python 300
```

## Solutions

| Language | File | Notes |
|----------|------|-------|
| C++    | [`solutions/cpp/solution.cpp`](solutions/cpp/solution.cpp) | Aliens + heap, ~1.1 s for n = 5·10⁵ |
| C++    | [`solutions/cpp/brute.cpp`](solutions/cpp/brute.cpp) | DP O(n·k²), reference for stress tests |
| Python | [`solutions/python/solution.py`](solutions/python/solution.py) | same idea; too slow for max tests |
