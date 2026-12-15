# Plan: Fuld hardware-RE for Partner (RC750/SW1500)

Dato: 2026-12-16. Status: forslag (skrevet på @ravn's ordre: "jeg vil gerne have en plan for fuld hardware-re. Du kan bruge mame til at forstå hardwareforskellene").
Arbejdsområde: `tasks/rc75x-ccpm/` (XIOS-kilden `rc/rc759/xios/`), MAME-driveren `mame/src/mame/regnecentralen/rc750.cpp`.
Relateret: `plan-xios-multiversion-2026-12-15.md` §3 (Partner-integrationsforsøg + maskin-akse `MACHINE`), `PROGRESS.md` #23-#26.

---

## 0. Mission og succeskriterier

1. **Byte-identisk Partner XIOS v1.0** via den fælles kilde med `MACHINE=1`:
   orakel `scratch/rc759-xios/partner-xios/partner_v2.0-30009620_xios.con`
   (29.184 B, sha256 `4abd0f51544c...`, banner "RC750 XIOS Version 1.0 April 1984";
   kilde: Bits:30009620 = SW1500 CCP/M-86 2.0-systemdisk).
2. Derefter **versions-stigen** r2.1 -> r2.2 -> r3.2 -> r3.3 (orakler findes allerede i
   `scratch/rc759-xios/partner-xios/`), samme metode.
3. **Runtime-orakel:** MAME rc750 booter `SW1500_2.0.imd` med genbygget XIOS
   (menu + DIR + korrekt display). IMD'er er skrivbare i denne MAME-build, så XIOS kan
   swappes ind i en kopi af afbildningen.
4. **Piccoline-regressions-gaten grøn** hele vejen (`build_uasm.sh`, 7 orakler byte-identiske).

**Hvorfor v1.0 som første identitets-mål — revisiteret 2026-12-16.** @ravn:
"det behøver ikke være 1.0 først, det var bare mit gæt på det der var nemmest."
Præmissen holder: "ældste = nemmest" er *ikke* grunden. Scope-insighten (plan §3)
viste, at den dominerende omkostning — hardware-driver-RE — er **version-uafhængig**
(samme maskine på tværs af v1.0 -> r3.3), så valget af første identitets-mål påvirker
kun det billige logik-lag, ikke hovedparten af arbejdet. v1.0-for-sig standser dog af
tre mere konkrete grunde:

1. **Skelet-match [verificeret, PROGRESS #25]:** v1.0's entry-header @`0x0C80` matcher
   kildens eksisterende `IF NOT HAS_CCPM31`-gren (xt_xpcns=0 / xt_nvcns=4 / xt_nccbs=6,
   dispatch `jmp +0x34`) — mindste afstand fra den grønne Piccoline-baseline.
2. **Eneste boot-verificerede MAME-pairing [verificeret]:** `mame/floppies/SW1500_2.0.imd`
   booter i MAME rc750 (drev A; DIR virker) og bærer præcis den v1.0-XIOS, som oraklet
   er extraheret fra. Første "byte-identisk + booter i MAME"-milepæl er dermed ét samlet,
   straks provbart sted. r3.3-diskene *findes* visse IMD-form
   (`scratch/rc759-xios/ddhf-cache/new-2026-12/extracted/30007366/SW1500_CCPM-86_v3.1_r3.3/
   data/disk1.imd` + `disk2.imd`), men bootbarhed i MAME rc750 er **ubekræftet**
   (to-disk layout, CCP/M-86 3.1 modsat den boot-verificerede 2.0) — et WP0-diagnostik
   afklarer det billigt (se WP0).
3. **Ingen ulåste strukturelle blokkeringer:** v1.0's dispatch er verificeret. r3.3 bærer
   den ulåste K-tabel-placering (PROGRESS #23: "tabel-filplacering (K) findes ikke endnu")
   + 67 funktioner at dække — en ærligt større first-identity.

**Produktions-destinationen er r3.3** (nyeste discsæt; VEDL-familien kræver "XIOS version
3.0 eller senere"; WDVEDL 3.5). Stigen r2.1 -> r2.2 -> r3.2 -> r3.3 er veien derned;
v1.0 er beviset på hele kæden (kilde -> byte-identisk -> MAME-boot), ikke målet i sig
selv. Beslutningen er **reversibel**: WP1-WP7 (hardware-RE) er identiske uanset rækkefølge,
så et spring til r3.3-first kan til enhver tid tilvages uden spildt arbejde.

## 1. Korrektion (2026-12-16): Partner-display er 82730 - IKKE 6845

Den hidtidige påstand "Partner = 6845 CRTC + 24 KB frame-buffer i system-RAM"
(plan §3, hardware_map.md, screen-arkitektur-dokumentet, PROGRESS #24/#25, xios.inc-kommentarer)
er **forkert** og trækkes tilbage. Evidens (alt *kendt*, verificeret i dag):

1. **Partner Programmer's Guide v3** (officielt manual, 284 pp., txt-lag):
   §4.1 (TXT-linje 1384): "The CRT controller is built around an **Intel 82730** text
   processor." **Nul træf af "6845"** i hele guiden. §4.1.1: INT-28h `AL=21` (0x15)
   returnerer 82730-kommandoblokkens adresse (ES:SI). §4.1.2: **32 KB pixel-hukommelse
   @F000:0000**; display-ord: bits 0-9 = tegnadresse, 10-14 = palette, 15 = stream-kommando;
   tegnegrupper 7-15 px brede, 14 rækker høje.
2. **MAME rc750** (committet på master): 82730-emulering; `pixmem` 32 KB @`0xF0000`
   (`map(0xf0000,0xf7fff).ram().share("pixmem")`); boot-ROM'en loader den fulde 9x14-font
   ved POST (ROM-offset 0x1CE2, koerer @F9CE2 - commit `13263fd3f8d` dokumenterer det);
   ægte font-rendering (commit `2d6549a90d5`); SINT-ISR + CA-handshake @`0x240`/irst @`0x230`
   verificeret mod ROM-adfærd. Se `tasks/memory/project_rc750_partner_boot_bringup.md`.
3. **Orakel-scan (2026-12-16, denne session):** Partner XIOS v1.0 indeholder **ingen
   indlejret font-data**. Struktur-scan for 9x14-glyffer (28 B blokke, MSB-justerede ord med
   bit0=0) finder kun tilfælde af nul-regioner; de høje-bit "strenge" (f.eks. @`0xCBA`+) er
   8086-maskinkode. Påstanden "67 strenge = 6845-glyf-data (8x8)" er med andre ord dubbel-forkert:
   verken 6845 eller glyf-data.
4. **Fejlenes oprindelse:** `screen_architecture_piccoline_vs_partner.md` linje 153
   ("diskret video-controller + de øverste 24 KB"-fortællingen, mærket *[kendt]* men i
   faktisk en vurdering) -> smittet af til hardware_map.md:23, plan §3 (fire steder),
   PROGRESS #24/#25 og xios.inc-kommentarerne.

**Konsekvens for planen:** display-driveren bliver en **delt 82730-driver med maskine-konfig**
(præcis som Piccolines allerede er) - ikke en 6845-driver fra scratch. Det formindsker den
dominerende post i omslags-estimatet fra plan §3's scope-insight, men Partnerens geometri,
timing og font-sti skal stadig RE'es. Ingen font-blob skal udvindes fra XIOS: fonten kommer
fra boot-ROM'en ved POST; XIOS' rolle er `define_font` (INT-28h fn 52, runtime-redigering,
RcFont) + mode-genoprettelse.

## 2. Hardware-forskelle Piccoline vs Partner (RE-målet)

Fordelet her er "forstå hardwareforskellene" leveret via MAME + guides + binæranalyser.
Mærkning: *[kendt]* = verificeret (MAME-korre, guide-citat, byte-scan eller kilde);
*[uafklaret]* = RE-opgave i en wp.

| Komponent | Piccoline (RC759, MACHINE=0) | Partner (RC750, MACHINE=1) | Kilde/status |
|---|---|---|---|
| CRT-controller | Intel 82730 | Intel 82730 | *[kendt]* guide §4.1 + MAME |
| Skærm-RAM | 32 KB dedikeret @`0xD0000` | 32 KB pixel-RAM @`0xF0000` (F000:0000) | *[kendt]* MAME + guide §4.1.2 |
| Tegnecelle | 7x10 (DK710), 10 scanlinjer/række | 9x14 (DK914), 14 rækker/glyf, 32 B-block pr. glyf (@`0xF0000`+C*32) | *[kendt]* MAME + RcFont-manual + guide §4.1.2 |
| Font-load | font-ROM (display_v10.asm tegner 7x10-bitmaps fra font-ROM) | boot-ROM loader fuld 9x14-font ved POST; XIOS: define_font fn 52 (4 banke, runtime) | *[kendt]* MAME (ROM-trace) + guide §4.3 |
| 82730-porte | CA `0x240`, irst `0x230` | CA `0x240`, irst `0x230` (samme) + mailbox @`F000:2000` | *[kendt]* hardware_map.md + MAME |
| Rulning | blød (scanline-DMA, SCROLL.RSP) | hård? - screen-arch-dokumentets påstand er pålideligheds-belastet; afkod i XIOS-koden | *[uafklaret]* wp2 |
| FDC | WD2797 (allerede RE'd i kilde + hardware_map) | **WD1797** @`0x200-0x206`; ctrl-latch `0x210` (bit3=drev-vælger, bit6=enable/motor, bit0=density; readback bit2-3); sense `0x220` (bit4=LAN, bit6-7=monitor-jumpere, bit5-0=enhedstilsted, aktiv lav) | *[kendt]* MAME (ROM-verificeret) |
| Serial | iSBX-8251 | **Intel 8274 MPSC** (egne interrupt; Timer 0 = baudrate) - **porte ikke verificeret** | *[kendt]* guide §7.3 + linje 481/799/951; porte *[uafklaret]* wp4 |
| NVM-block-select | PPI port C bit4-5 | PPI **port A** bit6-7 @`0x70` | *[kendt]* MAME-bringup |
| Tastatur | HLE @`0x20` (rc75x-fælles) | samme | *[kendt]* MAME |
| RTC | MM58167 @`0x5a/0x5c` (fælles) | samme | *[kendt]* MAME |
| Lyd | SN76489A @`0x56` (fælles) | samme | *[kendt]* MAME |
| Printer | - (jfør hardware_map) | Centronics @`0x250/0x260`; XIOS-sti: "Skriver ikke klar" findes i begge maskiner | *[kendt]* MAME; XIOS-sti *[uafklaret]* wp5 |
| LAN | ingen | LAN-kort (sense-bit4; INT `0x100` umappet; POST-fejl 39 hvis fraværende) | *[kendt]* MAME; driver *[uafklaret]* wp6 |
| SCSI/Winchester | ingen | SCSI @`0x30-0x36`+`0x40-0x46`; model /20 = 1x FD + 20 MB HD. **Ikke emuleret i MAME.** XIOS: "Winchester disk X er ikke initialiseret" i 11/12 binærer | *[kendt]* MAME + systemarkitektur (Bits:30005001); XIOS-omfang *[uafklaret]* wp6 |
| RAM | 384 KB base + 24 KB-reservation (`[0x593d]=0x18`, kun RC759) | 512 KB base; reservation fraværende (byte-scan); pixel-RAM @`0xF0000` | *[kendt]* byte-scan 2026-12-16 + MAME |
| sys_type | `0x50` (AUTOCONF_SYS_RC759, xios.inc:165) | **ukendt** - kun 0x50 er defineret i kilden | *[uafklaret]* wp0 (MAME: læs `0000:0050` på kørende rc750) |
| Monitor | standard Piccoline-monitor | 60 Hz Partner-monitor, 350x720 (hardware_map.md:23 - oprindelse uklar) | *[uafklaret]* wp2 (guide §4 + MAME mode-block) |

**MAME rc750's nuværende tilstand** (committet på master, ses 2026-12-16):
80186@8MHz, 8259A, 8255 PPI, 82730 + pixmem, MM58167, NVM, SN76489A, HLE-tastatur, PIC,
palette `0x180-0x1be`, WD1797 + ctrl/sense, Centronics. **Booter CCP/M-86 2.0 fra
`SW1500_2.0.imd` på drev A** (DIR virker). Åbne issues: #45 (read-path-robusthed),
#47 (farve/palette-dekodning), #49 (drev-B: Record Not Found / Lost Data).
8274 er listet som enhed i rc750.cpp, men porte er ikke verificeret mod ROM.
ROMs: `ROD398.bin`/`ROD399.bin` = **diagnostik**-ROM V.4.3 (med snooper); produktions-boot-ROM **mangler**.

## 3. Assets-inventar

- **MAME:** `rc750.cpp` + delt `rc75x.cpp/.h` (rc750/rc759 arver uafhængigt); commits
  `13263fd3f8d`, `b60a83f9604`, `920aac8e62f`, `f4ae4351b33`, `2d6549a90d5`, `38bedd46aa7`,
  `d50c63c9fd6` m.fl.; i82730.cpp DIP-guard-patch; probe-lua'er
  `scratch/rc750_status_probe.lua`, `rc750_cbp_probe.lua`, `rc750_decide.lua`.
  Byg: `make SUBTARGET=regnecentralen REGENIE=1 DEBUG=1 SOURCES="...rc759.cpp,...rc750.cpp" TOOLS=1 SYMLEVEL=3 SYMBOLS=1 OSD=sdl -j10`
  (faldgruber: forældede bins - vælg nyeste-mtime; release vs debug er separate bins).
- **Disketter:** `mame/floppies/SW1500_2.0.imd` (= orakel-disk 30009620, booter),
  `mame/floppies/SW1435_RcFont_1.3.imd` (DK914-font-disk).
- **Dokumenter:** `rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.pdf/.txt`
   (authoritativ; Appendix B I/O-map er OCR-tøm); `rc700-gensmedet/docs/rc750/`
   (brugervejledning 30002753 txt, systemarkitektur 30005001 txt, `rc750_boot_realfont.mp4`);
   RcFont-manual (`rc700-gensmedet/docs/RcFont_Brugervejledning_v1.3_30002765.pdf`).
- **Task-dokumenter:** `hardware_map.md` (Kræver korrektion :23), `int28h_functions_map.md`
   (Piccoline, 54 funktioner - Skabelon for Partner-maptet), `nvram_map.md` (begge maskiner,
   verificeret mod guide §3.2), `DATA_STRUCTURES.md`, `screen_architecture_piccoline_vs_partner.md`
   (Kræver 6845-korrektion), `PROGRESS.md` #1-#25.
- **Harness:** `scratch/rc759-xios/partner-build/build_and_diff.sh` (MACHINE=0/1 x XIOS_VER,
   diff'er mod orakler; MACHINE=1 er i dag no-op), `build_uasm.sh` (7 Piccoline-orakler),
   dis86/uasm/emu2/link86 verificeret til stede.
- **Wrapper-model:** `scripts/rc759_boot_cpm.sh` (windowed, skip_gameinfo, nyeste-mtime-binær-valg,
   disk-håndtering + stale-guard). En rc750-modepsætning mangler (wp0).
- **Forudgående RE:** `scratch/tmp/mod4_xios.asm` (ældste db-drevne disassemblering, Piccoline),
   plan §3's binæranalyser (dphtab-geometri, streng-katalog, dispatch-struktur).

## 4. Metode: triangulering

Tre uafhængige kilder, hvor den binære/empiriske er dommer:

- **(a) Statisk:** dis86-folddisassemblering af Partner XIOS v1.0 (+ ROD398/399 hvor relevant);
   alle IN/OUT-instruktioner -> port-map; data-regionklassifikation (tabeller/kode/vektorer);
   kryds-tjek mod Piccoline-kildens skelet og mod4.
- **(b) Dynamisk (MAME):** port-traces, RAM-dumps (pixmem, NVM, `0000:0050`), INT-28h-logning,
   POST-errcode-læsning `[0x120]`. **MAME er hardware-adfærds-orakel - aldrig byg-dommer.**
- **(c) Dokumentarisk:** guide (display §4, serial §7, NVM §3.2), brugervejledning/service-OCR
   (fejkoder pp.126-127), RcFont-manual (fontformat). Guidens påstande verificeres mod
   binær/MAME før brug (Appendix B er OCR-tøm).

Dome-regler: byte-diff-harnessen dømmer byg; MAME-boot dømmer runtime; alt noteres
kendt vs vurdaret. MAME køres **alene** via wrapper-script (hårde regel - se CLAUDE.md).

## 5. Arbejdspakker

**WP0 - RE-beredskab (0.5-1 session).**
Wrapper `scripts/rc750_re.sh` (hårde rule-flage: `-window -skip_gameinfo -sound none`;
nyeste-mtime-binær; A: = `SW1500_2.0.imd`; valgfri B:). Verificér debug-build reproducibilitet.
Lua-port-taps til stede (82730 CA/irst, FDC, PPI; 8274-probe). **Læs sys_type @`0000:0050`
på kørende rc750** (uafklarer maskin-værdien for Partner). **Diagnostik (billig; afklarer
stigens top):** prøv om r3.3-systemdiskene booter i MAME rc750 — IMD'erne findes allerede
(`scratch/rc759-xios/ddhf-cache/new-2026-12/extracted/30007366/SW1500_CCPM-86_v3.1_r3.3/
data/disk1.imd` + `disk2.imd`), men er boot-uafprøvede (kun `SW1500_2.0.imd` er testet).
Hvis de booter: runtime-oraklet udvides tidligere op ad stigma + hardware-config (512K,
monitor) bekræftes. Hvis ikke: tidlig RE-finding (hvorfor ikke? — boot-sektor, drev-layout
eller RAM). NB: `rc759.cpp` har en ukommitteret 1-linjes WIP (384K->512K RAM, RCGENNET)
- røre ikke, commit ikke i denne linje.
Gate: wrapper kører; sys_type noteret; r3.3-bootbarhed afklaret (ja/nej + grund).

**WP1 - Statisk skeletkort over XIOS v1.0 (1-2 sessioner).**
Fold-disassembler; modul-grænsekort mod Piccoline v1.0
(header/int28h/disk_v10/serial_v10/display_v10/rtc_v10/init_v10); IN/OUT-inventar ->
port-map-tabel (kryds mod MAME-verificeret kort + guide); data-regionklassifikation
("67 strenge" = kode, verificeret 2026-12-16); **int28h-funktionstabel -> funktion->hardware-matrix**
(Partner-udgave af int28h_functions_map.md; v1.0's funkionsantal er uafklaret - r3.3 har 67);
dphtab 4-drev-geometri (A/B/C/D @`0x3D1A/0x3D2E/0x3D42/0x3D56`, 20 B interval) -> DPB-indhold.
Gate: port-map + funktion-matrix + modul-kort.

**WP2 - Display (2-3 sessioner).**
Verificér 82730 i XIOS-koden (kommandobytes MODE SET / LOAD INTMASK / LOAD CBP / START DISPLAY;
ingen 6845R0-R15-registermønster); kortlæg Partner-timing-block (MPTR) + geometri
(14 rækker, 9 px, 32 B-block); rulning: hard vs soft (afkod - screen-arch er pålideligheds-belastet);
font-sti: XIOS' rolle (define_font fn 52 + mode-restore fn 25/26?) vs boot-ROM'ens;
integration som Partner-modstykke til `crtdata.asm` (crt_geom_lpr=14, stride) + CB/MPTR-tabeller.
Gate: display-modul byte-identisk; MAME-screenshot vs orakel-boot.

**WP3 - FDC/disk (1-2 sessioner).**
WD1797 vs WD2797-protokol-difference i XIOS-koden; `0x210`-ctrl + `0x220`-sense-anvendelse;
dphtab/DPB-bytes; MAME's drev A som dynamisk orakel (boot+DIR virker); drev B blokeret af #49
(fiks eller enclet-drev-scope - men DPB-bytes for C/D skal stadig være rettige i bygget).
Gate: disk-modul byte-identisk + MAME-boot.

**WP4 - Serial (1-2 sessioner).**
Lokaliser 8274 (WP1's port-map + guide §7 + MAME-trace - enheden findes i rc750.cpp,
porte er måske ikke wired); init-sekvens (guide §7.3); XIOS' serial-funktioner;
sammenlign med Piccolines iSBX-8251-sti. Gate: serial-modul byte-identisk.

**WP5 - Tastatur/RTC/printer/NVM/lyd (1 session).**
rc75x-fælles kerne vs Partner-specificeret; NVM-layout (guide Tabel 3-2 + nvram_map.md;
block-select port A bit6-7); printer-sti ("Skriver ikke klar"; Centronics `0x250/0x260`);
lyd: rører XIOS SN76489A? Gate: moduler byte-identiske.

**WP6 - LAN/SCSI/Winchester: scope-afgørelse (0.5 + evt. mere).**
WP1's matrix viser om v1.0 indeholder disse stier. LAN: ingen emulation, ingen dokumentation
-> hvis i v1.0: statisk-only + risiko-note. SCSI/winchester: ikke emuleret; hvis i v1.0:
afgøringspunkt (minimal MAME-SCSI-emulering = scope-udvidelse, eller statisk verifikation).
Gate: eksplicit scope-erklæring pr. komponent.

**WP7 - Versions-stigen (0.5-1/version).**
r2.1 -> r2.2 -> r3.2 -> r3.3: diff mod forgænger (metoden fra r3.3->r3.3.1-arbejdet);
udvid XIOS_VER-aksen; byte-diff-gate; MAME-boot hvor disk findes (senere versioner:
30007367/68, 30009621, 30004760 - tilgængelighed skal tjekkes).

## 6. Verifikation og måler

- **Måler:** byte-identiske moduler talt af `build_and_diff.sh` (nu: 0 for Partner);
  Piccoline-gaten grøn ved hver session.
- **Runtime:** ved første byte-identiske byg: swap XIOS ind i en kopi af `SW1500_2.0.imd`
  -> boot -> menu + DIR + screenshot mod orakel-boot. Indtil da bruges MAME kun til
  hardware-afdækning (traces/dumps), ikke til byg-test.
- **MAME altid via wrapper** (hårde regel).

## 7. Risici og uafklaret

- **Produktions-boot-ROM mangler** (kun diagnostik V.4.3): sys_type-værdi (wp0 løser via MAME),
  font-load-sti kan afvige, ekstra POST-trin.
- **Guide Appendix B (I/O-map) er OCR-tøm** -> port-map skal komme fra binær + MAME + brugervejledning.
- **8274-porte ikke verificeret** i MAME (muligvis ikke wired).
- **#49 drev-B** (RNF/Lost Data) - arbejdsvej: drev A.
- **SCSI/LAN ikke emuleret** (wp6-afgørelse).
- **Monitor-geometri 350x720** - hardware_map.md:23's kilde er uklar.
- CCP/M kan checksumme XIOS ved load - irrelevant for byte-identiske byg, men iteratoriske
  byg kan ikke bootes (struktur-can-crashe); expected.

## 8. Dok-corrections (pre-work, 0.5 session - før WP0)

Ret med datoenote, ikke stilhed-overskriv (historie bevares):
- `screen_architecture_piccoline_vs_partner.md`: korrektions-banner + inline-note ved :19/:153.
- `hardware_map.md`:23 (24 KB-claims for Partner).
- `plan-xios-multiversion-2026-12-15.md` §3: hardware-bullet, hardwar inventar-tabel,
   arbejdsplan-trin 3 + 2026-12-16-subsectionens 6845-claims (rettet direkte denne session,
   se der).
- `PROGRESS.md` #24/#25: datanote.
- `xios.inc`:18/31 (HAS_6845_CRTC-kommentarer).
- Memory-node + MEMORY.md-index (rettet denne session: `reference_partner_display_82730.md`).

## 9. Session-plan

Rækkefølge: WP0 -> WP1 -> (WP2 parallel med WP3/WP4 i wherever muligt) -> WP5 -> WP6
afgørelse -> WP7. Estimat i alt **~8-13 sessioner** (formindsket ifh. plan §3's uspecifikke
"fler-sessioners" because display-del er deleabel 82730-config i stedet for 6845-driver
fra scratch - men Partner-geometri/font/timing er fortsat reelt arbejde).

Pr. session: baseline (gate grøn) -> ændring -> byte-diff -> (ved identisk: MAME-boot) ->
PROGRESS-entry. Ingen spekulativ kilde-landing: hver landing skelet-lækker mod et orakel.