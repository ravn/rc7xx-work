# Reference: RC759 Piccoline Boot PROM (Version 2.1)

Denne reference dokumenterer den komplette arkitektur, hukommelsesmodel, hardware-initialisering og boot-sekvens for Regnecentralen RC759 Piccolines 32 KB Boot PROM (Version 2.1).

* **ROM-fil:** `mame/roms/rc759/rc759-1-2.1.rom` (32.768 bytes)
* **Datamuseum BitStore:** `ROA955.bin` (Even/Low Byte) + `ROA956.bin` (Odd/High Byte), 2x 27128 EPROMs
* **Hashes:** CRC32: `3a777d56`, SHA1: `a8592d61d5e1f92651a6f5e41c4ba14c9b6cc39b`
* **Disassembly (autoritative kilde):** [`rc759_bootloader_v2.1.asm`](file:///Users/ravn/z80/tasks/rc759-bootprom/rc759_bootloader_v2.1.asm) (vedligeholdes direkte i hånden; oprindelig generator `disassemble_bootrom.py` er udfaset og slettet 2026-12-01. Verificeres byte-eksakt mod PROM via `verify_asm_coverage.py`, `verify_font_incs.py` og DR ASM86-kæden `asm86_port.py` -> `asm86_run.py` -> `asm86_h86_verify.py` + `asm86_stmt_diff.py`.)

---

## 1. Hukommelsesmodel og Dynamisk Segmentberegning

Boot-PROM'en er på 32 KB og er fysisk mappet i toppen af 80186-processorens 1 MB adresseområde:
* **Fysisk adresseområde:** `0xF8000` – `0xFFFFF` (og spejlet ved `0xE8000` – `0xEFFFF`).
* **Hardware Reset-vektor:** 80186 starter ved fysisk `0xFFFF0` (`FFFF:0000h`), svarende til fil-offset `0x7FF0`.

Kildeteksten deklarerer ingen magiske faste hex-segmenttal, men udleder samtlige segmenter, baser og hop via symbolske beregningsformler i headeren:

```asm
ROM_SIZE_BYTES          EQU 08000h                       ; 32 KB Boot PROM
ROM_BASE_PHYSICAL       EQU (0100000h - ROM_SIZE_BYTES)  ; 0F8000h (Toppen af 1 MB CPU-adresserum)
ROM_DATA_SEGMENT        EQU (ROM_BASE_PHYSICAL >> 4)     ; 0F800h (Fuld PROM dækkes fra offset 0000h)

; Datasektion (0000h - 383Bh) og beregning af kodesegment-base via 16-byte paragrafjustering (ALIGN 16)
ROM_DATA_SIZE_BYTES     EQU 0383Ch                       ; Datasektionens faktiske slutning før padding
ROM_CODE_OFFSET         EQU ((ROM_DATA_SIZE_BYTES + 15) & ~15) ; 03840h (Næste paragrafgrænse, ALIGN 16)
ROM_CODE_PHYSICAL       EQU (ROM_BASE_PHYSICAL + ROM_CODE_OFFSET) ; 0FB840h
CODE_SEGMENT_BASE       EQU (ROM_CODE_PHYSICAL >> 4)     ; 0FB84h

; 80186 Reset-stub (initial far jump target fra CPU reset-vektor)
RESET_ENTRY_ROM_OFFSET  EQU 07F88h                       ; 80186 Reset-stub filoffset i PROM
RESET_STUB_PHYSICAL     EQU (ROM_BASE_PHYSICAL + RESET_ENTRY_ROM_OFFSET) ; 0FFF88h
RESET_STUB_IP           EQU 00008h                       ; Entry offset i reset-stub segmentet
RESET_STUB_SEGMENT      EQU ((RESET_STUB_PHYSICAL - RESET_STUB_IP) >> 4) ; 0FFF8h

; 80186 CPU Power-On Reset Vektor (fysisk fastlagt af CPU-arkitekturen til CS:IP = FFFF:0000h)
CPU_RESET_PHYSICAL      EQU 0FFFF0h                      ; CPU Power-on hardware reset entry
RESET_VECTOR_ROM_OFFSET EQU (CPU_RESET_PHYSICAL - ROM_BASE_PHYSICAL) ; 07FF0h (ROM filoffset for reset-vektor)
RESET_VECTOR_SEGMENT    EQU (CPU_RESET_PHYSICAL >> 4)    ; 0FFFFh

; Eksterne hardware- og buffersegmenter
CRT_VRAM_SEGMENT        EQU 0D000h                       ; Intel 82730 VRAM & display-controller styreblok (D000:0000)
LAN_BUFFER_SEGMENT      EQU 03600h                       ; Intel 82586 Ethernet LAN controller buffersegment (3600:0000)
LAN_BUFFER_ALT_SEGMENT  EQU 03000h                       ; Intel 82586 LAN buffer / alternativt testområde (3000:0000)
```

| Segment | Formel / Base | Fil-offset | Formål |
|---|---|---|---|
| **`ROM_DATA_SEGMENT`** | `(ROM_BASE_PHYSICAL >> 4)` = `0F800h` | `0x0000` | **Data-segment:** Alle fonte, tabeller, menutekster og fejlmeddelelser tilgås via `ROM_DATA_SEGMENT:xxxx`, hvor offset `xxxx` svarer til fil-offsettet i ROM'en. |
| **`CODE_SEGMENT_BASE`**| `((ROM_BASE_PHYSICAL + ROM_CODE_OFFSET) >> 4)` = `0FB84h` | `0x3840` | **Hoved-kodesegment:** Al eksekverbar programkode (POST, selftest, CRT-init og bootloader) kører i `FB84h`. Offset i `FB84h` = `fil-offset - 0x3840`. |
| **`RESET_STUB_SEGMENT`**| `((RESET_STUB_PHYSICAL - RESET_STUB_IP) >> 4)` = `0FFF8h` | `0x7F80` | **Reset-stub segment:** Modtager det første far-jump fra reset-vektoren (`RESET_STUB_SEGMENT:reset_entry_fff8_0008` = fil-offset `0x7F88`). |
| **`RESET_VECTOR_SEGMENT`**| `(CPU_RESET_PHYSICAL >> 4)` = `0FFFFh` | `0x7FF0` | **Reset-vektor segment:** CPU reset-vektor (`RESET_VECTOR_SEGMENT:0000h`). |

---

## 2. Fuld Symbolsk Opløsning af Hop, Kald og Tabeller

I kildeteksten findes der **0** uoversatte rå hex-hop eller funktionskald og **0** anonyme `sub_XXXX`-funktioner:
1. **1.396 interne hop og funktionskald** er opløst til symbolske labels (alle 622 `CALL` og 774 `JMP / Jcc / LOOP`), og samtlige funktioner i hele 32 KB PROM'en er navngivet med funktions-blokkommentarer.
2. **Alle 4 hop-tabeller** (`diag_test_jump_table`, `boot_device_vector_table`, `diag_test_handler_vector_table` og `menu_format_vector_table`) samt datapekertabellerne (`diag_test_descriptor_table`, `diag_test_menu_config`, `diag_error_code_table`, `nvram_param_descriptor_table`, `boot_media_ptr_table`) bruger meningsfulde symbolske labels:
   - **`diag_test_jump_table` (15 POST tests)**: `diag_test_init_dummy` (Test 0), `diag_test_ram_refresh` (Test 1), `diag_test_8255_ppi` (Test 2), `diag_test_centronics_local` (Test 3), `diag_test_nvram` (Test 4), `diag_test_i186_timers` (Test 5), `diag_test_i186_dma` (Test 6), `diag_test_i186_interrupts` (Test 7), `diag_test_8259_pic` (Test 8), `diag_test_keyboard` (Test 9), `diag_test_cassette` (Test 10), `diag_test_centronics_remote` (Test 11), `diag_test_82586_lan` (Test 12), `diag_test_wd2797_fdc` (Test 13), `diag_test_82730_crt` (Test 14).
   - **`boot_device_vector_table` (10 indgange, matcher `boot_media_ptr_table` @ `31F7h`)**: `boot_from_floppy_a_or_b` (A/B/C/D), `boot_from_network` (N: Downline Load, 28BDh), `boot_from_rom_disk` (M: PROM Load, 27EEh), `config_net_parameters` (K: Netværksparametre, 4191h), `config_system_parameters` (Q/L: Systemparametre/NVRAM, 27CEh) samt `config_clock_date_parameters` (W: Ur/dato-parametre/RTC, 41CFh).
   - **`diag_test_handler_vector_table` (LAN IEEE 802.2 LLC-dispatch)**: `lan_llc_handler_nop`, `lan_llc_handle_connect_ack`, `lan_llc_handle_ack`, `lan_llc_handle_data_frame`.
   - **`menu_format_vector_table` (Net/RTC-konfigurationsmenu)**: `cfg_field_byte_dec`, `cfg_field_yes_no_bit`, `cfg_field_filename_str`, `cfg_field_station_id`, `cfg_field_word_dec`, `cfg_menu_exit_or_save`.
   - **Snooper monitor**: `snooper_main_loop` (0DC7h), `snooper_read_hex_input` (0D61h), `conout_hex_word` (0345h).
   - **KDEF.SYS & CP/NET NDOS**: Fuld CP/M-directory-søgning og `KDEF.SYS`-parser (`kdef_*`, `cpm_*`) samt CP/NET 1.2 NDOS-klient over 82586 Ethernet (`lan_*`, `ndos_*`, funktionerne `4Dh` discover, `40h` logon, `41h` logoff, `2Ch` multisector, `4Bh` bufsize, `0Fh` open, `14h` read, `10h` close).
3. **Indirekte dispatch-kald** (`CALL WORD [ES:DI+diag_test_jump_table]`, `CALL WORD [CS:BX+diag_test_handler_vector_table]`, `CALL WORD [CS:BX+menu_format_vector_table]`) refererer tabellerne ved navn, og 76 `MOV reg, imm16` kode-/data-pointere er opløst symbolsk.
4. **Hardware I/O-porte**: Fuld dækning af RC759 specifikke porte inklusive `io_lan_ca_pulse` (0100h - Intel 82586 Channel Attention), `io_floppy_test_ctrl` (028Ah - WD2797 Floppy Test/Motor) og `io_i186_int_in_service` (FF2Ch - 80186 INTC In-Service).
5. **Coroutine og returadresse-mønster (DI som retur-register):** Under tidlig koldstart (inden `SS:SP` er konfigureret) kaldes hjælperutiner via `MOV DI, retur_label; JMPS rutine`, hvorefter hjælperen afslutter med `JMP DI`. Alle sådanne rutiner og returadresser er navngivet sigende:
   - SN76494 lyd-dæmpning: `mute_sn76494_channel` med trin-labels `mute_sound_channel_1`, `mute_sound_channel_2`, `mute_sound_channel_3` og afslutning i `init_interrupt_controllers`.
   - Seriel hex-udskrift: `serial_tx_hex_word` (konverterer `CX` til 4 ASCII hex-cifre til iSBX) med trin-labels for CRT VRAM fejlrapportering (`post_report_crt_vram_error` m.fl.) og on-screen register-dump (`post_screen_dump_subcode` m.fl.).
6. **Prototype Interrupt Vector Table (`prototype_ivt_table`):** Alle 28 interrupt-vektorer peger direkte på symbolske ISR-labels (`isr_default_trap`, `isr_nmi`, `isr_keyboard_scancode`, `isr_fdc_wd2797`, `isr_82730_command_done`, etc.).
7. **Arbejdssegmenter (`RAM_0000` og `WORK_3600`):** Opdelt i to adskilte ikke-ROM segmenter uden urefererede udfyldningshuller (124/124 variabler aktivt refereret):
   - **`SEGMENT RAM_0000 AT 0000h`**: Hardware-detektionsflags (`005Dh` NET, `005Eh` iSBX, `005Fh` DPA), tastatur selftest (`0065h-0066h`), beregnede DPB-parametre (`006Ah-0080h`), POST/selftest/tastatur/timer (`0120h-0139h`), DRAM refresh-buffer (`0400h`), LAN-selftest (`6476h-6478h`) og konfigurationsmenu-tilstand (`6488h-648Ch`).
   - **`SEGMENT WORK_3600 AT LAN_BUFFER_SEGMENT` (`3600h`)**: Sat i `DS` af `bootloader_main_entry` og FDC-selftest. Indeholder FDC CHS-request (`0000h-0002h`), DMA0-cache (`0003h-0012h`), bootsektor DPB + OS-header (`00C7h-00DEh`), Intel 82586 SCB/ISCP/CB (`00E0h-0103h`) og NDOS/LAN-boot tilstand (`4B1Eh-4BB6h`).
8. **Paragraf-alignment fra `LINK86`/`LOC86`:** På tværs af alle 5 32 KB RC75x ROM-varianter placeres `CODE`-segmentet på første 16-byte paragrafgrænse efter `DATA` (med 1, 3 eller 4 bytes `FFh`-padding før 4-byte segmenthovedet `00 F8 00 00`), mens moduler *inde i* `CODE`-segmentet kombineres tæt uden paragrafhuller.

---

## 3. ROM Layout

```
0000h - 009Dh    (158 B) : Intel 82730 Display Coprocessor initialiseringsblokke
                            - 0005h: SCB (System Configuration Block, 7 bytes -> D000:6000)
                            - 000Ch: CB (General Command Block, 38 bytes -> D000:2000)
                            - 0032h: 50 Hz PAL timing & formatparametre (54 bytes -> D000:2026)
                            - 0068h: 60 Hz NTSC timing & formatparametre (54 bytes -> D000:2026)
009Eh - 01DCh    (319 B) : Specialtegn og grafik-ikoner (tegnkode 01h - 1Fh)
01DDh - 0B8Ch  (2.480 B) : 50 Hz PAL skærmfont, DK710 (10 scanlines/tegn, 20h - FFh)
                          stride 11 @01DDh, 224 poster, terminator 00h @0B7Dh,
                          00h-padding 0B7Dh-0B8Ch (se §3.1)
0B8Dh - 2161h  (5.560 B) : 60 Hz NTSC skærmfont, DK914 (14 scanlines/tegn)
                          DEL 1 stride 15 @0B8Dh, 123 poster koder 01h-7Eh (uden
                          0Ah/0Dh/5Fh; styrtegn forer, printbar del fra 0D40h),
                          terminator @12C2h; DEL 2 stride 29 @12E0h, 128 poster
                          80h-FFh (se §3.1)
2162h - 21D1h    (112 B) : Tastatur-scancode til ASCII opslagstabel
21D2h - 2247h    (118 B) : Fejlmeddelelser for POST som PASCAL-STRENGE
                          ([laengde][tegn]); tabel = diag_error_code_table @2686h
2248h - 22B7h    (112 B) : Prototype for Interrupt Vector Table (IVT 0000:0000)
22B8h - 2378h    (193 B) : Snooper monitor / debugger kommando- og prompt-tekster
2379h - 2479h    (257 B) : Skærmbannere og register-udskriftsformater
247Ah - 2608h    (399 B) : Selftest-menu og hardware-konfigurationsparametre
260Ah - 26E6h    (221 B) : Diagnostiske tabeller (fejlformat 260Ah, jump-table 262Dh,
                           14 test-deskriptorer 264Bh, 33 fejlkoder 2683h)
26E7h - 289Ah    (436 B) : Tekster for kerne-diagnostik (RAM, Timer, DMA, 8259, Kbd, LAN)
289Bh - 28F4h     (90 B) : Intel 82586 LAN loopback-selftest blokke (SCB, CFG, TX, TBD, RFD/RBD)
28F5h - 2A61h    (365 B) : Tekster for perifer diagnostik (PPI, NVRAM, LPT, Cassette, CRT, FDC)
2A62h - 2A80h     (31 B) : FDC selftest CHS track/sector/head sekvens (9x3 B + FFh)
2A81h - 2B5Dh    (221 B) : NVRAM systemparameter-deskriptortabel (13 x 16 B + FFh)
2B5Eh - 2E91h    (820 B) : NVRAM parameter-vaerditabeller (13 opslagstabeller)
2E92h - 2F3Eh    (173 B) : Systemkonfigurationsmenu hovedtekst + 'UNDEFINED'
2F3Fh - 2F8Ch     (78 B) : KDEF.SYS filnavn, besked og 9x3 B NVRAM-noegletabel
2F8Dh - 3179h    (493 B) : RTC ur/dato-konfigurationsmenu (8x60 B + min/max-graenser)
317Ah - 31F6h    (125 B) : Bootloader banner, fejlmeddelelser og loadmedium-prompt
31F7h - 320Ah     (20 B) : boot_media_ptr_table (10 DW-pointere til boot-menupunkter)
320Bh - 3347h    (317 B) : Boot- og konfigurationsmenu (A..D, N, M, K, L, W)
3348h - 35DFh    (664 B) : Standard OS filnavn ('CCPM    SYS') og netværksfejlmeddelelser
35E0h - 383Fh    (608 B) : Konfigurationsmenu for netværksparametre og maskin-ID
3840h - 3843h      (4 B) : Segment-headere ([CS:0000] = F800h, [CS:0002] = 0000h)
3844h - 7A2Ch (16.873 B) : KODE: POST, RAM-test, 82730 driver, bootloader
                          (RETTET 2026-11-30: den oprindelige grænse 7F87h var
                          1.359 B for vid. Målt 0xFF-run 7A2Dh-7F7Fh = ikke-brændt
                          EPROM; værktøjet tæller 99.8% FF der, jf. variants/rc759-1-2.1.map.txt)
7A2Dh - 7F7Fh  (1.363 B) : Ikke-brændt EPROM (0xFF)
7F80h - 7F87h      (8 B) : Pointer/short data foran reset-stubben
7F88h - 7FDFh     (88 B) : Reset-entry stub: 80186 PCB Chip-Select registeropsætning
7FE0h - 7FEFh     (16 B) : Padding (FFh)
7FF0h - 7FFFh     (16 B) : 80186 Reset-vektor (CLI, JMPF FFF8:0008)
```

### 3.1 Dataformer i data-sektionen (maalt 2026-11-30, vaerktoej: `tools/data_shapes.py`)

De tidligere "DATA"-regionerne er nu laaset som konkrete poster. Alt nedenfor er
**[V]** = maalt paa byte og verificeret med en uafhaengig egenskab (pointer,
terminator eller laesbar glyf), medmindre andet er taaget.

**Skriftsnit er posttabeller, ikke raster.** Hver post er `[kodebyte][scanlinjer]`
med fast stride. Tabellen SKES laeses via sine KODEBYTE — ellers forlaeber
positionen en: raekkefoelgen er ikke stigende, og koder mangler.

| Region | Struktur | Indhold |
|---|---|---|
| 01DDh–0B7Ch | stride **11** = kode + 10 scanlinjer | 224 poster, koder 20h–FFh, terminator 00h @0B7Dh. 7 px, MSB = vinstre (DK710 7x10 pr. Datasheet AFSnit 3.3.1) |
| 0B7Dh–0B8Ch | 00h-padding | 16 B; adskiller de to fonte |
| 0B8Dh–12C1h | stride **15** = kode + 14 scanlinjer | **EN** tabel, 123 poster, koder 01h–7Eh **uden** 0Ah, 0Dh, 5Fh: de 29 forste poster er styrtegn 01h–1Fh, de 94 sidste er de printbare tegn (forste printbare post @0D40h). 8 px, MSB = vinstre. Terminator 00h @12C2h (DK914 7x14 pr. Datasheet AFSnit 4.3.1) |
| 12C2h–12DFh | terminator + ubenyttet post | 12C2h = 00h; de naeste 29 B er en ufyldt post i del 2's format (kun atribut-par) |
| 12E0h–215Fh | stride **29** = kode + 14 **ord** | 128 poster, koder 80h–FFh, terminator 00h @2160h. **Moenster staar i hoeje byte** (7 px, MSB = vinstre); **lave byte = ATTRIBUT** (3Fh normal, BFh/FFh blok/hoj intensitet) |

Vigtige detaljer, der ikke kan ses af en hexdump:

* **Raekkefoelgen er skriftsnittets egen**: i 60 Hz-del 1 goer 2Ah -> **2Dh -> 2Bh
  -> 2Ch** -> 2Eh, dvs. minus foer plus og komma. En laeser der antager stigende
  ASCII rammer forkert glyf fra position 11 og frem.
* **De danske nationaltegn** (ISO 646-DK) staar i 60 Hz-del 1 paa de internationale
  koder: 5Bh = **AE**, 5Ch = **OSTREG**, 5Dh = **AA**, 7Bh = **ae**, 7Ch = **ostreg**,
  7Dh = **aa**. Glyferne er laesbare som henholdsvis AE, O-med-streg, A-med-ring
  (maalt som ASCII-art). Dermed er paastaanden "Standard ASCII (20h-7Eh)" og
  etiketter som `('\')` i `font_60hz_dk914.inc` / `font_50hz_dk710.inc` **forkerte**
  for disse seks koder — filerne var genereret uden tegnsats-kendskab.
* Kode 5Fh (understregning) findes slet ikke i 60 Hz-del 1.

**To forskellige strengformater forekommer, og de skal ikke forveksles:**

* `diag_error_code_table` @2686h: `DB fejlkode, DW ptr` — pointeren rammer
  **laengdebyteen**, ikke foerste tegn. Alle **32/32** poster er gyldige
  **Pascal-strenge** (`[laengde][laengde printbare tegn]`). Eksempel:
  `2686h kode 01h -> 21D1h`, hvor `d[21D1h] = 15h = 21` og teksten er
  `" Prom checksum error "`. Sidste gyldige post slutter 26E6h, hvor naeste felt
  (`kode=00, ptr=4152h`) afvaeger — tabellens ending er altsaa maalt, ikke gattet.
  Skelnen er verificeret negativt: `21D2h` (foerste tegn) er **IKKE** pointeret til
  nogen steder fra.
* `diag_test_descriptor_table` @264Bh: `DW ptr, DW laengde` — her peger ptr paa
  **foerste tegn** og laengden staar i et separat felt. Alle **14/14** poster
  godkendt mod det frie printbare loeb (fx `2667h: 2764h/21 = "8259 interrupt test :"`).
* `":Memory test :"` @21FBh (14 B) er den eneste printbare streng i POST-området
  som **ingen** DW-tabel peger paa. Naermeste byte foran er `06h` @21FAh (kan ikke
  vaere en laengdeyte). **[V]** Referencen sker via to direkte `MOV`-instruktioner:
  (1) `MOV BX, 21FBh; CALL serial_tx_banner_loop CX=1` (FB84:05F4h) — sender ét
  byte (`:`) til iSBX-serielkonsol i POST CRT-VRAM-fejlsti; (2) `MOV AX, 21FCh;
  CALL print_string_es_ax CX=0Dh` (FB84:0CD9h) — viser `Memory test :` (13 tegn)
  paa skaermen ved selftest-menu-initialisering.

**Ikon-tabellen 009Eh–01DCh** (tegnkoder 00h–1Fh) er laaset **[V]** (maalt
2026-11-30 via manuel hex-trace + generatorfiks i `disassemble_bootrom.py`):

| Parameter | Vaerdi |
|---|---|
| Stride | **11** = 1 kodebyte + 10 scanlinjer |
| Poster | **29** (koder 00h–1Fh, UDEN 07h BEL, 0Ah LF, 0Dh CR) |
| Scanlinjer | **10** (8 pixel pr. linje, MSB = vinstre) |
| Raekkefoelge | Tabellens EGEN — ikke stigende ASCII |
| Farpointer | `[7F80h] DW 009Eh, F800h` i reset-stubbens data |

Generatoren emitterer per-glyf-blokke med `; --- Glyf 0NNh (CTRL-NAVN) [XXXXh] ---`
som sektionshovedkommentarer. Alle 319 byte (29 × 11) er daekket af
`verify_asm_coverage.py`.

**Vaerktoj der holder paastaenderne ærlige** (begge koerer fra enhver cwd):

* `tools/data_shapes.py font KEY --base --stride [--rowoff] [--wide] [--codes]`
  gaar tabellen via **kodebyteene** og rapporterer antal poster, kodeomraade,
  **udeladte** koder, afvigelser fra stigende raekkefoelge og terminator — plus
  ASCII-art for valgte koder. Uden denne fremgangsmade bliver en tabel med egen
  raekkefoelje (som 60 Hz-del 1) staahende i halvdelen.
* `tools/data_shapes.py strings KEY` verificerer de to strengformater mod det frie
  printbare loeb og lister strenge ingen tabel peger paa.
* `tools/verify_font_incs.py` er den **uafhængige oracle** for de to genererede
  .inc-filer: den trækker DB/DW-værdierne i rækkefølge og sammenligner byte for
  byte med ROM-indholdet på de påståede intervaller (01DDh–0B8Ch, 0B8Dh–12C2h,
  12E0h–2161h) og kravler tillige at ingen byte står uden for dem. Seneste kørsel:
  **alle tre segmenter IDENTISK, 0 byte udenfor**. Kommentarer kan lyve; det kan
  denne check ikke.
* `tools/verify_asm_coverage.py` er den **uafhængige oracle for hele ASM'ens**
  byte-indhold: den genopbygger PROM-billedet fra ASM'alene og sammenligner med ROM
  (se §3.2). Kører med `--detalje` for alle huller/symboler og med `RC759_ASM=` til at
  måle på muterede kopier (negative kontroller).

`tools/disassemble_bootrom.py` (genereren) er rettet efter målingerne: 50 Hz-
filen stopper nu ved 0B8Dh (den stjaael ikke laengere 60 Hz-tabellen), 60 Hz-filen
begynder ved 0B8Dh saaledes at styrtegnene 01h–1Fh er med, de to postformater er
adskilt eksplicit (stride 11 / 15 / 29), og de seks nationaltegn faar korrekte
etiketter. Efter regenerering er `rc759_bootloader_v2.1.asm` **byte-identisk** med
den haandverificerede version (0 diff-linjer), saaledes er alene kommentarer og
udvidelse af .inc-filerne aendret.

**Kryds-PROM: 60 Hz-tabellen er den samme i hele familien med een undtagelse.**
De tre rc700.dk-slaegte-PROM'e (1-5.1, 2-4.0, 2-5.1) indeholder **begge** 60 Hz-dele
byte-identisk med v2.1, blot **forskudt -3 B** - hele data-sektionen bærer samme
forskydning (ikon-defs FORSKYD -3 B, 82730-initblokke FRAVAER). Byte-for-byte-sammenligning
af hele regionen 0B8Dh–2161h mod den forskudte kopi giver **9 afvigende byte ud af 5589**
i alle tre. De ni byte er **post 6, kode 07h**: v2.1 har tom glyf (alle 14 scanlinjer 00h),
slaegten en hul kasse (`7E 42 42 42 42 42 42 42 7E`). Styrtegnspaefikset (29 poster,
01h–1Fh) er til stede i alle fire - v2.1 @0B8Dh, slaegten @0B8Ah **[V]**. Det er altsaa en
reel **maskinbestemt forskel i chargen**, ikke en anden tabelstruktur, og det er den
eneste grund til at `compare_roms.py regions` melder "21/22 chunk genfundet" for
NTSC-regionen. 50 Hz-regionen er 10/10 chunk identisk i PAL-slaegten.

### 3.2 Er `rc759_bootloader_v2.1.asm` byte-eksakt med PROM? (maalt 2026-11-30, vaerktoj: `tools/verify_asm_coverage.py`)

Spørgsmålet "er ASM byte-identisk med PROM" kan ikke besvares som stillet: ASM er en
**tekstfil** (10102 linjer) og kan aldrig være byte-identisk med et binariae. Den
meningsfulde påstand er **daækning + troenhed**, og den er målt:

| Målt | Værdi |
|---|---|
| ROM-byte repræsenteret af en eksplicit værdi i ASM/.inc | **32739 / 32768 = 99,91%** |
| Dækkede byte der **ikke** er PROM's byte | **0** |
| Hul | **29 byte @12C3h–12DFh** — den ubenyttede 60 Hz-post, som genereren springer over efter aftale (dokumenteret i `.inc`-hovedet) |

Byte-kilderne tællers adskilt: 7129 linjer med byte-annotation (`; [IP: BA 76 00]`),
372 med offset-annotation (`DB ... ; [01DAh]`), 510 uden annotation (placeret løbende),
1 `ALIGN 16, DB 0FFh`, samt de to font-.inc på deres opmålte intervaller.

**Symbolske indgange er også verificeret.** IVT-prototypen og vektor-tabellerne står som
`DW isr_default_trap, CODE_SEGMENT_BASE`. Vaerktojet opbygger derfor to tabeller fra
ASM'alene — 85 `EQU`-konstanter (udtrykket evalueres med en afsnævert AST-mapper, kun
heltal/navne/`+ - * & | ^ ~ << >>`) og 901 **etiket-adresser** fra dekodningens egne
byte-annotationer — og kan derpå læse symbolske DW-indgange som byte. Dermed er IVT's
112 byte (2248h–22B7h) ikke blot "til stede" men **enighedstjekket**: hver peger
indeholder netop IP for den rutin, dekodningen siger navnet hører til **[V]**.

**To fund i ASM's egen notation** (ikke i PROM):
* To haandskrevne `DW`-linjer ved 7F80h/7F84h anfører **absolut** ROM-offset
  (`; [7F80h]`), hvor genererens konvention er segment-relativt (`[IP: ...]`). Begge
  fortolkninger kan ikke gælde samtidig; kun den der rammer inden for billedet er mulig,
  og PROM-sammenligningen er den endelige dommer.
* `0B000h`-klassen: en hex-literal der begynder med `0b` skal laeses som hex **foer**
  `0b`-binaert, ellers forsvinder 2 byte som et falsk hul. Raekkefoelgen er laast i
  `num_value()` med kommentar.

**Negative kontroller (koert paa muterede kopier via `RC759_ASM=`):** aendret
hex-literal `0B000h -> 0B001h` giver `byte-afvigelser mod PROM: 1 (3D05h)`; flippet byte
i en instruktions-annotation (`BA 76 00 -> BA 76 01`) giver `1 (3846h)`; slettet data-linje
giver daækning −2 byte **uden** falsk afvigelse. Vaerktojet exit'er 1 kun ved afvigelser,
sa hulle er synlige men ikke faejl. Positive kontroller indbygget: reset-vektor+SCP
(7FF0h–7FFFh), 50 Hz-font via .inc, foerste 256 B kode, POST-strenge og IVT-prototypen —
alle 100% daekket og rigtige.

Bemaerk forskellen til paastanden om **regenerering** laengere oppe (0 diff-linjer mod
den haandverificerede ASM): den måler generator-overensstemmelse, ikke ROM-troenhed. Denne
§3.2 er den eneste check der måler ASM mod **PROM-indhold**.

---

## 4. Eksekveringssekvens (Cold Boot til CCP/M)

```mermaid
sequenceDiagram
    participant CPU as 80186 Reset (FFFF:0000)
    participant PCB as Chip Selects (FFF8:0008)
    participant POST as POST & Checksum (FB84:0004)
    participant CRT as Intel 82730 VRAM & Font
    participant RAM as System RAM Test (FB84:086B)
    participant Menu as Selftest Loop (FB84:0CFF)
    participant Boot as Bootloader (FB84:2700)
    participant FDC as WD2797 Floppy Controller

    CPU->>PCB: CLI, JMPF FFF8:0008
    PCB->>PCB: Sæt UMCS, LMCS, MMCS, MPCS, PACS
    PCB->>POST: JMPF FB84:0004
    POST->>POST: PPI 8255, Lyd mute, PIC 8259 ICW1/2
    POST->>POST: 32 KB PROM Checksum test
    POST->>CRT: 32 KB CRT-RAM 2-pass test (55AA/AA55)
    CRT->>CRT: Nulstil VRAM, overfør 50/60Hz fonte, init 82730
    POST->>POST: 40.000 shift delay-løkke + vis banner
    POST->>RAM: Fuld RAM-test (2 passes: 55AAh + AA55h)
    RAM->>Menu: RAM OK (AL=0, JMPN 0A44h)
    Menu->>Menu: Nedtælling (venter på taster eller timer-ticks)
    Menu->>Boot: JMPN 2700h (Bootloader start)
    Boot->>Boot: Læs NVRAM byte 25 (boot-enhed)
    Boot->>FDC: Floppy reserve (028Eh), Motor ON (0288h)
    FDC->>FDC: Restore til spor 0 (recalibrate)
    FDC->>Boot: Indlæs spor 0 sektor 1 til 001Ah:0000h
    Boot->>CPU: JMPF [001Ah] (Overdrag kontrol til OS bootsektor)
```

---

## 5. Hardware I/O Port Map

| I/O Port | Enhed | Funktion i Boot-PROM |
|---|---|---|
| `0000h` | 8259A PIC | ICW1 (initialisering: `0x19`) |
| `0002h` | 8259A PIC | ICW2 (vektor-offset `0x20`), OCW1 (interrupt masker) |
| `0020h` | Tastatur | Udlæsning af rå scancodes og tastaturstatus |
| `0056h` | SN76494 Lyd | Dæmpning af de 4 lydkanaler ved boot (`9Fh, BFh, DFh, FFh`) |
| `005Ah` | MM58167 RTC | RTC Data-register |
| `005Ch` | MM58167 RTC | RTC Adresse- og kontrolregister |
| `0070h` | 8255 PPI Port A | Bit 4–5: Hukommelsesstørrelse (256K, 384K, 512K, 640K) |
| `0072h` | 8255 PPI Port B | Status: Bit 1: RTC type; Bit 2: Lyd READY; Bit 6: Skærm (0=50Hz Piccoline, 1=60Hz Partner); Bit 7: iSBX multimodul (0=tilstede) |
| `0074h` | 8255 PPI Port C | Bit 4–5: NVRAM bank switch; Bit 7: Tastatur enable |
| `0076h` | 8255 PPI Kontrol | Konfigurationsord: Mode 0, Port A/B input, Port C output (`0x92`) |
| `0080h–00FFh`| NVRAM | 128 bytes CMOS NVRAM (bank 0–3 styret via port 74h) |
| `0180h–01BFh`| Palette RAM | Skærm-farvepaletter |
| `0230h` | 82730 CRT IRST | Reset af Intel 82730 tekst-coprocessor |
| `0240h` | 82730 CRT CA | Channel Attention puls til 82730 (starter kommando-eksekvering) |
| `0280h–0286h`| WD2797 FDC | Diskettecontroller Status/Command, Track, Sector, Data |
| `0288h` | FDC Kontrol | Bit 0: Drev A/B; Bit 1: Motor 0; Bit 5: DDEN; Bit 6: 1/2MHz ur |
| `028Eh` | Floppy Reserve | Reservering og ack-polling for diskettedrevet |
| `0290h` | Floppy Release | Frigivelse af diskettedrevet |
| `0300h–0316h`| iSBX Slot | Seriel kommunikation (8274 / 8251) ved remote hardware-debug |
| `FFA0h` | 80186 UMCS | Upper Memory Chip Select (`0xF838`: 32 KB boot-ROM) |
| `FFA2h` | 80186 PACS | Peripheral Chip Select (`0x3FF8`: base 0000h) |
| `FFA4h` | 80186 LMCS | Lower Memory Chip Select (`0x003A`: base-RAM) |
| `FFA6h` | 80186 MPCS | Mid-Range Peripheral Chip Select (`0x01F8`) |
| `FFA8h` | 80186 MMCS | Mid-Range Memory Chip Select (`0x90BA`: CRT-RAM D0000h) |

### 5.1 SN76494 Lydarkitektur og Afvikling

* **Hardware-opbygning:** Texas Instruments SN76494 (taktet ved 2,0 MHz via 20 MHz XTAL / 10) med 3 firkantbølge-tonegeneratorer og 1 støjgenerator (hvid/periodisk støj).
* **Autonom toneafspilning:** Chippen afspiller den valgte tonehøjde og volumen kontinuert i hardwaren, når data først er skrevet til port `0x0056`, uden videre CPU-intervention.
* **Power-On initialisering:** SN76494 har ingen hardware-reset-pin. Ved power-on har chippen tilfældige registerværdier og vil hyle for fuld styrke, medmindre den dæmpes omgående. Derfor er de 4 mute-skrivninger (`9Fh`, `BFh`, `DFh`, `FFh`) noget af det allerførste koldstartskoden udfører.
* **Programmeret lyd / musik uden realtidsløkke:** Chippen har ingen egne interrupt-ben (kun et `READY`-signal ført til 8255 PPI Port B bit 2). Programmeret musik og dynamiske lydeffekter (konvolutter/ADSR) afvikles derfor ved at lade en baggrunds-lydmotor i RAM opdatere port `0x0056` i takt med et **timer-interrupt** (f.eks. 80186 Timer 0/2 eller operativsystemets 50/100 Hz system-tick), så det styrende applikationsprogram ikke behøver køre i realtid.
* **Bip-højttaler:** Udover SN76494 har maskinen en separat 1-bit højttaler direkte forbundet til 80186 on-chip Timer 1 (`tmrout1`), som bruges til enkle systembip (ASCII BELL).

---

## 6. Systemvariabler i RAM (Scratchpad `0000:0000`–`0000:0200`)

| Adresse | Type | Betydning i Boot-PROM |
|---|---|---|
| `0000:0014h` | Byte | Bootloader status (`0xFF` = vellykket bootsektor-load) |
| `0000:0019h` | Byte | Boot-enhed (`0x00` = Drev A, `0x01` = Drev B, `0x04` = Net) |
| `0000:001Ah` | DWord | Hop-adresse til indlæst bootsektor (`JMPF [001Ah]`) |
| `0000:0065h` | Byte | NVRAM validerings-magic (`0xAA`) |
| `0000:0067h` | Byte | Forudvalgt boot-drevbogstav (`'A'`, `'B'`, `'N'`) fra tastatur |
| `0000:0120h` | Byte | Fejlflag for selftest (`0x00` = ingen fejl, `0x01` = PROM fejl, etc.) |
| `0000:0125h` | Word | Beregnet PROM-checksum eller fejlkode |
| `0000:0127h` | Word | Segment for hukommelsesfejl |
| `0000:0121h` | Word | Offset for hukommelsesfejl |
| `0000:012Dh` | Word | **Selftest statusord:** Bit 9 (`0x0200`) er **varmstart-flaget**, der springer RAM-test og nedtælling over! |
| `0000:012Fh` | Byte | Tastatur-modifier tæller (`0x02` når både Ctrl og Alt holdes) |
| `0000:0132h` | Byte | Tastatur hændelsesflag (`0xFF` = ny tast modtaget) |
| `0000:0133h` | Byte | ASCII-værdi af seneste tastetryk |
| `0000:0134h` | Byte | Rå scancode fra tastaturport 20h |
| `0000:0135h` | Word | Timer 0 tick-tæller (inkrementeres af Timer ISR) |

---

## 7. Særlige Tastatur-Genveje og Hotkeys

1. **Afbryd Selftest og Boot Straks (Ctrl + Alt + Backspace):**
   * Implementeret i `FB84:03F6`: Hvis `[012Fh] >= 2` (både Ctrl og Alt er trykket) og scancode `0x0E` (Backspace/Del) modtages, kaldes `FB84:0D28h` $\rightarrow$ `JMPN 2700h`, hvilket øjeblikkeligt afbryder selftest og hopper direkte til bootloaderen.
2. **Forudvælg Drev (Tryk `A` eller `B` under POST):**
   * Implementeret i `FB84:0474`: Tastatur-handleren gemmer tasten i `[0067h]`. Bootloaderen (`2700h`) læser denne adresse og starter direkte på det valgte drev uden at vise menuen.
3. **Selftest Menu (Tryk Mellemrum):**
   * Åbner menuen: `<0>: proceed`, `<1>: list of tests`, `<2>: enter snooper`, `<3>: change parameters`, `<4>: show hardware configuration`.

---

## 8. Fast-Boot Patch (9 bytes til < 0,5 sek. opstart)

For at få Piccolinen i MAME eller på en EPROM til altid at starte lynhurtigt som ved varmstart, patches 4 steder i `rc759-1-2.1.rom`:

```
1. Fil-offset 3D39h: 74 4D       -> EB 4D        (Spring PROM checksum over)
2. Fil-offset 3D88h: FD B8 AA 55 -> E9 21 01 90  (Spring 32 KB CRT-RAM mønstertest over)
3. Fil-offset 406Ch: 74 03       -> 90 90        (Spring 40.000 delay + 384K RAM-test over)
4. Fil-offset 44F8h: 75 6E       -> EB 6E        (Spring selftest menu-nedtælling over)
```
Med dette patch initialiseres al hardware fortsat korrekt, men maskinen booter ethvert operativsystem på under 0,5 sekunder.
