// Raper (PA 2013, runda 5A) — Aliens trick (WQS binary search) + zachłan z "żalem".
// Złożoność: O(n log n log V).
#include <bits/stdc++.h>
using namespace std;
using ll = long long;

int n, k;
vector<ll> A, B;

// Każda para (tłoczenie i, brokat j, i <= j) kosztuje A[i] + B[j] - lam.
// Minimalizujemy sumę po DOWOLNEJ liczbie par (bez ograniczenia k).
// Zwraca {minimalny koszt, maksymalna liczba par wśród rozwiązań optymalnych}.
pair<ll, int> relaxed(ll lam) {
    // (wartość, typ): typ 0 = świeże A (nowa para, +1 do licznika),
    //                 typ 1 = "żal" -B[j] (podmiana brokatu w istniejącej parze, +0).
    // Przy remisie wartości preferujemy typ 0 => maksymalizujemy liczbę par.
    priority_queue<pair<ll, int>, vector<pair<ll, int>>, greater<>> pq;
    ll cost = 0;
    int cnt = 0;
    for (int j = 0; j < n; j++) {
        pq.push({A[j] - lam, 0});  // dzień j można tłoczyć i pokryć tego samego dnia
        auto [t, type] = pq.top();
        if (t + B[j] <= 0) {
            pq.pop();
            cost += t + B[j];
            if (type == 0) cnt++;
            pq.push({-B[j], 1});  // później możemy "oddać" B[j] i wziąć tańsze B
        }
    }
    return {cost, cnt};
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    cin >> n >> k;
    A.resize(n);
    B.resize(n);
    for (auto &x : A) cin >> x;
    for (auto &x : B) cin >> x;

    // Szukamy najmniejszej kary lam, przy której opłaca się wziąć >= k par.
    ll lo = 0, hi = 2 * 1000000000LL + 2;
    while (lo < hi) {
        ll mid = lo + (hi - lo) / 2;
        if (relaxed(mid).second >= k) hi = mid;
        else lo = mid + 1;
    }
    auto [cost, cnt] = relaxed(lo);
    cout << cost + lo * (ll)k << "\n";
}
