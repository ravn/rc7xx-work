# Partner (RC750/SW1500) display er Intel 82730 — IKKE 6845 (RETTELSE 2026-12-16)

**Varigt faktanode. Lest 2026-12-16 i anledning af hardware-RE-planen
(`tasks/rc75x-ccpm/plan-partner-hardware-re-2026-12-16.md`).**

## Korrektionen

Partner-maskinens CRT-controller er **Intel 82730** (text processor), præcis som
Piccoline/RC759. Påstande om "6845" i Partner-dokumentationen er **forkerte**
og stammer fra en usikker antagelse, ikke kilde-læsning.

Evidens (alt *known*, verificeret 2026-12-16):

- Partner Guide v3 (jun 1986, `rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.txt`):
  §4.1 linje 1384 "The CRT controller is built around an Intel 82730 text
  processor"; **nul hits på "6845"** i hele 284-sidet teksten.
- §4.1.1: INT-28h AL=21h returnerer 82730-kommandoblokadresse i ES:SI.
- §4.1.2: 32 KB pixel-memory i `F000:0000`; display-ord bits 0-9 = tegnadresse,
  10-14 = palette, 15 = stream-kommando; tegnbredde 7-15 px, højde op til 14 linjer.
- MAME rc750-driver (committed master): `map(0xf0000,0xf7fff).ram().share("pixmem")`
  — 32 KB, matcher 82730-framebuffer-modellen.

## Font-fakta (Partner)

- **9×14 px** (DK914), 32 B pr. glyph (14 rækker × 2 B, MSB-justerede ord,
  bit15 = venstre pixel); glyph C ligger @ `0xF0000 + C*32`.
- Fonten loades af **boot-ROM'et under POST** (ROM-offset 0x1CE2, køres @F9CE2,
  efter RAM-test; MAME-commit 13263fd3f8d) — **XIOS indeholder INGEN font-data**
  (strukturel scan af v1.0-oraklet 2026-12-16: kun 8086-kode i high-bit-runs;
  påstanden "67 strenge = 6845-glyph-data" var forkert — dem er kode).
- XIOS' rolle: define_font fn 52 (runtime, 4 banks, RcFont).
- Piccoline er 7×10 (DK710) fra font-ROM — @ravn 2026-12-16: "rc750 fontene har
  flere pixels end rc759 fontene". Fælles-kilden forudsiger allerede begge:
  `crtdata.asm` `crt_geom_lpr` ("10 eller 14") + `crt_geom_stride_w` ("100h/160h").

## Fejlenes oprindelse (lærdommen)

En *gætning* i `screen_architecture_piccoline_vs_partner.md:153` ("diskret
video-controller + de øverste 24 KB",.fejlagtigt mærket *[kendt]*) fik en
efterfølger-kæde: `hardware_map.md:23`, multiversion-planen §3, PROGRESS
#24/#25, `xios.inc:18/31`. Lektionen: "diskret controller" + "24 KB" var en
usikker antagelse fra før Partner-Guide-læsningen — Guiden §4.1.2 siger 32 KB
pixel-memory i F000:0000, og controlleren er 82730. Mærk *[kendt]* kun efter
kildesitat.

Rettet 2026-12-16: multiversion-planen (6 [RETTELSE]-nota'er), hardware-RE-planen.
Tilbage stoende (pre-work, plan §8): hardware_map.md:23,
screen_architecture-doc'en (korrektionsbanner), xios.inc:18/31, PROGRESS #24/#25.

## Assets

- **MAME rc750 = dynamisk orakel** for Partner-hardware-RE (WP i hardware-RE-planen):
  bootROM mangler i prod-version (ROD398/399 = diagnostic V.4.3), men boot fra
  SW1500_2.0.imd virker (drive A; drive B fejler #49). Port-kortlægning i
  `project_rc750_partner_boot_bringup.md`.
- Partner sys_type-værdi i autoconf-blokken (0000:0050) er **ukendt** — skal
  aflæses i kørende MAME (WP0); Piccoline = 0x50, variant 0x20 (`xios.inc:165-166`).
- Orakler: `scratch/rc759-xios/partner-xios/` (v1.0 29184 B sha 4abd0f51544c +
  r2.1/r2.2/r3.2/r3.3 + 30002783≡r3.3 + r3.3-D2 ccpm.sys).