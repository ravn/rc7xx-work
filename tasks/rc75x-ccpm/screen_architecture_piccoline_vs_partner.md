# Skærmarkitektur og -håndtering: RC759 Piccoline vs. RC750 Partner

Dette dokument analyserer de tekniske forskelle i skærmhåndteringen mellem **RC759 Piccoline** og søstermaskinen **RC750 Partner** i Concurrent CP/M-86 3.1 XIOS (`mod4_xios.asm`), samt den historiske og teknologiske rationalisering bag de valgte løsninger.

Konklusionerne er opdelt efter verificeret status:
* **[kendt]**: Verificeret direkte i kildekoden for XIOS (`rc/rc759/xios/`), *PICCOLINE Programmer's Guide v2*, hardware-registre og MAME/PCE drivere.
* **[vurderet]**: Historisk, arkitektonisk og forretningsmæssig rationalisering baseret på Regnecentralens produktlinje og 1983–1985 mikrocomputer-teknologi.

> **Proveniens-advarsel for `mod4_xios.asm` (@ravn 2026-12-16):** mod4 er den oprindelige **rå** db-drevne disassemblering af ccpm.sys-modul 4 — den stammer fra *før* arbejdet med at gøre XIOS læselig (ikke "en gammel version"); den læselige kilde er `rc/rc759/xios/`. Headeren selv siger "RC759 Hardware XIOS & SYSDAT", altså **Piccoline (RC759)**. Konsekvens: (1) mod4's linjenumre og features matcher **ikke** den læselige kilde — kilden er dommer; (2) mod4 er Piccoline-specifik og derfor **ikke** bevis for Partner-adfærd — Partner-udsagn her der alene citerer mod4 (f.eks. rækken "Debugger / Afbrydelser: bevarer INT 1/3/0xE1" forneden) skal re-verificeres mod Partner-binærerne; (3) disassembleren fortolker data-regioner som instruktioner (støj). Se `tasks/memory/reference_rc759_xios_re_2026-11-20.md`.

> **⛔ KORREKTION 2026-12-16 — Partnerens skærmaritektur er 82730, ikke "diskret CRTC"/6845/frame-buffer.**
> Alle påstande i dette dokument om Partnerens "diskrete CRTC", "6845", "frame-buffer i toppen af
> system-RAM" og "delt VRAM" er **forkerte** og trækkes tilbage. Verificerede fakta: Partnerens
> CRT-controller er en **Intel 82730** (Partner Programmer's Guide v3 §4.1, TXT-linje 1384:
> "The CRT controller is built around an Intel 82730 text processor"; **nul hits** på "6845" i hele
> 284-sidet tekstu) med **32 KB dedikeret pixel-RAM @`0xF0000`** (F000:0000; guide §4.1.2 + MAME
> rc750's `pixmem` 0xF0000-0xF7FFF). Font: 9×14 DK914, 32 B/glyf, loades af boot-ROM ved POST
> (MAME-commit 13263fd3f8d); XIOS' rolle er define_font fn 52 (runtime). Fejlen opstod som en
> gætning i §3.1-strengsætningen ved :153 (fejlagtigt mærket *[kendt]*) og smittede af til
> hardware_map.md:23, PROGRESS #24/#25 og xios.inc-kommentarer. **Konsekvens:** §2.2's Partner-
> subgraph ("Klassisk Shared VRAM"/"Standard CRTC"), §1-tabellens Partner-column om CRTC/RAM/
> rulning/DMA/tegnmatrix og §3.1's historiske forklaring er invalide. Partner-displayet bliver en
> **delt 82730-driver med maskine-konfig** (præcis som Piccolines allerede er), ikke en ny
> controller-arkitektur. Fuld evidens-kæde: `plan-partner-hardware-re-2026-12-16.md` §1 +
> `tasks/memory/reference_partner_display_82730.md`. Den gamle tekst bevares nedenfor med inline-
> noter (historie bevares — jf. plan §8).

---

## 1. Sammenlignende Oversigt

| Parameter | RC759 Piccoline | RC750 Partner | Kilde / Verifikation |
|---|---|---|---|
| **Maskin-ID i Auto-Config (`sys_type` @ `0000:0050h`+`0x17`)** | `0x50` = `AUTOCONF_SYS_RC759` (Piccoline) | ikke-`0x50` (Partner-værdi ikke verificeret) | **[verificeret, korrigeret]** xios.inc:161 + init.asm:507-511; den oprindelige 'P'=Partner-læsning var vendt |
| **Maskin-ID i NVRAM** | `0xFF` i NVRAM byte 53 (`0x35`) | `0x00` i NVRAM byte 53 (`0x35`) | **[kendt]** *Prog. Guide* s. 20 |
| **Videocoprocessor / CRTC** | **Intel 82730** Text Coprocessor | ~~Diskret CRTC / integreret video-controller~~ → **Intel 82730** [RETTELSE 2026-12-16] | ~~[kendt]~~ → [korrigeret 2026-12-16: guide v3 §4.1 + MAME; oprindelig påstand var en gætning — se banner] |
| **Placering af skærm-RAM** | **Dedikeret Pixel/CRT-RAM** på `0xD0000`–`0xD7FFF` (32 KB) | ~~Delt i toppen af system-RAM~~ → **32 KB dedikeret pixel-RAM @`0xF0000`** (F000:0000) [RETTELSE 2026-12-16] | ~~[kendt] `mod4_xios.asm:17183`~~ → [korrigeret: guide v3 §4.1.2 + MAME `pixmem`; mod4 er Piccoline-kilde og ikke bevis for Partner] |
| **RAM-fradrag i XIOS (`[cs:0x593d]`)** | **24 KB** (`mov word [cs:0x593d], 0x18`, gatel af `sys_type==0x50`=RC759) | Ingen sådan reservation i XIOS.CON (mekanisme ikke verificeret) | **[verificeret, korrigeret]** mod4 0BFD2-0BFD8 + init.asm:507-511; oprindelig tilskrivning var vendt |
| **Rullemekanisme (Scroll)** | Både hård linjerulning og **blød scanline-rulning** via `SCROLL.RSP` | ~~Kun hård linjerulning (ingen 82730 scanline-DMA)~~ → hard vs. soft **uafklaret** [RETTELSE 2026-12-16] | ~~[kendt]~~ → [uafklaret: bygger på den invalide CRTC-antagelse; Partner har 82730 — afkod i WP2] |
| **Skærmopdatering / DMA** | Channel Attention (CA) puls via I/O-port `0x0240` | ~~Direkte frame-buffer / systembus opdatering~~ → 82730 med CA-handshake @`0x240`/irst @`0x230` (samme porte som Piccoline) [RETTELSE 2026-12-16] | ~~[kendt] `mod4_xios.asm:10508`~~ → [korrigeret: MAME rc750 ROM-verificeret SINT-ISR + CA] |
| **Tegnmatrix & Tegngenerator** | 512 programmerbare tegn i RAM (9×14 matrix i 80×25 tekst) | ~~Fast ROM-tegnsæt / standard CRTC-matrix~~ → **9×14 DK914** (32 B/glyf @`0xF0000`+C*32), loades af boot-ROM ved POST; runtime-redigering via define_font fn 52 [RETTELSE 2026-12-16] | ~~[kendt] *Prog. Guide* s. 53~~ → [korrigeret: MAME 13263fd3f8d + guide v3 §4.1.2/4.3] |
| **Debugger / Afbrydelser** | XIOS overtager **INT 3** (`CS:0x471E`) | XIOS **bevarer INT 1, INT 3 og INT 0xE1** fra Partner ROM | **[kendt]** `mod4_xios.asm:16830-16885` |

---

## 2. Den Tekniske Implementering i XIOS (`mod4_xios.asm`)

XIOS er bygget som en fælles, dynamisk driver for begge maskiner. Under koldstart probes maskintypen én gang, hvorefter to vidt forskellige hardware-stier aktiveres.

### 2.1 Hukommelsesberegning og 24 KB reservation
Når XIOS skal oprette styresystemets hukommelsespartitioner for Concurrent CP/M-86, læses maskinens samlede RAM-størrelse fra bootloaderen (`mod4_xios.asm:17174`):

```assembly
; mod4_xios.asm:17173 (filoffset 0x0C0AF)
loc_0C0AF:
  mov bx, 0x4225                 ; BX peger på Auto-Configuration Map
  les di, [bx]                   ; Indlæs 32-bit total RAM i bytes
  mov ax, es
  shl ax, 6
  shr di, 10
  add ax, di                     ; AX = Samlet systemhukommelse i KB (f.eks. 256 el. 384)
  mov [cs:0x593f], ax            ; Gem total RAM i KB

  mov bx, [cs:0x593d]            ; Hent skærmreservation!
  sub [cs:0x593f], bx            ; Fratræk skærmreservation fra fri hukommelse!
```

**Korrection (2026-12-16, gate-verifikation):** gate-betingelsen `cmp byte [bx+0x17],0x50` sammenlignes med `AUTOCONF_SYS_RC759 equ 50h` (xios.inc:161) — altså **RC759/Piccoline**, ikke Partner. Vores egen kilde (`init.asm:507-511`) gater `xios_mx_low_mem_reserve = 0x18` på `sys_type == AUTOCONF_SYS_RC759` og fratrækker den fra total-RAM-KB — præcis som mod4. 24 KB-reservationen er **Piccoline-specifik**; den oprindelige tekst her (Piccoline 0 KB / Partner 24 KB) var vendt.

* **På Piccoline (`sys_type==0x50`=RC759):** `[cs:0x593d]` sættes til `0x18` (24 KB) og fratrækkes total-RAM. Med 256 KB RAM får CCP/M-86 `256 - 24 = 232 KB`:
  ```assembly
  mov word [cs:0x593d], 0x18     ; 0x18 = 24 decimal = 24 KB reservation (RC759-gate)
  ```
* **På Partner (ikke-RC759):** denne XIOS.CON indeholder slet ikke 24 KB-reservationen (0x593d-write mangler i Partner-bytene). Hvordan Partner fratrækker hukommelse — om hele taget — er **ikke verificeret** og skal kortlægges separat.

---

### 2.2 Intel 82730 vs. Klassisk Frame-Buffer

> **[RETTELSE 2026-12-16]** Hele dette afsnits Partner-del er invalider: der findes **ikke**
> "klassisk shared VRAM"/"standard CRTC" på Partneren — den har en Intel 82730 med 32 KB dedikeret
> pixel-RAM @`0xF0000` (guide v3 §4.1-4.1.2 + MAME). Diagrammet og punkterne 1-2 bevares uændret
> herunder som historie; see korrektionsbanner øverst. Spørgsmålet om Partner-rulning (hard vs.
> soft) er genåbnet som [uafklaret] WP2-opgave i hardware-RE-planen.

Forskellen i hukommelsesreservation skyldes hardwarens opbygning:

```mermaid
graph TD
    subgraph "RC759 Piccoline (Intel 82730 Coprocessor)"
        P_CPU["80186 CPU (6 MHz)"]
        P_RAM["System RAM<br>(256 / 384 KB)<br>100% fri til programmer"]
        P_VRAM["Dedikeret Pixel/CRT RAM<br>(32 KB på 0xD0000)<br>Tegngenerator + Display-lister"]
        P_82730["Intel 82730 Coprocessor<br>Autonom DMA-læsning"]
        P_MON["Monitor (50/60 Hz)"]

        P_CPU -. "Kommandoer (CA Port 0x240)" .-> P_82730
        P_82730 -->|"Egen bus / DMA"| P_VRAM
        P_82730 --> P_MON
        P_CPU <--> P_RAM
    end

    subgraph "RC750 Partner (Klassisk Shared VRAM)"
        PA_CPU["80186 CPU (6 MHz)"]
        PA_RAM["System RAM<br>(256 / 384 KB)"]
        PA_FB["Øverste 24 KB af System RAM<br>Frame-Buffer (0x3A000..0x3FFFF)"]
        PA_CRTC["Standard CRTC / Video Logic"]
        PA_MON["Partner 60 Hz Monitor"]

        PA_CPU <--> PA_RAM
        PA_RAM --- PA_FB
        PA_FB --> PA_CRTC
        PA_CRTC --> PA_MON
    end
```

1. **Piccolines Intel 82730**:
   * Intel 82730 er en avanceret tekstcoprocessor. Den læser ikke et færdigt bitmap-billede, men eksekverer en **display-liste** af strenge og attributter via egne DMA-cyklusser.
   * Den har sine egne 32 KB RAM på `0xD0000`–`0xD7FFF`. CPU'en behøver kun skrive tekst og attributter her; den rører aldrig systembussen under raster-tegningen.
   * Dette muliggør hardware-features som **blød rulning (smooth scrolling)**: Coprocessoren kan instrueres i at forskyde start-scanlinen for en hel tegnrække via `SCROLL.RSP` og XIOS-kald `INT 0x28, AL=2`.
2. **Partnerens Frame-Buffer**:
   * Partneren benytter en mere traditionel videoarkitektur, hvor skærmen er et direkte hukommelsesmappet frame-buffer i toppen af CPU'ens normale adresserum.
   * For at hardwaren kan hente videodata, må system-RAM deles mellem CPU og videologistik.
   * Der findes ingen 82730 display-liste, og dermed heller ingen understøttelse af `SCROLL.RSP` eller scanline-forskydning. Rulning foregår altid som hård linjerulning (jump scroll) ved at flytte tekstlinjer i hukommelsen.

---

### 2.3 Interrupthåndtering og Debugger-støtte

En anden afgørende forskel er måden, maskinernes afbrydelsesvektorer (IVT) initialiseres på (`mod4_xios.asm:16823-16892`):

```assembly
; 1. Gem Partner-vektorer før IVT renses
mov bx, 0x4225
and byte [bx + 0x17], 0xdf
cmp byte [bx + 0x17], 0x50       ; Er det en Partner ('P')?
jne loc_0BDDA                    ; Nej (Piccoline) -> spring over

; Gem de 3 eksisterende ROM-vektorer:
mov di, 0x5087                   ; Sikkerhedskopi i RAM
mov cx, 3
mov bx, 0x5093                   ; Tabel med offsets: 0x0004 (INT 1), 0x000C (INT 3), 0x0384 (INT 0xE1)
; ... kopierer vektorerne ...

; 2. XIOS initialiserer og renser hele IVT (alle 256 vektorer) med dummy-handler
loc_0BDDA:
; ... fylder 0000:0000 - 0000:03FF ...

; 3. Gendan vektorer på Partner
cmp byte [bx + 0x17], 0x50
jne loc_0BE16
; ... genskriver INT 1, INT 3 og INT 0xE1 ...

; 4. Piccoline-specifik INT 3 handler
loc_0BE16:
cmp byte [bx + 0x17], 0x50
je loc_0BE2F                     ; Partner springer over!
mov di, 0x000c                   ; INT 3 vektor
mov ax, 0x471e                   ; Sæt Piccolines interne breakpoint handler
stosw
stosw
```

* **Partner ('P')**: Partneren var en professionel udviklings- og arbejdsstationsmaskine. Dens bundkort og boot-ROM indeholdt en permanent hardware-/ROM-monitor og in-circuit debugger, der var afhængig af **INT 1** (Single-step) og **INT 3** (Breakpoint). XIOS tager derfor eksplicit hensyn til ikke at ødelægge disse vektorer.
* **Piccoline**: Piccoline var beregnet til skole- og kontorbrug, hvor XIOS selv håndterer software-afbrydelser og fejlfinding for brugerprogrammer. XIOS installerer derfor sin egen breakpoint-handler på INT 3 (`CS:0x471E`).

---

## 3. Vurdering: Hvorfor er det lavet sådan?

Hvorfor har to så nært beslægtede maskiner fra Regnecentralen (begge 80186-baserede fra 1983–1984) to vidt forskellige skærmarkitekturer?

### 3.1 Historisk kontekst og produktlinjer **[vurderet]**
1. **RC750 Partner (1983) — Den mobile arbejdsstation**:
   * Partneren blev designet først. Den var en transportabel arbejdsstation i en kuffert med indbygget 9" CRT-skærm, møntet på professionelle ingeniører, programmører og erhvervslivet.
   * Partneren var bygget til at afløse og supplere **RC702 Piccolo**.
   * Da Partneren blev udviklet, var Intel 82730 tekstprocessoren enten ikke tilgængelig i produktionsmængder eller for dyr/kompleks til formålet. Regnecentralen valgte en gennemprøvet, robust arkitektur: en diskret video-controller, der læser direkte fra de øverste 24 KB af systemets RAM, kombineret med en lynhurtig integreret **Intel 8274 MPSC** seriel controller. **[RETTELSE 2026-12-16: denne sætning —fejlenes oprindelse— er falsk. Partneren HAR Intel 82730 (guide v3 §4.1) med 32 KB pixel-RAM @`0xF0000`; der er ingen diskret controller og ingen frame-buffer i system-RAM. 8274 MPSC-delen står ved lag (guide §7.3), men "lynhurtig" vs. 8251 er vurdaret. Se banner øverst.]**
2. **RC759 Piccoline (1984) — "Skolecomputeren" med pædagogisk fokus**:
   * Piccoline blev udviklet specifikt til det danske undervisningsministerium og den store satsning på IT i folkeskolen og gymnasiet.
   * I et undervisningsmiljø var skærmergonomi altafgørende: Elever skulle sidde foran skærmen i timevis. Kravene her var:
     * Højere opløsning (720×350 punkter).
     * Dansk tegnsæt i høj kvalitet (9×14 matrix med rigtige underlængder på 'g', 'j', 'p', 'y' samt æ, ø, å).
     * Matematik- og specialtegn (krævede 512 programmerbare tegn i RAM).
     * **Blød rulning (smooth scrolling)**: I 1984 var hård rulning (hvor teksten hopper en hel linje i ryk) kendt for at give trætte øjne. Ved at vælge Intels helt nye 82730 tekstprocessor kunne Piccoline tilbyde blød, flydende rulning.

### 3.2 Hukommelsesøkonomi i 1984 **[vurderet]**
I 1984 var RAM ekstremt dyrt:
* En standard Piccoline blev leveret med **256 KB RAM** på bundkortet.
* Concurrent CP/M-86 er et ægte multitasking-operativsystem, der kræver plads til:
  * Styresystemkernen (`CCPM.SYS` fylder alene ~78 KB i RAM).
  * Systemtabeller, diskbuffere og køer.
  * Flere samtidige virtuelle konsoller og brugerprogrammer.
* Hvis man stjal **24 KB** fra en 256 KB maskine til skærmen, var der under 150 KB tilbage til brugerens programmer. *(Note: 24 KB-reservationen `[cs:0x593d]=0x18` er gatel af RC759/Piccoline — **ikke** Partner-specificeret som oprindeligt anført. Formålet er ikke verificeret; da Piccoline har dedikeret CRT-RAM, er det ikke indlysende at det er en skærmbillede-buffer.)*
* Ved at udstyre Piccoline med **32 KB dedikeret Pixel/CRT-RAM** uden for CPU'ens primære adresserum, bevarede man 100% af de 256 KB system-RAM intakt til multitasking.

### 3.3 Ingeniørmæssig elegance: Ét samlet operativsystem **[kendt/vurderet]**
I stedet for at vedligeholde to separate styresystemer og to XIOS-kildekodetræer til henholdsvis Partner og Piccoline, designede Regnecentralen (med Flemming Kraglund i spidsen) **én universel XIOS**:
* Koden tilpasser sig dynamisk ved opstart via auto-konfigurationsflaget (`sys_type`; `0x50`=RC759/Piccoline).
* Kører den på en **Piccoline** (RC759), reserverer den 24 KB system-RAM (`[cs:0x593d]=0x18`), aktiverer Intel 82730 coprocessoren og kobler `SCROLL.RSP` på til blød rulning.
* Kører den på en **Partner** (ikke-RC759), udfører denne XIOS ikke 24 KB-reservationen. Hvordan Partnerens hukommelse regnes, og debugger-underbrydelseshåndteringen, er **ikke verificeret** og skal kortlægges separat.
* Dette sparede Regnecentralen for enorme softwareomkostninger og sikrede, at softwarepakker (som f.eks. RC-Partner/Piccoline integrerede værktøjer) var 100% binært kompatible på tværs af de to platforme.
