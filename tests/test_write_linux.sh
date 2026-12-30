#!/usr/bin/env bash
# Exercise the actual writer with a short write, a hard error and a full write.
set -eu
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cc -I"$here/../linux" -x c -o "$tmp/check" - <<'C'
#include <unistd.h>
static int calls;
static ssize_t result;
static ssize_t simulate(int fd, const void *data, size_t len) {
    ++calls;
    return result;
}
#define write simulate
#define main writer
#include "mxswitch-write.c"
#undef main
int main(void) {
    char *args[] = {"writer", "11ff0a1a01000000000000000000000000000000", NULL};
    for (result = -1; result <= 20; ++result) {
        calls = 0;
        if (writer(2, args) != (result == 20 ? 0 : 1) || calls != 1) return 1;
    }
    return 0;
}
C
"$tmp/check"
echo "Single-write checks passed"
