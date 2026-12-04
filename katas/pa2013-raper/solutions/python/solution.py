"""Raper (PA 2013, round 5A) — Aliens trick + regret greedy on a heap.

Same idea as solutions/cpp/solution.cpp. In Python it is too slow for
n ~ 5*10^5 under contest limits — this version is for learning.
"""
import heapq
import sys


def relaxed(a, b, lam):
    """Min. sum of (A[i] + B[j] - lam) over any number of pairs i <= j.

    Returns (cost, maximum pair count among optimal solutions).
    Heap items: (value, type), type 0 = fresh A (+1 pair),
    type 1 = "regret" -B[j] (glitter-day swap, pair count unchanged).
    """
    heap = []
    cost = 0
    cnt = 0
    for x, y in zip(a, b):
        heapq.heappush(heap, (x - lam, 0))
        t, typ = heap[0]
        if t + y <= 0:
            heapq.heapreplace(heap, (-y, 1))
            cost += t + y
            if typ == 0:
                cnt += 1
    return cost, cnt


def main():
    data = sys.stdin.buffer.read().split()
    n, k = int(data[0]), int(data[1])
    a = list(map(int, data[2:2 + n]))
    b = list(map(int, data[2 + n:2 + 2 * n]))

    lo, hi = 0, 2 * 10**9 + 2
    while lo < hi:
        mid = (lo + hi) // 2
        if relaxed(a, b, mid)[1] >= k:
            hi = mid
        else:
            lo = mid + 1
    cost, _ = relaxed(a, b, lo)
    print(cost + lo * k)


if __name__ == "__main__":
    main()
