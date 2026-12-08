---
name: feedback_cpm86_wsize_overflow
description: CP/M-86 unzip WSIZE=65536 overflow — 16-bit zcalloc product overflows to 0, slide buffer = NULL, CRC = 0
metadata:
  type: feedback
---

USE_DEFLATE64 defineres automatisk for alle non-SFX builds (unzpriv.h linje 89-90).
Det sætter WSIZE=65536. zcalloc(16384, 4) expanderer til calloc((unsigned)16384, (unsigned)4).

Watcom's calloc (clib/heap/c/calloc.c) beregner produktet som 32-bit:
  chk_size = (unsigned long)n * el_size;   // = 65536 (korrekt)
  el_size = chk_size;                       // size_t=uint16: 65536 → 0 (truncation!)
  #if _M_I86
    if (el_size != chk_size) return NULL;   // 0 != 65536 → eksplicit NULL
  #endif

size_t er 16-bit på _M_I86, så malloc(size_t) kan max anmode om 65535 bytes.
65536 = 2^16 er præcis 1 for meget. Calloc fanger dette med en explicit overflow-guard
og returnerer NULL. Det er IKKE OOM — far-heapen har principielt plads til 64 KB
(segmenteret adresserum), men size_t kan ikke udtrykke 65536 som én allokering.

Resultat: G.area.Slide = NULL → inflate skriver til fysisk adresse 0 og sender NULL
til flush() → crc32() early-returns 0 (NULL buf-check).

**Fix:** `#define WSIZE 0x8000` i cpm86cfg.h (inkluderes ved linje ~508 i unzpriv.h,
FØR `#ifndef WSIZE`-guard ved linje 1028). Dette begrænser deflate-vinduet til 32 KB.
zcalloc(8192, 4) = 32768 bytes — ingen overflow. Alle 16 corner.zip-filer passer -t.

**Diagnose-trail:** rawbuf=0000:0000 i flush() (via type-punning), men rawbuf[0]=0x58
(fysisk adresse 0 indeholdte tilfældigvis 0x58). crc32() trykte "DBG crc32TOP:
buf=0000:0000" — bekræftede NULL far-pointer. Slide-allokering i unzip.c linje 938.

**Vigtigt:** #undef USE_DEFLATE64 virker IKKE i cpm86cfg.h fordi USE_DEFLATE64
allerede er defineret på linje 90, og `#define NO_DEFLATE64` virker heller ikke da
linje 82-91 allerede er evalueret. Eneste løsning: eksplicit `#define WSIZE 0x8000`.

**How to apply:** For enhver 16-bit CP/M-86 Watcom-port af software der bruger
zlib-lignende sliding window: tjek altid om WSIZE ganget med antal chunks passer
i unsigned int (≤ 65535). Overvej `#define WSIZE 0x8000` fra starten.
