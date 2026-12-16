---
description: RC759/CCPM31 soft scroll — 82730 SL SCROLL command words in the DMA line buffer, template decode, buffer geometry, parameter sequences, save/restore block, SCROLL.RSP protocol, NVRAM/ESC/VMenu gating (incl. fn56-vs-rtc nibble discrepancy), and the v1.0 dead-code proof.
---

# RC759 Soft Scroll: 82730 SL SCROLL-mekanen (XIOS CCPM31)

Traret 2026-12-16 i `tasks/rc75x-ccpm/` (fuld fortælling: PROGRESS #33).
Alle [verificeret]-påstande er checket mod kilde, byte-orakler eller MAME-code
den pågældende session; [uafklaret]-punkter kræver MAME #23 eller rig HW.

## 1. Kommando-ord-format [verificeret — MAME i82730.cpp:111-125/717-737 + handbook Table 4, PDF s. 1161]

82730'en henter 16-bitord LE fra hukommelsen (`read_byte(addr) | read_byte(addr+1)<<8`):
- **bit 15 = 1** ⇒ kommando: **opcode i den HØJRE adresse (bits 15-8)**, parameter i
  den VENSTRE (bits 7-0) — `execute_datastream_command(data>>8, data&0xff)`.
- **bit 15 = 0** ⇒ tegn/attribut-ord; tælles mod MAX DMA COUNT (=80).

Advarselslinje: LE-hentningen betyder at et "0x84PP"-parameterpar ser ud som 0xPP84
i LE-læsning — let at læse forkert (sket i PROGRESS #32, rettet i #33).

## 2. Template + buffergeometri [verificeret]

Template (7 byte, ligger umiddelbart efter nulfeltet): `84 00 88 00 85 00 88`
= **STRT(0) / ENDSTRG / END(0) / ENDSTRG**. Ord ved slot A = `[param,84h]` =
SL SCROLL STRT(param); slot B = `[param,85h]` = SL SCROLL END(param);
`0x8800` = ENDSTRG = tom linje.

| | v1.0 | CCPM31 (v2.2+) |
|---|---|---|
| buffer | 4 hdr + **117** null + 7 = 128 B | 4 hdr + **125** null + 7 = 136 B |
| entries | 29 × 4 B = 0x74 | 31 × 4 B = 0x7C |
| slot A / B | +0x74 / +0x78 | +0x7C / +0x80 |
| shift_dma-kopi | 0x3A ord (116 B) | 0x3E ord (124 B) |

Entries er 4-byte 20-bit fysisk desektorer (crt_dma_make_phys_desc /
crt_calc_20bit_phys_addr, mouse.asm:195-230). Scroll-koden skriver KUN
parameter-bytejne; 84h/85h/88h-template-byteene røres aldrig.

## 3. Parameterskvenser [verificeret fra kode]

- v1.0 op (A,B): (2,1)→(4,3)→(8,7)→(12,11); ned: (8,7)→(6,5)→(4,3)→(2,1).
  **A=B+1 invariant overalt**; add/sub_lines ±4 pr. trin.
- CCPM31 v2.2: op_shift al=5 / down_shift al=3 — **byttet** mht. v1.0's 3/5
  (hvorfor, [uafklaret]).
- v3.1: geometri-styret (op_shift al=crt_geom_lpr−5, down_start cl=crt_geom_lpr−3).

## 4. Save/restore: temp_offset + param_block er ÉT block [verificeret]

mouse.asm:499-500: `xios_scroll_temp_offset dw 0` (2 B) umiddelbart efterfulgt
af `xios_scroll_param_block db 8 dup(0)` (8 B) = **ét kontigu 10-byte-block**.
`scroll_save_registers` (display.asm:1682) skriver 5 ord {ax,bx,cx,dx,si} via
temp_offset-labelen og løber præcis over i param_block[0..3];
`scroll_restore_registers` (1696) læser dem igen: bx=CCB, row_start=[1],
row_end=[2], si=kilde-række-pointer, ax=temp_offset[0].
v1.0's `crt_scroll_load_params` (display_v10.asm:909) læser samme 4-ords-signatur.
**Der fandtes ingen "manglende writer" — det var en label-illusjon.** Lærdom:
rekonstruerede feltnavn kan være fiction; krydtjef altid mod buffergeometri.

## 5. CCPM31 edge-desektorer peger ind i DMA-bufferen, ikke CCB'en [verificeret]

`crt_swap_active_line_buffers` returnerer bx = di = **inaktiv DMA-buffer**, så
`lea ax,[bx].XIOS_CCB.scroll_pixel` i scroll-koden = DMA_buf+0x7C. Hentede ord
bliver derved [param,84h]=STRT og [param,85h]=END. XIOS_CCB-feltnavnene
scroll_pixel (+0x7C) / char_attr (+0x80) er navneficton i DMA-buffer-sammenhæng.

## 6. STRT/END-semantik [verificeret — handbook 7-53 / PDF s. 1163]

- **STRT (84h)** loader 82C3's Slow Scan-register: "the line count for that row
  will start with the value specified by the Slow Scan register".
- **END (85h)** loader row-characteristics' scroll location: "number of lines to
  be displayed ... instead of the regular LPR ... for this particular row",
  "used in the last row of a slow scroll for terminating".
- MGN=0 ⇒ ingen margin; STRT/END indbyrdes eksklusive på samme række.
- Hele 1361-siders handbook nævner Slow Scan kun s. 1163 (+EOF-frame-timing
  s. 1170) — **felterække-adfærd er udokumenteret**.

## 7. Protokol + gating [verificeret]

- **SCROLL.RSP** (rsp/scroll/scroll.asm) udfører INGEN hukommelsesskrivninger —
  kun BDOS (flag wait/set, MXdma0-kø åbn/læs/skriv, yield) + INT 28H fn 2.
  Flags: TRIGGER=4, STEP=9, IDLE=10. Protokolet: vent flag 4 → lås MXdma0 →
  6 trin (fn 2 + yield/frame) → trin 5 returnerer AL=0 ⇒ frigiv + idle (flag 10).
  Header: scanline-offsets 2/4/8/12, ~80-100 ms pr. scroll, 62,5 Hz/16 ms frames.
- **Initiering** (display.asm:1600-1618): SCROLL_LOCK-flag, save_registers,
  dir_up 0FFh→vent 10 ticks→0, step_counter=di (0=op / 6=ned; v3.1:
  crt_geom_scroll_step 6/8), ccb_ptr=bx, `rtm_set_flag(4)`, yield, timer_wait(9).
  `rtm_set_flag` (header.asm:402-415) går gennem xios_rtm_svc_call (SVC til RTM
  via SYSDAT) — flags kan IKKE sættes af direkt bit-write fra XIOS.
- **Gate**: blød rulning kræver CCB.scroll_mode≠0 (display.asm:1576) OG
  start≠end; ellers hard-refresh (clear + refresh_all + toggle + trigger_ca).
- **CCB.scroll_mode-writers**: (a) CCB-load fra NVRAM (rtc.asm:1605/1854, se under);
  (b) ESC 244 (0xF4)→1 / ESC 245 (0xF5)→0 (display.asm:1083/1088, handbook
  s. 63 / App. F); (c) VMenu punkt 3 (keyboard.asm:869) sætter BÅDE
  CCB.scroll_mode og xios_crt_font_alt_flag fra al.
- **Kobling [verificeret, overraskende]**: CCB.scroll_mode indlæses fra
  `xios_crt_font_alt_flag` — scroll-mode og alternativ tegnsæt deler ét flag i
  XIOS (navnet afslører det: "1 = alternativ skrifttype aktiv").
- **NVRAM 0x12-nibble-discrepans [verificeret, uafklaret]**: rtc-loaderne tester
  **0F0h** (øvre nibble; rtc.asm:1571/1817 → font_alt_flag = (0F0h≠0)) mens
  INT 28H fn 56 tester **bit 0** (display.asm:2900; AH=1=line, AH=0=soft).
  Samme byte, to forskellige nibbler, samme formål. Semantikken mellem de to
  ubekendt — fn 56 er dokumenteret som "scroll-mode-NVRAM" i
  reference_rc759_int28h_xios_api.md. NVRAM-kortet (reference_rc759_nvram_map.md)
  siger "4 MSB: 0x10 = soft scroll" — konsisten med rtc-loaderen, ikke med fn 56.

## 8. v1.0's blød rulning = død kode [verificeret]

Bevis (alle punkter byte-underbyggede af 7/7 byte-identiske builds):
1. Ingen `rtm_set_flag(4)` i v1.0-kilden — eneste i hele træet er display.asm:1612
   (CCPM31). keyboard.asm:366's generiske `rtm_set_flag(dx)` får kbd_con_dest
   ∈ {0..3, 0x18} — aldrig 4.
2. `crt_scroll_step_state` init 0FFh (display_v10.asm:1928) skrives af ingen kode;
   INT 28H fn 2 med start-tilstand 0FFh springer til [0x1FE+tabel] uden for den
   12-entry-tabel.
3. v1.0's eget `crt_scroll_param_block` (1938) kun læst (909).
4. `v10_video_mode_jump_table` refereret kun af int28_fn_02 (1009).
**Konklusion: blød rulning (SCROLL.RSP + 6-rame-protokol) er en CCPM31 (v2.2+)-funktion;
v1.0-scrollning = hard refresh alene.**

## 9. Åbnt [uafklaret/gæt]

- (a) Visuel semantik af felterækker: STRT/END påvirker kun edge-rækker iflg. 7-53;
  hypotese [gæt]: Slow Scan gælder hele feltet (MGN-teksten "top row of slow
  scroll window ... small number of scan lines" antyder variabel top-række-højde);
  P_A=12 > 10 scanlinjer/række antyder kumulativ offset. Definitivt svar kræver
  MAME #23 (SL SCROLL-stubs uimplementerede i i82730.cpp — set i
  reference_rc759_i82730_display.md) eller HW.
- (b) P_A=12 ud over 10-scanliniers rækkehøjde.
- (c) v1.0's 29 vs. CCPM31's 31 entries (geometri: status/mode-rækker?).
- (d) Filler-blob mellem v1.0's finish_repaint-ret og load_params
  (`db 53h,8Eh,0C5h,...` — byte-eksakt fra original-imagem, uafkodet).
- (e) Hvorfor v2.2 byttede op/ned-shift-værdier i forhold til v1.0.
- (f) fn 56 bit-0 vs. rtc 0F0h-nibble-discrepansen (§7).

## 10. Kilder

- `tasks/rc75x-ccpm/rc/rc759/xios/`: display.asm (CCPM31: 1571-1618 init, 1621-1670
  trin, 1682-1706 save/restore, 1708-1737 shift_line_pointers, 1749+ shift_dma,
  1822-1841 fn2, 2896 fn56), display_v10.asm (855-1024 maskine, 909 load_params,
  1920-1945 data), mouse.asm (480-505 state, 195-230 fysisk desektorer),
  crtdata.asm (233-255 Buffers + template-kommentar), header.asm (200-260 int28,
  402-415 rtm_set_flag), keyboard.asm (862-874 vmenu), rtc.asm (1568-1610, 1817-1856).
- `tasks/rc75x-ccpm/rc/rc759/rsp/scroll/scroll.asm` — SCROLL.RSP.
- MAME `src/mame/regnecentralen/i82730.cpp` (word-hentning + command-udførelse).
- Intel handbook Vol. 2: Table 4 s. 7-51 (PDF 1161), STRT/END s. 7-53 (PDF 1163);
  lokal kopi `tasks/rc75x-ccpm/docs/82730/page_1161.png`.
- Byte-orakler: `build_uasm.sh` — 7 varianter (100/1, 220/1, 220/4, 230/1, 230/4,
  310/1, 310/4) 100% byte-identiske (verificeret 2026-12-16, før og efter
  komentareredigering).