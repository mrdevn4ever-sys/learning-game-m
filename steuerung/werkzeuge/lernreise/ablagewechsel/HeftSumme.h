#ifndef CHNOBEL_PRUEFSUMME_H
#define CHNOBEL_PRUEFSUMME_H
#include <stddef.h>
#if __has_include(<openssl/sha.h>)
#include <openssl/sha.h>
#else
// Öffentliches Einmal-API der Systembibliothek libcrypto.so.3 im Linux-Prüfcontainer.
extern unsigned char *SHA256(const unsigned char *, size_t, unsigned char *);
#endif

static inline int heft_digest(const unsigned char *quelle, size_t laenge, unsigned char *ziel) {
    return SHA256(quelle, laenge, ziel) == ziel;
}
#endif
