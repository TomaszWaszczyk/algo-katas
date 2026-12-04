#!/usr/bin/env bash
# Wspólna logika: jak skompilować i uruchomić plik rozwiązania w danym języku.
# Użycie (source): build_solution PLIK KATALOG_BUILD  -> wypisuje polecenie uruchomienia
# Nowy język = nowa gałąź w case poniżej.

build_solution() {
    local src=$1 out=$2 name
    name=$(basename "${src%.*}")
    case "$src" in
        *.cpp)
            g++ -O2 -std=c++17 -o "$out/$name" "$src" >&2
            echo "$out/$name" ;;
        *.c)
            gcc -O2 -std=c11 -o "$out/$name" "$src" -lm >&2
            echo "$out/$name" ;;
        *.py)
            echo "python3 $src" ;;
        *.go)
            go build -o "$out/$name" "$src" >&2
            echo "$out/$name" ;;
        *.rs)
            rustc -O --edition 2021 -o "$out/$name" "$src" >&2
            echo "$out/$name" ;;
        *.js|*.mjs)
            echo "node $src" ;;
        *.ts)
            echo "node --experimental-strip-types $src" ;;
        *.java)
            mkdir -p "$out/$name.java.d"
            javac -d "$out/$name.java.d" "$src" >&2
            echo "java -cp $out/$name.java.d Main" ;;
        *)
            echo "nieobsługiwane rozszerzenie: $src" >&2
            return 1 ;;
    esac
}
