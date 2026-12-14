#!/bin/sh
set -eu

CC=${CC:-cc}
AR=${AR:-ar}
DEFS=${DEFS:-}
OUT=${OUT:-out}
BLST=${BLST:-blst}

if [ ! -d "$BLST" ]; then
	git clone -q https://github.com/supranational/blst.git "$BLST"
	git -C "$BLST" checkout -q "$BLST_COMMIT"
fi

CFLAGS="-std=gnu2x -O2 -fPIC -D__BLST_PORTABLE__ $DEFS -I$BLST/bindings -I$BLST/src -Iinclude -Isrc"

mkdir -p "$OUT/lib"
for src in src/bbs.c src/bbs_ciphersuites.c src/bbs_util.c src/compat-string.c src/sha256.c src/shake256.c \
	"$BLST/src/server.c" "$BLST/build/assembly.S"; do
	$CC $CFLAGS -c "$src" -o "$OUT/lib/$(basename "$src").o"
done
rm -f "$OUT/libbbs.a"
$AR rcs "$OUT/libbbs.a" "$OUT"/lib/*.o
if [ -n "${SHARED:-}" ]; then
	$CC -shared -o "$OUT/libbbs$SHARED" "$OUT"/lib/*.o ${LIBS:-}
fi
