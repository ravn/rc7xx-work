# RC759 XIOS reverse engineering — progress

Plan: `tasks/memory/reference_rc759_xios_re_2026-11-20.md`  
Opus-plan dokumenteret i session 2026-11-20.

## Fase 0.1 — CFG symbol-tabel (DONE 2026-11-20)

`tools/build_xios_map.py` — Capstone 16-bit CFG-traversal fra kendte seeds.
- Output: `xios_map.json` + `xios_map.txt`
- 48 seeds, 2797 instruktioner kortlagt (~7.5% af ccpm.sys)
- Automatisk krydsreference (callers/calls) for alle symboler
- I/O-port-annotation ved OUT/IN

Kan genkøres når nye labels tilføjes.

## Fase 0.2 — Loader-model (DONE 2026-11-20)

ccpm.sys består af 5 MEMIF-moduler, alle med samme sysdat=0x06FA og
supervisor=0x0048:0x0003. Fil loades ved paragraph 0x0048 (physical 0x0480).

| # | Fil-range | Størrelse | DRI-kilde | Indhold |
|---|-----------|-----------|-----------|---------|
| 0 | 0x00080–0x0163F | 5568 B | RTM.A86 | RTM-kerne (scheduler, flags, queues) |
| 1 | 0x01640–0x026BF | 4224 B | BDOS.A86 del 1 | fil-system del 1 (file1-3.bdo) |
| 2 | 0x026C0–0x031DF | 2848 B | BDOS.A86 del 2 | fil-system del 2 + konsol I/O |
| 3 | 0x031E0–0x03ACF | 2288 B | BDOS.A86 del 3 | konsol-I/O manager |
| 4 | 0x03AD0–0x12EFF | 62512 B | XIOS+SYSDAT | RC759 XIOS (Flemming Kraglund) |

Modul 4 indeholder både SYSDAT (data-segment) og XIOS (kode), som linkes sammen.

**SYSDAT segment**: DS=0x06FA, physical 0x06FA0, fil-offset 0x06B20.
**XIOS kode**: starter ved fil 0x0B163 (= SYSDAT:0xC00).
**Dispatch-tabel**: fil 0x16A4 (inde i modul 1).

Modul 4's `mod4_init` ved 0x03B1C er bare `RETF` — faktisk init sker i XIOS'
egen `xios_init` ved fil 0x0B169 (via JMP ved 0x0B163).

## Fase 1.1 — RTM service-tabel (DELVIST DONE 2026-11-20)

RTM-kernen ved fil 0x0282 slår op i tabel ved SYSDAT+0xAA (fil 0x06BCA).
Mapping AL → tabel-indeks:

| AL-range | SI-beregning | Bemærkning |
|----------|--------------|------------|
| 0x00–0x50 | SI = AL×2 | kerne-tjenester (scheduler, memory) |
| 0x62–0x74 | SI = (AL-0x11)×2 | I/O-tjenester |
| 0x80–0xA4 | SI = (AL-0x1C)×2 | konsol/serial-tjenester |

**Verificerede handlers i den statiske binær**:

| AL | Beskrivelse | Handler-fil-offset |
|----|-------------|-------------------|
| 0x80 | poll console buffer (io_const) | **0x8517** |
| 0x87 | blocking read (io_conin) | **0x851E** |

0x851D er en padding-byte (DAS); handleren starter ved 0x851E med klassisk
funktion-prologue (`push si / push di / call ...`).

**Åbent spørgsmål**: AL=0x02 (io_read) giver handler=0x06FA, som er
SYSDAT-segment-værdien, ikke en gyldig kode-adresse. Det TYDER på at nogle
entries patches af GENSYS ved boot. Verificering via MAME-trace er næste skridt.

## Fase 1.2 — XIOS entry() ved 0x8C (DONE 2026-11-20)

`JMP entry` i XIOS-headeren peger på `POP BP / RET` ved XIOS+0x8C.

**Konklusion**: Det er en **ubrugt placeholder**. Der er ingen matchende
`PUSH BP` i init() og ingen eksterne kaldere af XIOS-header fra kode.
RC759 XIOS bruger IKKE DRI's standard JMP init/JMP entry-konvention —
alle XIOS-kald sker via:

1. Dispatch-tabellen ved CS:0x16A4 (io_const, io_conin, ...)
2. RTM service-tabellen ved SYSDAT+0xAA (RTM AL-funktioner)

Både init()-fald-gennem og JMP entry lander samme sted (0x8C) som bare returnerer.

## Fase 1.3 — Inter-modul søgeloop (DONE 2026-11-20)

XIOS+0x4EE3 har `JMP 0x4F20` (bytes E9 3A 00) — koden fra 0x4EE6 til
0x4F17 er **sprunget over** i den statiske binær.

**Konklusion**: Søgeloopet er en **GENSYS extension point** til multi-modul
XIOS-konfigurationer. Søgnøglen ved 0x2B0 (maskinkode fra RTM-kerne!) ville
aldrig matche tabellen ved 0x15F3 (boot-banner-tekst "3.1\r\nCopyright...").
GENSYS kunne patche starten til ikke at springe over, hvis der var flere
XIOS-moduler at dispatch mellem. RC759 bruger single-modul XIOS så koden
er bypass'et.

Den reelle dispatch (brugt i praksis): `JMP CS:[BX + 0x16A4]` ved XIOS+0x4F12,
med BX = funktionsnummer × 2. Dette er allerede kortlagt i xios_map.json.

## Fase 2.1 — iSBX konsol-I/O (DONE 2026-11-20) — POLLING, ikke interrupt!

**Overraskende fund**: CCPM 3.1 på RC759 bruger **polling** for konsol-input,
ikke interrupt-drevet. Der er INGEN ISR for iSBX seriel i den statiske binær.

**Konsol status-polling** (`sub_AD8E`):
```asm
AD8E: mov dx, 0x302         ; iSBX seriel data/status
AD91: in al, dx              ; læs
AD92: test al, 0x80          ; bit 7 = "data klar"?
AD94: mov ax, 0xFFFF
AD97: jne 0xAD9A              ; hvis ja, returner 0xFFFF
AD99: inc ax                  ; ellers AX = 0x0000
AD9A: ret
```

**Konsol data-læsning** (`sub_B032`):
```asm
B032: mov dx, 0x302           ; iSBX seriel
B035: in al, dx                ; læs status/data byte
B036-B05D: bit-pak til AL (bit 7→8, bit 4→4, bit 2→1, bit 1→0x20)
B05D: ret
```

Returnerer kodet statusord: bit 4 (0x80 status) → 0x08; bit 2 (strømfejl?) → 0x04;
bit 1 (overrun?) → 0x01; bit 0 (data ready?) → 0x20.

**Arkitektur**: RTM-scheduleren tillader multitasking mens konsol-polling kører.
io_const (0x282C) kalder RTM fn 0x80 der til sidst poller via 0xAD8E.
Ingen ringbuffer-udfyldning via interrupts — tegn læses direkte når RTM-polling
schedules.

Den tidlige ISR-kandidat ved 0xB110-0xB24B er **reconfigurations-kode** for
iSBX MCS1 (port 0x314/0x316), ikke konsol-input. ISR'en genbruger XIOS init()-koden
(hopper til 0xB169) for at genprogrammere iSBX-kortet.

## Fase 4.1 — io_conout og escape-sekvenser (DONE 2026-11-20)

**io_conout** (fil 0x4F8C) er en **buffer-baseret skriver** — ingen escape-parsing!

```asm
4F8C: mov dx, 0x20         ; parameter til helper
4F8F: call 0x4DAF          ; "tilføj tegn til buffer"
4F92: pop bx / pop ax
4F94: mov [bx], al          ; gem tegnet i ring-buffer
4F96: mov byte [0x8C8], 0   ; opdater status-flag
4F9B: call 0x4B29           ; "flush eller signal"
4F9E: jmp 0x4286            ; retur til hovedloop
```

**Søgte efter ESC (0x1B) i ccpm.sys**: 0 forekomster af `CMP AL, 0x1B` i nogen form.
Der er INGEN ANSI/VT terminal-escape-parser i XIOS.

**i82730 CRT-kommandoer** sendes via port 0x230 (reset) + 0x240 (channel attention).
Kun 4 kaldesteder — og de er initialisering, ikke terminal-tolkning:
- Fil 0x7BFE: init-sekvens (reset + CA)
- Fil 0x9607: "post command to CRT and wait for completion" (polling [0x5FA4])
- Fil 0xB9B7: mode-switching

**Konklusion**: 
- XIOS leverer tegn RÅ til en lokal ring-buffer per konsol
- CRT-chip (i82730) læser direkte fra VRAM via DMA
- Terminal-escape-sekvenser (hvis understøttet) må være implementeret:
  1. I et separat screen-manager-modul (ikke fundet i ccpm.sys)
  2. ELLER håndteres kun af GSX-driveren (dd759*.sys) i grafik-mode
  3. ELLER CCPM's console er basalt rå (ingen cursor-movement via ESC)

**For dansk-fasen**: Terminal-escape-dansk-kodning er IKKE issue for XIOS
niveau. Dansk håndteres via:
- Tastatur-XLAT-tabel (fase 4.2: 0x2C52)
- Boot-banner strenge (ordene "hoved lager", "Diskette", "konsol" m.fl.)
- ASCII-niveau tegn-koder (ÆØÅ via høj-bit eller ISO-646 DK {|}[\\])

## Fase 5.1 — dd*.sys er GSX-86 drivere, ikke XIOS drivere (DONE 2026-11-20)

**Opklaring**: dd*.sys er IKKE XIOS device drivers — de er **GSX-86 drivere**
(Graphics System Extension fra Digital Research). "Not Enough Disk Space for
Object List" er en GSX-specifik fejl: GSX bufferer tegne-kommandoer i "object
lists" på disk (`GSXTMP.$$$`) når RAM-bufferen er fuld.

**Driverklasser**:
- `dd759*.sys` (12 varianter, 7.9–8.6 KB): RC759 SKÆRM-drivere
  - Konvention: h/m × d/m-suffix × 1/4 (resolution × mode × farve-antal)
- `dd604*.sys` (4 varianter, 16.6 KB): PRINTER-drivere
  - C. Itoh 8510A HR A4 (dot-matrix, sort/hvid + color varianter)
- `dd621.sys` (13.8 KB): plotter? (indeholder DRI C runtime 1.10)

**Status**: Alle 12 dd759*.sys er ALLEREDE fuldt reverse engineerede i
`rc700-gensmedet/rc759-gsx/` (fælles `src/dd759.a86` kilde, 100% byte-match
mod `originals/`, verificeret 2026-11-01). Se:
- `rc700-gensmedet/rc759-gsx/notes/01-initial-findings.md`
- `rc700-gensmedet/rc759-gsx/notes/04-gsx11-source-comparison.md`
- `tasks/memory/reference_rc759_82730_graphics.md` (hvordan GSX tegner via
  82730's programmerbare char-generator)

Fase 5.1 behøver intet yderligere arbejde fra RC759 XIOS RE-sporet.
Issue #17 kan lukkes med pointer til eksisterende arbejde.

## Fase 4.2 — Tastatur HLE (DONE 2026-11-20)

Tastatur-handler ved **0x7A99** (ikke ISR, hybrid polling/interrupt):
```asm
7A99: PUSHA                  ; gem alle registers
7AA1: push ds / pop es        ; ES = DS
7AA3: CALL 0xAF11             ; send EOI
7AA6: IN AL, 0x20             ; læs scancode fra tastatur
7AA8: mov cs:[0x1044], al     ; gem scancode i buffer
7ABE: mov bx, 0x2C52          ; XLAT-tabel pointer
7AC1: XLATB                   ; konverter scancode → tegn
7AC2: mov cs:[0x1040], al     ; gem konverteret tegn
7AC9: call 0x78C0             ; videregiv til RTM
...
7B67: POPA / RET              ; returnér (NB: ikke IRET)
```

**EOI-helper ved 0xAF11**:
```asm
AF11: mov al, 0x20            ; EOI command
AF13: out 0, al               ; send til 8259A PIC
AF15: mov dx, 0xFF22          ; 80186 PCB EOI register
AF18: mov ax, 0x8000          ; non-specific EOI
AF1B: out dx, ax
AF1C: ret
```

**Konklusion**: Både konsol OG tastatur bruger **polling-model**, ikke interrupts.
EOI'en sendes dog fordi handleren kaldes efter en INT-indikation (sandsynligvis
via RTM-flag). Scancode-tabellen ved 0x2C52 er 256 bytes, muligvis DS-afhængig
ved runtime (statisk form ser ud som kode). Dansk-mapping (ÆØÅ/æøå) er
til stede men kræver yderligere analyse under runtime.

## Status 2026-11-20 (dagsopsummering)

**Gennemført**: 6 af 11 faser i Opus-planen (fase 0.1, 0.2, 1.1, 1.2, 1.3, 2.1).
**Instruktioner kortlagt**: 2797 (udvides automatisk når seeds tilføjes).
**Åbne issues** (ravn/rc7xx-work):
- #16 Verificer RTM fn 2 patches io_read handler ved runtime
- #17 Disassembler dd759*.sys device drivers
- #18 Kortlæg dansk oversættelse (strings + ÆØÅ + escape-sekvenser)
- #19 MAME: verificer behov for port 0x060 (i82730 command block) emulation

**Vigtigste arkitektoniske fund**:
1. RC759 XIOS bruger IKKE DRI's standard JMP init/JMP entry — alle kald via
   dispatch-tabel ved CS:0x16A4 + RTM service-tabel ved SYSDAT+0xAA.
2. GENSYS extension point ved XIOS+0x4EE3 er bypass'et (single-modul XIOS).
3. **Konsol-input bruger POLLING, ikke interrupts** (sub_AD8E + sub_B032).
4. DPC delt-disk-reservation forklarer port 0x28E/0x290 i io_read/io_write.

## Fase 3.1 — FDC/DMA fuld annotation (DONE 2026-11-20)

**io_read-kæden** (statisk bekræftet):
```asm
0A05: push es
0A06: mov cx, 2       ; RTM fn 2 = disk I/O
0A09: jmp 0x313       ; → RTM-dispatcher (DS=SYSDAT, kalder 0x282)
```
RTM fn 2 patches af GENSYS ved boot — statisk binær har tabel-entry = SYSDAT-segment-adresse
(0x06FA), ikke en kode-adresse. Runtime-tabellen sættes til fdc_fcr_setup-kæden.

**io_write (0x0A6B)**: Betinget — checker `[bx+0x13]` (dirty flag), springes over hvis ren.

**fdc_fcr_setup (0x09D4E)**:
```asm
OUT 0x288, AL    ; Floppy FCR: drive/motor/precomp
CMP CH, 0        ; motor-delay?
JNE .done
MOV DX, 0x3C / MOV CL, 0x8D
CALL 0x78D3      ; RTM-timer (cooperative delay)
```

**fdc_send_cmd (0x09F06)**: `OUT 0x280 (WD2797 cmd), AL → CALL fdc_wait`

**fdc_wait (0x09F4D)** — *cooperative wait*, ikke busy-poll:
```asm
MOV byte cs:[0x376E], 1   ; sæt interrupt-venteflag
MOV DX, 8
CALL 0x78D1               ; RTM sover (yield), vågner ved interrupt
```

**fdc_read_path (0x0A00B)**: `OUT 0x280 (WD2797 Read Sector) → fdc_wait → JMP 0xA13C`

**fdc_isr @ 0x0A2BE** *(fejlnavnet fdc_force_int — rettes)*: **Dette er FDC-ISR'en**:
```asm
OUT 0x280, 0xD8   ; Force Interrupt til WD2797
...
OUT 0xFF22, 0x8000  ; 80186 PCB: non-specific EOI
IRET
```

**floppy_ack (0x0AC27)**: DPC-reservation via to separate kanaler:
```asm
; Drev 0: port 0x292 (DMA-ack)
OUT 0x292, 0xFF → IN 0x292 → test bit 7  (0=ikke klar, 1=klar)
; Drev 1: port 0x28E (DPC-ack)
OUT 0x28E, 0xFF → IN 0x28E → test bit 7
```

**floppy_status_check (0x0AD64)** — **NY port opdaget**:
```asm
IN AL, 0x28C    ; test bit 4 (DMA ready?) + bit 3 (motor on?)
IN AL, 0x260    ; drev 1 tilsvarende
→ 0xFFFF hvis klar
```
Port 0x28C og 0x260 var ikke i hardware-kortet. Muligvis FCR-status read-back.

**fdc_release (0x0CB31)**:
```asm
OUT 0x290, AL       ; frigiv DPC
MOV cs:[0x5E42], 0  ; ryd DPC-reservation-flag
```

**Nyt hardware-korttillæg** (manglede i ref):
| Port | Retning | Funktion |
|------|---------|----------|
| 0x28C | R | Floppy status/ready (drev 0) |
| 0x260 | R | Floppy status/ready (drev 1) |
| 0x292 | R/W | Floppy DMA-acknowledge |
| 0x294 | W | DMA-kanal/scroll (uafklaret) |

**Omdøbning i symbolkortet**: `fdc_force_int` → `fdc_isr`; `crt_fcr_cmd` → navn TBD
(den skriver til 0x288+0x280+0x294, ikke CRT-porte).

**#16-status**: Statisk analyse bekræfter at RTM fn 2 patches ved boot. MAME-trace
kan verificere den præcise handler-adresse, men arkitekturen er klar.

---

## Fase 6.1 — i82730 CRT-driver (DONE 2026-11-20)

**Afgørende fund: Port 0x060 bruges ALDRIG i ccpm.sys.** Nul søgeresultater for
`OUT 0x060` eller `MOV DX, 0x060`. MAME behøver IKKE implementere port 0x060 for
at køre CCPM 3.1 korrekt. **Issue #19 lukkes.**

i82730 styres udelukkende via:
- **0x230** (IRST reset): 1 sted — kun ved init
- **0x240** (Channel Attention): 3 steder — init, post-cmd-loop, mode-switch

**crt_init_reset+CA @ 0x7BFE**:
```asm
OUT 0x230, AX    ; IRST (hardware reset af i82730)
OUT 0x240, AX    ; Channel Attention
...
OUT 0xFF5E, 0xC003/0xC002  ; 80186 PCB timer-register (display timing?)
LCALL cs:[0x4325]           ; far callback (sandsynligvis VRTC-handler)
CALL 0xAF11                 ; EOI
```

**crt_post_cmd+wait @ 0x9607** (hvad der sendes til 0x240 bestemmes af kalderen):
```asm
OUT 0x240, AL              ; Channel Attention
CMP cs:[0x5FA4], AL / JE . ; poll completion-flag (sættes af VRTC ISR?)
MOV cs:[0x5FA4], 0x900     ; reset status
RET
```
Completion signaleres via shared variable — XIOS sender CA og venter på VRTC-ISR.

**crt_mode_switch @ 0xB9B7**:
```asm
OUT 0x240, AL          ; Channel Attention (mode-kommando)
; Clear VRAM
MOV ES, cs:[0x2C45]    ; VRAM segment
REP STOSW 0xFFFF × 0x4000 words  ; clear 32 KB VRAM
; Upload charset
LDS SI, cs:[0x6228]    ; charset-pointer
LODSB / SHL AX,5       ; tegn-index × 32 → VRAM-offset
MOV CX, 0xA / STOSW × 10  ; 10 × 2 bytes = 20 B per glyph-row
```
Charset-data hentes fra en far-pointer — kan opdateres runtime (f.eks. Danish charset).

**crt_fcr_cmd @ 0xC08A** *(forkert navn — skriv til floppy/DMA, ikke CRT)*:
```asm
OUT 0x288, AL    ; Floppy FCR
IN  AL, 0x280    ; WD2797 status
OUT 0x294, AL    ; ukendt port (DMA-kanal scroll-offset?)
```
Beregner scroll-offset fra en far-pointer (`cs:[0x4225]`) og udfylder en tabel ved
`cs:[0x3932]`. Muligvis displayscroll i forbindelse med floppy-DMA-state.

**Konklusion**:
- RC759 XIOS bruger i82730 via IRST+CA-protokol (reset+attention) — klassisk 82730 model
- Ingen DMA-setup-kode for 82730 i XIOS (DMA-kanaler konfigureres sandsynligvis af CRT-
  command blocks i VRAM, styret af 82730 selv)
- port 0x060 er i82730 "Command Block Busy" (CBB) — bruges KUN hvis softwaren poller
  CBB-status; RC759 XIOS bruger i stedet completion-flag i SYSDAT ([0x5FA4])

---

## Fase #18 — Dansk tegnsæt og ÆØÅ-encoding (DONE 2026-11-20)

### Encoding: ISO-646-DK (streng substitution)

Alle danske strenge i ccpm.sys bruger **ISO-646-DK**:

| Byte | Tegn | Eksempel i kode → læsning |
|------|------|--------------------------|
| 0x5B | Æ | — |
| 0x5C | Ø | — |
| 0x5D | Å | — |
| 0x7B | æ | `indl{sni` → "indlæsning" |
| 0x7C | ø | (strenge med ø) |
| 0x7D | å | `}bnes` → "åbnes", `lagergr{nse` → "lagergrænse" |

Ingen ISO-8859-1 i tekststrenge — alle 0xC6/0xD8/0xC5-forekomster er kode-bytes.

### Danske UI-strenge (alle i modul 4, ISO-646-DK)

```
0x0B34E: "759 SKÆRMTRIMNING"
0x0B361: "Markør Blink"  "Markør Højde"  "Blød Rulning"
0x0B397: "Sluk Skærm   sort  blå  grøn  cyan  rød  magenta  gul  hvid   NEJ JA"
0x0B42B: "Dynamisk  Bufferet  Buffer  Låst  LÅS  - Tryk på en tast"
0x0B4F9: "** Venter på fælles diskettestation"
0x0B59B: "PICCOLINE XIOS version 2.3 - Marts 1985"
0x0B767: "Winchester disk x har dårlig konfigurations sektor"
0x10E20: "Program indlæsning"
0x10F04: "Løsen passer ikke"
0x11146: "Program løsen: "
0x111DA: "Menu kø kan ikke åbnes"
0x111F5: "Ulovlig lagergrænse, (16-768 K)"
```

### Keyboard layout (dansk QWERTY) ved 0x9802

```
0x09802: "qwertyuiopæå\r"    (lowercase rad 3)
0x0981D: "øzxcvbnm,./"      (lowercase rad 4)
0x09865: "QWERTYUIOPÆÅ\r"   (uppercase rad 3)
0x09880: "ØZXCVBNM<>?"      (uppercase rad 4)
```

XLAT-tabel ved 0x2C52 (256 bytes): high-bit værdier er special keys, ikke
printable. Danske bogstaver sidder ved ISO-646-DK-positionerne i ASCII-delen.

### ESC-sekvenstabel ved 0x112BD

RC759-specifik escape-sæt (ikke VT100):
```
ESC M         → Reverse Index (scroll up)
ESC : <A..o>  → ~16 kommandoer (cursor-movement, scroll, erase, ...)
```
Behandles af konsol-manager (modul 3), ikke af XIOS `io_conout` —
bekræfter fase 4.1-fund (io_conout er rå buffer-skriver).

### Charset ved 0x7C55

Charset-tabellen indeholder eksplicit Æ Ø Å og æ ø å ved ISO-646-DK-positionerne.
i82730 character generator lades med disse glyphs ved mode-switch.

---

## Status 2026-11-20 (afslutning)

**Alle 11 Opus-faser + #18 gennemført**.

**Åbne issues**:
- **#16**: LUKKET (MAME-trace 2026-11-20 — se nedenfor)
- **#17**: LUKKET (fase 5.1)
- **#18**: LUKKET (ovenfor)
- **#19**: LUKKET (fase 6.1)

## #16 — RTM fn 2 runtime-verifikation (DONE 2026-11-20, MAME-trace)

MAME Lua-trace ved t=301s emuleret (CCPM 3.1 fuldt bootet, menu kørende).
Metode: `emu.register_frame_done` + `manager.machine.devices[":maincpu"].spaces["program"]:read_u16()`.

**RTM service-tabel ved runtime** (SYSDAT+0xAA = physical 0x704A):

Tabellen bruger **kodet format**: `0xMMFF` = modul×0x100 + funktionsnummer (inter-modul kald).

| AL | Beskrivelse | Runtime-adresse | Fortolkning |
|----|-------------|-----------------|-------------|
| 0x02 | **io_read** | **0x0401** | Modul 4 (XIOS), fn 1 |
| 0x80 | io_const (poll) | **0x0306** | Modul 3 (BDOS3), fn 6 |
| 0x87 | io_conin (blocking) | **0x8205** | Modul 2 (BDOS2), fn 5 |

**Konklusion**: RTM fn 2 (`io_read`) patches til `0x0401` = XIOS modul 4, funktion 1.
Det er XIOS IO_READ-handleren leveret via den inter-modul dispatch-mekanisme
(CX = modul×0x100 + fn) som vi kortlagde i fase 3.1. Statisk analyse var korrekt —
GENSYS patcher tabellen med modul/funktionsnummer, IKKE direkte kodepointere.

Alle issues (#16-#19) nu lukkede. RE fuldstændig afsluttet.

**Vigtigste arkitektoniske fund**:
1. XIOS bruger IKKE DRI's standard JMP init/JMP entry
2. Konsol-input er **polling** via RTM-scheduler (ikke interrupts)
3. FDC-I/O er **cooperative yield** — fdc_isr er en rigtig ISR med IRET
4. i82730 styres via IRST+CA — port 0x060 bruges **aldrig**
5. Dansk tegnsæt: **ISO-646-DK** gennemgående
6. ESC-parser er i konsol-manager (modul 3), ikke i XIOS io_conout

---

## BDOS/MEM/CIO dispatch-tabel-dump (GENNEMFØRT 2026-11-20)

MAME runtime-trace via `tasks/rc75x-ccpm/tools/run_bdos_dispatch_dump.sh` ved t=301s.
Modulernes placering og dispatch-tabeller verificeret direkte i RAM og SYSDAT:

| Modul | DRI-komponent | CS | Fysisk adresse | Dispatch-tabel | Antal funktioner |
|-------|---------------|----|----------------|----------------|------------------|
| 0 | **SUP + RTM** | `0x0048` | `0x00480` | `SYSDAT+0xAA` | RTM-service |
| 1 | **BDOS** (filsystem) | `0x01A4` | `0x01A40` | `CS:0x006C` | 26 funktioner |
| 2 | **MEM** (hukommelse) | `0x02AC` | `0x02AC0` | `CS:0x004C` | 13 funktioner (1:1 match med `MEMIF.MEM`) |
| 3 | **CIO** (tegn-I/O) | `0x035E` | `0x035E0` | `CS:0x004C` | 29 funktioner (1:1 match med `CIOIF.CIO`) |
| 4 | **XIOS + SYSDAT** | `0x03ED` | `0x03ED0` | `CS:0x16A4` | RC759 XIOS (Flemming Kraglund) |

Alle 13 MEM-funktioner og 29 CIO-funktioner identificeret og tilføjet som labels i `gen_nasm.py`.
Se `HANDOFF-2026-11-20.md` for fuld funktionsfortegnelse.

---

## Model B+2: Fuld symbolisering af branch-instruktioner og labels (GENNEMFØRT 2026-11-20)

`tasks/rc75x-ccpm/tools/convert_branches_b2.py`:
1. **Instruktionskonvertering (B)**:
   - Alle 5.184 direkte branch-instruktioner i `ccpm.asm` (`call`, `jmp short`, `jmp near`, `j<cc>`, `loop`, `jcxz`) er konverteret fra `db ... ; mnem 0x...` til rigtige NASM-instruktioner med symbolske labels.
   - 0 direkte branches med numeriske adresser tilbage i koden.
2. **Systematisk navngivning (2)**:
   - 619 subroutines er navngivet `sub_XXXXX` (eller meningsfuldt DRI-navn som `bdos1_...`, `mem_...`, `cio_...`, `rtm_...`, `xios_...`).
   - 2.369 lokale hop er navngivet `loc_XXXXX`.
   - 509 manglende branch-labels oprettet og indsat på de korrekte adresser.
   - Alle tidligere generiske `L_XXXXX:` labels er erstattet.
3. **Verifikation**:
   - Reassembled med `rc759-nasm` Docker-container.
   - Verificeret mod original `ccpm.sys`: **PASS (77.568 bytes, 100% byte-identisk)**.

---

## Fuld semantisk DRI-identifikation af subroutines i Modul 1, 2 og 3 (GENNEMFØRT 2026-11-21)

Via kildekodematching mod DRI CCP/M 3.1 (`scratch/ccpm31-src/`):
- **Modul 2 (MEM — 12 subroutines, 100% identificeret)**:
  - `mem_free_memory` (0x028BC, `CPMMEM.MEM`)
  - `mem_try_mau` (0x02AE0, `MEMORY.MEM`)
  - `mem_take_scl` (0x02B57, `MEMORY.MEM`)
  - `mem_free_mau_call` (0x02C30, `MEMORY.MEM`)
  - `mem_mau_split` (0x02E4A, `MAU.MEM`)
  - `mem_mau_collapse` (0x02E72, `MAU.MEM`)
  - `mem_mau_release` (0x02F0A, `MAU.MEM`)
  - `mem_mau_insert` (0x02F34, `MAU.MEM`)
  - `mem_mla_value` (0x02FA5, `ML.MEM`)
  - `mem_ml_insert` (0x0310B, `ML.MEM`)
  - `mem_getmd` (0x03125, `UTIL.MEM`)
  - `mem_freemd` (0x03148, `UTIL.MEM`)
- **Modul 3 (CIO — 27 subroutines, 100% identificeret)**:
  - `cio_xios_far_call`, `cio_xios_call` (0x03270, 0x03276, `CIOIF.CIO`)
  - `cio_lcb_verify`, `cio_ccb_verify`, `cio_ciodetach`, `cio_condetach_dev`, `cio_wake_disp`, `cio_conassign_match`, `cio_getccbadr`, `cio_getccbadr_spec`, `cio_getlcbadr` (0x03286–0x034C7, `CONSOLE.CIO`)
  - `cio_dirio_status`, `cio_set_raw_mode`, `cio_clr_raw_mode`, `cio_chk_ctrlp`, `cio_conout`, `cio_chk_cmode`, `cio_ctlout`, `cio_tabout`, `cio_crlf`, `cio_prcsmsg`, `cio_constf`, `cio_coninf`, `cio_conout_sleep`, `cio_conoutf`, `cio_listf`, `cio_goxios` (0x035CF–0x03A3F, `CHARIO.CIO`)
- **Modul 1 (BDOS — 26 subroutines, 100% identificeret)**:
  - 26 interne hjælpefunktioner for filsystemet, stakskift, procesaktivering (`bdos1_set_p_ready`, `bdos1_calc_abs_para`, `bdos1_calc_record_offset`, `bdos1_mxdisk_sync`, `bdos1_mxdisk_unsync`, `bdos1_wake_next_process` m.fl.).
- **Modul 0 (SUP+RTM — 29 subroutines, 100% identificeret)**:
  - 29 interne funktioner for proces-dispatch, tidsformatering, CLI og parsing (`rtm_func_check`, `cli_parse_tail`, `cli_crlf`, `cli_prchar`, `cli_prtime`, `cli_prnum`, `cli_prfilnam`, `cli_prdisk`, `cli_prcusp`, `cli_prcsm`, `cli_prtyp`, `cli_prnam`, `cli_flclse`, `cli_flopn`, `cli_open_wait`, `cli_osif`, `cli_sync`, `cli_unsync`, `cli_pfn`, `cli_conasn`, `load_tblsrch`, `load_group`, `load_xfer`, `rtm_put_drl`, `rtm_get_pmem`, `parse_setfld`, `parse_delim`, `parse_debl`, `parse_fcbi`).

---

## Modulær opdeling af ccpm.asm & udskillelse af RSP-processer (GENNEMFØRT 2026-11-22)

Den oprindeligt monolitiske assembly-fil (39.500 linjer) er nu fuldt modulariseret i 5 kerne-/drivermoduler plus 5 selvstændige RSP-processer i `tasks/rc75x-ccpm/`, bundet sammen via `%include` i master [ccpm.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/ccpm.asm):

### Kerne- og drivermoduler:
1. `mod0_rtm.asm` (2.654 linjer, fil 0x00000–0x0163F, 5.568 B): Supervisor & Real-Time Monitor
2. `mod1_bdos.asm` (2.217 linjer, fil 0x01640–0x026BF, 4.224 B): BDOS filsystem
3. `mod2_mem.asm` (1.608 linjer, fil 0x026C0–0x031DF, 2.848 B): Hukommelsesmanager (MEMIF.MEM)
4. `mod3_cio.asm` (1.372 linjer, fil 0x031E0–0x03ACF, 2.288 B): Tegn-I/O (CIOIF.CIO)
5. `mod4_xios.asm` (24.776 linjer, fil 0x03AD0–0x0FD3F, 49.776 B): RC759 Hardware XIOS & SYSDAT

### Resident System Processes (RSP):
6. `rsp_tmp759.asm` (2.397 linjer, fil 0x0FD40–0x1156F, 6.192 B): Terminal Message Processor (CLI/kommandofortolker)
7. `rsp_clock.asm` (380 linjer, fil 0x11570–0x117CF, 608 B): Tids-/datostyring via systemtick (venter på Flag 2)
8. `rsp_pin.asm` (1.704 linjer, fil 0x117D0–0x125DF, 3.600 B): Process INput (tastatur- og linjeeditering for Piccoline)
9. `rsp_vout.asm` (1.155 linjer, fil 0x125E0–0x12E5F, 2.176 B): Virtual OUTput multiplexer (skærmoutput)
10. `rsp_scroll.asm` (102 linjer, fil 0x12E60–0x12EFF, 160 B): Blød rulning via Intel 82730 tekstprocessor og MXdma0

Reassembly verificeret via Docker `rc759-nasm`: **PASS (77.568 bytes, 100% byte-identisk)**.

## SW1400 CCP/M-86 3.1 Distributionsanalyse & Målidentifikation (2026-11-22)

Baseret på **Bits:30005381** (`CCPM_v3.1_releasenotes.pdf`, dateret 03.02.1987) og scanning af de 4 distributionsdisketter (`scratch/rc759-pce/images/disk[1-4].img`):

1. **Vores målbinær (`ccpm.sys`, 77.568 bytes) er `CCPM1.SYS`**:
   - 100% byte-for-byte identisk med `CCPM1.SYS` på Disk 3/4.
   - Konfiguration: **1 virtuel konsol uden netværk** (`nvcns = 1`, `xpcns = 1`, 9 CCBs, 3 LCBs).
   - Linket med **`XIOS1.CON`** (25.728 bytes, 99,4% blok-identisk med modul 4).
   - 4-konsol modparten er **`CCPM4.SYS`** (87.168 bytes, linket med **`XIOS4.CON`**, 29.440 bytes, `nvcns = 4`).

2. **Udtræk af officielle kerne-moduler (`.CON`) og RSP-processer (`.RSP`)**:
   - Udtrækket til `scratch/tmp/dist/` via nyudviklet værktøj `tasks/rc75x-ccpm/tools/cpm_extract.py`:
     - `BDOS.CON` (15.744 B), `CIO.CON` (5.504 B), `MEM.CON` (6.144 B), `RTM.CON` (7.552 B), `SUP.CON` (5.632 B)
     - `SYSDAT.CON` (3.328 B), `XIOS1.CON` (25.728 B), `XIOS4.CON` (29.440 B)
     - `CLOCK.RSP` (640 B), `PIN.RSP` (3.328 B), `SCROLL.RSP` (640 B), `TMP759.RSP` (7.168 B), `VOUT.RSP` (2.944 B)
   - Dokumentation samlet i `tasks/rc75x-ccpm/distribution_sw1400.md`.

3. **Afkodning af XIOS-konfigurationstabel (`struct xios_table`)**:
   - Identificeret ved `SYSDAT:0x0C0C` (fil-offset `0x77AC`):
     - `xt_ticks_sec = 60` (60 Hz VSYNC systemtick).
     - `xt_nvcns = 1` (1 virtuel konsol).
     - Drev-tabel `xt_dphtab`: Drev A = `0x3942`, Drev B = `0x3956`, Drev M (M-Disk) = `0x3A32`.
   - Tidligere fejlagtig adskillelse som kode (`aad 0xe`, `inc dx`, `cmp [bp + 0x39], dx`) oprettet som strukturerede data i `mod4_xios.asm`.


Alle 65 subroutines er opdateret i `tasks/rc75x-ccpm/ccpm.asm` og `KNOWN_LABELS` i `tasks/rc75x-ccpm/tools/gen_nasm.py`.

## NVRAM / NVM Komplet Specifikation & Scroll-mode (2026-11-22)

1. **Udtømmende NVRAM specifikation etableret**:
   - Oprettet [tasks/rc75x-ccpm/nvram_map.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/nvram_map.md) med samtlige bytes 0–127 afkodet og verificeret mod *Programmer's Guide* kapitel 3 og XIOS-kildekoden.
   - Alle tidligere gættede bytes i default-konfigurationen (`0x0D`–`0x35`) er nu 100% verificerede facts:
     - `0x0D=0x90`: iSBX 351 seriel kanal (9600 baud, virtuel konsol).
     - `0x0E=0x04`: 1 stopbit, ingen paritet.
     - `0x11=0xC0`: 8 databits pr. tegn.
     - `0x12=0x01/0x10`: CRT scroll mode (4 MSB: 0=line scroll, 1=soft scroll).
     - `0x13=0x21`: Cursor (2 linjers højde, blinkende).
     - `0x14=0x05`: Floppymotor slukketid (5 sekunder).
     - `0x16=0x07`: Forgrundsfarve (hvid, normal intensitet).
     - `0x1B=0x00`: M-disk (RAM-disk) størrelse (0 KB standard).
     - `0x35=0xFF`: Maskin-ID (`0xFF` = RC759 Piccoline, `0x00` = RC750 Partner).
   - Checksum-regel dokumenteret: $\sum_{i=0}^{95} \text{byte}[i] \pmod{256} = \text{0xAA}$.

2. **Kortlægning af blød vs. hård rulning**:
   - Konsol-flag: `[bx + 0x71]` (og global standard `[cs:0x2c08]`).
   - `0` = Hård rulning (*Line/Jump Scroll*): Opdaterer 82730 displayliste direkte.
   - `1` = Blød rulning (*Soft Scroll*): XIOS signalerer Flag 4 (vækker `SCROLL.RSP`) og synkroniserer med Flag 9/10.
   - Dynamisk skift via escape-koder:
     - `ESC <244>` (`0x1B, 0xF4`): Set Soft Scroll (`mov byte [bx + 0x71], 1`).
     - `ESC <245>` (`0x1B, 0xF5`): Set Line Scroll (`mov byte [bx + 0x71], 0`).

3. **Skærmarkitektur og -håndtering: Piccoline vs. Partner**:
   - Oprettet [screen_architecture_piccoline_vs_partner.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/screen_architecture_piccoline_vs_partner.md).
   - Beskriver de to fundamentale forskelle:
     - **Skærm-RAM (0 KB vs. 24 KB)**: Piccoline bruger 32 KB dedikeret CRT-RAM uden for system-RAM via Intel 82730 coprocessor; Partner stjæler de øverste 24 KB af system-RAM til sit frame-buffer.
     - **Interrupthandlere**: På Partner bevares og gendannes INT 1, INT 3 og INT 0xE1 for at beskytte maskinens indbyggede ROM-debugger; på Piccoline overtager XIOS selv INT 3 (`CS:0x471E`).
   - Indeholder historisk og ingeniørmæssig analyse af, hvorfor Regnecentralen valgte disse to løsninger og forenede dem i ét dynamisk tilpassende XIOS.

## RSP Grænserevision & Fuldførelse af CLOCK.RSP & PIN.RSP (2026-11-22)

1. **Afkodning af GENCCPM-pakkede RSP-strukturer**:
   - `GENCCPM` adskiller koden og dataene i to segmenter pr. proces og placerer Data Segment først (`RSPHDR` + `PD` + `UDA`) efterfulgt af Code Segment.
   - Reelle grænser og segmentstørrelser:
     - `rsp_tmp759.asm`: `0x0FD40`–`0x1142F` (TMP kode & data)
     - `rsp_clock.asm`: `0x11430`–`0x115EF` (CLOCK Data 320 B + Kode 128 B = 448 B)
     - `rsp_pin.asm`: `0x115F0`–`0x125DF` (PIN Data 480 B + Kode)
   - `rsp_clock.asm` er 100% symboliseret, kommenteret og verificeret mod Digital Research kilderne (`CLOCK.A86`).
   - PIN dataområdet (480 B) er flyttet til `rsp_pin.asm`.

## Kortlægning og Symbolisering af samtlige 54 INT 28H Funktioner (2026-11-22)

1. **Udtømmende kortlægning af INT 28H funktioner**:
   - Oprettet [int28h_functions_map.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/int28h_functions_map.md) med samtlige 54 funktioner (Funktion 0–53) dokumenteret og verificeret mod *PICCOLINE Programmer's Guide v2*, Appendix A (*Int-28h Function Interface PICCOLINE*, side 183–202).
   - Beskriver kaldeparametre, returværdier, registre og implementering i Flemming Kraglunds XIOS for alle 54 funktioner.
2. **Rekonstruktion af INT 28H dispatch-tabellen i `mod4_xios.asm`**:
   - Den tidligere rå disassemblering ved `0x0784C`–`0x078B7` (108 bytes, 54 ord) er erstattet af den strukturerede tabel `int28h_jump_table`.
   - Etableret `xios_code_base` ved `0x06BA0` som grundlag for CS-offset beregning: `dw target - xios_code_base`.
   - Alle 54 funktions-indgangspunkter er forsynet med beskrivende labels (`xios_int28_fn_...`).
   - Fejldisassemblering af kassettebånd-hovedlæsning (`0x0C6B6`) rettet til `call sub_0C9D9`.
3. **Reassembly-verifikation**:
   - `rebuild_and_verify.sh`: **PASS (77.568 bytes, 100% byte-identisk mod original ccpm.sys)**.

## Fuld Genskabelse af Samtlige 5 RSP-Moduler som Selvstændige Moduler (2026-11-23)

Samtlige 5 Resident System Processes (RSP) fra Regnecentralen Piccoline SW1400 CCP/M-86 release 3.1 er nu fuldstændigt rekonstrueret som selvstændige assemblerkilder, kompileret rent via Docker `rc759-nasm` og verificeret **100% byte-identiske (0 bytes difference)** mod de originale distributionsbinærer:

| Modul | Fil | Størrelse | Funktion | Status |
|-------|-----|-----------|----------|--------|
| **TMP759.RSP** | `tmp759.asm`, `rsp_tmp759.asm`, `rsp_tmp759_data.asm` | 7.168 B | Piccoline CLI/kommandofortolker, 14 kommandoer, RC-Net | **100% PASS** |
| **SCROLL.RSP** | `scroll.asm` | 640 B | Intel 82730 smooth scrolling driver & DMA-synkronisering | **100% PASS** |
| **CLOCK.RSP** | `clock.asm`, `rsp_clock.asm` | 640 B | TOD ur & statuslinje, system-tick flag 2 | **100% PASS** |
| **PIN.RSP** | `pin.asm`, `rsp_pin_code.asm`, `rsp_pin_data.asm` | 3.328 B | Process INput, tastatur- og linjeeditering | **100% PASS** |
| **VOUT.RSP** | `vout.asm`, `rsp_vout_code.asm`, `rsp_vout_data.asm` | 2.944 B | Virtual OUTput multiplexer, skærmkøer (VOUTQ, VINQ, VCMXQ) | **100% PASS** |

### 1. SCROLL.RSP (Intel 82730 Smooth Scroll Driver)
- Oprettet [tasks/rc75x-ccpm/scroll.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/scroll.asm).
- Afkodet: 108 bytes 8086 kode, der koordinerer blød rulning per pixel-linje på Piccoline via Intel 82730 tekstprocessor og Intel 80186 DMA kanal 0 (`INT 28h, AL=2`), beskyttet af mutex `"MXdma0  "` og synkroniseret via System Flags 4, 7, 9 og 10.
- Bygget via Docker `rc759-nasm` og verificeret mod `scratch/tmp/dist/SCROLL.RSP`: **100% byte-identisk PASS (0 bytes diff)**.

### 2. TMP759.RSP (Terminal Message Processor / Piccoline CLI)
- Oprettet [tasks/rc75x-ccpm/tmp759.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/tmp759.asm) og [tasks/rc75x-ccpm/rsp_tmp759_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_tmp759_data.asm).
- Fuld 7.168 bytes selvstændig RSP-pakke (128 bytes CMD-header, 5.872 bytes kode via `rsp_tmp759.asm`, 1.120 bytes data via `rsp_tmp759_data.asm`).
- Komplet symbolisering af samtlige 14 kommandorutiner:
  - `cmd_user` (`USER` / `BRUGER`): Brugernummer (0..15).
  - `cmd_printer` (`PRINTER` / `SKRIVER`): Liste-enhed (BDOS 160 / 164).
  - `cmd_size` (`SIZE`): Hukommelsesgrænse (16..768 KB i 16-byte paragraffer).
  - `cmd_dir` (`DIR`): 4-kolonne katalogvisning, filtrering efter bruger og systemattribut `[S]` / `[G]`.
  - `cmd_abort` (`ABORT`): Procesafbrydelse (BDOS 151: P_ABORT).
  - `cmd_neton` / `cmd_netoff` (`TILMELD` / `AFMELD`): RC-Net login og logoff (BDOS 64 / 65).
  - `cmd_logon` / `cmd_logoff` (`OPRET` / `AFBRYD`): Virtuelle netværksdrev mod filserver (BDOS 66 / 67).
  - `cmd_navngiv` / `cmd_local` (`NAVNGIV` / `LOKAL`): Stationsnavngivning og drevnulstilling (BDOS 68 / 69, NAMSVR.DAT).
  - `cmd_screen` / `cmd_line`: Skærm- vs. linjetilstand.
  - `cmd_help` (`?`): Udskriver de 22 kommandonavne i 8-kolonne layout.
- `cmd_dispatch_table` fuldt symboliseret med relative offsets (`dw cmd_target - rsp_tmp759_start`).
- Symbolisering af alle centrale BDOS- og systemhjælperutiner.
- Bygget via Docker `rc759-nasm` og verificeret mod `scratch/tmp/dist/TMP759.RSP`: **100% byte-identisk PASS (0 bytes diff)**.

### 3. CLOCK.RSP (Piccoline TOD Clock & Status Line Driver)
- Oprettet [tasks/rc75x-ccpm/clock.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/clock.asm).
- 640 bytes selvstændig RSP-pakke (128 bytes CMD-header, 128 bytes kode via `rsp_clock.asm`, 320 bytes data, padding til 640 B).
- Venter på BDOS Flag 2 (system 1-sekunds tick), opdaterer klokkeslæt og statuslinje.
- Bygget via Docker `rc759-nasm` og verificeret mod `scratch/tmp/dist/CLOCK.RSP`: **100% byte-identisk PASS (0 bytes diff)**.

### 4. PIN.RSP (Piccoline Process INput — Keyboard & Line Editor)
- Oprettet [tasks/rc75x-ccpm/pin.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/pin.asm), [tasks/rc75x-ccpm/rsp_pin_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_pin_code.asm) og [tasks/rc75x-ccpm/rsp_pin_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_pin_data.asm).
- 3.328 bytes selvstændig RSP-pakke (128 bytes CMD-header, 2.672 bytes kode / 167 paragraffer, 480 bytes data / 30 paragraffer, 48 bytes padding).
- Indeholder tastaturlæsning, Piccoline linjeeditor, funktionstasthåndtering og printer/drev-fejlmeddelelser.
- Bygget via Docker `rc759-nasm` og verificeret mod `scratch/tmp/dist/PIN.RSP`: **100% byte-identisk PASS (0 bytes diff)**.

### 5. VOUT.RSP (Piccoline Virtual OUTput Multiplexer)
- Oprettet [tasks/rc75x-ccpm/vout.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/vout.asm), [tasks/rc75x-ccpm/rsp_vout_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_vout_code.asm) og [tasks/rc75x-ccpm/rsp_vout_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_vout_data.asm).
- 2.944 bytes selvstændig RSP-pakke (128 bytes CMD-header, 1.856 bytes kode / 116 paragraffer, 928 bytes data / 58 paragraffer, 32 bytes padding).
- Indeholder skærmoutput-multiplexer, terminal-escapekoder og kø-deskriptorer: `VOUTQ` (16 beskeder á 2 bytes), `VINQ` (64 beskeder á 2 bytes) og `VCMXQ` (semafor-kø).
- Bygget via Docker `rc759-nasm` og verificeret mod `scratch/tmp/dist/VOUT.RSP`: **100% byte-identisk PASS (0 bytes diff)**.

## Fuld Genskabelse af XIOS.CON og RC-Net Modulerne (2026-11-23)

Samtlige Regnecentralen systemdrivere og udvidelsesmoduler fra CCP/M-86 SW1400 distributionen er nu færdigrekonstrueret som selvstændige assemblerkilder og verificeret **100% byte-identiske (0 bytes forskel)**:

| Modul | Kildetekstfiler | Størrelse | Beskrivelse | Verifikation |
|-------|-----------------|-----------|-------------|--------------|
| **XIOS1.CON** | [xios1.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios1.asm), [xios_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios_code.asm) | 25.728 B | 1-konsol XIOS hardwaredriver | **100% PASS (0 bytes diff)** |
| **XIOS4.CON** | [xios4.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios4.asm), [xios4_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios4_code.asm) | 29.440 B | 4-konsol XIOS hardwaredriver | **100% PASS (0 bytes diff)** |
| **NETDRV.RSP** | [netdrv.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/netdrv.asm), [rsp_netdrv_common.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_netdrv_common.asm) | 17.664 B | RC-Net Intel 82586 Ethernet LAN controller datalink driver | **100% PASS (0 bytes diff)** |
| **NETDRVB.RSP** | [netdrvb.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/netdrvb.asm), [rsp_netdrv_common.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_netdrv_common.asm) | 22.784 B | RC-Net Intel 82586 driver (Revision B) | **100% PASS (0 bytes diff)** |

### 6. XIOS1.CON (1-konsol XIOS) & XIOS4.CON (4-konsol XIOS)
- **Arkitektur**:
  - `XIOS.CON` følger DRI 8080-modellen (enkelt kodesegment, ingen separat datagruppe).
  - De første 3.072 bytes (`0x0080`–`0x0C7F` i filen, offset `0x0000`–`0x0BFF` i kodesegmentet) er systembufferområde (`dw 0xFFFF` ved offset `0x8C`), så `struct xios_table` (`XTABLOC`) er placeret nøjagtigt ved `CS:0x0C0C` (`0x0C8C` i filen) som krævet af `GENCCPM`.
  - XIOS-indgangsvektorer starter ved `CS:0x0C00` (`0x0C80` i filen) med `jmp near xios_init` og `jmp near xios_entry`.
  - `XIOS1.CON` har `xt_nvcns = 1` og `xt_alloc = 0x01F4` (500 paragraffer).
  - `XIOS4.CON` har `xt_nvcns = 4` og `xt_alloc = 0x0500` (1280 paragraffer) med 3 ekstra sæt CCB'er og skærmkøer.
- Begge moduler er kompileret via Docker `rc759-nasm` og verificeret **100% byte-identiske mod originalerne (0 bytes diff)**.

### 7. NETDRV.RSP & NETDRVB.RSP (Intel 82586 Ethernet LAN Controller & RC-Net Datalink)
- **Arkitektur**:
  - Multithreaded Resident System Process bestående af 3 interne processer:
    1. `NETDRV` / `NETDRVB`: Hovedstyringsproces (prioritet 32, SP=0x015E, entry IP=0x0726).
    2. `REC`: Modtagerproces (prioritet 2, SP=0x03BE, entry IP=0x0E15).
    3. `XMIT`: Senderproces (prioritet 3, SP=0x061E, entry IP=0x0BF8).
  - Interne proceskøer: `link_req` og `XMIT_REQ`.
  - Hardware-kommunikation mod Intel 82586 LAN controller:
    - Channel Attention (CA) via I/O port `0x0100` (`in al, 0x100` / `out 0x100, al`).
    - Afbrydelsesstyring via `IR5` (Interrupt 37 = `0x25`).
    - Datalink-interface mod applikationer og CCP/M via `INT 29H` og `INT 28H`.
  - **Kildekodedokumentation & Reverse-engineering**:
    - `NETDRV.RSP` og `NETDRVB.RSP` er begge fuldt rekonstrueret fra rå `db 0x..` byte-dumps (henholdsvis 8.190 og 10.500+ linjer) og **forenet i én fælles master-kildetekst: `rsp_netdrv_common.asm` (2.956 linjer)**.
    - `netdrv.asm` definerer `%define NETDRV_REV 'A'` og `%include "rsp_netdrv_common.asm"`.
    - `netdrvb.asm` definerer `%define NETDRV_REV 'B'` og `%include "rsp_netdrv_common.asm"`.
    - Alle 3 processers UDA, stakke og Process Descriptors (`NETDRV`/`NETDRVB`, `REC`, `XMIT`) er identificeret og annoteret.
    - Samtlige 9 interne dispatch- og tilstandstabeller er udskilt fra kodeblokke og oprettet som symbolske `dw`-tabeller (`netdrv_req_table`, `sap_state_table_0a11`, `xmit_req_table`, `rec_dispatch_table_0fd2`, `rec_event_table`, `rec_state_table_1118`, `rec_state_table_11aa`, `rec_state_table_120e`, `rec_state_table_1293`).
    - Revision B udvider SAP- og forbindelsestabellerne fra 32 til 100 forbindelser (`MAX_CONNS` 0x20 $\rightarrow$ 0x64), forbindelsestabelstørrelsen (`CONN_TABLE_SIZE` 0x0960 $\rightarrow$ 0x1D4C) og tabeludfyldningen (`CONN_TABLE_PAD` 2.614 $\rightarrow$ 7.714 B, en forøgelse på præcis +0x13EC / 5.088 B).
    - Alle øvre rutiner, tabeller og buffere (multicast-adresser, SCB, timere, IR5 ISR, indication acknowledge og lavniveau helpers) er fuldt parameteriseret via symbolske forskydninger (`sym equ (base + SHIFT)`).
    - Intel 82586 hardware-initialisering, Channel Attention port 0x100 triggers, timer-håndtering, IR5 (INT 37) ISR og INT 29h indication acknowledge ISR er fuldt udredt og symboliseret.
    - Begge samles med `cpu 186` og `section text vstart=0` i `netdrv.asm` og `netdrvb.asm`.
- Begge moduler er kompileret via Docker `rc759-nasm` og verificeret **100% byte-identiske mod originalerne (0 bytes diff)**. Integreret i `build_and_verify_rsp.sh`.

### Samlet Status for Samtlige 9 Regnecentralen Moduler
Alle 9 moduler fra RC759 Piccoline SW1400 CCP/M-86 release 3.1 distributionen er nu 100% færdigrekonstrueret som assemblerkildetekster og passerer komplet binær verifikation mod originalerne:
1. `CLOCK.RSP` (640 B) — **PASS**
2. `SCROLL.RSP` (640 B) — **PASS**
3. `TMP759.RSP` (7.168 B) — **PASS**
4. `PIN.RSP` (3.328 B) — **PASS**
5. `VOUT.RSP` (2.944 B) — **PASS**
6. `XIOS1.CON` (25.728 B) — **PASS**
7. `XIOS4.CON` (29.440 B) — **PASS**
8. `NETDRV.RSP` (17.664 B) — **PASS**
9. `NETDRVB.RSP` (22.784 B) — **PASS**

### Monolitisk CCPM.SYS Verifikation
- Monolitisk `ccpm.sys` verificeret via `rebuild_and_verify.sh`: **PASS (77.568 bytes, 100% byte-identisk mod original ccpm.sys)**.

## Fuld Subroutine-Symbolisering og Dokumentation (2026-11-23)

Samtlige anonyme `sub_...` rutiner i de centrale RSP-moduler er nu fuldt identificeret, omdøbt til meningsfulde navne og forsynet med lagdelte kommentarer (WHAT/WHY):

1. **VOUT.RSP (`rsp_vout_code.asm`, `rsp_vout.asm`)**:
   - 1-til-1 afstemt mod Digital Research officielle kildeforlæg `VOUT.P86` og `RHVOUT.A86` i `scratch/ccpm31-src/D3/`.
   - Copyright-banner ved kodesegment-start gendannet som ren ASCII-streng: `COPYRIGHT (C) 1983, DIGITAL RESEARCH ` (37 bytes).
   - Omdøbt samtlige 22 procedurer: `vout_xdos`, `vout_intsys`, `vout_pxios1`, `vout_sleep`, `vout_wakeup`, `vout_read_change_mxq`, `vout_write_change_mxq`, `vout_delete_file`, `vout_make_file`, `vout_reset_file`, `vout_write_buf`, `vout_read_buf`, `vout_read_voutq`, `vout_drain_voutq`, `vout_put_char`, `vout_get_char`, `vout_full_disk`, `vout_buffer`, `vout_purge`, `vout_abort`, `vout_initq`, og entry point `vout_plmstart` (offset 0x0603).
   - Rettet split-instruktion ved 0x128EA til `mov byte [0x349], 0` (`active$msg = false`) og fjernet den vildledende `sub_128ED`-label.

2. **PIN.RSP (`rsp_pin_code.asm`, `rsp_pin.asm`)**:
   - 1-til-1 afstemt mod Digital Research officielle kildeforlæg `PIN.P86` og `RHPIN.A86`.
   - Omdøbt samtlige 23 procedurer: `pin_xdos`, `pin_intsys`, `pin_pxios1`, `pin_conin`, `pin_get_cons_mode`, `pin_read_change_mxq`, `pin_write_change_mxq`, `pin_sleep`, `pin_wake_up`, `pin_set_conout_flag`, `pin_reset_conout_flag`, `pin_wake_vout`, `pin_write_vinq`, `pin_set_ccb`, `pin_switch`, `pin_controlC`, `pin_controlO`, `pin_turn_off_ctrlO`, `pin_controlS`, `pin_controlQ`, `pin_controlP`, `pin_raw`, og event loop `pin_plmstart`.

3. **TMP759.RSP (`rsp_tmp759.asm`)**:
   - Omdøbt alle anonyme subrutiner til beskrivende funktionsnavne:
     - Drev- og mappestyring: `with_selected_disk`.
     - DIR-visning og formattering: `dir_is_entry_valid`, `dir_get_entry_0`, `dir_get_entry_di`, `dir_print_entry`, `dir_print_drive_user_header`, `dir_parse_options`, `dir_parse_single_option`, `print_dir_stopped_by_user`.
     - Tekst- og hex-output: `print_string_si_len_cx`, `print_char_al`, `print_hex_byte`, `print_hex_nibble`, `parse_hex_digit`.
     - RC-Net og netværksenheder: `rcnet_require_ready`, `rcnet_require_logged_on`, `parse_device_spec` (håndterer lokale drev `A:`, netværksprinter `LSTn:` og servernavne `"..."`), `rcnet_init_device_request`, `rcnet_parse_device_request`, `rcnet_reset_request_fcb`, `clear_fcb_name_buffer`, `parse_filename_upper`, `parse_filename_anycase`, `set_raw_console_mode`, `bdos_network_func_73`.

4. **XIOS Dispatch-Tabel og DRI Rutiner (`xios_code.asm`, `mod4_xios.asm`, `xios4_code.asm`)**:
   - 1-til-1 afstemt mod Digital Research officielle CCP/M-86 XIOS kildeforlæg `scratch/ccpm86-src/xios/xios.a86`.
   - Erstattet disassemblerens falske instruktioner ved `CS:0C47h` med en struktureret, fuldt symboliseret `xios_function_table:` bestående af 37 opslagsposter (funktion 0..13 standard, udvidede funktioner 19 og 30, samt 0x0D18 stubs).
   - Omdøbt de 14 standard destinationsrutiner samt udvidede rutiner til deres officielle DRI navne:
     - `io_const`: Konsol-input status check (CS:1116h)
     - `io_conin`: Konsol-input tegnhåndtering (CS:1119h)
     - `io_conout`: Konsol-output tegnhåndtering (CS:142Ch)
     - `io_listst`: Printer status check (CS:4190h)
     - `io_list`: Printer output byte (CS:40BFh)
     - `io_auxin`: Seriel/AUX input byte (CS:3C4Dh)
     - `io_auxout`: Seriel/AUX output byte (CS:3C50h)
     - `io_switch`: Virtuel konsol-omskifter (CS:1FE8h)
     - `io_statline`: Opdatering af statuslinje (CS:20C1h)
     - `io_seldsk`: Drev-valg og DPH-opslag (CS:2D7Bh)
     - `io_read`: Læsning af logisk disksektor (CS:2DD9h)
     - `io_write`: Skrivning af logisk disksektor (CS:2E99h)
     - `io_flushbuf`: Tømning af diskcache/buffer (CS:2F5Bh)
     - `io_poll`: Hardware device polling (CS:4081h, adskilt fra tabelfejl ved 0xAC20)
     - `io_auxist`: Seriel/AUX input status (CS:261Bh)
     - `io_setblank`: Skærmsluk / blanking (CS:264Eh)
   - Navngivet de dertilhørende hardware afbrydelsesrutiner (Interrupt Service Routines):
     - `i_keyboard`: Tastatur ISR (IR1 / 0x84, seriel scancode)
     - `i_crt`: Intel 82730 VSYNC ISR
     - `i_disk`: WD2797 / Intel 8272 Floppy transfer ISR (IR0 / 0x80)
     - `i_printer`: Centronics parallel printer ACK ISR
     - `i_tick`: MM58167A RTC 1-sekunds system-tick ISR (IR3 / 0x8C, signalerer Flag 2)
   - Gennemført i både `XIOS1.CON` (`xios_code.asm`), `XIOS4.CON` (`xios4_code.asm`) og den monolitiske kerne `ccpm.sys` (`mod4_xios.asm`).

5. **Fælles Master XIOS (`xios.asm`)**:
   - Etableret en fælles parameteriseret masterkilde [xios.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios.asm) styret af `%define NUM_VIR_CONS`:
     - `NUM_VIR_CONS = 1`: Bygger `XIOS1.CON` (25.728 bytes, 0x0633 paragraffer, checksum-byte 0xC8, 1 virtuel konsol).
     - `NUM_VIR_CONS = 4`: Bygger `XIOS4.CON` (29.440 bytes, 0x0719 paragraffer, checksum-byte 0xE5, 4 virtuelle konsoller).
   - [xios1.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios1.asm) og [xios4.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios4.asm) konverteret til tynde konfigurations-wrappers, der inkluderer `xios.asm`.
   - Begge varianter kompileret og verificeret 100% byte-identiske mod originalerne.

6. **Forening af XIOS-kilde og Udfasning af `xios4_code.asm` (2026-11-23)**:
   - Fuldstændig eliminering og sletning af `xios4_code.asm`.
   - Al driverkode for både 1 og 4 virtuelle konsoller er nu samlet i én fælles kilde: [xios_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios_code.asm).
   - [xios.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios.asm) inkluderer udelukkende `xios_code.asm` samt det parameteriserede tail-padding (`xios_tail`, 208 bytes for XIOS1, 240 bytes for XIOS4).
   - Fælles verifikation:
     - `nasm -f bin -DNUM_VIR_CONS=1 ... xios.asm` -> 100% byte-identisk mod `XIOS1.CON` (25.728 bytes, `cmp` 0 diff).
     - `nasm -f bin -DNUM_VIR_CONS=4 ... xios.asm` -> 100% byte-identisk mod `XIOS4.CON` (29.440 bytes, `cmp` 0 diff).
     - `nasm -f bin ... xios1.asm` -> 100% byte-identisk mod `XIOS1.CON`.
     - `nasm -f bin ... xios4.asm` -> 100% byte-identisk mod `XIOS4.CON`.
     - `./tasks/rc75x-ccpm/rebuild_and_verify.sh` -> 100% byte-identisk mod `ccpm.sys` (77.568 bytes).

7. **Dansk Tegnsætskonvertering via `db_dk` (2026-11-23)**:
   - Udviklet preprocessor-makroen `db_dk` i [hardware.inc](file:///Users/ravn/z80/tasks/rc75x-ccpm/hardware.inc), som under assemblering oversætter UTF-8 kodede strenge til RC759 Piccolines 7-bit ISO-646-DK tegnsæt (`æ`->`{`, `ø`->`|`, `å`->`}`, `Æ`->`[`, `Ø`->`\`, `Å`->`]`).
   - Tilføjet include-guards (`%ifndef _HARDWARE_INC_`) for sikker genbrug på tværs af moduler.
   - Konverteret samtlige danske bruger- og systembeskeder i [xios_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios_code.asm), `mod4_xios.asm` og [rsp_tmp759.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_tmp759.asm) til `db_dk`.
   - Alle 9 distributionsmoduler og den monolitiske `ccpm.sys` bygger fortsat 100% byte-identisk (0 bytes diff mod originalerne).

8. **Fjernelse af `xios_code_base` & Dynamisk `.CMD`-Header (2026-11-23)**:
   - Opdelt [xios.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios.asm) i `section header vstart=0 align=1` (128 bytes CMD-header) og `section text vstart=0 align=1` (kodesegmentet).
   - Med `section text vstart=0` starter CS-offset for koden ved `0x0000`, nøjagtig som hvis filen var samlet af RASM86.
   - Fjernet alle `- xios_code_base` i `xios_function_table` og `int28h_jump_table` i [xios_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios_code.asm), så labels peger direkte på deres CS-offset.
   - Gjort CMD-headerens paragrafstørrelser dynamisk beregnede: `(xios_code_end - xios_code_base) / 16` evaluerer automatisk til `0x0633` (XIOS1) og `0x0719` (XIOS4).
   - Gjort `ch_fixrec` dynamisk beregnet: `1 + (xios_fixups - xios_code_base) / 128` evaluerer automatisk til record `0xC8` (XIOS1) og `0xE5` (XIOS4).
   - Omlagt tail-padding til `align 128, db 0`.
   - Gjort selve 4-byte fixup-posterne i `xios_fixups` fuldt dynamiske via `FIXUP_CODE` makro og labels (`xios_fixup_target_1`, `xios_fixup_target_2`) på de relokerede far pointers, så fixup-tabellen automatisk flytter sig ved kodeændringer.
   - 100% byte-identisk verificeret for `XIOS1.CON`, `XIOS4.CON` og `ccpm.sys`.

9. **Forening af Sektion 1, 2 og 3A i Master XIOS (2026-11-23)**:
   - Matematisk kortlægning af XIOS1 (22.320 B kode) vs XIOS4 (26.000 B kode): samlet forskel er præcis **3.680 bytes (0x0E60)** fordelt på 17 velafgrænsede strukturelle chunks.
   - Indført parametriserede kumulative adresseforskydninger:
     - `DELTA_VMENU = 74` (skærmtrimningsmenu og konsolvalidering)
     - `DELTA_WINDOW = 451` (vinduesstyringssubsystem for 4 konsoller)
     - `DELTA_TABLES = 909` (tastaturoversættelsestabeller og floppydriver)
     - `DELTA_TAIL = 3668` (skærmbuffere og halestatistik)
   - Forenet Sektion 1 (CS:0000..0D1F):
     - Master entry points og `xios_config_table` parametriseret med `NUM_VIR_CONS`.
     - `xios_function_table` med fælles DRI/CCP/M funktionslabels.
     - `int28h_dispatcher` og `int28h_jump_table` (alle 54 BIOS/XIOS-systemkald).
   - Forenet Sektion 2 (CS:0D20..0EF3):
     - Fælles RTM-hjælpere (`rtm_call_helper`, `rtm_timer_wait`, `xios_rtm_svc_call`).
     - Hele CCB-tabellen (alle 9 Console Control Blocks for fysisk + 4 virtuelle konsoller) og LCB-tabellen (3 List Control Blocks).
   - Forenet Sektion 3A (CS:0EF4..118D, 666 bytes):
     - `i_keyboard`: Tastatur ISR med rå scancode-læsning, modifier flags, Caps/NumLock og translation.
     - `i_crt`: Intel 82730 VSYNC ISR og system tick.
     - `io_const` og `io_conin`: Konsolstatus og tegnlæsning med funktionstastafkodning.
     - Løst disassembler-fejl: `cmp byte [cs:0x2a60 + DELTA_WINDOW], 0xff` (var fejlagtigt afkodet som `pusha ; db 0x2A, 0xFF`) og `je loc_07D2F` med indlejret byte-displacement (`74 43` / `74 4B`).
     - Forbundet 14 symbolske funktions- og rutinelabels mellem varianterne.
   - Resultat: Over 530 redundante linjer rå disassembly elimineret fra XIOS4-blokken.
   - Fuld verifikation:
     - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
     - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
     - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.
10. **Forening af Sektion 3B.1 og 3B.2 i Master XIOS (2026-11-23)**:
    - Forenet Sektion 3B.1 (CS:118D..12A6):
      - Chunk 1 (CS:118D, +50 bytes i XIOS4): Validering af konsolskift og omskifter for aktiv virtuel konsol (`loc_07D2D:` og `loc_07D2F:`).
      - Fælles skærmtrimningsmenu prologue (`loc_07D35:`).
      - Chunk 2 (CS:1288, +21 bytes i XIOS4): Opdatering af de 4 konsollers CCB-adresser (`0x2D2E`, `0x2DC2`, `0x2E56`, `0x2EEA`, 148 bytes stride) mod XIOS1 enkelt-konsol (`0x2B5D`).
    - Forenet Sektion 3B.2 (CS:12A7..1500):
      - `vmenu_item_table` og de 5 konfigurationsstrukturer (Normal/Invers, Markør Blinker, Understregning, Baggrund, Tastatur) parametriseret med `DELTA_VMENU_TBL = 71`, `DELTA_VMENU_PROLOGUE = 50` og `DELTA_TABLES = 909`.
      - Tal-strenge (`"1 2 3 4 5 6 7 8 9 101112131415", 0x9B, 0x20`, 33 bytes) forenet.
      - Terminal & konsol output (`loc_07EEC:`, `loc_07F37:`, `io_conout:`).
      - Chunk 3 (CS:14F6, +3 bytes i XIOS4): Virtuel konsol-opslag for skærmposition (`mov al, [cs:si + 0x4f9f]` for 4 konsoller hhv. `mov al, 1` for 1 konsol).
      - Rettet NASM short jump relokering på `jne short loc_080C5`.
    - Resultat: Yderligere 540 redundante linjer rå disassembly elimineret fra XIOS4-blokken (i alt > 1.070 redundante linjer fjernet).
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

11. **Forening af Sektion 3B.3 & 3B.4: Terminalemulatoren (CS:1500..2497, 2026-11-23)**:
    - Omfatter hele terminalemulatoren (`loc_080BE:` til `loc_08FDB:`), en massiv blok på over 3.800 bytes kode.
    - Forskydning mellem XIOS1 og XIOS4 i denne blok er konstant `+74` (`DELTA_VMENU`).
    - Rekonstrueret to centrale dispatch-tabeller, som i den oprindelige disassembly var fejlagtigt afkodet som tilfældige instruktioner:
      - **Escape Sequence Dispatch Tabel (186 bytes)**: 62 word-pointere til ANSI/VT100 escape-handlers (`0x1942 + DELTA_VMENU`, `0x192a + DELTA_VMENU`, osv.) efterfulgt af 62 match-bytes (`=HCDBAEIJKLMNOPQYabcdefghijklmnopqstruvwxz:<>012367\xF1..\xFE`).
      - **State Dispatch Tabel (24 bytes)**: 12 word-pointere (`0x1be9 + DELTA_VMENU`, `0x1cd3 + DELTA_VMENU`, osv.) for tilstandsmaskinen.
    - Parametriseret konsolløkke i skærminitialisering (`loc_08D94:`): `mov cx, NUM_VIR_CONS` (1 konsol i XIOS1, 4 konsoller i XIOS4).
    - Parametriseret 10 rå `db 0x2E`-instruktioner med hårdkodede adresser til ægte symbolske instruktioner (`mov word [cs:0x5fbe + DELTA_TAIL], 0xffff`, `mov word [cs:0x4884 + DELTA_TABLES], 0x2030`, osv.).
    - Indført `DELTA_VIDTBL = 2907` (`0x4bc4`) og `DELTA_49FA = 859` (`0x49fa`).
    - Håndteret Chunk 4 ved `08FBC`: `call sub_09079` (kopiering af 24 KB skærm-RAM, kun i XIOS1, omgået i XIOS4).
    - Resultat: Yderligere **1.583 redundante linjer rå disassembly** elimineret fra XIOS4-blokken (i alt > 2.650 linjer fjernet på tværs af foreningen).
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

12. **Forening af Sektion 3B.5: Musedriver & CRT-register setup (CS:249F..264C, 2026-11-23)**:
    - Omfatter `sub_08FDC:` til `loc_091BA:` (ret) (479 bytes i XIOS1, 450 bytes i XIOS4):
      - `sub_08FDC:`, `sub_08FE7:`, `sub_08FEE:`, `sub_09001:`, `loc_09012:`, `sub_09073:`.
      - `sub_09079:` (kopiering af 24 KB skærm-RAM) indkapslet i `%if NUM_VIR_CONS == 1` (29 bytes, kun i XIOS1).
      - BIOS systemkald 35: `xios_int28_fn_35_write_str:`.
      - Konsol-planløkke (`loc_0902B:`): `mov cx, 4 * NUM_VIR_CONS` (4 blokke i XIOS1, 16 blokke i XIOS4).
      - Konsolvalidering (`091A9:`): `cmp dl, NUM_VIR_CONS` (afviser konsoller >= 1 i XIOS1 hhv. >= 4 i XIOS4).
      - Omskrevet 4 rå `db 0x2E`-instruktioner til ægte `mov word [cs:0x613c + DELTA_TAIL], 0x000f` osv.
      - Parametriseret med `DELTA_VMENU`, `DELTA_WINDOW`, `DELTA_TABLES` og `DELTA_TAIL`.
    - **Arkitektur: Mus via tastaturcontroller**:
      - Musen er fysisk tilkoblet via tastaturet (ingen separat seriel museport/ISR i Piccoline-bundkortet).
      - Tastaturets microcontroller multiplexer musedata ind i tastaturets scancode-strøm via prefix-byten `0xE3`.
      - `i_keyboard` fanger `0xE3` ved `loc_07AE3:` og sætter flaget `[cs:0x1048] = 0xFF`.
      - Den efterfølgende byte udløser kald til `sub_094EB`, en 5-byte tilstandsmaskine (`[cs:0x291b]` tæller ned fra 5):
        - Byte 5: Knapstatus (`not al; and al, 7` for venstre, midterste, højre knap).
        - Byte 4 & 2: Delta X bevægelse (akkumuleres i `[cs:0x291e]`).
        - Byte 3 & 1: Delta Y bevægelse (akkumuleres i `[cs:0x2920]`).
      - BIOS INT 28h funktion 30 (`xios_int28_fn_30_mouse` ved CS:094A0) udlæser musens X/Y-delta og knapstatus atomisk med `cli` og `xchg`.
    - Resultat: Yderligere **189 redundante linjer rå disassembly** elimineret fra XIOS4-blokken (i alt > 2.840 linjer fjernet på tværs af foreningen).
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

13. **Forening af Sektion 5: Floppydisk Driver (CS:2D7B..4081 / CS:3108..440E, 2026-11-24)**:
    - Omfatter hele diskettedriveren for NEC µPD765 / WD FDC controlleren samt NetCon netværksterminal-support (4.932 bytes kode og datatabeller).
    - Driveren er 100% strukturelt symmetrisk mellem XIOS1 og XIOS4 (nøjagtig samme længde på 4.932 bytes).
    - Samtlige 267 forskelle er forenet via parametrisering:
      - **DPH & ALV/CSV datatabeller**: Rekonstrueret Drive A og Drive B disk-parameter headers og checksum-vektorer, som tidligere var fejlagtigt afkodet som tilfældige instruktioner (`add [bp + di - 0x3dc5], dh`, `ret 0x3b`, osv.).
      - **NetCon (Network Console Driver)**: Rekonstrueret `"NetConI "` (Network Console Input) og `"NetConO "` (Network Console Output) dispatch-strukturer.
      - **Funktion 18 & FDC dispatch-tabeller**: Rekonstrueret word-pointer arrays (`0x3cbe`, `0x3cbd`, `0x3c74`, `0x402f`, `0x4058`, `0x3e22`, `0x3d46`, osv.).
      - **Tabel- og I/O-adresser**: Parametriseret med `DELTA_TABLES = 909` for alle buffer- og controller-adresser (`0x2F59..0x4256`).
      - **Tail-adresser**: Parametriseret med `DELTA_TAIL = 3668` (`0x5fa4`) og `DELTA_TAIL_PRE = 3669` (`0x5e42`, `0x5999`, `0x59c5`).
      - Omskrevet 10 rå `db 0x2E`-instruktioner med hardkodede adresser (`0x373b`, `0x3c4c`, `0x3c72`, `0x3d44`) til ægte symbolske instruktioner.
    - Resultat: **2.141 redundante linjer rå disassembly** elimineret fra XIOS4-blokken (i alt næsten 5.000 redundante linjer fjernet på tværs af projektet).
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

14. **Forening af Sektion 4B: Fælles Mus- og CRT-driver (CS:2980..2BD0 / CS:2B43..2D93, 2026-11-24)**:
    - Omfatter musens BIOS INT 28h funktion 30 handler (`xios_int28_fn_30_mouse`), 5-byte muse-tilstandsmaskinen (`sub_094EB`), CRT trigger & command wait (`xios_crt_trigger_ca`, `crt_post_cmd_wait`), paletterutiner og display list refresh (`sub_09621`, `sub_09623`, `sub_09630`, `sub_09643`, `sub_09694`, `sub_096B8`, `sub_096CF` til `loc_096F0: ret`).
    - Nøjagtig 593 bytes kode i både XIOS1 og XIOS4 (100% strukturelt symmetrisk).
    - Forenet 55 adresse-forskelle:
      - 37 adresser parametriseret med `DELTA_WINDOW = 451` (`0x2913..0x2b58`).
      - 10 tail-adresser parametriseret med `DELTA_TAIL = 3668` (`0x5fa4`, `0x5fa6`, `0x5fbe`, `0x5fdc`, `0x5ff2`, `0x5ff6`, `0x61ec`).
      - 5 buffer-adresser parametriseret med `DELTA_TABLES = 909` (`0x2bf1..0x2bff`).
      - 1 terminal-parameter parametriseret med `DELTA_VMENU = 74` (`0x1560`).
      - Rekonstrueret musens 4-word jump table (`0x2928`, `0x292c`, `0x292b`, `0x2932`), som tidligere var afkodet som rå `sub`/`xor` instruktioner.
    - Resultat: Yderligere **225 redundante linjer rå disassembly** elimineret fra XIOS4-blokken (i alt > 5.200 linjer fjernet på tværs af projektet).
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

15. **Forening af Sektion 4A og 4C: Vinduesmanager, Klipning & Display Lister (2026-11-24)**:
    - **Sektion 4A: Funktion 16..24 & Konsolskift (CS:264C..2980 i X1 / CS:2696..2B43 i X4)**:
      - XIOS1 indeholder `io_auxist` (44 bytes), funktionsstubs (7 bytes) og `io_setblank` (4 bytes).
      - XIOS4 indeholder den fulde 4-konsol vinduesstyring for funktion 16..24 og `io_setblank` (168 bytes).
      - Samtlige subrutiner (`sub_091F2` til `sub_09473`) er nu **100% forenede til én fælles kilde**:
        - Konsolløkker parametriseret med `NUM_VIR_CONS` (`mov cx, NUM_VIR_CONS`).
        - Konsol-deskriptor 0 (CCB) parametriseret: `0x2b5d` for 1 konsol hhv. `0x2d2e` for 4 konsoller.
        - Prioritets- og vinduesadresser parametriseret med `DELTA_WINDOW = 451` (`0x2b53`, `0x2b5b`, `0x2b5a`).
        - Buffer-adresser parametriseret med `DELTA_TABLES = 909` (`0x2bf1`, `0x2bf3`, `0x2bfb`).
        - Selvkodende tegnmodus-variabel ved CS:0x28CE / CS:0x2A80 forenet som symbolsk label `xios_char_mode_byte: db 0`.
        - De 3 multi-konsol clipping-rutiner i XIOS4 (+295 bytes i alt) er indkapslet under `%if NUM_VIR_CONS == 4` med symbolske labels:
          1. `xios4_clip_setup:` (91 bytes i X4, returnerer direkte i X1).
          2. `sub_x4_clip_repaint_entry:` & `sub_09333:` (193 bytes multi-konsol rektangel-clipping og genmaling i X4, dummy returns i X1).
          3. `sub_0946F:` tegn-/attribut-clipping mod aktiv konsol (19 bytes i X4, dummy return i X1).
      - Fjernet 12 midlertidige stub-definitioner (`sub_091F2 equ ...`, `sub_0920B equ ...`, osv.) fra header-blokken.
      - Slettede over **550 linjer redundante rå `db` statements** fra XIOS4.
    - **Sektion 4C: Display Lists, Konsol-deskriptorer (CCB) & CRT Output Buffere (CS:2BD0..2D7B / CS:2D93..3108)**:
      - Struktureret som 1-konsol CCB (148 bytes) og display lister under `%if NUM_VIR_CONS == 1` og 4-konsol CCB (592 bytes) og display lister under `%else`.
    - Resultat: Sektion 4 er nu **100% fuldført og forenet**!
    - Samlet reduktion på tværs af projektet: **Over 5.750 linjer redundans elimineret**.
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

16. **Indførelse af `rasm86.inc` Kompatibilitetsmakroer (2026-11-24)**:
    - Digital Researchs RASM-86 assembler (brugt til det originale XIOS) genererer modsat direction-bit (`d=1`) for to-registers 8086-instruktioner i forhold til NASMs standard (`d=0`).
    - Oprettet `tasks/rc75x-ccpm/rasm86.inc` med symbolske makroer for register-register instruktioner (`add_bp_bx`, `add_dx_bx`, `sub_cx_dx`, `sub_bx_dx`, `cmp_ch_al`, `mov_bp_dx`, `xor_di_di`, osv.).
    - Erstattet 240 rå `db 0x..` instruktioner i `xios_code.asm` med disse symbolske makroer, så koden fremstår som regulære assembly-instruktioner.
    - Fuld verifikation:
      - `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      - `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original.

17. **Komplet Eliminering af Samtlige DELTA-Makroer & Fuld Symbolisering (2026-11-24)**:
    - **Opgør med syntetiske adresseforskydninger**:
      Samtlige 8 midlertidige delta-makroer er nu **100% elimineret** fra kildekoden:
      * `DELTA_VMENU_PROLOGUE` (50) & `DELTA_VMENU_TBL` (71)
      * `DELTA_VMENU` (74)
      * `DELTA_WINDOW` (451)
      * `DELTA_VIDTBL` (789)
      * `DELTA_49FA` (906)
      * `DELTA_TABLES` (909)
      * `DELTA_TAIL_PRE` (3665) & `DELTA_TAIL` (3668)
    - **Systematisk symbolisering af 179 tabeller, buffere og datastrukturer**:
      * **Group 4C (CS:2BF1..2D18)**: Tastatur-buffer, musetilstand, CCB-felter.
      * **Group 1 & FDC ISR (CS:2F59..2F5E, CS:33BA..3729)**: Floppy controller- og ISR-adresser.
      * **Group A (CS:373B..3933)**: 40 floppyparametre og drevkonfigurationsblokke.
      * **Group B & C (CS:3A82..3CBE)**: DPB, BCB, NMI og seriel/AUX buffere.
      * **Group D & E (CS:3D3C..4256)**: Printer-, CRT- og timer-tabeller.
      * **Hooks & Stack (CS:4324..4428)**: RTM timer/hook-adresser.
      * **Group F (CS:4573..497E)**: Diagnostic strings og VMenu strukturer.
      * **Tail & Queues (CS:593B..6228)**: RTM MX-køer, linjebuffere og skrifttypetabeller.
    - **Refaktorisering af Betingede Labels og Dispatch-tabeller**:
      * Fjernet utilsigtede duplikerede labels (`loc_0B79D`).
      * Placerede funktions-labels (`io_auxist`, `io_setblank`, `xios_clip_draw_char`) uden for `%if`-blokke, så de kun defineres ét sted.
      * Omdøbt disassembler-adresser til selvforklarende navne:
        - `loc_07D2D` $\rightarrow$ `xios_handle_con_switch_key`
        - `loc_07D2F` $\rightarrow$ `xios_handle_vir_con_switch`
        - `sub_09333` $\rightarrow$ `xios_clip_repaint_windows`
        - `sub_0946F` $\rightarrow$ `xios_clip_draw_char`
      * Dispatch-tabellen (`int28h_function_table`) refererer nu direkte til `io_auxist` under begge konfigurationer.
    - **Slutresultat for XIOS-foreningen**:
      * `tasks/rc75x-ccpm/xios_code.asm` er nu en **100% ægte symbolsk master-source** for både XIOS1 og XIOS4 uden hårdkodede forskydninger.
      * NASM relokerer alle adresser automatisk ved blot at definere `-DNUM_VIR_CONS=1` eller `-DNUM_VIR_CONS=4`.
    - **Verifikation (0 bytes diff)**:
      * `XIOS1.CON` (25.728 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      * `XIOS4.CON` (29.440 bytes): **100% byte-identisk (0 bytes diff)** mod original.
      * `ccpm.sys` (77.568 bytes): **100% byte-identisk (0 bytes diff)** mod original via `./tasks/rc75x-ccpm/rebuild_and_verify.sh`.

12. **Fuld Forening af Kilder og Udfasning af Monolitter (2026-11-28)**:
    - **Udfasning af den 24.884-linjers `mod4_xios.asm`**:
      * `mod4_xios.asm` (den ældre monolitiske disassemblering med over 9.400 `db`-linjer) er fuldstændigt slettet.
      * Erstattet i [ccpm.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/ccpm.asm) med den kanoniske, fuldt symboliserede [xios_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/xios_code.asm) (`NUM_VIR_CONS=1`), afgrænset af DRI dispatcheren [mod4_xiosif.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/mod4_xiosif.asm) og databufferne [mod4_xios_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/mod4_xios_data.asm).
    - **Udfasning af rå byte-dumps for standalone RSPs**:
      * Samtlige `rspsrc/*_code_disk.asm` og `rspsrc/*_data_disk.asm` er slettet.
      * Standalone RSPs ([clock_rsp.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/clock_rsp.asm), [pin_rsp.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/pin_rsp.asm), [scroll_rsp.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/scroll_rsp.asm), [tmp759_rsp.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/tmp759_rsp.asm), [vout_rsp.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/vout_rsp.asm), [netdrv.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/netdrv.asm), [netdrvb.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/netdrvb.asm)) bygger nu udelukkende fra rene, annoterede kilder.
    - **Fælles modulære kilder for RSPs i både standalone og `ccpm.sys`**:
      * [rsp_clock_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_clock_code.asm) og [rsp_clock_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_clock_data.asm) deles nu mellem `clock.rsp` og `ccpm.sys`.
      * [rsp_scroll_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_scroll_code.asm) og [rsp_scroll_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_scroll_data.asm) deles nu mellem `scroll.rsp` og `ccpm.sys`.
      * [rsp_pin_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_pin_code.asm) og [rsp_pin_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_pin_data.asm) deles nu mellem `pin.rsp` og `ccpm.sys`.
      * [rsp_vout_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_vout_code.asm) og [rsp_vout_data.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_vout_data.asm) deles nu mellem `vout.rsp` og `ccpm.sys`.
      * [rsp_netdrv_common.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_netdrv_common.asm) deles mellem `netdrv.rsp` og `netdrvb.rsp`.
      * De ældre monolitter `rsp_pin.asm` og `rsp_vout.asm` er slettet.
    - **Fuld Verifikation (0 bytes diff overalt)**:
      * `build_and_verify_rsp.sh`: **PASS** for alle 7 RSPs (clock, pin, scroll, tmp759, vout, netdrv, netdrvb).
      * `build_and_verify_xios.sh`: **PASS** for XIOS1.CON (25.728 B) og XIOS4.CON (29.440 B).
      * `rebuild_and_verify.sh`: **SUCCESS** for ccpm.sys (77.568 B, 100% byte-identisk).

13. **Standardisering af RASM-86 Instruktionsmakroer i Piccoline ASM-filer (2026-11-28)**:
    - **Baggrund & Teknisk Analyse**:
      * RASM-86 genererede konsekvent direction bit $d=1$ for to-registers 8086 ALU- og MOV-instruktioner (`xor`, `mov`, `add`, `sub`, `and`, `cmp`, `or`, `xchg`), modsat NASMs standard $d=0$. Desuden genereredes specifikke encodings for `mul`, `div` og `push`.
      * Dybdegående undersøgelse af alternative assemblere (GNU as `.d` suffix, FASM/NASM macro-overloading, A86, original RASM-86 under emulering) er dokumenteret i [ASSEMBLER_COMPATIBILITY.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/ASSEMBLER_COMPATIBILITY.md).
    - **Udvidelse af `rasm86.inc`**:
      * Tilføjet 117 nye instruktionsmakroer (bl.a. `sub_bx_bx`, `mov_dx_sp`, `sub_cx_cx`, `mov_cx_bx`, `mov_di_dx`, `mul_cx`, `div_cx`, `and_al_cl`, `cmp_al_cl`, `push_es`, `xchg_ah_al` osv.) uden navnekollisioner.
      * [rasm86.inc](file:///Users/ravn/z80/tasks/rc75x-ccpm/rasm86.inc) indeholder nu 248 præcise instruktionsmakroer.
    - **Erstatning og Fuld Eliminering af Rå Instruktions-db**:
      * I alt **1.082 rå `db`-instruktionslinjer** er blevet systematisk erstattet med deres læsbare makrokald på tværs af samtlige aktive ASM-kildetekster.
      * De resterende ca. 100 rå opkodelignende sekvenser er fuldstændigt afklaret og renset:
        - **Ægte instruktioner konverteret til NASM mnemonics**: `call pin_xdos` (10x i `rsp_pin_code.asm`), 16-bit displacements `call word [cs:word si + 0x6c]`, `cmp word [cs:word si + 0], -1`, `idiv word [si + 0x3f0]`, `rol word [di], cl`, `imul ax, word [bp + di], 0x7e`, `div word [0x8a3]`, `cs xlatb`, FPU-instruktionerne `fnstcw`, `fnsave`, `frstor`, `fimul`, `fiadd`, samt segment-prefixede `mov`/`and`/`or`-instruktioner.
        - **Fejldisassemblerede ASCII-tekststrenge genoprettet**: Den store BDOS/XIOS-fejlmeddelelsestabel i `mod4_xiosif.asm` (0x074B0–0x07699: `"Read/Only Disk"`, `"Invalid Drive"`, `"File Currently Open"` osv.), processnavnet `"Init    "` (0x07049), Mutual Exclusion Queue-navnene `"MXdisk  "` (0x076DE, 0x076FC), samt statusstrengen `" Msg Qued\0(User 0)"` i `mod0_rtm.asm` (0x00B35).
        - **Fejldisassembleret NVRAM-tabel**: Tabellen `xios_nvram_table` i `xios_code.asm` er konverteret fra fejlagtige mnemonics (`pop ss`, `popa`, `pusha`, `inc di` osv.) til rene NVRAM-konfigurationsbytes.
      * **Resultat**: Der er nu **0** uafklarede rå `db`-instruktionslinjer tilbage i hele kildetræet.
      * `rasm86.inc` er inkluderet i [rsp_pin_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_pin_code.asm) og [rsp_vout_code.asm](file:///Users/ravn/z80/tasks/rc75x-ccpm/rsp_vout_code.asm).
    - **Verifikation (0 bytes diff overalt)**:
      * `rebuild_and_verify.sh`: **SUCCESS** — `ccpm.sys` (77.568 B) er 100% byte-identisk mod originalen.
      * `build_and_verify_xios.sh`: **PASS** — `XIOS1.CON` (25.728 B) og `XIOS4.CON` (29.440 B) er 100% byte-identiske.
      * `build_and_verify_rsp.sh`: **PASS** — alle 7 moduler (`clock`, `pin`, `scroll`, `tmp759`, `vout`, `netdrv`, `netdrvb`) er 100% byte-identiske.

14. **Fuld Migrering til DRI RASM-86 v1.2 og Disassemblering af Alle 7 RSP'er (2026-11-28)**:
    - **Udfasning af NASM og rå `db` kodeblokke**:
      * Samtlige 7 Resident System Processes (`CLOCK`, `SCROLL`, `VOUT`, `PIN`, `TMP759`, `NETDRV`, `NETDRVB`) under `tasks/rc75x-ccpm/rc/rc759/rsp/` er fuldstændigt disassembleret fra rå byte-dumps til ren, læsbar Digital Research `RASM-86 v1.2` assembly-kildetekst (`.A86`).
      * Hele byggepipelinen er konsolideret på DRI's officielle værktøjer (`rasm86.cmd`, `link86.cmd`, `genccpm.cmd`) afviklet under `emu2-cpm86/emu2`, og NASM samt Docker er helt udfaset for Piccoline CCP/M-86.
    - **Vigtige tekniske opdagelser for RASM-86 v1.2**:
      * **CRLF linjeafslutninger**: Assembleren kræver obligatorisk Windows CRLF (`\r\n`); UNIX LF forårsager `ERROR NO: 10 (UNDEFINED ELEMENT OF EXPRESSION)` på linjen efter en label.
      * **80-kolonners linjeloft**: Inputlinjer over ca. 80 tegn afkortes i tokenizeren. Lange `db '...'` strenge skal opdeles på flere linjer à under 64 tegn for ikke at miste data.
      * **Strenge**: Accepterer udelukkende single quotes (`'...'`); double quotes (`"..."`) udløser `ERROR NO: 20 (ILLEGAL EXPRESSION ELEMENT)`.
      * **Labels som operander**: `mov ax, label` afvises (`ERROR NO: 7`). Offset af labels skal altid angives med `offset label` (`mov ax, offset label`). Rå numeriske og EQU-hukommelsesadresser kræver punktum (`mov ds, word ptr .0`, `callf dword ptr .28h`).
      * **Segment overrides**: Skal placeres foran typen: `es:byte ptr [di]` og `push es:word ptr 16h[bx]`.
      * **Hop**: Betingede hop er altid 8-bit short i 8086 og forbyder nøgleordet `short` (`je target`). Ubetinget 8-bit hop kræver den særlige mnemonik `jmps target` (2 bytes, `EB xx`), mens `jmp target` genererer et near hop (3 bytes, `E9 xx xx`).
      * **186 opkoder**: `pusha` (`60h`) og `popa` (`61h`) emittes som eksplicitte bytes, da RASM-86 v1.2 er en ren 8086-assembler.
    - **Fuld Verifikation (0 bytes diff mod distributionsdisketterne)**:
      * `CLOCK.A86` (640 B) &rarr; **100% byte-match**.
      * `SCROLL.A86` (640 B) &rarr; **100% byte-match**.
      * `VOUT.A86` (2.944 B) &rarr; **100% byte-match**.
      * `PIN.A86` (3.328 B) &rarr; **100% byte-match**.
      * `TMP759.A86` (7.168 B) &rarr; **100% byte-match**.
      * `NETDRV.A86` (17.664 B) &rarr; **100% byte-match**.
      * `NETDRVB.A86` (22.784 B) &rarr; **100% byte-match**.
      * Samlet `CCPM1.SYS` (77.568 B) genereret af `GENCCPM.CMD` &rarr; **100% byte-match**.

15. **Struktureret Dokumentation og Annotering af Styresystemets Datastrukturer (2026-11-28)**:
    - **Oprettelse af teknisk datastruktur-reference**:
      * Udarbejdet [DATA_STRUCTURES.md](file:///Users/ravn/z80/tasks/rc75x-ccpm/DATA_STRUCTURES.md) med visuelle hukommelseslayouts, bitmasker og felt-for-felt beskrivelser baseret på Digital Researchs originale `.def`/`.fmt` specifikationer (`kern/rsp.def`, `kern/pd.def`, `kern/uda.def`, `kern/uda.fmt`, `kern/qd.def`, `kern/mem.def`, `kern/ccb.def`) samt RC759 *Piccoline Programmer's Guide v2*.
    - **Systematisk strukturering og annotering af kildeteksterne i `.A86`**:
      * **`CLOCK.A86`**: 16-byte RSP Header, Process Descriptor (prioritet 190, `pf_keep`), UDA (`u_sp=0x013A`) og stak med 152 guard bytes.
      * **`SCROLL.A86`**: RSP Header, Process Descriptor (prioritet 176, `pf_keep`), UDA og 16-byte Queue Parameter Block (QPB) for `MXdma0` ved offset `0x00A8` (anvendt af BDOS 135/137/139).
      * **`VOUT.A86`**: RSP Header (`rsp_sdatvar=0x0047`), Process Descriptor (prioritet 180, `p_mem=0x00FF`), UDA, Queue Descriptor `VOUTQ` (outputkø, 16×2B), `VINQ` (inputkø, 64×2B) og `VCMXQ` (virtuel konsol mutex).
      * **`PIN.A86`**: RSP Header (`rsp_sdatvar=0x009F`), Process Descriptor (prioritet 96, `pf_sys|pf_keep`), UDA og printer-fejlmeddelelser.
      * **`TMP759.A86`**: RSP Header (`rsp_sdatvar=0x0047`), Process Descriptor (prioritet 198, CLI), UDA, STARTUP-kommandoblok, QPB `Tmp p` (input), QPB `Tmp d` (display) samt netværks-FCBs (`PASSWORD`, `NAMSVR.DAT`).
      * **`NETDRV.A86` & `NETDRVB.A86`**: RSP Header, PD 1 `NETDRV`/`NETDRVB` (prioritet 32), UDA, PD 2 `REC` (prioritet 2), UDA, PD 3 `XMIT` (prioritet 3), UDA samt Intel 82586 Ethernet SCB/CB/RFD/RBD deskriptorer.
    - **Verifikation**:
      * `./tasks/rc75x-ccpm/build_all.sh` afviklet: Samtlige XIOS-moduler, alle 7 RSP'er og `CCPM1.SYS` opretholder **100% byte-match (0 bytes diff)**.

16. **Dokumentation af BDOS-funktionskald med Officielle DRI-Navne (2026-11-28)**:
    - **Annotation af registerbaserede BDOS-kald (`mov cl, <func>` / `int 0e0h`)**:
      * Samtlige registerbaserede BDOS-kald i `.A86`-kilderne er nu systematisk annoteret med Digital Researchs officielle symbolnavne og funktionsnumre fra `kern/modfunc.def` og `pin/mfunc.lit`:
        - `SCROLL.A86`: `f_qopen` (135 / 87h), `f_flagset` (133 / 85h), `f_flagwait` (132 / 84h), `f_qread` (137 / 89h), `f_qwrite` (139 / 8bh), `f_delay` (141 / 8dh).
        - `CLOCK.A86`: `f_flagwait` (132 / 84h, Wait on Flag 2 system-tick).
        - `TMP759.A86`: 68 BDOS-kald annoteret (`f_seterror` 45, `f_delim` 110, `f_conmode` 109, `f_netconnect` 64, `f_delay` 141, `f_qmake` 134, `f_qopen` 135, `f_setdma` 26, `f_fopen` 15, `f_freadseq` 20, `f_prt_block` 111, `f_fclose` 16, `f_clicmd` 150, `f_rawconio` 6, `f_ret_ser` 106, `f_searchfirst` 17, `f_searchnext` 18, `f_constat` 11, `f_conin` 1, `f_abortprocess` 157, `f_netstatus` 73, `f_netcfg` 72, `f_netlogoff` 74, `f_netdisconnect` 65, `f_netstation` 69, `f_netreset` 69, `f_netlogin` 68, `f_netnodestat` 71, `f_conout` 2, `f_usercode` 32, `f_conwrite` 9, `f_setdefcon` 148, `f_diskselect` 14, `f_getdefdisk` 25, `f_setdeflst` 160, `f_getdeflst` 164, `f_cconattch` 162, `f_condetach` 147, `f_conread` 10, `f_freedrive` 39, `f_cqread` 138).
        - `NETDRV.A86` & `NETDRVB.A86`: 29 BDOS-kald hver (`f_qopen` 135, `f_qread` 137, `f_delay` 141, `f_qwrite` 139, `f_sdataddr` 154, `f_createproc` 144, `f_qdelete` 136, `f_terminate` 143, `f_flagwait` 132, `f_flagset` 133).
    - **Verifikation**:
      * `./tasks/rc75x-ccpm/build_all.sh` afviklet: Samtlige 7 RSP'er, begge XIOS-varianter og `CCPM1.SYS` opretholder **100% byte-match (0 bytes diff)** mod distributionsbinærerne.

17. **Kildekoderekonstruktion i Intel PL/M-86 og Compiler-Arkitektur (2026-11-28)**:
    - **Genoprettelse af VOUT.PLM og PIN.PLM**:
      * `VOUT` og `PIN` er blevet kildekodemæssigt rekonstrueret i autentisk Intel PL/M-86 (`tasks/rc75x-ccpm/rc/rc759/rsp/vout/VOUT.PLM` og `tasks/rc75x-ccpm/rc/rc759/rsp/pin/PIN.PLM`).
      * Alle nødvendige PL/M include-filer (`.lit`) er oprettet under `tasks/rc75x-ccpm/rc/rc759/include/` (`copyrt.lit`, `comlit.lit`, `qd.lit`, `mfunc.lit`, `mxfunc.lit`, `fcb.lit`, `sd.lit`, `vccb.lit`, `proces.lit`, `sdpin.lit`).
      * Begge kilder kompilerer fejlfrit (0 errors) under `emu2` med Intel PL/M-86 v3.30 (`cpm86-crossdev/share/intel/plm86.exe`).
    - **Afklaring af Historisk Compiler-Arkitektur**:
      * **Digital Researchs oprindelige miljø (april 1983)**: DRI benyttede **Intel PL/M-86 v1.0** som krydskompiler på DEC VAX/VMS (`VAX/VMS PL/M-86 V1.0 COMPILATION OF MODULE VOUT`, med `PLM86 VOUT.PLM OPTIMIZE(3) DEBUG XREF`).
      * **Hvorfor `PLM86.CMD` ikke findes**: PL/M-86 var Intels proprietære sprog; DRI solgte PL/I-86, men aldrig PL/M-86 til CP/M-86. Intel udgav det kun til ISIS-II, VAX/VMS og senere MS-DOS.
      * **7 bytes delta i VOUT (v1.0 vs v3.30)**: Intel PL/M-86 v1.0 genererede `mov ax, 0` (`B8 00 00` – 3 bytes), mens v2.7/v3.30 indførte en fast peephole-optimering i `OPTIMIZE(2/3)` der udsender `xor ax, ax` (`31 C0` – 2 bytes). I `VOUT.PLM` er der præcis 7 forekomster, hvilket sparer 7 bytes (1.703 bytes vs. 1.710 bytes). Compileren tilbyder intet `NOPEEPHOLE`-flag til at deaktivere individuelle regler.
    - **Regnecentralens Hardwaretilpasninger i PL/M-kilden**:
      * `VOUT.PLM`: Præcis 1 linjes forskel fra DRIs standard: `call pxios1(mx$upstatus, 0, ccb.pc);` i stedet for `0, 0` for at videregive fysisk konsolindeks.
      * `PIN.PLM`: Præcis 3 ændringer: `cnmode word` variabel, `get$cons$mode` procedure (PXIOS funk. 30) og konsolmode-validering i `switch`: `if low(cnmode) > 0fh then return;`.
    - **Dual-Source Strategi og Fremtidige Builds**:
      * `VOUT.A86` og `PIN.A86` bibeholdes i testkæden som deterministiske 100% byte-match orakler mod de originale 1983-disketter.
      * `VOUT.PLM` og `PIN.PLM` er de primære, kanoniske kildetekster til videreudvikling.
      * Til fremtidige builds, når vi ændrer på kildeteksten (f.eks. til RC750 Partner eller driverudvidelser), er 100% byte-match mod 1983-disketterne ikke længere et krav eller forventet.
    - **Verifikation**:
      * `./tasks/rc75x-ccpm/build_all.sh` afviklet: Samtlige XIOS-varianter, alle 7 RSP'er og `CCPM1.SYS` opretholder **100% byte-match (0 bytes diff)**.

18. **Milepæl: 100% Kildekode-Generering af DRI-Kernen og Fuld GitHub Actions CI (2026-11-29)**:
    - **Fuld assemblering og linkning af Digital Research CCP/M-86 v3.1 kernen fra kildekode**:
      * Samtlige 6 officielle DRI kernemoduler (`SUP.CON`, `RTM.CON`, `MEM.CON`, `CIO.CON`, `BDOS.CON`, `SYSDAT.CON`) assembles og linkes nu fra kildetekster i `tasks/rc75x-ccpm/dri/src/` via ren DRI værktøjskæde (`ASM86 v1.1` og `RASM86 v1.2` + `LINK86 v1.4`).
      * Kildeteksterne inkorporerer Flemming Kraglunds officielle OEM-kundenummer (`1034-0261-007041`), Kraglunds forfattersignatur i `INIT.SUP` samt CLI-rettelser i `COMMAND.SUP` (password-bypass, udvidet fejltabel og Ctrl-C beskyttelse under fil-lukning).
      * Samtlige 6 moduler opnår 100% byte-for-byte identisk match mod distributionsoraklerne.
    - **Komplet End-to-End Systembygning (`CCPM1.SYS`)**:
      * `GENCCPM.CMD` tager de frisk-byggede DRI moduler, frisk-byggede XIOS moduler (`XIOS1.CON` / `XIOS4.CON`) og samtlige 7 frisk-byggede RSP-processer og genererer `CCPM1.SYS` (77.568 bytes).
      * `CCPM1.SYS` matcher den officielle distributionskerne med 0 bytes diff (100% byte-perfekthed).
    - **Selvkørende Byggemiljø og Robusthed**:
      * `build_all.sh` og `build_dri.sh` bygger automatisk `emu2` fra submodulet via `make`, hvis eksekverbaren ikke er til stede.
      * Kildetekster og includes normaliseres deterministisk til CP/M CRLF + `^Z` format, og casing håndteres case-insensitivt for at sikre problemfri kørsel på både macOS og Linux.
    - **Automatiseret GitHub Actions CI (`.github/workflows/rc75x-ccpm.yml`)**:
      * Etableret path-gated CI, der trigger ved ændringer i `tasks/rc75x-ccpm/**`.
      * Workflowet bygger `emu2`, afvikler hele `./tasks/rc75x-ccpm/build_all.sh` under en pseudo-terminal (`pty`) og verificerer 100% byte-match på samtlige delkomponenter og `CCPM1.SYS`.
      * Opgraderet til `actions/checkout@v7` (Node 24) med ren, grøn CI-status.




19. **XIOS-versioner: dækningsaudit (2026-12-15)**:
    - **Spørgsmål**: "er der flere XIOS-versioner vi mangler?" — fuld gennemgang af alle 192 Bitarkiv-katalogposter (`scratch/rc759-xios/ddhf-cache/catalog.json`) + alle lokale orakler (banner-strengs + sha256).
    - **Afgrænsning (@ravn)**: "vi er ligeglade med versioner der ikke findes diskettebilleder derinde" — matricen er kun v1.0/v2.2/v2.3/v3.1; v3.0/v4.0/v5.0 er uden for scope og kræver ikke indsamling.
    - **Dækket**: v1.0 (Maj 1984), v2.2 (Januar 1985), v2.3 (Marts 1985), v3.1 (Januar 1987) — XIOS1/XIOS4-varianter. v2.2-oraklet ligger i `scratch/tmp/sw1400-v2.2/` (tmp — bør flyttes til `dist/`).
    - **Mangler binært**: v3.0 (kun release-notes-PDF, id 30010548/30010547), v4.0 (kun app-tjek-streng "mindst XIOS version 4.0" på CDOS-disk), v5.0 August 1988 (kun strenge i `CDOS-systemdisk.bin`'s CCPM.SYS; ingen standalone XIOS.CON på nogen cachet disk). Kandidat for v5.0-system: `Dymos_II_CDOS_v5.0.bin` (30003050, ikke cachet).
    - **Mistanke om "XIOS v1.2" modbevist**: "PICCOLINE XIOS Version 1.2"-strengene på `SW1400_Piccoline_v1.2.imd` er CCPM.SYS-config-beskeder — diskens XIOS.CON er byte-identisk (sha256 `47a7ad82be2d`) med v1.0-oraklet; de "to XIOS CON-mappeposter" er to extents af én fil. Der findes ikke en "XIOS v1.2".
    - **CDOS-æraen (1987-1990)** shipper CCPM.SYS + DD\*.SYS-drivere i stedet for standalone XIOS.CON — relevant for Fase 5-planlægningen.
    - **Værktøjer**: `scratch/rc759-xios/tools/imd_rebuild_extract.py` (IMD 1.18 -> sector-lineær raw -> filekstraktion; sammenligning på tværs af IMD-offsets er UGYLDIG pga. framing-bytes — det forvoldt en falsk "+24 byte"-diskrepans indtil rebuilt-raw-metoden). Detaljer + formatreference: `tasks/memory/reference_rc759_xios_version_audit_2026-12-15.md`.
20. **Live-arkiv-gennemgang: Bitarkiv + rc700.dk (2026-12-15)**:
    - **Spørgsmål (@ravn)**: "du har undersøgt bitarkivet direkte og rc700.dk om vi har andre versioner end dem vi har set?" + "der er også et rc750 keyword der modsvarer partner - piccolinens business model".
    - **Bitarkiv live**: RC759-keyword-siden = præcis de 192 katalogposter (diff tom) → lokal cache komplet som RC759-sæt; SW1400-matricen uændret. RC750 (Partner)-side: 154 poster, 131 ukcachet → hel SW1500-linie fundet (CCP/M-86 v2.0/r2.1/r2.2/r3.3/r3.3.1 + CD 4.2/5.0/5.2/XM 5.12/6.01 + sysgen).
    - **18 diske nedhentet + banner-scannet** (`scratch/rc759-xios/ddhf-cache/new-2026-12/`): XIOS 1.0 Apr-1984 (30009620) · 2.1 Nov-1984 (30007364) · 2.2 Feb-1985 (30007365) · 3.2 Sep-1985 (rc700.dk) · 3.3 Nov-1985 (30007366, 30002782/83) · `CR16 XIOS vers 4.1` 1986 (30004193) · CDOS `Partner Version 4.2/5.0/5.2/6.0` · XM 6.01 = VERSION 6.0.1 + **XIOS386/XIOSXM 386-variante** (30004760, GENSYS 15-Feb-88).
    - **CR Diplomat 16 ("CR16")** = GN Netcom A/S' egen maskine med own XIOS-gren (2.1 850125 / 2.2 850214 / vers 4.1) — diske 30005829-32. Tredje maskinfamilie.
    - **Rettelse**: v4.0-notes findes — 30005382 "Concurrent DOS 4.1 PICCOLINE XIOS Release 4.0 - 10.02.1987", cachet som `CDOS_v4.1_releasenotes.pdf` (vildledende navn). §2.3 opdateret.
    - **rc700.dk**: eneste kilde til **r3.2** (RC750_Concurrent_CPM86_v3.1_r3.2_Disk1/2, dansk "XIOS Version 3.2 September 1985"); desuden CD5-Disk3 (kun 3/3) + Distributionssystem v2.3/v3.1 (duplikater) + ~60 app-discs + manual-PDFs. Ingen ny Piccoline-XIOS.
    - **Partner-discs bærer `Kan ikke køre på PICCOLINE`** — eksplicit afvisning imellem linierne.
    - **Konklusion**: Piccoline/SW1400-scope uberørt og komplet; økosystemet har langt flere XIOS-versioner med disketter (Partner 1.0→3.3, CDOS 4.x-6.x, CR16) — om de kommer i scope er @ravn's beslutning. Detaljer: plan §2.4 + memory-noden.

21. **Partner-XIOS vs. Piccoline-XIOS: sammenligning for én fælles kildetekst (2026-12-15)**:
    - **Spørgsmål (@ravn)**: "jeg vil gerne undersøge om partner xios ligner piccoline xios nok til at det giver mening med en enkelt samlet kildetekst".
    - **Materiale**: 5 Partner-XIOS.CON (v2.0 `30009620` sha `4abd0f51544c`, r2.1 `c021e8fce082`, r2.2 `a155598636af`, r3.2 `3add6a1f16e0`, r3.3 `38c6cc7e5de9`) + Partner r3.3 CCPM.SYS (`c0f5e8cc2470`) udtrukket til `scratch/rc759-xios/partner-xios/` (gitignored); Bitarkiv-"r3.3.1" (30002783) XIOS = byte-identisk med r3.3 (samme sha). Piccoline r2.2-orakler **flyttet scratch -> `dist/sw1400-v2.2/XIOS{1,4}.CON`** (shas uændrede `91e0053ed63e`/`5ad68f6811e3`) -> lukker #19's housekeeping-post.
    - **Metodisk korrektion**: §3's rå 16B-blokmatch inflationeres af zero-/periodisk-fyld (14-33 % af blocks; v1.2 værst med 33,4 %) — genberegningsmatrice uden fyld i plan §3. Desuden: blokmatch måler byte-identitet, ikke kilde-identitet (adresse-operander i `call`/`jmp`/`mov` ødelægger blokke ved selv 1 bytes forskydning).
    - **Korrigeret matrix (nøglelinjer)**: samme-kilde-reference XIOS1->XIOS4 (v2.3) 40,6 % korrigeret / 48,9 % rå; cross-linje samme-periode v2.2_4->par r2.1 **27,8 %** / 44,8 % rå; par r2.1->r2.2 (nabo) 55,6 %; par r3.2->r3.3 54,1 %; pic v2.3_4->par r3.3 19,4 % / 38,4 % rå.
    - **Hård evidencia for fælles kilde**: (a) maskine-probe `cmp byte [bx+0x17],0x50` + IVT-backup-skellet (INT 1/3/0xE1, `mov cx,3`, `movsw;movsw;loop`) strukturelt byte-identisk i alle 15 binærer på tværs af begge linjer — kun RAM-adresserne differer (verificerer screen-dokument §2.3 på binærniveau); (b) identisk dansk meddeleelseskatalog med de samme tegnkorruptioner ("Grafiksk{rm", "Tryk p} en tast", "Skriver ikke klar", "DynamiskBufferet", "MXdma") i alle 12 XIOS; (c) fælles feature-evolution ("Illegal Int-28" kun r3-era på BEGGE linjer; "1=gentag,2=afbryd,3=ignorer" i v2.2/v2.3 + par r2.1/r2.2; identiske tastatur-layout-strenge v1.2<->par v2.0); (d) parallel versionering med samme ordforråd men ikke fælles release-tog (Piccoline-hul Mar-1985->Jan-1987).
    - **Maskinkonditionerede forskelle**: Partner konsekvent 1,1-2,5 KB større; maskinnavne kompileret ind (ingen dual-navne-binær; Partner-discs: "Kan ikke køre på PICCOLINE") -> én fælles **kilde**, kompileret pr. maskine — IKKE ét universelt binær.
    - **Modstrid flagget [uløst]**: `mov word [0x593d],0x18` (24 KB-reservation) findes kun i pic v2.3 XIOS1 + v2.3 ccpm.sys — ikke i Partner — modsat screen-dokument/mod4_xios.asm:17084-tilskrivningen (disassembly er ikke længere på disk). Måske XIOS1-skærmbuffer-mekanisme (jf. PROGRESS-chunk 4 "24 KB skærm-RAM-kopiering, kun i XIOS1").
    - **Vurdering: JA** — én samlet kildetekst er berettiget; binærvinduet viser originalerne blev bygget sådan (skelet-deling + maskinkonditionerede hardware-sektioner + compile-time flags). Arkitektur = plan §3's princip + maskine-akse (SW1400/SW1500) oven i NUM_VIR_CONS-aksen. Detaljer: plan §3, ny undersektion "Partner (SW1500/RC750) vs. Piccoline (SW1400)". Partner-integration (hardware-INCLUDEs + 5 orakler) er et nyt scope-punkt til @ravn's afgørelse.

22. **Partner r3.3 vs. r3.3.1: verifieret diff (2026-12-15)**:
    - **Spørgsmål (@ravn)**: "v3.3.1 er formentligt en bugfix, hvis ikke i xios, så i nogen brugerprogrammer. Måske netværktøjerne?"
    - **Metodisk korrektion (vigtig)**: den første per-fil-diff i sessionen (12/13 filer "ændrede", herunder XIOS.CON) var en **parser-artefakt** — bloksemantikken var ikke afklaret. Kalibrering mod kendte oracle-ekstraktioner (r3.3 XIOS.CON `38c6cc7e5de9`/38784 B, d2 CCPM.SYS `c0f5e8cc2470`/150528 B) afslørede det sande CP/M-86-diskformat. Nyt værktøj `scratch/rc759-xios/tools/partner_dir_extract.py` reproducerer begge orakler eksakt. Lærdom: validér extraktoren mod oracle-shas FØR tillid til en diff. Den forkerte liste blev aldrig skrevet til nogen projekfil.
    - **RC750 CP/M-86-diskformat [verificeret]**: 1232×1024 B-sektorer (77 spor × 2 sider × 8 sek); bladposter 32 B i sektor-addr 32-36; e[14:16] = rekordantal **stort-endian**; e[16:32] = 8 LE-bloknumre; **1 blok = 2048 B**; blok L ligger på fysiske sektorer (2L+32, 2L+33) i track-outer-sektor-lineært rum (addr = tr·16 + side·8 + (log-1); IMD-interleave-map (2,3,4,5,6,7,8,1) på alle 154 spor). Volumemærkat identisk på alle fire diske ("Udgave 3.3 1") — kan ikke skelne udgivelser.
    - **r3.3 -> r3.3.1 diff [verificeret]**: ingen filer tilføjet/fjernet. d1: 3/62 ændrede, d2: 13/54 ændrede. **XIOS.CON byte-identisk** (`38c6cc7e5de9`) — #21's påstand genverificeret. 15 filer med præcis 4-byte diff = **serial-restamp** `1034-0261-008287` -> `1034-0261-009900` (net-værktøjer bruger præfiks `1029-`): CCPM.SYS ×2, GRAPHICS.CMD, BDOS/CIO/MEM/RTM/SUP.CON, GENCCPM.CMD, DRNET/LOGON/NETON/RNET/RSNET/SNET.CMD. **Net-værktøjer: kun serial — ingen kodeændringer.**
    - **Eneste reelle ændring: WDVEDL.CMD** (d1; backup/bånd-module — "Sikkerhedskopiering"-meddeleelseskatalog med b}nd/EOM/film{rke/streamer): 71808 -> 72960 B (+1152), **Version 3.3 -> 3.5**, ny advarsel `"Sikkerhedskopi fejlbeh{ftet. Tryk RETUR"`, typo-ret `Truk` -> `Tryk` i "Ukendt fejl kode %d ved %s/%-2d.", fjernet generisk `"L{se fejl p} b}nd. Tryk RETUR"`. Alle øvrige filer i VEDL-familien (DISKVEDL, MENUVEDL, WDINIT, NETVEDL, SYSVEDL m.fl.) forbliver "Version 3.3" og uændrede.
    - **VEDL-familien = Vedligeholdelse [verificeret med strenge, begge bags]**: `System Vedligeholdelse` (SYSVEDL — launcher: "Programmet skal startes fra <SYSVEDL>"), `Diskettevedligeholdelse` (DISKVEDL), `Menuvedligeholdelse` (MENUVEDL) — VEDL = VEDLigeholdelse bekræftet (@ravn's hypotese). WDVEDL = winchesterdisk(harddisk)-vedligeholdelsesmodulet ("Sikkerhedskopiering af filer fra winchesterdisk %c"); NETVEDL = netværks-vedligeholdelse. PIP-commandos i strenge: `pip $1:=diskvedl.cmd`, `pip $1:=wdvedl.cmd`.
    - **Verdict (@ravn's hypotese)**: halv korrekt — det ER en bugfix/hardening i et brugerprogram (backup-modulet WDVEDL), men IKKE netværktøjer (kun serial-restamps) og IKKE XIOS (byte-identisk). Omstemplingen 008287 -> 009900 antyder at r3.3.1-mediet er et andet fysisk eksemplar / en remix.
    - **Bonus [verificeret]**: CCPM.SYS har XIOS-kode indlejret (36/38 af XIOS' 512 B-blokke fundet i den; GENCCPM fletter .CON-moduler ind) — forklarer "forældreløse" region 78..111 = CCPM.SYS' blokke 23..39. Sektordiff: d1 125/1232, d2 129/1232 (track-outer-alignment).
    - **Serial-undersøgelse (tillæg)**: serial-getet (sidste 4: 008287 -> 009900) er indlejret i tre stempertyper på d1: DRI-copyright (`1034-0261-`/`1029-0261-`), ændringsstemplet `"Modifyed by Flemming Kraglund Rc-Computer Denmark"`, og `"Serial No. 5044-0261-XXXX All Rights Reserved"`. Begge bags har samme RC-Computer/Kraglund-attribution — forskellen er altså ikke mellem forskellige modifikatorer. A/S Regnecentralens copyright (84/10/09) sidder i VINDUE.CMD + VMENU.CMD (vindue/menu-produkt, begge bags). Ingen licenstager-navne på diskene -> @ravn's hypotese (forskellige licenstagere) plausibel men **ubekræftet**; "All Rights Reserved" + 5044-præfikset taler snarere for DRI-masterserial pr. presning/batch.

23. **WDVEDL og båndstation: delvist svar + Partner int28h-dispatcher kortlagt (2026-12-15/16)**:
    - **Spørgsmål (@ravn)**: "hvordan taler wdvedl med en båndstation?" — undersøgelsen **sat på pause af @ravn** før endegyldigt verdict ("stop for nu og gem din nye viden i projektet"). Fund nedenfor; det uløste er markeret.
    - **WDVEDL har ingen direkte hardware-adgang [verificeret]**: nul IN/OUT-instruktioner i WDVEDL.CMD r3.5 (72.960 B). Alt hardware-går gennem XIOS: int E0h ( køer/enheder) + int 28h (system). Port-0x200-probe @7BD3 har nul kaldere (død kode mistænkt).
    - **int E0h-køer i brug [verificeret]**: (a) `MXcass   ` (DS:03B4 = fil 0xda0c) — qopen (fn 135) @7CE9 i startup; meddelelsen "Kan ikke køre p} PICCOLINE" (conwrite fn ~127, CX=9) tilhører denne guard-gren — retningen (afbryd ved tilstedeværelse eller fravær) skal genverificeres (JCXZ-semantik). (b) `Tmp?    ` (DS:0498) — temporær kø: qopen + cqread (fn 138) + 9-byte-compare ([DS:048F] vs [DS:04A8], REP CMPSB) + cqwrite (fn 140) ved uoverensstemmelse (@7EB6-7EEF). **Ingen bånd/streamer-kønavn findes i WDVEDL selv.**
    - **int 28h fn 56 = versions-gatel capability-probe [verificeret]**: @7E6C: int E0 fn 163 (`MOV CL,0A3`); hvis resultat < 0x31 -> spring over; int 28 fn 53 (XIOS-version); **version >= 0x30 -> int 28 fn 56 (@7E8C)**, ellers fallback int 28 fn 4 (`get_autoconfig_map`, @7E7D). Matcher streng "Kr{ver XIOS version 3.0 eller senere" (fil 0xdab8). Den tidligere hypotese "fn 56 = bånd" er dermed **svækket**.
    - **fn 56 i genbygningen = scroll-mode-NVRAM [verificeret i kilde]**: `rc/rc759/xios/header.asm` HAS_V31_EXT-tabel (fn 54-75): fn 54 = konfigurér iSBX351/seriel port, fn 55 = hent seriel/iSBX-portstatus, **fn 56 = tjek scroll mode i NVRAM** (`int28_fn_56_check_scroll_mode`), fn 57 = funktionstast-opslag, fn 58 = skærmtrimning/diagnosemenu, fn 61 = CCB fill-tegn, fn 62 = statuslinje-buffer, fn 63/64 = tastatur-indsprøjtning/scancode, fn 65 = seriel bufferstatus, fn 66 = konsol-palet, fn 67 = Net Buffer Information, **fn 68 = Modem Control (Partner Guide p. 215)**, fn 69 = statuslinje-besked, fn 70 = serielle styresignaler, fn 75 = CPU-type (6/8 MHz). Dette er **Piccoline v3.1**; Partner's fn 56 kan afvige [uafklaret]. fn 68's "Partner Guide"-henvisning antyder delte funktionsnumre på tværs af linjer [gættet].
    - **Partner int28h-dispatcher [verificeret, absolute fil-offsets i `partner_r3.3-D2_ccpm.sys`]**: entry **0x788A**: `push ds; mov ds,[cs:0C06]` (SYSDAT); `mov bx,[cs:0068]; mov es,[bx+10]` (aktiv UDA); `push ax; call 0x9216` (**maskine-tjek**); `cmp ax,0; pop ax; jz 0x78B9` (dispatch hvis maskine-tjek OK). Ellers: `repne scasb` scanner **19 byte ved CS:0DC9** efter funktionsnummer-biten AL = **reject-set**; fundet -> `jmp 0x7980` (ulovlig), ikke fundet -> dispatch. Dispatch @0x78B9: `mov bl,al; shl bx,1; lea ax,[bx+0D42]; cmp ax,0DC8; jnc ulovlig; call word [cs:bx+0D42]; pop ds; iret` (@0x78D0). Tabel = **67 poster (fn 0-66), CS:0D42..0DC8**. Efter IRET (0x78D1+) ligger en CMP-kæde (3C E0/E1/E2/FE/FF/8A, 3D 7D 63) — ser ud som int21h-tjek, ikke relateret.
    - **Partner's tabel-filplacering (K) findes ikke endnu [ åbnt]**: r3.1-konventionen (K_r31 = 0x6BA0; tabel lige efter dispatcher-IRET; stub-værdi = illegal-jmp-mål) er verificeret for rr3.1-d1 (tabel fil 0x786D, stub 0D71 -> fil 0x7911 = illegal-path) og genccpm-kit (tabel fil 0x783C, reconstructionens "0x784C" var 0x10-for-skud). Men K=0x6BA0 virker **ikke** for Partner (ville lande på CMP-kæden). Der skal scannes efter en 67-word-tabel med plausibel kode-pointer + det 19-byte reject-set lige efter. fn47-50-korrespondancen i r3.1-tabelen tjekkes programmatisk før reconstructionens fn-numrering lægges til grund.
    - **WDVEDL's bånd-facade [verificeret, strenge med fil-offsets]**: "Winchesterdiskvedligeholdelse" (0xe588), "streamercat" (0x1025a), "MXdisk  " (0xeb6f), "Disk format stemmer ikke overens med b}nd" (0x1080e), "Kan ikke reinitialisere disk %c" (0x1088c), "Streamer fejl" (0x109cb), "Film{rke - læs/checklæs" (0x10b5c), "Skrivning ikke tilladt f|r EOM" (0x10c57), "L{sning ikke tilladt efter EOM" (0x10c82), "Film{rke - l{s" (0x10cdd), "Film{rke - checkl{s" (0x10d2d), "Film{rke - spol" (0x10dab), "B}nd snart slut - skriv film{rke" (0x10ea6), "Kan ikke l{se sense information" (0x1102d). Ordforrådet (EOM, filmærke, sense information, spol) = quarter-inch-streamer med smart controller.
    - **DATA-base-mapping [verificeret]**: fil = **0xD658** + DATA-offset (DATA-gruppens base). MXcass@DS:03B4 = fil 0xda0c ✓; " k}|re p} PICCOLINE"@DS:03F4 = fil 0xda4c ✓; banner "Version 3.5 "@DS:03C6 = fil 0xda1e ✓.
    - **Bånd-mekanismen: UAFKLARDET [ åbnt]**. Ingen port-I/O og intet bånd-kønavn i WDVEDL. Kandidater: (a) int E0h-enheder via køer etableret af VEDL-systemet (SYSVEDL/DISKVEDL kan åbne bånd-køer for WDVEDL); (b) Partner-specifikke int28h-funktioner (fn 56 eller andre) — kræver Partner's fn-tabel; (c) device-drivere på utility-disketten (DD6xx.SYS-familien). Næste trin: find kode-referencer til bånd-fejlstrengene (DATA-offsets 0x31B6-0x39D5) i disassemblyet og inspicér I/O-kaldene lige foran.
    - **Værktøjs-faldgruber [verificeret]**: (1) `dis86` viser offsetter **relativt** disassembly-start, ikke absolute fil-offsets — add start-offsets (forvanskede en læsning af Partner-dispatcheren). (2) Rå-byte-scan for IN/OUT DX i Partner-ccpm.sys giver 854 triviale hits (ED/EE/EF-overbelastet) — ubrugelig utan disassembly.

24. **Fælles Piccoline/Partner-XIOS: maskin-akse introduceret + 0x593d-modstrid afklaret og korrigeret (2026-12-16)**:
    - **Udgangspunkt**: @ravn: "tilbage til xios piccoline/partner fælles". Baselinegenoptaget: `build_uasm.sh` bygger alle 7 Piccoline-varianter 100 % byte-identiske (grøn). Kildestien er rent Piccoline-hardware (82730, PPI/cassette, WD2797, iSBX-8251, RTC); eksisterende akser: `XIOS_VER`, `NUM_VIR_CONS`, `HAS_V31_EXT` (154 brug), `HAS_CCPM31` (15) — **ingen maskine-akse endnu**.
    - **mod4_xios.asm genfundet [verificeret]**: planens Partner-nota henviste til disassemblyen `mod4_xios.asm:17084` men antog den tabt ("tasks/rc759-xios/ er væk"). Den findes: `scratch/tmp/mod4_xios.asm` (32.007 linjer; "ccpm.sys — Modul 4: RC759 Hardware XIOS & SYSDAT", offset 0x03AD0-0x12F00). Det er en byte-disassembly (db + komentario) af XIOS-modulet i CCPM.SYS — ikke den standalone XIOS.CON.
    - **0x593d-24 KB-reservation: modstrid afklaret OG korrigeret [verificeret i disassembly + kilde]**: write'et `mov word [cs:0x593d],0x18` (0BFD8) gates af `cmp byte [bx+0x17],0x50` (0BFD2) — og **0x50 er `AUTOCONF_SYS_RC759` (xios.inc:161), altså RC759/Piccoline — ikke Partner**. Den oprindelige 'P'=Partner-læsning var forkert og er rettet: 0x50 falder bare tilfældigvis sammen med ASCII 'P'. AUTOCONF-feltet `sys_type` ligger på +0x17 (matcher mod4's `[bx+0x17]`), variant-bit 5 nulstilles af `and byte[bx+0x17],0xDF`. Vores egen kilde gør det samme: init.asm gater `xios_mx_low_mem_reserve = 0x18` på `sys_type == AUTOCONF_SYS_RC759` og fratrækker den fra total-RAM-KB (610-615), præcis som mod4 0C0C0-0C0C9. mod4 og kilden er **enige**; 24 KB-reservationen er **Piccoline-specifik**. **Screen-dokumentets tilskrivning (Piccoline 0 KB / Partner 24 KB) er vendt mod koden** — dens Partner-gate er en mislæsning af 0x50. Byte-scan-asymmetrien (kun pic, ikke Partner-XIOS.CON) forklares heraf: det er en pic-funktion, ikke en "inaktiv Partner-gren". Læren: gate-betingelsen skal læses og konstanten verificeres, ikke attributteres fra en plausibel hardware-fortælling.
    - **Maskin-akse introduceret [kodændring, bagudkompatibel]**: `xios.inc` får `IFNDEF MACHINE / MACHINE EQU 0 / ENDIF` + validering (0=SW1400/Piccoline default, 1=SW1500/Partner), parallel med XIOS_VER/NUM_VIR_CONS. Alle 7 Piccoline-orakler forbliver byte-identiske (genvalideret med build_uasm.sh efter ændringen). Afledte flags (IS_PARTNER etc.) venter til første Partner-modul.
    - **Hardware-inventar og arbejdsplan** skrevet ind i plan §3 (Partner-underafsnit): fælles skelet (probe/IVT-backup/katalog/.CON/dispatch — allerede i kilde) vs. Piccoline-hardware (færdig) vs. Partner-hardware (6845-CRTC + 24 KB frame-buffer, Partner-FDC, 8274, tastatur/RTC — ikke påbegyndt) *[RETTELSE 2026-12-16: "6845-CRTC + 24 KB frame-buffer" er forkert — Partner = 82730 @F000:0000; se #26 og plan §8]*. Arbejdsplan i 6 trin; trin 1 (maskin-akse) + trin 2 (maskine-probe/hukommelses-reservation, referencen 0BFD2-0BFD8/0C0C0-0C0C9 verificeret) er non-committal; trin 3+ (Partner-display m.m.) venter på @ravn's scope-beslutning om SW1500 ind i CI-matricen.

25. **Ældste Partner-XIOS v1.0 integrationsforsøg i fælles kilde: analyse-landinger + scope-fork (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "prøv at se om du kan få den [ældste Partner-XIOS] ind i den fælles xioskildetekst" (intuitiv: "den ældste … er nok den enkleste").
    - **Versions-præcisering [verificeret]**: filnavigationen "v2.0" (id `30009620`, 29184 B, sha `4abd0f51544c`) bærer banneren **"RC750 XIOS Version 1.0 April 1984"** — den er XIOS **v1.0**, ikke CCP/M-86 v2.0's XIOS-nummerering. Piccoline v1.0: **"PICCOLINE XIOS Version 1.0 Maj 1984"**. Samme XIOS-generation, en måned fra hinanden.
    - **Baseline [grøn]**: alle 7 Piccoline-orakler byte-identiske; `MACHINE=1` producerer i dag **identisk** output med `MACHINE=0` (ingen MACHINE=1-kodestier endnu). Iterations-harness: `scratch/rc759-xios/partner-build/build_and_diff.sh` (bygger MACHINE=1, diff'er mod Partner v1.0-oraklet).
    - **Delt v1.0-rammeværk [verificeret]**: Partner v1.0's entry-header @`0x0C80` matcher kildens `IF NOT HAS_CCPM31`-gren (`xt_xpcns=0`/`xt_nvcns=4`/`xt_nccbs=6`, dispatch `jmp +0x34`); maskine-probe/IVT-backup-skelet (`cmp byte [bx+0x17],0x50`) i **begge**; 33/39 Piccoline-strenge (dansk meddeleelseskatalog + tastatur-layouts) genfindes i Partner.
    - **Maskinforskelle [verificerede]**: `xt_nlcbs` pic=3 vs par=1; `xt_dphtab` pic=2 drev (A/B) vs par=4+ drev (A/B/C/D, 20 B interval); Piccoline har kassette ("MXcass") + skærmtrim-menu, Partner ikke. 67 Partner-only strenge ≈ **6845-CRTC glyf/font-data** (8×8-bitmaps) *[RETTELSE 2026-12-16: forkert — strenge er 8086-kode; Partner XIOS v1.0 indeholder ingen font-data (font loades af boot-ROM); se #26]*.
    - **Scope-insight (afgørende)**: "Ældste = enkleste" holder kun delvist — det lette lag (rammeværk/katalog/tastatur/logik) er allerede delt; **dominerende omkostning, hardware-driver-RE (6845-CRTC + font, Partner-FDC, 8274 MPSC, tastatur/RTC), er version-uafhængig** *[RETTELSE 2026-12-16: "6845-CRTC + font" er forkert — 82730 + boot-ROM-font; dominerende-post-formuleringen holder dog; se #26]* (samme maskine-hardware på tværs af alle Partner-versioner 1.0→r3.3). v1.0 minimerer kun logik-/konfig-laget, ikke hovedarbejdet. Byte-identisk v1.0-integration = **fler-sessioners RE**, ikke ét session.
    - **Landing**: analyse + baseline + iterations-harness; **ingen spekulativ kildeændring** (hardware-RE kræver binæret som dommer i fokuserede sessioner). **Scope-fork til @ravn (trin 6)**: (a) fuld hardware-driver-RE (fler-session), (b) integrer kun konfig-niveau-forskelle nu, (c) parker Partner-linien. Detaljer: plan §3, underafsnit "Partner v1.0 (eldste) integrationsforsøg".

26. **Partner (RC750/SW1500) fuld hardware-RE-plan + 6845->82730-korrektion (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "jeg vil gerne have en plan for fuld hardware-re. Du kan bruge mame til at forstå hardwareforskellene" — dvs. go-ahead for scope-fork (a). Dermed: "rc750 fontene har flere pixels end rc759 fontene".
    - **Leverance**: `plan-partner-hardware-re-2026-12-16.md` — mission (byte-identisk Partner XIOS v1.0-orakel 29184 B sha `4abd0f51544c`, derefter r2.1->r3.3-stigen; MAME rc750 som dynamisk orakel via IMD-swap; Piccoline-gate forbliver grøn), hardware-forskel-tabel Piccoline vs Partner (known/uafklaret pr. række), asset-inventar, triangulerings-metode (statisk dis86 / dynamisk MAME / dokumenter; MAME = adfærds-orakel, aldrig byg-dommer), arbejd Pakker WP0-WP7, verifikation, risici, pre-work doc-rettelser (§8), session-plan (~8-13 sessioner).
    - **6845->82730-korrektion [verificeret — kildecitat]**: Partner's CRT-controller er **Intel 82730**, ikke 6845. Partner Guide v3 §4.1 (linje 1384): "The CRT controller is built around an Intel 82730 text processor"; **nul hits på "6845"** i hele 284-sidet teksten. §4.1.2: 32 KB pixel-memory @F000:0000 — matcher MAME rc750's `pixmem` (0xF0000-0xF7FFF). Fejlen stammede fra en gætning i `screen_architecture_piccoline_vs_partner.md:153` (fejlagtigt mærket *[kendt]*) og propagatede til hardware_map.md:23, multiversion-plan §3, PROGRESS #24/#25 og xios.inc:18/31.
    - **Font-fakta [verificeret + @ravn]**: Partner 9×14 px (DK914; 32 B/glyph; bit15 = venstre pixel) vs Piccoline 7×10 (DK710). Fonten loades af boot-ROM under POST (MAME-commit 13263fd3f8d); **Partner XIOS v1.0 indeholder ingen font-data** (strukturel scan 2026-12-16: high-bit-runs er 8086-kode; #25's "67 strenge = 6845-glyf-data" er forkert — dem er kode). XIOS' rolle = define_font fn 52 (runtime). Fælles-kilden forudsiger allerede begge geometrier: `crtdata.asm` `crt_geom_lpr` ("10 eller 14") + `crt_geom_stride_w` ("100h/160h").
    - **Doc-rettelser udført**: 6 [RETTELSE 2026-12-16]-nota'er i plan-xios-multiversion-2026-12-15.md (hardware-bullet, HAS_6845_CRTC-flag-navn, hardware-inventartabel, arbejdsplan-trin 3, 67-strenge-påstanden, scope-insight-omkostningsvurdering) + status-peger. Resterende pre-work (plan §8): hardware_map.md:23, korrektionsbanner på screen-arch-dok, xios.inc:18/31, daterede noter på PROGRESS #24/#25.
    - **Memory**: ny node `reference_partner_display_82730.md` + MEMORY_PARKED-index-entry.
    - **Status**: plan leveret; WP0-WP7 ikke påbegyndt (afventer @ravn's start). MAME rc750-driver committed på master (HEAD 6ee1c3a1f4e); rc759.cpp bærer @ravn's ubekendte 1-linjes WIP (512K for RCGENNET) — urørt.

27. **Partner v6.0-bootprom-variant: A/B POST-halt + disk/NVM-verifikation (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "du kan tilføje en partner variant mere der kører v6.0 bootprom." Tilføjet `rc750v6` (v6.0-bootprom ROE114+ROE115, **lineær** 32 KB — ikke to byte-plane-EPROMs som v4.3-paret; verificeret lineær via reset-vektor `FA EA 00 00 F8 FF` @0x7ff0) som ny `ROM_START(rc750v6)` + `COMP`-linje i `rc750.cpp` + `mame.lst`-registrering. Bygget og boot-testet via launcheren.
    - **A/B #1 — ikke ROM-version-specifik [verificeret, nuværende binary, samlet disk]**: `rc750v6` (v6.0) og `rc750` (v4.3, ROD398/399) med frisk NVM giver **identisk** trace `00→55→AA→00→48`, stop ved t≈29 s, bitbang 0x13. Min rc750.cpp-edit tilføjer kun en ny ROM_START + COMP — den rører ikke rc750-definitionen, så den kan ikke forklare en regulering.
    - **A/B #2 — ikke NVM-tilstand-specifik [verificeret]**: `rc750` med den rigere 02:18-NVM (backup `scratch/rc750_nvm_backup_20261216_0218.bin`, byte0=0xd3, checksum-invariant opfyldt) giver også identisk `0x48@t=29`. Frisk (nvram_init_partner) og rig NVM-halter ens.
    - **NVM-checksum-akse [verificeret i kilde]**: Partner-selftest summerer NVM-block 0+1+2 (96 B) mod 256, kræver **0xAA** (Partner Guide 3.2). `nvram_init_partner` (rc750.cpp:377) keder byte0=0x69 + byte25=0x41 ('A'-loaddevice) = 0xAA — gyldigt frø. Den delte rc75x-base keeder et Piccoline-billede med sum **0x2A** — derfor overstyrer rc750 (rc750.cpp:140-kommentar + :442 `set_custom_handler`). @ravn's rc75x-WIP (byte0 0xdf→0x5f) påvirker derfor **rc759, ikke rc750**. *Bemærk [uafklaret]: rc75x.cpp's nvram_init-kommentar hævder byte0=0xdf→sum 0xAA, hvilket strider mod rc750.cpp:140's "Piccoline sum = 0x2A" — hvilken checksum der er korrekt for Piccoline er ikke afklaret [tilhører @ravn's WIP-område].*
    - **Disk-verifikation [verificeret]**: `SW1500_2.0.imd` — Partner-bootdisk ifølge `reference_rc7xx_mame_boot_disks.md` — er integritet: working copy `mame/rc750_re/SW1500_2.0.imd` er **byte-identisk** med kilde `mame/floppies/SW1500_2.0.imd` (cmp), uændret siden 3. sep. (da den bootede). Launcherens working-copy-genbrug har ikke forårsaget drift.
    - **0x48-betydning [uafklaret]**: Ikke NVM-checksum-fejlen (ERR 19 — separat fixet via port-A block-latch, rc750.cpp:130-136). v6.0-ROM's "error: NN"-tabel dækker kun 41-47 (net/NDOS), så 0x48 (=72) er ikke en vist besked-index. ROM-strenge afslører mange disk-/floppy-fejspor ("Seek error", "CRC error", "NOT READY", "FLOPPY CONTROLLER ERROR", "DISKETTE NOT FORMATTED", "OEM ERROR, BAD DISK FORMAT", "BAD FILE HEADER IN FILE: CCPM.SYS", "$READ ERRORS") + en selftest der eksplicit tjekker "Diskettes" — men [0x120]=0x48 er ikke entydigt afkodet til en enkelt fejl [gæt, ikke verificeret].
    - **Sept→nu-regresion [åben, uafklaret]**: Memory-noden (`project_rc750_partner_boot_bringup.md`) registrerer september 2026 nåede errcode 0 → CCP/M-86 2.0-boot ("Drev A booter nu CCP/M-86 2.0 fra SW1500, DIR A: virker", efter FDC-fix f4ae4351b33). Nuværende binary halter ved 0x48 i POST (t≈29, før floppy-adgang). Cause ikke etableret — kandidater: MAME-core-regresion, anderledes test-betingelser, eller 0x48-fortolkningen er forkert. Ikke efterspurgt i denne session.
    - **"@ravn: disken er forkert åbenbart" [ambigu — afventer @ravn]**: @ravn kom med denne bemærkning (med IDE-selektion af `tasks/rc75x-ccpm/rc/rc759/xios/crtdata.asm:241-242` = 82730-CRT-DMA line-buffers, tilsyneladende incidental til disk-bemærkningen). Disk-verifikationen (overfor) finder ingen fejl; `myresnak.sh` er RC759/Piccoline (ikke Partner). Uafklaret hvilken disk @ravn mener og hvad der er forkert — @ravn var utilgængelig for opklaring (ask_user).
    - **Status**: Deliverable = rc750.cpp + mame.lst (rc750v6-variant), **upcommitted** (mame-repoet bærer @ravn's WIP: rc759.cpp unstaged RAM 384K→512K, rc75x.cpp staged display-revert + nvram byte0 — må ikke committes sammen). Ingen PR/push (afventer eksplicit go-ahead).
28. **Partner XIOS v1.0 WP1 statisk skeletkort: modul-regioner + funkionsgrænser + 0xFF50-korrektion (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "jatak, fortsæt til det bliver svært" (go-ahead for WP1 statisk analyse).
    - **WP1-leverance [gitignored scratch]**: Statisk skeletkort over Partner XIOS v1.0 (29184 B, sha `4abd0f51544c`) i `scratch/rc759-xios/partner-build/`: `function_map.md` (146 port-adgange, funkionsgrænser, call-graph), `module_region_map.md` (modul-regioner), `wp1_diff_card.md` (byte-diff), `wp1_status_report.md`.
    - **0xFF50-korrektion [verificeret — to rettelser i træk]**: Min første WP1-vurdering "0xFF50 = SCSI sekundær kontrol-port" var en **ubekræftet inferens fra kode-nærhed** og trækkes tilbage. Piccoline's egen `hardware.inc:283` definerer `PORT_PCB_T0_CNT equ 0FF50h` — 80186 PCB Timer 0 count-register. Begge Partner-adgange (0x4936, 0x6927) er `OUT FF50, 0` + `ADD DX,+2` (PCB-register-write-mønster). Tælling: pic v1.0-build har 1× `MOV DX,FF50`, Partner har 2× — porten er **ikke** Partner-only. Læren: "port X optræder i et SCSI-sekvens" er ikke bevis for "port X er en SCSI-port" — kilde-definitioner og adfærd skal tjekles først.
    - **Modul-regioner [kortlagt]**: FDC WD1797 (0x200-0x206/0x210) 0x2770-0x6A09; SCSI (0x34/0x36/0x40) 0x41B3-0x6970; 82730 (0x230/0x240) med delte init-offsets mod Piccoline (~0x1167); RTC (0x5C) 0x487B/0x4897/0x67CF; NVM (0x70) 0x6617; Centronics (0x250/0x260); palette (0x180); window-PPI (0xFF22/0xFF28/0xFF5E).
    - **Call-graph [analyseret]**: 385 CALLs / 116 unikke targets; hot-spots 0x0D43 (×23), 0x0D41 (×22), 0x0D3D (×20), 0x2394 (×16), 0x4897 (×11). RETN=284, RETF=15, IRET=24. Fire rene PUSHA/POPA/RETN-grænser (0x2921, 0x33D7, 0x3402, 0x4182).
    - **Byte-diff pic(MACHINE=1) vs Partner [kvantificeret]**: 147 blokke >= 16 B, 5293 B fælles (18.1% af Partner). Top: 399 B @0x0FD3/0x0FC3, 314 B @0x4AA9/0x4A7C, 174 B, 146 B (RTC-region), 129 B. Lav andel — men forventet mens MACHINE=1-kodestier mangler; diff-kortet bruges som alignment-baseline når Partner-kode tilføjes.
    - **Runtime-tabeller [åben]**: `int28h_jump_table` + `xios_function_table` ligger ikke ved deres kommenterede fil-offsets (0C47h/0CAC) i v1.0-builds; dispatch-zone 0x0C47-0x0C80 er nuls i både pic- og Partner-binær → tabeller bygges til køretid eller placeres af link86 et andet sted. Andet dispatcher-mønster `CALL WORD [CS:BX+0C80]` ~0x0CE6 i begge. Placering uløst — kræver link86-map eller MAME.
    - **Ukendte port-klynger [åbne]**: 0x0006 (×8) + 0x0007 (×9) uafklaret; 0x6CC6/0x6CF2/0x6D1E formodentlig dis86-misalign-artefakter (værdierne ligner kode-adresser).
    - **[RETTELSE 2026-12-16 (2)]**: Port 0x34/0x36/0x40 er **IKKE SCSI** — Partner Guide v3 side 219: `0034H I8274 channel B command`, `0036H I8274 channel B data`, `0040H I8254 I/O`. "SCSI-controller"-regionen var helt forkert; den dækker i8274 MPSC serial + 8254 timer. WP4 (8274) er nu lokaliseret. Læren er indlagt i `feedback_langsommere_grundigere.md`.
    - **Status**: WP1 skeletkort leveret (med 2 korrektioner); WP2+ ikke påbegyndt. Næste: ukendte porte (kontekst), link86-map til tabel-placering, derefter wp1-diff-dybdeanalyse når Partner-kodestier findes.

29. **Partner v1.0 WP1-videreførelse: ukendte porte = false positives + tabel-placering afklaret (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "fortsæt fra hvor vi nåede til" — #28's åbne WP1-poster (ukendte port-klynger, tabel-placering).
    - **Ukendte port-klynger LUKKET [verificeret]**: 0x0006/0x0007/0x6CC6/0x6CF2/0x6D1E er **ikke porte** — alle fem er `MOV DX,imm` + `CALL 0D3D/0D41` = **SYSDAT-dispatcher-thunk** (`MOV CL,84h/85h; XOR CH,CH; MOV DS,[CS:0C06]; CALLF [CS:0C08]; RETN`; 65 sites; [CS:0C06]/[CS:0C08] = loader-udefyldte SYSDAT-ord, header.asm:67-69). Den gamle scanner talte `MOV DX,imm` som port-adgange — "146 port-adgange" var kontamineret. **Ægte census [verificeret, gen-regenereret]**: 173 IN/OUT = 38 umiddelbare (25 distinkte porte) + 135 DX-operande (88 traced + 47 uafklarede). Detaljer + tabeller: `function_map.md` KORREKTION 3. Hot-spot-omlægning: 0x0D3D/0x0D41/0x0D43 er SYSDAT-dispatchere, ikke I/O-hjælpere.
    - **Tabel-placering [position verificeret, mekanisme åben]**: `CALL WORD [CS:BX+0C49]` @0x0CC1 → **xios_function_table @CS:0C49** (område nulfyldt i .CON → loader-relocation fikserer *[guessed]*); stubben matcher kildens `IF NOT HAS_CCPM31`-gren byte for byte. **Men** int28h-dispatcheren @0x0CE5-0x0CFF kalder `[CS:BX+0C80]` — og 0x0C80-0x0C9F bærer module-entry-headeren i filen (jmp init→0x6625, jmp dispatch→0x0CBA, xt_ticks_sec/konsol-tællere/dphtab). Kollision uløst: hypoteser (1) init bygger int28h-tabel til køretid og overskriver headeren, (2) dispatcheren er vestigial i v1.0 (ingen statisk reference til 0x0CE5). Kildens kommentar-offsets 0C47h/0CAC er Piccoline v3.1-layout, ikke Partner v1.0. Løses med init-trace @0x6625 / link86-map / MAME.
    - **Nye [guessed]**: 0x0032 (1× IN) = 8274 kanal A (modspejler 0x34/0x36 = kanal B); 0x0080-klynge (3×) i NVM-regionen nær `CALL 6617` = NVM-block-select.
    - **Status**: WP1-skeletkort korrigeret (KORREKTION 3 i function_map.md + peger i module_region_map.md); upcommitted (samme tilstand som #28 — tasks/rc75x-ccpm bærer §8-WIP). Næste WP1: init-trace (int28h-kollision + 47 DX-sites), Piccoline-krydsreference, CL=84h/85h-semantik.

30. **Partner XIOS v1.0: +0x80-forskydningen afsløret — tabel-mysteriet løst (2026-12-16)**:
    - **Spørgsmål (@ravn)**: autopilot-videreførelse af #29's åbne tabel-placering ("fortsæt fra hvor vi nåede til").
    - **Modellen [verificeret]**: link86/emu2 præfikerer segment-billedet med en **0x80-byte container-header** (fil = kilde + 0x80); CCP/M loaderen placerer segment-billedet (SYSDAT-præfiks + header + kode) ved **CS:0000 = fil 0x80**, container-prefikset under CS. Alle memory-displacementer er derfor **kilde-offsets og korrekte ved runtime uden relocation**: `CALL [CS:BX+0C49]` → fn-tabel (fil 0CC9), `CALL [CS:BX+0C80]` → int28h-tabel (fil 0D00), `MOV BX,[CS:0068]` → sysdat_rlr, header ved CS:0C00 (fil 0C80 — DRI's faste header-position, derfor paddes præfikset til 3072).
    - **Bevis [verificeret]**: (a) kilde-layout-aritmetik i header.asm rammer præcis 0C49/0C80 (17-entry fn-tabel + 21 B v1.0-dispatcher); (b) fn-tabel-words[14]/[15]/[16] = 0x2E1E/0x1E8E/0x0C06 = v10_xios_fn_14/v10_xios_fn_15/xios_sysdat_segment_val — **identiske i Partner og our build**; (c) dispatcheren @0CEB (21 B,uden PUSH/MOV DS) er **byte-identisk i Partner og build**; (d) int28h-tabel@0D00 = 33 entries (v1.0: func 0-32), entries[16]/[17] = 0x0CC2 = int28_stub_ret, fil 0D42 = C3 (ret) ✓; (e) fil 0x80-stubbet E9 02 00 90 90 = kilde 0x00's v1.0-datablobs (r2.2's HAS_CCPM31-gren har nuller der — observeret ✓); (f) r2.2 (3.1-generation) falder også i modellen (0C47→0CC7, 0CAC→0D2C).
    - **#29's tabel-bulleted punkt erstattet**: "0C80-kollisionen" var en **fil/CS-koordinat-blanding** (dissolveret); "fn-tabel nulfyldt → relocation" var forkert (tabellen ligger ved fil 0CC9, ikke 0C49); "dispatcheren @0CE5 m. PUSH DS/MOV DS,[CS:0C06]" var et **lineær-disassembling-alignment-artefakt** (bytes 1E 2E 8E 1E 06 0C @0CE5 er tabel-words 14-16, ikke instruktioner). Se `function_map.md` KORREKTION 4 (3c superseded) + verify_partner.py.
    - **Forbliver åbent**: container-headerens 8 første bytes-semantik (Partner `01 07 07 00 00 07 07 00`); E9 02 00 90 90 @CS:0000's formål; v1.0-dispatcherens POP DS uden PUSH DS (source-asymmetri — ægte DRI-kilde ukendt); hvorledes dispatcheren hookes ind (IVT 00A0/sysdat_int_vec — ingen statisk reference).
    - **Status**: WP1-tabel-mysterie LUKKET. Leverancer: KORREKTION 4 i `function_map.md`, NOTE 2 i `module_region_map.md`, `verify_partner.py`. Upcommitted (samme tilstand som #28/#29).

31. **Partner XIOS v1.0: container-prefikset = standard CMD-header + r2.2's fixups afkodet (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "det lyder som CMD-headeren i de 128 bytes" (incidental IDE-selektion af crtdata.asm:241-242 — tilsyneladende ikke relateret til budskabet).
    - **CMD-header bekræftet [verificeret]**: #30's 0x80-præfiks er CP/M-86's standard 128-byte command-file header (cmdh.def-layout via `reference_cpm86_cmd_header_ccpm_source.md`). GD[0] afkodet for alle tre filer: ch_form=01 (Code), ch_base=0 (relocatable), ch_min=ch_length, ch_max=0 (loader substituerer min); GD[1].ch_form=0 = terminator. ch_length = præcis content-størrelse: Partner 0x0707=1799 par (28.784 B), pic r2.2 0x0622=1570 par (25.120 B), our build 0x060F=1551 par (24.816 B) — verificeret ved fil-tails (content-slut = padding/CC-fill-grænse). **#30's åbne punkt "container-headerens 8 første bytes" LUKKET.**
    - **r2.2's fixups [verificeret]**: ch_fixrec=198 + ch_lbyte=0x80 (bit 7 = fixup records present) peger på record 198 @ fil 0x6300: to 4-byte fixups (fix_grp=0x11, fix_para=0x042C, fix_offs=05/09) der patcher segment-ordene af to far-pointers `C2 42 00 00` (offset 0x42C2, segment 0) — loaderen adderer load-segmentet (load.sup:402-449). Partner v1.0: ch_lbyte=0, ingen fixups — konsistent med rent CS-relative v1.0-kode (KORREKTION 4a).
    - **E9-stub-spørgsmålet skærpet**: single code group ⇒ 8080-model ⇒ standard load ville overskrive 0x00-0xFF med base page — men image'et bruger 0x00-0xFF til egne data (sysdat_rlr @0x68) ⇒ non-standard load (monitor/GENCCPM). Forbliver åbent.
    - **[åbent, minor]**: Partner har to zero-record'er (0x7100-0x71FF) efter den record-paddede image uden fixup-flag; our build har ingen trailing records. Semantik ukendt.
    - **Status**: KORREKTION 4-tillæg 4e i `function_map.md` (+ 4d-opdateringer). Upcommitted (samme tilstand som #28-#30).

32. **DMA-linje-bufferens "sentinel" identifieret: 82730-scrolltemplates, ikke en sentinel (2026-12-16)**:
    - **Spørgsmål (@ravn)**: "fortsæt" med IDE-selektion af crtdata.asm:241-242 (sentinel-linjen `db 84h, 00h, 88h, 00h, 85h, 00h, 88h`).
    - **Udkommet [verificeret]**: Bytes'ene er **ikke en sentinel/canary** — de er statisk indhold af to **82730-scroll-kommandotemplates** i enden af hver DMA-linjebuffer. Fra buffer-start +0x74: `00 84 00 88 00 85 00 88` = fire LE-ord **0x8400/0x8800/0x8500/0x8800** = Table 4-kommandoerne **SL SCROLL STRT(0), ENDSTNG(0), SL SCROLL END(0), ENDSTNG(0)** (handbook page_1161.png: opcodes 84/85/88; bit 15 sæt = kommando — MAME-driveren rc75x.cpp bekræfter samme word-format). Felt A (+0x74) = STRT+ENDSTNG, felt B (+0x78) = END+ENDSTNG.
    - **Beviskæde**: (a) Mønsteret findes i alle 6 partner-XIOS-versioner (v1.0 `30009620`, r2.1, r2.2, r3.2, r3.3, r3.3.1/`30002783`) + RC759 XIOS1.CON (25728 B — **v2.3**; label rettet 2026-12-16, banner "XIOS version 2.3 - Marts 1985" verificeret i `dist/XIOS1.CON`) — 2 kopiér pr. fil. **Tilføjet**: v1.0-oraklet `dist/sw1400-v1.2/xios.con` (25216 B, sha `47a7ad82be2d`) igennem samme scan: sentinels @0x5f2b/0x5fab (afstand 0x80) + v1 line-entry @0x6068 — identisk geometri som partner-builds; v2.2 (25472 B) @0x600f/0x6097 og v3.1 (32256 B) @0x7ad7/0x7b5f har begge afstand 0x88 og ingen v1-entry. NB: byg-scriptets faktiske byte-match-orakler er v2.2 + v3.1 (`build_uasm.sh:96-97`); `dist/XIOS1.CON` (v2.3) er en separat orphan-kopi. (b) Block-geometri bekræfter crtdata.asm's IF-grene: v1.0 = 128 B/pr. buffer (4 hdr + 117 + 7, afstand 0x80), r2.x = 136 B (4 + **125** + 7, afstand 0x88 = HAS_CCPM31-udgaven). (c) Kodeanalyse (display_v10.asm): `rep movsw` cx=0x3A = 58 ord = 29×4-byte line-entry-felter (+0x00..+0x73); derefter `lea ax,[bx+74h]`/`[bx+78h]` = A/B spejles som far-pointers ind i line-tabelens start_row-/end_row+2-entries; **kun parameter-bytejne** +0x74/+0x78 skrives nogensinde (censur: 12 sites, alle i scroll-koden): 8/7 ved scroll-start (down), 3/4 (op) / 5/6 (ned) ved shift, ±4 pr. add/sub_lines-trin. Høje bytes (0x84/0x85/0x88) writees aldrig — kommandoerne er permanente, parametrene levende.
    - **Mekanisme [lead, upåvist]**: under blød scroll rammer 82730's line-fetch A/B-templates ved scroll-grænserne og eksekverer hardware-scroll-kommandoer med live parametre — hardware-scroll indflettet i display-streamen. Forbrugssiden (82730's DMA-tag fra line-tabel-entry) er Ikke direkte traced.
    - **Rettet**: crtdata.asm's to kommentarer ("Sentinel (XIOS-intern): uden for max_dma_count=80") var en mislæsning — erstattet (kommentar-only; db-byte uændrede, output byte-identical per konstruktion).
    - **Bifund [verificeret]**: `crt_dma_desc_count` statisk forskel: RC759/our build = 0x0009, partner RC750 v1.0 = 0x000D (samme strukturelle position; ellers 1:1-identisk region incl. GCB + 0x8200 stop). Runtime-koden overskriver uanset til 9 (tekst) / 15 (grafik) (display_v10.asm:1712/1719) — statisk værdi er så at sige ligegyldig; 13's oprindelse ukendt (minor).
    - **Status**: crtdata.asm-kommentarer rettet. Upcommitted (samme tilstand som #28-#31).

33. **Blød rulning fuldt afkodet: kommando-ordformat, template-slotter, save/restore-mysteriet løst, v1.0 = død kode (2026-12-17)**:
    - **Spørgsmål (@ravn)**: "fortsæt til det bliver svært. Vær omhyggelig og grundig" — #32's åbne mekanisme-lead om 82730-scrolltemplates.
    - **Kommando-ordformat [verificeret — MAME i82730.cpp:111-125/717-737 + handbook Table 4, PDF 1161]**: 82730 henter 16-bitord LE fra hukommelsen (`read_byte(addr) | read_byte(addr+1)<<8`); bit 15 = 1 ⇒ kommando med **opcode i den HØJRE adresse (bits 15-8)** og **parameter i den VENSTRE (bits 7-0)** (`execute_datastream_command(data>>8, data&0xff)`); bit 15 = 0 ⇒ tegn/attribut-ord (tælles mod MAX DMA COUNT = 80). **#32's LE-læsning (0x8400/0x8800/...) var dermed vendt på hovedet** — rettet.
    - **Template-afkodning [verificeret]**: v1.0-template `84 00 88 00 85 00 88` ligger +0x75..+0x7B (efter 117 null): ord ved +0x74 = [param_A,84h] = **0x84PP = SL SCROLL STRT(PP)**, +0x76 = 0x8800 = ENDSTRG, +0x78 = [param_B,85h] = **0x85PP = SL SCROLL END(PP)**, +0x7A = ENDSTRG. Det statiske 5F3A-ord = 0x8800 = ENDSTRG = tom linje. CRTDATA-kommentaren opdateret (dækker nu begge varianter); build forbliver 7/7 byte-identisk.
    - **Kommandosemantik [verificeret ordret, handbook 7-53 / PDF 1163]**: STRT loader 82C3's Slow Scan-register med SCR LINE (5 bit, 0-31): "the line count for that row will start with the value specified by the Slow Scan register". END loader row-characteristics' scroll location: "number of lines to be displayed ... instead of the regular LPR ... for this particular row" — "used in the last row of a slow scroll for terminating". MGN=0 ⇒ ingen margin. Indbyrdes eksklusive på samme række. Hele 1361-siders handbook nævner Slow Scan kun på s. 1163 (+EOF-frame-interrupt-timing s. 1170) — **felterække-adfærd er udokumenteret**.
    - **Parameterskvenser [verificeret fra kode]**: v1.0 op (A,B): (2,1)→(4,3)→(8,7)→(12,11); ned: (8,7)→(6,5)→(4,3)→(2,1). **A=B+1 invariant overalt**. CCPM31 v2.2: op_shift al=5 / ned_shift al=3 (byttet mht. v1.0's 3/5); v3.1: geometri-afhængige (crt_geom_lpr−5 / lpr−3).
    - **Save/restore-mysteriet — LUKKET [verificeret]**: Den "manglende param_block-writer" var et label-illusjon. mouse.asm:499-500: `xios_scroll_temp_offset dw 0` (2 B) umiddelbart efterfulgt af `xios_scroll_param_block db 8 dup(0)` (8 B) = **Et kontigu 10-byte-block**. `scroll_save_registers` (display.asm:1682) skriver 5 ord {ax,bx,cx,dx,si} via temp_offset-labelen — løber præcis over i param_block[0..3] = {bx,cx,dx,si}. `scroll_restore_registers` (1696) læser dem igen: bx=param_block[0] (CCB), row_start=[1] (cx=start-række), row_end=[2] (dx=end-række), si=[3] (kilde-række-pointer), ax=temp_offset[0]. v1.0's `crt_scroll_load_params` (display_v10.asm:909) læser samme 4-ords-signatur. Ved kaldet holder calleren præcis disse værdier (bx=CCB, cx=start, dx=end, si=kilde fra crt_window_scroll_up_helper). **Ingen manglende writer findes — i nogen variant.**
    - **CCPM31-edge-entries ER kommandoer — LUKKET [verificeret]**: CCPM31's DMA-buffer er `125 dup(0)` (mod v1.0's 117) ⇒ template +0x7D..+0x83; param-slotter +0x7C (før 84h) og +0x80 (før 85h — overskriver template'ens 00-placeholder). `scroll_shift_line_pointers` indsætter `lea ax,[bx+0x7C]`/`[bx+0x80]`-desektorer, hvor **bx = inaktiv DMA-buffer** (fra crt_swap_active_line_buffers) — ikke CCB'en. Hentede ord = [scroll_pixel,84h]=0x84PP (STRT) og [char_attr,85h]=0x85PP (END). XIOS_CCB-feltnavnene scroll_pixel/char_attr ved +0x7C/+0x80 er navnefiktion — i DMA-buffer-sammenhæng er det param-slotter. Rekonstruktionens kommentarer "start-/slut-LPR-kommando" er korrekte.
    - **Buffergeometri [verificeret]**: v1.0: 4 hdr + 117 + 7 = 128 B; 29 entries × 4 B = 0x74 ⇒ slot A=+0x74, B=+0x78; shift_dma kopierer 0x3A ord (116 B). CCPM31: 4 + 125 + 7 = 136 B; 31 entries × 4 B = 0x7C ⇒ slot A=+0x7C, B=+0x80; shift_dma kopierer 0x3E ord (124 B). Entries = 4-byte 20-bit fysisk desektorer (crt_dma_make_phys_desc / crt_calc_20bit_phys_addr, mouse.asm:195-230 = v1.0's crt_82730_store_cs_far_ptr/store_far_ptr).
    - **v1.0 blød rulning = død kode [verificeret]**: (a) ingen rtm_set_flag(4)-call i v1.0-kilden — eneste er display.asm:1612 (CCPM31); keyboard'ens generiske rtm_set_flag(dx) får kbd_con_dest ∈ {0..3, 0x18} — aldrig 4. (b) `crt_scroll_step_state` init 0FFh (display_v10.asm:1928) skrives af ingen kode — INT 28H fn 2 med start-tilstand springer til [0x1FE+tabel] uden for 12-entry-tabelen. (c) v1.0's eget `crt_scroll_param_block` (1938) kun læst (909). (d) `v10_video_mode_jump_table` refereret kun af int28_fn_02 (1009). (e) byte-identisk build dokumenterer at v1.0-oraklet indeholder præcis denne frakoblede maskine. **Konklusion: blød rulning (SCROLL.RSP + 6-rame-protokol) er en CCPM31 (v2.2+)-funktion; v1.0-scrollning = hard refresh alene.**
    - **SCROLL.RSP [verificeret, byte-identisk rekonstruktion]**: udfører ingen hukommelsesskrivninger — kun BDOS (flag wait/set, MXdma0-kø, yield) + INT 28H fn 2. Protokol: vent flag 4 → lås MXdma0 → 6 trin (INT 28H fn 2 + yield/frame hver) → trin 5 returnerer AL=0 ⇒ frigiv + idle (flag 10) → vent næste. Header-kommentar bekræfter: scanline-offsets 2/4/8/12, ~80-100 ms pr. scroll, 62,5 Hz/16 ms frames.
    - **CCPM31-initiering [verificeret, display.asm:1600-1618]**: Sætter CCB_FLG_SCROLL_LOCK, save_registers, dir_up_flag=0FFh→vent 10 ticks→0, step_counter=di (0=op, 6=ned; v3.1: crt_geom_scroll_step 6/8), ccb_ptr=bx, rtm_set_flag(4), yield, timer_wait(9). Kræver scroll_mode≠0 (NVRAM bit 0 / INT 28H-setter) og start≠end.
    - **Felt-animationsmodel [gæt]**: STRT/END påvirker kun edge-rækker iflg. 7-53; hvordan felterækker animeres (hel-felt-skift vs. kun edges) er udokumenteret → hypotese: Slow Scan gælder hele feltet (MGN-teksten "top row of slow scroll window... small number of scan lines" antyder variabel top-række-højde); P_A=12 > 10 scanlinjer/række antyder kumulativ offset frem for per-række-modulo. Definitivt svar kræver MAME #23 (SL SCROLL-stubs uimplementerede i i82730.cpp) eller HW.
    - **Forbliver åbent [uafklaret]**: (a) visuel semantik af felterækker; (b) P_A=12 ud over 10-scanliniers rækkehøjde; (c) v1.0's 29 vs. CCPM31's 31 entries — de 2 ekstra (geometri: status/mode-rækker?); (d) byte-eksakt filler-blob mellem v1.0's finish_repaint og load_params (`db 53h,8Eh,...` — bevaret fra original-imagem, uafkodet); (e) hvorfor v2.2 byttede op/ned-shift-værdier i forhold til v1.0; (f) ældre tråde: WP1 init-trace @0x6625, 47 DX-sites, CL=84h/85h SYSDAT-subkoder, 0x48 POST-regression #27, desc_count 13-provenans, CB/IBP @0xFFFFFFFC.
    - **Status**: crtdata.asm-kommentar opdateret (dækker nu begge varianter + byte-orden); 7/7 varianter byte-identiske efter redaktionen. Intet committet. Leverance: fuldstændig mekanisme-afkodning af blød rulning — alle tidligere "manglende brikker" (param_block-writer, CCPM31 kommando-eller-data) viste sig at være eksisterende kode læst gennem forkerte labels.

## Handoff-note og aktuelle tråde (2026-12-16)

**Til næste AI/udvikler**: al permanent viden ligger i `tasks/memory/` — RC759-indekset
er `MEMORY_PARKED.md` §"RC759 / CP/M-86 references". Nøglesnoder:
`reference_rc759_soft_scroll_82730.md` (blød-rulnings-mekanen, nyeste),
`reference_partner_display_82730.md` (Partner har 82730 — IKKE 6845/frame-buffer),
`reference_rc759_xios_unification_architecture.md` (kildetekst-arkitektur),
`reference_rc759_nvram_map.md` (NVRAM-kort + fn56-discrepans).
Denne fil er den kronologiske log — #28-#33 er den nyeste tilstand.
Ved kildeændringer: kør `rc/rc759/xios/build_uasm.sh` — 7 varianter skal være
100% byte-identiske (verificeret 2026-12-16 med dette træ).

### Åbne tråde — blød rulning (#33 "Forbliver åbent")
1. Felterækkers visuelle semantik: STRT/END påvirker kun edge-rækker (handbook 7-53);
   kræver MAME #23 (SL SCROLL-stubs uimplementerede i
   `mame/src/mame/regnecentralen/i82730.cpp`) eller fysisk HW.
2. P_A=12 ud over 10-scanliniers rækkehøjde — semantik ukendt.
3. v1.0's 29 vs. CCPM31's 31 entries (geometri: status/mode-rækker?).
4. Filler-blob mellem v1.0's finish_repaint og load_params — uafkodet.
5. Hvorfor v2.2 byttede op/ned-shift-værdier (3/5 -> 5/3) mht. v1.0.
6. Nibble-discrepans NVRAM 0x12: INT 28H fn 56 tester bit 0, rtc-loaderne tester
   0F0h for samme formål (fundet 2026-12-16; node §7 + nvram_map-krydnote).

### Åbne tråde — Partner hardware-RE
- `plan-partner-hardware-re-2026-12-16.md` (WP0-WP7); WP2 = Partner-rulning
  (hard vs. soft genåbnet, da Partner viste sig at have 82730).
- MAME-submodule: master pushet til origin 2026-12-16 (gitlinken `6ee1c3a1f4e`
  peger siden 2026-11-23 på et commit der manglede på mame-origin — nu
  resolvable). Ucommitted rest, stadig
  dokumenteret i #1233: rc750v6-leverancen (rc750.cpp + mame.lst, afventer
  @ravn's go-ahead), @ravn's WIP i rc759.cpp (512K RAM, urørt) og en STAGED
  revert i rc75x.cpp. ADVARSEL om den stagede revert: dens nvram-ændring
  byte0 0xdf->0x5f er aritmetisk forkert — med dagens bytes[1..95] (sum
  0xcb) giver 0x5f checksum 0x2A, ikke den dokumenterede 0xAA (nvram_map §2;
  ERROR: 19 ved boot). 0xdf er den verificerede værdi (mame-commit
  a5efa30dfe1, 2026-09-05 "fix seeded NVRAM checksum"). Commit den ikke.

### Åbne tråde — XIOS RE v1.0 (#28)
- Init-trace @0x6625 (int28h-tabel-kollision + 47DX-sites), CL=84h/85h
  SYSDAT-subkode-semantik, 0x48 POST-regression (#27), desc_count 13-provenans
  (#32), CB/IBP @0xFFFFFFFC.


## RC750 boot-PROM-inventar + v4.3-arkivering (2026-12-17)

**Spørgsmål (@ravn)**: "alle rc750 boot proms?" — efter "er vi færdige med bootprom?".

**Svar (inventar)**: corpus'et indeholder to forskellige RC750 boot-PROM'er:
1. **v4.3-diagnostik** (`ROD398.bin` + `ROD399.bin`, "RC750 *** TEST, V.4.3 ***" med
   snooper; booter alligevel til CP/M `A>` — snapshot-bevist). RE: statistisk dekoding
   `rc759-bootprom/variants/rc750-4.3.asm` (52,2% auto-dækning) + 82 KB extraction-doc
   (§1-12, alle 69 regioner deodet); ikke byte-eksakt. MAME-def `rc750` (committet).
2. **v6.0** (ROE114/115, crc32 `32d220c0`). Arkiveret + registeret; disassembleret
   (`rc750-6.0.asm`, 48,3%); +256B-dekomponeret. MAME-def `rc750v6` upcommitted.
3. `rod398-test` (`rc759-test.rom`, 16 KB) er byte-identisk med `ROD398.bin`
   [V 2026-12-17: crc32+sha1 ens] — samme fil, ikke en tredje version.
**Mangler**: produktions-boot-ROM for RC750 (dokumenteret gap,
`plan-partner-hardware-re-2026-12-16.md`:118). Om andre versioner cirkulerer "ude i
verden" er uoplagt.

**Durability-gap lukket [V]**: v4.3-materialet fandt KUN i gitignede mapper
(`mame/roms/rc750/`, `scratch/`); `ROD399.bin` fandtes i præcist én kopi på disk og var
aldrig committet. Nu:
- `ROD398.bin`, `ROD399.bin` + lineær rekonstruktion (`RC750_V4.3-linear_ROD398-ROD399.rom`,
  crc32 `731d2f46`) committet under `tasks/rc759-bootprom/roms/`.
- ROMS-register: tre nye nøgler (`rod398`, `rod399`, `rc750-4.3`); `rod398-test`-note
  opdateret [G]→[V]; `rc750-6.0`-note rettet (MAME-def `rc750v6` findes nu, upcommitted).
- `compare_roms.py`: `locate_download` falder tilbage på `entry["file"]` for kilde-/løse
  entries (arkivkopi finder nu også på frisk clone); `provenans` inkluderer arkivkopi for
  dem; MANIFEST får separat tabel "Lokale artefakter" + provenans-nota. `ident`/`provenans`
  OK for alle ni nøgler.
- **Advarsel** (også i `roms/MANIFEST.md`): ROD398/399's herkomst er ikke dokumenteret
  (dumps "kom" sept. 2026, leverandør ikke optegnet). Repoet er PUBLIC; commit sket på
  @ravn's standing-instruks "gem al relevant viden i projektet og commit". Ønskes de ikke
  public, skal de fjernes — git-historik er public.
- `reference_rom_variants.md` §1: tre nye rækker + v4.3-afsnit; memory-noder opdateret.
