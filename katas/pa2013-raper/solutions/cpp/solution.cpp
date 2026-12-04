// Raper (PA 2013, round 5A) — Aliens trick (WQS binary search) + regret greedy.
// Complexity: O(n log n log V).
#include <bits/stdc++.h>
using namespace std;
using ll = long long;

int n, k;
vector<ll> A, B;

// Every pair (press day i, glitter day j, i <= j) costs A[i] + B[j] - lam.
// Minimise the sum over ANY number of pairs (no k constraint).
// Returns {minimum cost, maximum pair count among optimal solutions}.
pair<ll, int> relaxed(ll lam) {
    // (value, type): type 0 = fresh A (new pair, count +1),
    //                type 1 = "regret" -B[j] (swap the glitter day of an existing pair, +0).
    // On equal values type 0 wins => we maximise the number of pairs.
    priority_queue<pair<ll, int>, vector<pair<ll, int>>, greater<>> pq;
    ll cost = 0;
    int cnt = 0;
    for (int j = 0; j < n; j++) {
        pq.push({A[j] - lam, 0});  // day j can press and glitter on the same day
        auto [t, type] = pq.top();
        if (t + B[j] <= 0) {
            pq.pop();
            cost += t + B[j];
            if (type == 0) cnt++;
            pq.push({-B[j], 1});  // later we may "give back" B[j] for a cheaper B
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

    // Find the smallest bonus lam for which taking >= k pairs pays off.
    ll lo = 0, hi = 2 * 1000000000LL + 2;
    while (lo < hi) {
        ll mid = lo + (hi - lo) / 2;
        if (relaxed(mid).second >= k) hi = mid;
        else lo = mid + 1;
    }
    auto [cost, cnt] = relaxed(lo);
    cout << cost + lo * (ll)k << "\n";
}
