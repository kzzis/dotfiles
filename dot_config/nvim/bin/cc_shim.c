/* cc.cmd (バッチファイル) 経由だと
 * tree-sitter.exe -> cmd.exe -> cc.cmd -> cmd.exe -> zig.exe
 * と cmd.exe が二重に挟まり、Windows の匿名パイプ絡みでハングする
 * (mise の shim が起こすのと同じ問題)。
 * cmd.exe を一切経由せず、_spawnv で直接 zig.exe を子プロセスとして起動し、
 * 現在の標準入出力ハンドルをそのまま継承させることでこれを回避する。
 *
 * もう一点、tree-sitter (cc-rs 由来) は Rust/LLVM 形式のターゲット triple
 * (--target=x86_64-pc-windows-msvc のような arch-vendor-os-abi) を渡してくるが、
 * zig のターゲット構文は vendor を持たない arch-os-abi 形式を要求するため
 * そのままでは "UnknownOperatingSystem" で失敗する。vendor 部分
 * (pc / unknown / apple / none) を取り除いてから zig に渡す。
 *
 * さらに msvc ABI は Windows SDK が要る (未インストールだと WindowsSdkNotFound)
 * ので、zig 同梱の mingw-w64 (gnu ABI) に強制する。ただし GCC/Clang の gnu
 * ドライバは既定で DLL のグローバルシンボルをエクスポートしないため、
 * tree_sitter_<lang> が uv_dlsym (GetProcAddress) で見えなくなる。
 * gnu へ書き換えたときは --export-all-symbols を足して回避する。
 */
#include <process.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int is_known_vendor(const char *s) {
    return strcmp(s, "pc") == 0 || strcmp(s, "unknown") == 0 || strcmp(s, "apple") == 0
        || strcmp(s, "none") == 0;
}

/* "x86_64-pc-windows-msvc" -> "x86_64-windows-gnu"
 * 該当しない場合は NULL を返す (呼び出し側で元の文字列をそのまま使う) */
static char *strip_vendor(const char *triple) {
    char *copy = _strdup(triple);
    if (!copy) return NULL;

    char *parts[8];
    int n = 0;
    char *tok = strtok(copy, "-");
    while (tok && n < 8) {
        parts[n++] = tok;
        tok = strtok(NULL, "-");
    }

    if (n != 4 || !is_known_vendor(parts[1])) {
        free(copy);
        return NULL;
    }

    const char *abi = strcmp(parts[3], "msvc") == 0 ? "gnu" : parts[3];

    size_t len = strlen(parts[0]) + strlen(parts[2]) + strlen(abi) + 3;
    char *out = (char *)malloc(len);
    if (out) snprintf(out, len, "%s-%s-%s", parts[0], parts[2], abi);
    free(copy);
    return out;
}

/* "--target=<triple>" だけを書き換えた新しい文字列を返す。対象外なら NULL。 */
static char *rewrite_target_arg(const char *arg) {
    const char *prefix = "--target=";
    size_t plen = strlen(prefix);
    if (strncmp(arg, prefix, plen) != 0) return NULL;

    char *stripped = strip_vendor(arg + plen);
    if (!stripped) return NULL;

    size_t len = plen + strlen(stripped) + 1;
    char *out = (char *)malloc(len);
    if (out) snprintf(out, len, "%s%s", prefix, stripped);
    free(stripped);
    return out;
}

int main(int argc, char **argv) {
    const char *zig = getenv("CC_SHIM_ZIG_EXE");
    if (!zig || !*zig) {
        fprintf(stderr, "cc_shim: CC_SHIM_ZIG_EXE is not set\n");
        return 1;
    }

    int forced_gnu = 0;

    /* argv: [self, <cc args...>] -> newargv: [zig, "cc", <cc args (書き換え済み)...>, 追加分, NULL] */
    int extra = 1; /* --export-all-symbols 用に 1 枠確保 (使わなければ詰める) */
    int newargc = argc + 1 + extra;
    char **newargv = (char **)malloc(sizeof(char *) * (size_t)(newargc + 1));
    char **owned = (char **)calloc((size_t)argc, sizeof(char *)); /* free 対象を控えておく */
    if (!newargv || !owned) return 1;

    newargv[0] = (char *)zig;
    newargv[1] = "cc";
    int pos = 2;
    for (int i = 1; i < argc; i++) {
        char *rewritten = rewrite_target_arg(argv[i]);
        owned[i] = rewritten;
        if (rewritten) forced_gnu = 1;
        newargv[pos++] = rewritten ? rewritten : argv[i];
    }
    if (forced_gnu) newargv[pos++] = "-Wl,--export-all-symbols";
    newargv[pos] = NULL;

    intptr_t rc = _spawnv(_P_WAIT, zig, newargv);

    for (int i = 1; i < argc; i++) free(owned[i]);
    free(owned);
    free(newargv);

    if (rc < 0) {
        perror("cc_shim: _spawnv failed");
        return 1;
    }
    return (int)rc;
}
