# Datastrukturer i Concurrent CP/M-86 og RC759 Piccoline

Dette dokument beskriver samtlige centrale styresystems- og hardware-datastrukturer i **Digital Research Concurrent CP/M-86 v3.1** og **Regnecentralen RC759 Piccoline**.

Dokumentet fungerer som teknisk reference for disassemblering, annotering og vedligeholdelse af kildeteksterne for XIOS og de 7 Resident System Processes (RSP): `CLOCK.A86`, `SCROLL.A86`, `VOUT.A86`, `PIN.A86`, `TMP759.A86`, `NETDRV.A86` og `NETDRVB.A86`.

Kildereferencer:
- Digital Research CCP/M-86 v3.1 kernel definitioner: `kern/rsp.def`, `kern/pd.def`, `kern/uda.def`, `kern/uda.fmt`, `kern/qd.def`, `kern/mem.def`, `kern/ccb.def`, `kern/system.def`.
- Regnecentralen: *Piccoline Programmer's Guide v2*, §4.6 ("Virtual Consoles and CCB") og §5 ("Networking").

---

## Indholdsfortegnelse
1. [RSP Header (Resident System Process Header)](#1-rsp-header-resident-system-process-header)
2. [Process Descriptor (PD)](#2-process-descriptor-pd)
3. [User Data Area (UDA) & Eksekveringskontekst](#3-user-data-area-uda--eksekveringskontekst)
4. [Queue Descriptor (QD) & Queue Parameter Block (QPB)](#4-queue-descriptor-qd--queue-parameter-block-qpb)
5. [Memory Descriptor (MD)](#5-memory-descriptor-md)
6. [Console Control Block (CCB / VCCB) & RC759 Udvidelser](#6-console-control-block-ccb--vccb--rc759-udvidelser)
7. [System Data Area (SYSDAT) Variabler](#7-system-data-area-sysdat-variabler)
8. [Intel 82586 Netværksdeskriptorer (NETDRV)](#8-intel-82586-netv%C3%A6rksdeskriptorer-netdrv)
9. [BDOS Funktionskald og Konventioner](#9-bdos-funktionskald-og-konventioner)
10. [System Flags (Logiske Interrupt-flags)](#10-system-flags-logiske-interrupt-flags)

---

## 1. RSP Header (Resident System Process Header)

En Resident System Process (RSP) indledes altid i starten af sit datasegment (`DSEG:0000h` eller foran PD) med en **16-byte RSP Header**. 

Under systemgenerering (`GENCCPM`) læses headeren for at bestemme antal kopier og fælles kodesegment, og under systeminitialisering (`INIT.SUP`) kædes samtlige RSP'er sammen i en linked list via `rsp_link`.

### 1.1 Hukommelseslayout (16 bytes)

```text
  +-------------+-------------+------+------+-------------+-------------+---------------------------+
  |  rsp_link   | rsp_sdatvar | ncp  | res1 |   rsp_md    |   rsp_cs    |      reserved (6B)        |
  +-------------+-------------+------+------+-------------+-------------+---------------------------+
   00            02            04     05     06            08            0A                        0F
```

| Offset | Størrelse | Feltnavn | Beskrivelse |
|:---|:---|:---|:---|
| `00h` | 2 bytes (word) | `rsp_link` | Kædepeger til næste RSP i systemet. Initialiseres af `GENCCPM` til SYSDAT segmentadresse. |
| `02h` | 2 bytes (word) | `rsp_sdatvar` | Offset til SYSDAT-variabel, der angiver antal kopier (0 hvis fast antal). |
| `04h` | 1 byte | `rsp_ncopies` | Antal kopier af denne RSP, som `GENCCPM` skal generere. Overskrives med aktuelt kopinummer under init. |
| `05h` | 1 byte | `rsp_reserved` | Reserveret (0). |
| `06h` | 2 bytes (word) | `rsp_md` | Memory Descriptor pointer for RSP. |
| `08h` | 2 bytes (word) | `rsp_cs` | Segmentbase for fælles kodesegment ved flerkopierede RSPs. |
| `0Ah` | 6 bytes | `rsp_res2` | Reserveret polstring til 16-byte paragrafgrænse (altid 0). |

### 1.2 RSP-headerens Oprindelse: Byggeværktøj vs. Kildetekst

Et vigtigt arkitektonisk spørgsmål er, om RSP-headeren genereres/injiceres automatisk af byggesystemet (`GENCCPM`), eller om den skal defineres eksplicit i `.A86`-kildeteksten:

- **Eksplicit i kildeteksten**: RSP-headeren skal altid ligge i kildeteksten som de første 16 bytes i `DSEG` (offset `0x0000`).
- **Verifikation via GENCCPM-kildekoden (`genccpm.c`, linje 1622–1668)**:
  `GENCCPM` forventer, at RSP-filen er en standard 8086 CMD-fil med separate Code- og Data-grupper. `GENCCPM` læser data-gruppen direkte fra filen og forudsætter, at `rsphdr` allerede findes ved `dseg:0`:
  ```c
  /* Read RSP header from beginning of DSEG */
  read_bytes(rsp_fd, (char *)&rsp_hdr, sizeof(struct rsp_header));
  ncopies = (rsp_hdr.sdatvar != 0) ? sysdat[rsp_hdr.sdatvar] : rsp_hdr.ncopies;
  ```
  `GENCCPM` kæder herefter RSP-processerne sammen ved at patche `rsp_link` og allokere PD/UDA-hukommelse.
- **Bekræftelse i DRI's officielle kilder**: Digital Researchs egne build-scripts (`PIN.CSD`, `VOUT.CSD`) samler kilden med `RASM86` og linker med `LINK86 [DATA[ORIGIN[0]]]`, hvor `rsphdr` er defineret øverst i kildens datasegment.

---

## 2. Process Descriptor (PD)

Hver proces i Concurrent CP/M-86 repræsenteres af en **Process Descriptor (PD)**. PD'en indeholder processtatus, prioritet, flag, navn, standarddrev, konsoltilknytning samt links til systemkøer.

### 2.1 Visuelt Hukommelseslayout (0x00 - 0x30 / 0x38)

```text
        +-----+-----+-----+-----+-----+-----+-----+-----+
     00 |   p_link    | p_thread  |stat |prior|   p_flag    |
        +-----+-----+-----+-----+-----+-----+-----+-----+
     08 |                     p_name                    |
        +-----+-----+-----+-----+-----+-----+-----+-----+
     10 |    p_uda    | dsk | user| ldsk|luser|    p_mem    |
        +-----+-----+-----+-----+-----+-----+-----+-----+
     18 | cmod|tkcnt|   p_wait    | p_org | p_net |p_parent |
        +-----+-----+-----+-----+-----+-----+-----+-----+
     20 | cns |abort|  p_conmode  | lst |    reserved   |
        +-----+-----+-----+-----+-----+-----+-----+-----+
     28 |        reserved       |   p_pret    |p_scratch|
        +-----+-----+-----+-----+-----+-----+-----+-----+
```

### 2.2 Feltoversigt

| Offset | Type | DRI Feltnavn | Beskrivelse | RC759 Værdier / Eksempel |
|:---|:---|:---|:---|:---|
| `00h` | Word | `p_link` | Kædepeger i aktive systemlister (RLR, DLR, TLR) | `0000h` ved opstart |
| `02h` | Word | `p_thread` | Kædepeger til søskendetråde i samme procesfamilie | `0000h` (peger på REC i NETDRV) |
| `04h` | Byte | `p_stat` | Procesaktivitetstilstand (se statuskoder nedenfor) | `0` (`ps_run`) |
| `05h` | Byte | `p_prior` | Procesprioritet (0 = højest, 255 = lavest) | `CLOCK`: 190, `SCROLL`: 176, `VOUT`: 180, `PIN`: 96, `TMP759`: 198, `NETDRV`: 32, `REC`: 2, `XMIT`: 3 |
| `06h` | Word | `p_flag` | Procestilstandsflag (bitmaske, se nedenfor) | `0002h` (`pf_keep`), `0003h` (`pf_sys` \| `pf_keep`) |
| `08h` | 8×Byte| `p_name` | 8-tegns ASCII procesnavn (blank-pad) | `'CLOCK   '`, `'SCROLL  '`, `'VOUT    '`, `'PIN     '`, `'Tmp     '`, `'NETDRV  '`, `'REC     '`, `'XMIT    '` |
| `10h` | Word | `p_uda` | Paragrafadresse / offset til User Data Area (UDA) | `0004h` (i RSPs relativt til DSEG; patches af GENSYS) |
| `12h` | Byte | `p_dsk` | Nuværende standarddrev (0 = A:, 1 = B:, ...) | `0` |
| `13h` | Byte | `p_user` | Nuværende standard brugernummer (0..15) | `0` |
| `14h` | Byte | `p_ldsk` | Drev programmet blev indlæst fra | `0` |
| `15h` | Byte | `p_luser` | Brugernummer programmet blev indlæst fra | `0` |
| `16h` | Word | `p_mem` | Peger på Memory Descriptor (MD) liste over tildelt RAM | `0000h` (RSP er resident) |
| `18h` | Byte | `p_cmod` | Kompatibilitetstilstand (F1..F4 funktionsflag) | `0` |
| `19h` | Byte | `p_tkcnt` | Tempkeep tæller (antal gange tempkeep er slået til) | `0` |
| `1Ah` | Word | `p_wait` | Parameterfelt under ventetilstand i systemlister | `0000h` |
| `1Ch` | Byte | `p_org` | RC-Net netværksknude der oprettede processen | `0` |
| `1Dh` | Byte | `p_net` | RC-Net netværksknude der afvikler processen | `0` |
| `1Eh` | Word | `p_parent` | Pointer til forælderprocessens PD | `0000h` |
| `20h` | Byte | `p_cns` | Standard konsolnummer (0..3 på RC759) | `0` (eller tilknyttet konsol) |
| `21h` | Byte | `p_abort` | Fejlkode ved afbrudt proces | `0` |
| `22h` | Word | `p_conmode` | Konsoltilstand for BDOS funktion 109 | `0000h` |
| `24h` | Byte | `p_lst` | Standard liste-/printer-enhed | `0` |
| `25h` | 3B | - | Reserveret | `0` |
| `28h` | 4B | - | Reserveret | `0` |
| `2Ch` | Word | `p_pret` | Returkode ved procesafslutning | `0000h` |
| `2Eh` | Word | `p_scratch` | Midlertidigt registerord for dispatcher | `0000h` |

### 2.3 Processtatusværdier (`p_stat`)
Defineret i `kern/pd.def`:
- `ps_run` (`0`): Aktiv i Ready List Root (`rlr`). Eksekverer eller klar til CPU.
- `ps_poll` (`1`): Venter i poll-listen på I/O completion.
- `ps_delay` (`2`): Venter i delay-listen på timer-udløb (f.eks. `CLOCK` via BDOS func 141).
- `ps_swap` (`3`): Midlertidigt udswappet til disk.
- `ps_term` (`4`): Under afslutning / terminering.
- `ps_sleep` (`5`): Sover i sleep-listen (afventer software-vækning).
- `ps_dq` (`6`): Blokeret på kø-læsning (`read_queue` / `dq`, afventer besked).
- `ps_nq` (`7`): Blokeret på kø-skrivning (`write_queue` / `nq`, kø er fuld).
- `ps_flagwait` (`8`): Venter på systemflag via BDOS func 132 (`flag_wait`).
- `ps_ciowait` (`9`): Venter på tegn-I/O (tastatur eller seriel port).
- `ps_sync` (`10`): Venter på ressource-synkronisering.

### 2.4 Procestilstandsflag (`p_flag`)
- `pf_sys` (`0001h`): Systemproces (eksekverer med systemprivilegier).
- `pf_keep` (`0002h`): Må aldrig termineres automatisk af styresystemet.
- `pf_kernal` (`0004h`): Resident i operativsystemets kerne.
- `pf_pure` (`0008h`): Ren / delelig hukommelsesbeskrivelse.
- `pf_table` (`0010h`): Oprettet fra systemets faste PD-tabel.
- `pf_resource` (`0020h`): Venter på hardware- eller systemressource.
- `pf_raw` (`0040h`): Rå konsol-I/O uden kontroltegnsfortolkning.
- `pf_ctlc` (`0080h`): Abort-anmodning verserer (Ctrl-C trykket).
- `pf_active` (`0100h`): Aktiv interaktiv terminalproces.
- `pf_tempkeep` (`0200h`): Midlertidig beskyttelse mod terminering.
- `pf_ctld` (`0400h`): Eksplicit konsol-afkobling foretaget.
- `pf_childabort` (`0800h`): Underproces termineret unormalt.
- `pf_noctls` (`1000h`): Ctrl-S / Ctrl-Q scroll-lås ignoreret.
- `pf_dskld` (`2000h`): Proces indlæst fra disk (`.CMD`).
- `pf_nokbd` (`4000h`): Ignorér tastaturinput.
- `pf_8087` (`8000h`): Processen anvender 8087 matematisk coprocessor.

---

## 3. User Data Area (UDA) & Eksekveringskontekst

**User Data Area (UDA)** fungerer som en udvidelse af Process Descriptoren, men rummer de data, der udelukkende er relevante, mens processen eksekverer i kontekst.

Når styresystemet kaldes via BDOS software interrupt (`INT 0E0h`), peger ekstra segmentregisteret **`ES`** altid på starten af den aktive proces' UDA.

### 3.1 UDA Layout (`kern/uda.fmt`)

| Offset | Type | DRI Navn | Funktion |
|:---|:---|:---|:---|
| `00h` | Word | `u_dparam` | Argument til dispatcher |
| `02h` | Word | `u_dma_ofst` | BDOS DMA-buffer offset |
| `04h` | Word | `u_dma_seg` | BDOS DMA-buffer segment |
| `06h` | Byte | `u_func` | Nuværende BDOS funktionsnummer |
| `07h` | Byte | `u_searchl` | BDOS søgelængde for katalogkald |
| `08h` | Word | `u_searcha` | BDOS søge-FCB offset |
| `0Ah` | Word | `u_searchabase`| BDOS søgesegment |
| `0Ch` | Word | `u_dcnt` | BDOS katalogtæller |
| `0Eh` | Word | `u_dblk` | BDOS katalogblok |
| `10h` | Byte | `u_error_mode` | BDOS fejlreturtilstand (sat via BDOS 45) |
| `11h` | Byte | `u_mult_cnt` | Multi-sektor tæller |
| `12h` | 8×Byte| `u_df_password`| Standard password |
| `1Ah` | Byte | `u_pd_cnt` | Procesoptælling |
| `1Bh` | Byte | `u_in_int` | Interrupt-tilstand |
| `1Ch` | Word | `u_sp` | **Gemt Stack Pointer (SP)** |
| `1Eh` | Word | `u_ss` | **Gemt Stack Segment (SS)** |
| `20h` | Word | `u_ax` | Gemt AX |
| `22h` | Word | `u_bx` | Gemt BX |
| `24h` | Word | `u_cx` | Gemt CX |
| `26h` | Word | `u_dx` | Gemt DX |
| `28h` | Word | `u_di` | Gemt DI |
| `2Ah` | Word | `u_si` | Gemt SI |
| `2Ch` | Word | `u_bp` | Gemt BP |
| `2Eh` | Word | `u_wrkseg` | Nuværende arbejdsegment for buffere |
| `30h` | Word | `u_retseg` | Retursegment for bruger ES |
| `32h` | Word | `u_ds_sav` | Gemt bruger-DS under interrupts |
| `34h` | Word | `u_stack_sp` | Gemt bruger-SP |
| `36h` | Word | `u_stack_ss` | Gemt bruger-SS |
| `38h` | 4×Word| `u_ivectors` | Gemte interruptvektorer INT 0, 1 |
| `40h` | 2×Word| `u_unused` | Ubenyttet |
| `44h` | 4×Word| `u_ivectors2` | Gemte interruptvektorer INT 3, 4 |
| `4Ch` | Word | `u_es_sav` | Gemt bruger-ES under interrupts |
| `4Eh` | Word | `u_flag_sav` | Gemte CPU flags under interrupts |
| `50h` | Word | `u_initcs` | Oprindelig start CS |
| `52h` | Word | `u_initds` | Oprindelig start DS |
| `54h` | Word | `u_inites` | Oprindelig start ES |
| `56h` | Word | `u_initss` | Oprindelig start SS |
| `58h` | Dword | `u_os_vec` | Operativsystem interrupt-vektor |
| `5Ch` | Dword | `u_debug_vec` | Debug/RTS interrupt-vektor |
| `60h` | Byte | `u_insys` | Tæller for antal samtidige systemkald |
| `61h` | Byte | `u_stat_sav` | Gemt status under interrupt |
| `62h` | Word | `u_conccb` | Pointer til tilknyttet konsols CCB |
| `64h` | Word | `u_lstccb` | Pointer til tilknyttet printers CCB |
| `66h` | Byte | `u_delim` | Strengafgrænser for BDOS funktion 9 |

---

## 4. Queue Descriptor (QD) & Queue Parameter Block (QPB)

Inter-proces kommunikation i Concurrent CP/M-86 sker gennem **Køer (Queues)**. En kø administreres af operativsystemet via en **Queue Descriptor (QD)**, mens brugerprocesser tilgår køen gennem en **Queue Parameter Block (QPB)**.

### 4.1 Queue Descriptor (QD) (26 bytes / 0x1A)
Defineret i `kern/qd.def`:

```text
  +----+----+----+----+----+----+----+----+
00|  q_link   |net |org |  q_flags |  q_name...
  +----+----+----+----+----+----+----+----+
08            ...q_name         | q_msglen|  
  +----+----+----+----+----+----+----+----+
10|  q_nmsgs  |   q_dq    |   q_nq    | q_msgcnt|
  +----+----+----+----+----+----+----+----+
18|  q_msgout |   q_buf   |
  +----+----+----+----+---+
```

| Feltnavn | Type | Beskrivelse |
|:---|:---|:---|
| `q_link` | Word | Linkfelt i systemets køliste (`qlr`) |
| `q_net` | Byte | Netværksknude |
| `q_org` | Byte | Oprindelsesmaskine i RC-Net |
| `q_flags` | Word | Kø-flag: `0001h` (`qf_mx` = Mutex-kø), `0002h` (`qf_keep` = Må ikke slettes), `0004h` (`qf_hide` = Skjult), `0008h` (`qf_rsp` = RSP-kø) |
| `q_name` | 8×Byte | 8-tegns ASCII kidenavn (f.eks. `'MXdma0  '`, `'VOUTQ   '`, `'VINQ    '`, `'VCMXQ   '`, `'Tmp   0 p'`) |
| `q_msglen` | Word | Beskedlængde i bytes (0 for MX-køer) |
| `q_nmsgs` | Word | Maksimalt antal samtidige beskeder i køen |
| `q_dq` | Word | Rod for venteliste af processer, der venter på at læse (`read_queue`) |
| `q_nq` | Word | Rod for venteliste af processer, der venter på at skrive (`write_queue`) |
| `q_msgcnt` | Word | Antal beskeder i køen lige nu |
| `q_msgout` | Word | Næste beskedindeks der skal udlæses |
| `q_buf` | Word | Pointer til beskedbuffer i hukommelsen (for MX-køer: pointer til ejer-processens PD) |

### 4.2 Queue Parameter Block (QPB) (16 bytes)
Bruges af applikationer og RSPs ved kald til BDOS funktion 134 (`make_queue`), 135 (`open_queue`), 137 (`read_queue`) og 139 (`write_queue`):

```text
  +----+----+----+----+----+----+----+----+
00|flgs|net |  qaddr  |  nmsgs  | buffptr |
  +----+----+----+----+----+----+----+----+
08|                 qpb_name              |
  +----+----+----+----+----+----+----+----+
```

| Feltnavn | Type | Beskrivelse |
|:---|:---|:---|
| `qpb_flgs` | Byte | Kontrolflag |
| `qpb_net` | Byte | Netværksknude (0 = lokal) |
| `qpb_qaddr` | Word | Køens ID / adresse (udfyldes af BDOS ved `open_queue`) |
| `qpb_nmsgs` | Word | Antal beskeder der skal læses eller skrives |
| `qpb_buffptr`| Word | Offset til data-buffer i kalderens datasegment |
| `qpb_name` | 8×Byte | Køens 8-tegns navn |

### 4.3 Oversigt over RC759 RSP Køer
| RSP | Kø-navn | Type | Funktion |
|:---|:---|:---|:---|
| `SCROLL` | `MXdma0  ` | MX (Mutual Exclusion) | Sikrer eksklusiv adgang til Intel 82730 display controller DMA kanal 0 |
| `VOUT` | `VOUTQ   ` | Beskedkø | Modtager tegn og kontrolsekvenser til skærmoutput |
| `VOUT` | `VINQ    ` | Beskedkø | Modtager rå inputhændelser fra tastaturdriver |
| `VOUT` | `VCMXQ   ` | MX | Mutex for virtuel konsolomskiftning |
| `TMP759` | `Tmp   x p` | Beskedkø | Prompt/input-kø for virtuel konsol *x* (0..3) |
| `TMP759` | `Tmp   x d` | Beskedkø | Display/status-kø for virtuel konsol *x* (0..3) |

---

## 5. Memory Descriptor (MD)

Allokering og frigivelse af RAM administreres af CCP/M-86 via en kædet liste af **Memory Descriptors (MD)** (`kern/mem.def`).

### 5.1 Format i Free List (MFL) og Allocated List (MAL)
| Felt | Type | Beskrivelse |
|:---|:---|:---|
| `m_link` | Word | Peger på næste MD i listen (eller 0) |
| `m_start` | Word | Paragrafstartadresse for hukommelsesblokken (`seg_addr = m_start`) |
| `m_length`| Word | Blokkens længde i paragraffer (16-byte enheder) |
| `m_plist` | Word | Ejer-processens PD adresse |
| `m_unused`| Word | Ubenyttet |

---

## 6. Console Control Block (CCB / VCCB) & RC759 Udvidelser

Hver virtuel skærmkonsol har en **Console Control Block (CCB)**. RC759 udvider Digital Researchs standard 44-byte CCB med RC-specifikke felter til vindueskoordinater, attributter og hardware-scrolling.

### 6.1 Standard DRI Felter (0x00 - 0x2B)
- `00h`: `c_link` — Link i konsollisten.
- `02h`: `c_stat` — Konsolstatusflag.
- `04h`: `c_con` — Fysisk konsolnummer.
- `06h`: `c_queue` — Tilknyttet inputkø.
- `08h`: `c_buf` — Konsolbuffer.

### 6.2 RC759 Piccoline Udvidelser (0x2C - 0x40)
*Kilde: Piccoline Programmer's Guide v2, §4.6, side 61-63.*

| Offset | Type | Feltnavn | Beskrivelse |
|:---|:---|:---|:---|
| `2Ch` | Word | `c_vram_seg` | VRAM segmentbase for denne virtuelle konsol |
| `34h` | Byte | `c_extra_line` | Ekstra skærmlinje i brug ved scrolling |
| `34h` | Byte | `c_con_idx` | Virtuelt konsolindeks (0..3) |
| `35h` | Byte | `c_active` | Intern XIOS aktivitetstilstand / semafor |
| `36h` | Byte | `c_win_left` | Venstre kolonne for virtuelt vindue |
| `37h` | Byte | `c_win_right`| Højre kolonne for virtuelt vindue |
| `38h` | Byte | `c_win_top` | Øverste række for virtuelt vindue |
| `39h` | Byte | `c_win_bot` | Nederste række for virtuelt vindue |
| `3Ah` | Byte | `c_cur_col` | Cursor søjle (0..79) |
| `3Bh` | Byte | `c_cur_row` | Cursor række (0..24) |
| `3Ch` | Word | `c_state` / `c_flags`| Bitmaske for konsoltilstand (se nedenfor) |

### 6.3 RC759 Konsolflag (`c_state` / `CCB_FLAGS`)
- `0001h` (`CCB_FLG_SCROLL_LOCK`): Scroll-lås / bufferopdatering aktiv.
- `0002h` (`CCB_FLG_INACTIVE`): Baggrundskonsol (1 = inaktiv/skjult, 0 = synlig på skærm).
- `0004h` (`CCB_FLG_WINDOW`): Virtuelt vindue aktivt (1 = vindue, 0 = fuld skærm).
- `0008h` (`CCB_FLG_ATTR_DIRTY`): Skærmattribut ændret (afventer genberegning).
- `0010h` (`CCB_FLG_CLIPPED`): Vindue mindre end fuld skærm (clipping aktiv).
- `0100h` (`CCB_FLG_NOWRAP`): Kassér tegn ved linjeslut (ESC w / ESC v).
- `0200h` (`CCB_FLG_CUR_OFF`): Cursor skjult (ESC f / ESC e).
- `0400h` (`CCB_FLG_REVERSE`): Invers video aktiv (ESC p / ESC q).
- `0800h` (`CCB_FLG_CHARCONV`): Tastatur-tegnoversættelse aktiv (ESC 6 / ESC 7).
- `1000h` (`CCB_FLG_NONDISP`): Skjult tekst / non-display mode (ESC i / ESC x).

---

## 7. System Data Area (SYSDAT) Variabler

SYSDAT indeholder operativsystemets globale tilstandsvariabler (`kern/sysdat.a86` / `kern/sysdat.dat`). 

Under afvikling af RTM (Real Time Monitor) peger `DS` på SYSDAT segmentet (`06FAh` i standardkonfigurationen).

| SYSDAT Offset | Variabelnavn | Beskrivelse |
|:---|:---|:---|
| `0006h` | `sysdat` | Segmentbase for SYSDAT |
| `002Eh` | `rlr` | **Running List Root** — peger på PD for den proces, der eksekverer i CPU'en lige nu |
| `0030h` | `dlr` | **Delay List Root** — proceskø afventende timer-ticks |
| `0034h` | `tlr` | **Thread List Root** — liste over alle processer |
| `0038h` | `qlr` | **Queue List Root** — kæde af alle oprettede Queue Descriptors (QD) |
| `00AAh` | `rtm_svc_tbl` | Real Time Monitor servicetabel |
| `0219h` | `indisp` | **In-Dispatcher Flag** — 0: CPU i brugertilstand; 1: Dispatcher aktiv; 0FFh: Kritiske systemoperationer |
| `1040h` | `kbd_char` | Konverteret tegn fra tastatur-handler |
| `1044h` | `kbd_scan` | Rå scancode fra Piccoline tastatur |
| `2C45h` | `vram_seg` | Nuværende aktivt skærm VRAM-segment |
| `5E42h` | `dpc_reserved` | Disk Processor (DPC) reservationsflag |
| `5FA4h` | `crt_comp_flag`| Intel 82730 CRT command completion flag |

---

## 8. Intel 82586 Netværksdeskriptorer (NETDRV)

I `NETDRV.A86` og `NETDRVB.A86` håndteres Ethernet / RC-Net kommunikation direkte med **Intel 82586 LAN Coprocessor**. Driveren administrerer hardwaren gennem fire kædede deskriptor-strukturer:

### 8.1 System Control Block (SCB)
Intel 82586 kommunikationscenter i delt hukommelse:
- `scb_status`: Status for Command Unit (CU) og Receive Unit (RU).
- `scb_cmd`: Kommando-ack og kontrolord (CU start, RU start m.m.).
- `scb_cbl_offset`: Offset til Command Block List (CBL).
- `scb_rfa_offset`: Offset til Receive Frame Area (RFA).
- `scb_crc_errs` / `scb_aln_errs`: Fejltællere for modtagne pakker.

### 8.2 Receive Frame Descriptor (RFD)
Beskriver én modtaget Ethernet-ramme:
- `rfd_status`: Ramme-status (`0001h` = C (completed), `0002h` = B (busy), `2000h` = OK).
- `rfd_cmd`: Kontrolord (`EL` = End of List, `S` = Suspend).
- `rfd_link`: Offset til næste RFD i modtagerringen.
- `rfd_rbd_offset`: Offset til tilknyttet Receive Buffer Descriptor (RBD).
- `rfd_dest_addr` (6 bytes): Modtager MAC-adresse.
- `rfd_src_addr` (6 bytes): Afsender MAC-adresse.
- `rfd_length`: Længdefelt / Type.

### 8.3 Receive Buffer Descriptor (RBD) & Transmit Buffer Descriptor (TBD)
- `rbd_status`: Antal modtagne bytes i bufferen samt EOF-flag (`8000h`).
- `rbd_link`: Næste buffer i pakken.
- `rbd_buffer`: 24-bit fysisk adresse til databufferen i RAM.
- `rbd_size`: Bufferens kapacitet (f.eks. 1536 bytes).
- `tbd_status`: Antal bytes der skal sendes samt EOF-flag.
- `tbd_buffer`: Fysisk peger til transmissionsdata.

---

## 9. BDOS Funktionskald og Konventioner

I Concurrent CP/M-86 kaldes BDOS internt fra RSPs eller brugerprogrammer via software-interrupt `INT 0E0h` (interrupt 224).

### 9.1 Registerkonventioner ved BDOS-kald
- **CL**: BDOS-funktionsnummer (ved bruger- eller RSP-kald, hvor `CH = 0`).
- **DX**: Funktionsparameter (værdi, adresse eller pointer til datablok / FCB / QPB).
- **AL**: Primær returkode (status eller 8-bit resultat; `0xFF` angiver ofte fejl).
- **BX / AX**: Udvidet returkode eller segment/offset returpointer.

### 9.2 Officielle DRI BDOS Funktionskoder (Kilde: `kern/modfunc.def` & `pin/mfunc.lit`)

| Funktion (dec) | Funktion (hex) | DRI Symbolnavn | Beskrivelse |
|:---|:---|:---|:---|
| 1 | `01h` | `f_conin` | Console Input |
| 2 | `02h` | `f_conout` | Console Output |
| 6 | `06h` | `f_rawconio` | Direct Console I/O (`DL=0xFD`: vent på tast uden ekko) |
| 9 | `09h` | `f_conwrite` / `m$prtbuf` | Print String (`$`-termineret) |
| 10 | `0Ah` | `f_conread` | Read Console Buffer |
| 11 | `0Bh` | `f_constat` | Get Console Status |
| 14 | `0Eh` | `f_diskselect` / `m$select` | Select Disk |
| 15 | `0Fh` | `f_fopen` / `m$openf` | Open File via FCB |
| 16 | `10h` | `f_fclose` / `m$closef` | Close File via FCB |
| 17 | `11h` | `f_searchfirst` | Search First Directory Entry |
| 18 | `12h` | `f_searchnext` | Search Next Directory Entry |
| 20 | `14h` | `f_freadseq` / `m$readf` | Read Sequential (128-byte record) |
| 25 | `19h` | `f_getdefdisk` / `m$curdsk` | Get Current / Default Disk |
| 26 | `1Ah` | `f_setdma` / `m$setdma` | Set DMA Offset |
| 32 | `20h` | `f_usercode` / `m$setusr` | Get/Set User Code |
| 39 | `27h` | `f_freedrive` | Free Drive |
| 45 | `2Dh` | `f_seterror` / `m$errmode` | Set Error Mode (`DL=0xFF`: returnér fejl til kalder) |
| 64 | `40h` | `f_netconnect` | CP/Net: Network Connect |
| 65 | `41h` | `f_netdisconnect` | CP/Net: Network Disconnect |
| 68 | `44h` | `f_netlogin` | CP/Net: Network Login |
| 69 | `45h` | `f_netstation` / `f_netreset` | CP/Net: Network Station Name / Reset |
| 71 | `47h` | `f_netnodestat` | CP/Net: Get Node Status / Name Server |
| 72 | `48h` | `f_netcfg` | CP/Net: Return Network Configuration |
| 73 | `49h` | `f_netstatus` | CP/Net: Get Network Status |
| 74 | `4Ah` | `f_netlogoff` | CP/Net: Network Logoff |
| 106 | `6Ah` | `f_ret_ser` | Return Serial Number |
| 109 | `6Dh` | `f_conmode` | Get/Set Console Mode |
| 110 | `6Eh` | `f_delim` | Set Output Delimiter |
| 111 | `6Fh` | `f_prt_block` | Print Block to List Device |
| 132 | `84h` | `f_flagwait` | Wait on Flag (`DX` = flagnummer) |
| 133 | `85h` | `f_flagset` | Set Flag (`DX` = flagnummer) |
| 134 | `86h` | `f_qmake` / `m$makeq` | Make / Create Queue |
| 135 | `87h` | `f_qopen` / `m$openq` | Open Queue (`DX` = QPB pointer) |
| 136 | `88h` | `f_qdelete` / `m$deleteq` | Delete Queue |
| 137 | `89h` | `f_qread` / `m$readq` | Read Queue (blokerende læsning) |
| 138 | `8Ah` | `f_cqread` / `m$creadq` | Conditional Read Queue (ikke-blokerende) |
| 139 | `8Bh` | `f_qwrite` / `m$writeq` | Write Queue (blokerende skrivning) |
| 141 | `8Dh` | `f_delay` / `m$delay` | Delay (`DX` = system-ticks; 0 = yield CPU) |
| 142 | `8Eh` | `f_dispatch` / `m$dispatch` | Dispatch (afgiv CPU til anden klar proces) |
| 143 | `8Fh` | `f_terminate` | Terminate Process |
| 144 | `90h` | `f_createproc` | Create Process (`DX` = PD pointer) |
| 147 | `93h` | `f_condetach` / `m$detach` | Detach Console |
| 148 | `94h` | `f_setdefcon` / `m$setcns` | Set Default Console |
| 150 | `96h` | `f_clicmd` | CLI Command / Parse CLI |
| 154 | `9Ah` | `f_sdataddr` / `m$sysdat` | Get SYSDAT Segment Address |
| 157 | `9Dh` | `f_abortprocess` / `m$abort` | Abort Process |
| 160 | `A0h` | `f_setdeflst` | Set Default List Device |
| 162 | `A2h` | `f_cconattch` | Conditional / Wait Attach List Device |
| 164 | `A4h` | `f_getdeflst` | Get Default List Device |

---

## 10. System Flags (Logiske Interrupt-flags)

Concurrent CP/M-86 anvender **System Flags** (også kaldet *Logical Interrupt Flags*) som operativsystemets fundamentale synkroniserings- og signaleringsmekanisme mellem:
1. **Hardware Interrupt Handlers (ISRs i XIOS)** og **Systemprocesser (RSPs)**.
2. **XIOS driverkald** og **baggrundsprocesser** (f.eks. ved blød skærmrulning).
3. **Flere samtidige processer** (inter-process synkronisering).

### 10.1 Flag-arkitektur og Datastruktur

Hvert flag administreres via en 3-byte indgang i flag-tabellen i SYSDAT (`kern/flg.def` og `kern/flag.rtm`):
- `flg_pd` (2 bytes / word):
  - `00000h`: Flaget er frit / kan allokeres.
  - `0FFFFh` (`flag_off`): Flaget er allokeret, men inaktivt / ikke sat.
  - `0FFFEh` (`flag_on`): Flaget er sat af en ISR/proces, men ingen proces venter p.t.
  - `0xxxxh`: Segment- eller tabeloffset for den `Process Descriptor (PD)`, der p.t. venter på flaget.
- `flg_ignore` (1 byte):
  - `0FFh` (`flag_zig`): Normal tilstand.
  - Værdier under `0FFh` bruges til håndtering af gentagne interrupts/overruns.

En proces suspenderer sig selv ved at kalde **BDOS func 132 (`f_flagwait`)** med flagnummeret i `DX`. Processens tilstand sættes til `ps_flagwait` (`8`). Når en ISR eller proces kalder **RTM func 3 (`f_inflagset` / `rtm_set_flag`)** eller **BDOS func 133 (`f_flagset`)**, vækkes processen omgående og flyttes til *Ready List* (`RLR`).

### 10.2 Standard DRI Flag-definitioner (`kern/system.def`)

I standard Digital Research Concurrent CP/M-86 er de tre første flags reserveret til timer-del-systemet:
- **Flag 1 (`flag_tick`)**: System timer-tick (50 Hz eller 60 Hz). Sat af XIOS timer ISR.
- **Flag 2 (`flag_sec`)**: Sekund-tick (1 Hz). Sat af XIOS ur-rutine / RTC. Vækker `CLOCK.RSP` til opdatering af tid og statuslinje.
- **Flag 3 (`flag_min`)**: Minut-tick. Bruges af systemet til periodisk baggrundsvedligeholdelse.

### 10.3 RC759 Piccoline XIOS Flag-tildeling

I Regnecentralen RC759 Piccoline anvender XIOS (`xios_code.asm`) og de tilhørende RSPs følgende specifikke systemflags:

| Flag (dec) | Flag (hex) | Oprindelse | Modtager / Forbruger | Formål & Beskrivelse |
|:---|:---|:---|:---|:---|
| **1** | `01h` | XIOS 80186 Timer ISR (`xt_tick`) | Kernel RTM | System-tick (50 Hz periodisk tæller). |
| **2** | `02h` | XIOS RTC ISR (`.rtc_1sec_done`) | `CLOCK.RSP` | 1-sekunds RTC-tick. Vækker `CLOCK.A86` til opdatering af systemur og statuslinje. |
| **3** | `03h` | CCP/M Kernel | Kernel / RSPs | Minut-tick (standard DRI reservation). |
| **4** | `04h` | XIOS CRTC Output Handler | `SCROLL.RSP` | **Scroll Trigger Flag**: Sættes af XIOS når skærmoutput når bunden af skærmen/vinduet. Vækker `SCROLL.A86` (`wait_flag4`) til at udføre hardware-assisteret blød rulning via Intel 82730. |
| **5** | `05h` | XIOS Tastatur Handler | XIOS / PIN.RSP | Scancode-buffer klar: Sat når en scancode er lagt i `kbd_char_buffer`. |
| **8** | `08h` | XIOS Floppy ISR (`fdc_wait_flag`) | XIOS disk I/O | FDC Transfer Complete: Sat af floppy-disk controlleren når en DMA-overførsel er afsluttet. |
| **9** | `09h` | `SCROLL.RSP` | XIOS | **Scroll Step Flag**: Sættes af `SCROLL.A86` (`mov dx, 9; call set_flag_dx`) for hvert trin under blød rulning. |
| **10** | `0Ah` | `SCROLL.RSP` | XIOS | **Scroll Ready / Idle Flag**: Sættes af `SCROLL.A86` (`set_flag10: mov dx, 10; mov cl, 85h`) når rulleoperationen er afsluttet og scrolleren er klar til næste opgave. |
| **12** | `0Ch` | XIOS Parallel Printer ISR | XIOS / RTM | Centronics printer klar / interrupt fra printerporten (`PORT_PRN_CTRL`). |
| **16** | `10h` | XIOS Ethernet ISR (Intel 82586) | `NETDRV.RSP` / `NETDRVB.RSP` | RC-Net LAN Event: Sat ved modtagelse/afsendelse af netværkspakke. `NETDRV.A86` venter på Flag 16 via `bdos_wait_flag_16`. |
| **19** | `13h` | XIOS Tastatur Handler | XIOS | Prefix-tast / specialtast translateret. |
| **24** | `18h` | XIOS Konsolstyring | XIOS | Virtuel konsol skift/tilstandsændring for skærmvisning. |
| **25** | `19h` | XIOS DPC Printer ISR | XIOS | Delt Printer Controller (DPC) interrupt (`PORT_DPC_PRN_CTRL`). |

### 10.4 Handshake mellem XIOS og SCROLL.RSP (Flag 4, 9 og 10)

Blød rulning på Piccoline er et integreret samspil mellem hardware (Intel 82730 tekstcoprocessor), XIOS og baggrundsprocessen `SCROLL.RSP`:
1. **Hvile**: `SCROLL.RSP` signalerer **Flag 10** for at markere, at scrolleren er ledig, og blokerer derefter på **Flag 4** (`f_flagwait`, 4).
2. **Trigger**: Når en proces udskriver et linjeskift ved skærmens bund, registrerer XIOS behovet for rulning, konfigurerer trinantal og sætter **Flag 4** (`rtm_set_flag`, 4), hvorefter XIOS afgiver CPU'en (`RTM_SVC_YIELD`).
3. **Trinvis rulning**: `SCROLL.RSP` vågner, låser DMA-ressourcen (`MXdma0`), kalder XIOS trinrutine (`int 28h, al=2`), signalerer **Flag 9** (trin udført) og yielder CPU (`f_delay`, 0). Dette gentages for alle trin.
4. **Afslutning**: Når rulningen er fuldført, frigiver `SCROLL.RSP` DMA-låsen, sætter **Flag 10** (klar) og blokerer igen på **Flag 4**.


