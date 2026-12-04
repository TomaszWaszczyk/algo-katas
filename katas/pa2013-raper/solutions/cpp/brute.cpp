// Raper (PA 2013, runda 5A) — rozwiązanie wzorcowe-brutalne, O(n * k^2).
// dp[o][c] = minimalny koszt, gdy mamy o płyt wytłoczonych, ale jeszcze
// nie pokrytych brokatem, oraz c płyt gotowych.
#include <bits/stdc++.h>
using namespace std;
using ll = long long;

int main() {
    int n, k;
    ios::sync_with_stdio(false);
    cin.tie(nullptr);
    cin >> n >> k;
    vector<ll> A(n), B(n);
    for (auto &x : A) cin >> x;
    for (auto &x : B) cin >> x;

    const ll INF = LLONG_MAX / 4;
    vector<vector<ll>> dp(k + 1, vector<ll>(k + 1, INF));
    dp[0][0] = 0;
    for (int i = 0; i < n; i++) {
        // krok 1: tłocznia (opcjonalnie)
        auto p = dp;
        for (int o = 0; o < k; o++)
            for (int c = 0; o + c < k; c++)
                if (dp[o][c] < INF) p[o + 1][c] = min(p[o + 1][c], dp[o][c] + A[i]);
        // krok 2: brokat (opcjonalnie) — wymaga płyty w magazynie
        auto g = p;
        for (int o = 1; o <= k; o++)
            for (int c = 0; o + c <= k; c++)
                if (p[o][c] < INF) g[o - 1][c + 1] = min(g[o - 1][c + 1], p[o][c] + B[i]);
        dp = move(g);
    }
    cout << dp[0][k] << "\n";
}
