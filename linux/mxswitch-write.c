/* Build once with cc -O2 -o linux/mxswitch-write linux/mxswitch-write.c.
 * stdout is the open hidraw descriptor. Never retry a short report. */
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv) {
    static const char digits[] = "0123456789abcdef";
    unsigned char report[20];
    if (argc != 2) return 2;
    size_t len = strlen(argv[1]);
    if (len != 14 && len != 40) return 2;
    for (size_t i = 0; i < len; i += 2) {
        const char *hi = strchr(digits, argv[1][i]);
        const char *lo = strchr(digits, argv[1][i + 1]);
        if (!hi || !lo) return 2;
        report[i / 2] = (unsigned char)((hi - digits) * 16 + (lo - digits));
    }
    if (report[0] != (len == 14 ? 0x10 : 0x11)) return 2;
    return write(STDOUT_FILENO, report, len / 2) == (ssize_t)(len / 2) ? 0 : 1;
}
