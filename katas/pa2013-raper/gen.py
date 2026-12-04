"""Generator losowych testów: python3 gen.py SEED [MAXN] [MAXV]"""
import random
import sys

seed = int(sys.argv[1])
maxn = int(sys.argv[2]) if len(sys.argv) > 2 else 10
maxv = int(sys.argv[3]) if len(sys.argv) > 3 else 10
random.seed(seed)
n = random.randint(1, maxn)
k = random.randint(0, n)
print(n, k)
print(*[random.randint(1, maxv) for _ in range(n)])
print(*[random.randint(1, maxv) for _ in range(n)])
