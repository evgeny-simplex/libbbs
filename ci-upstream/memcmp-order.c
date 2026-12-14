#include <stdio.h>
#include <string.h>
#include "bbs.h"

int main(void) {
	unsigned char a[1] = {0x80}, b[1] = {0x01};
	int (*volatile cmp)(const void *, const void *, size_t) = memcmp;
	int order = cmp(a, b, sizeof(a));
	bbs_secret_key sk;
	bbs_public_key pk;
	int keygen = bbs_keygen_full(bbs_sha256_ciphersuite, sk, pk);
	printf("memcmp({0x80}, {0x01}, 1) = %d, bbs_keygen_full = %d\n", order, keygen);
	return order > 0 && keygen == BBS_OK ? 0 : 1;
}
