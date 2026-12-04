"""Raper (PA 2013, runda 5A) — Aliens trick + zachłan z "żalem" na kopcu.

Ta sama idea co solutions/cpp/solution.cpp. W Pythonie dla n ~ 5*10^5
będzie za wolno na limity olimpijskie — to wersja do nauki.
"""
import heapq
import sys


def relaxed(a, b, lam):
    """Min. suma (A[i] + B[j] - lam) po dowolnej liczbie par i <= j.

    Zwraca (koszt, maksymalna liczba par wśród rozwiązań optymalnych).
    Elementy kopca: (wartość, typ), typ 0 = świeże A (+1 para),
    typ 1 = "żal" -B[j] (podmiana brokatu, liczba par bez zmian).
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
