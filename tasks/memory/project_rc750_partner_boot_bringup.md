# RC750 Partner — MAME bring-up (boot fra ROM)

Session 2026-09-02. Mistral havde lavet driver-skelettet (`mame/src/mame/regnecentralen/rc750.cpp`,
delt kerne `rc75x.cpp/.h`). Nye ROM-dumps kom: `mame/roms/rc750/ROD398.bin` + `ROD399.bin`
(16 KB hver). Mål: se om rc750 kan boote (floppy).

## ⭐ FONT-ARKITEKTUR — ENDELIG/AUTORITATIV (2026-09-03, LØST)

**Kilde: Partner Programmer's Guide v3 §4.1.2 (`rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.pdf`).**
Dette supersederer al tidligere font-spekulation i denne note (0x7f-tabel-stopgap, RC759-backfill,
"produktions-PROM nødvendig", "XIOS loader den" — ALT det var forkert eller kun delvist).

- **Tegngeneratoren er 32 KB pixel-hukommelse (RAM) på fast adresse `F000:0000` = 0xF0000** (IKKE 0xD0000 —
  det er RC759/Piccolinens placering; Partner er en SØSKENDE, ikke samme maskine). Fast hardware-adresse-
  dekode, ikke en programmerbar pointer.
- **Display-ord** (82730 henter fra display-buffer): **bit 0-9 = pixel-blok/glyf-adresse**, bit 10-14 = palette-
  vælger, bit 15 = datastream-kommando-flag.
- **Glyf-format:** tegn C's glyf ligger på `0xF0000 + C*32` (32-byte blok = 1024 blokke × 32 = 32 KB), **14
  rækker, ét 9-px word pr. række, bit 15 = venstre pixel** (bit 15..7 = de 9 px; lav-bits = "hale"-guard 0x3F).
- **Hvem loader fonten:** **boot-ROM'en selv** ved POST — rutine @ROM-offset 0x1CE2 (kører **@F9CE2, ~t=0.85s**),
  lige efter den RAM-tester pixel-hukommelsen. Den fulde 9×14-font (STORE+små bogstaver + ramme-glyffer 0x80+)
  ligger i boot-ROM'en. Disk/CCP/M/XIOS er IKKE involveret i standard-fonten. (Den lille 0x7f-tabel var en
  ANDEN, mindre font — rød sild.)
- **XIOS INT-28h `define_font` (AL=52)** redigerer fonten ved RUNTIME (soft-fonts / 4 alternative banke,
  guide §4.3) — ikke nødvendig for standard-fonten.
- **82730-config indeholder INGEN font-pointer** (verificeret ved at dumpe mode-blokken: kun geometri —
  line_length=61, aktivt felt 720px=80×9, lpr=13→celle 14). Data-strømmen (tegn-koder) er programmerbar via
  CBP→liste→strenge; kun font-placeringen er fast hardware. Hvem der fysisk læser pixel-RAM'en (82730 selv vs
  ekstern video-logik) er uafklaret uden skematik (har vi ikke).
- **Implementering (commit `2d6549a90d5`, doc `13263fd3f8d`):** `map(0xf0000,0xf7fff).ram().share("pixmem")` +
  `optional_shared_ptr m_pixmem`; `txt_update_row` renderer `m_pixmem[(kode&0x3ff)*16 + lc]`, 9px, bit 15..7.
  RC759-backfill (`rc759_font.ipp`, `init_rc759_font`) FJERNET. **Banner + CP/M-menu (inkl. box-ramme + små
  bogstaver) renderer nu den ægte 9×14 Partner-font.** RC759 uændret (m_vram@0xD0000, m_use_rom_font=false).
- **Lærdom:** [[feedback_verify_machine_specific_before_concluding]] — læs maskinens egen memory map først, stol
  ikke på søskende-arvede adresser, test brugerens hypotese direkte, dump det artefakt du bliver bedt om.

## Partner-modeller (Bits:30005001, gemt i `rc700-gensmedet/docs/rc750/`)

Fire centralenheds-konfigurationer (alle 80186@8MHz, samme ROM, **512 KB base-RAM**): **/21** uden diske ·
**/22** 1× 1200 KB FD · **/23** 2× 1200 KB FD (ingen HD) · **/20** 1× FD + 1× 20 MB Winchester.
**MAME modellerer /23** (2 floppy-connectors, ingen SCSI/HD) → RAM sat til 512 KB (0x00000-0x7FFFF, var 384 KB
arvet fra RC759), FULLNAME "RC750/23 Partner" (commit `b60a83f9604`). Specs: 32 KB pixel-lager, 128 B CMOS,
trestemmig lyd, 80×25 tegn, 2×56 tegnsæt, Concurrent DOS. Doc: `RC750_Partner_systemarkitektur_30005001.pdf`.

**Kilder — datamuseum.dk (fulde links, så de kan genfindes):**
- Systemarkitektur/konfigurationer (/20-/23): <https://datamuseum.dk/bits/30005001>
- Partner brugervejledning / service-manual (fejlkoder, POST): <https://datamuseum.dk/bits/30002753>
- RcFont brugervejledning (font-værktøj, INT-28h define_font): <https://datamuseum.dk/wiki/Bits:30002765> (PDF: `/bits/30002765`)
- RcFont program + disk-image (SW1435, CHARSET-kilde): <https://datamuseum.dk/wiki/Bits:30005758> (IMD: `/bits/30005758`)
- Partner Programmer's Guide v3 (jun 1986) — kun lokal fil (`rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.pdf`), ingen kendt datamuseum-URL. §4.1.2 = pixel-hukommelse F000:0000; §4.3 = define_font.

## Verificerede fakta

- **ROM-interleave**: to byte-brede 16 KB EPROMs på 80186 16-bit bus.
  **ROD398 = even/lav byte, ROD399 = odd/høj byte** → reset-vektor @0xFFFF0 = `FA EA 00 00 F8 FF`
  (`CLI; JMP FFF8:0000`). Mistrals færdigsamlede `rc750.rom`/`rc750_swapped.rom` har FORKERT
  interleave — brug ROD*-filerne via `ROM_LOAD16_BYTE` (CRC rod398=37bb9bf8, rod399=53c8b085).
  Læsbar engelsk tekst i den flettede binær bekræfter rækkefølgen.
- **Boot-ROM er en diagnostik/selvtest-ROM**: banner "RC750 *** TEST, V.4.3 ***", menu, indbygget
  "Snooper" (port-I/O monitor), disk-boot-beskeder ("INSERT DISKETTE", "DISKETTE NOT FORMATTED",
  "NON EXISTING MEDIUM"). rc759's ROM er søskende: "PICCOLINE TEST, V.5.1". rc750 booter også fra
  Winchester (SCSI) — vi har ingen HD-images.
- **RAM-layout afviger fra Piccolinen**: selvtesten lægger stak i segment F000 (`SS=F000,SP=8000`)
  og rydder F000:0000-7FFF → kræver **RAM @ 0xF0000-0xF7FFF** (tilføjet i rc750_map). Uden den
  spinner CPU'en ved F951:07A0.
- **Port-map = rc759 delt kerne** (verificeret mod ROM'ens faktiske I/O): PIC 0x00, kbd 0x20,
  lyd 0x56, RTC 0x5a/5c, PPI 0x70, palette 0x180-0x1be. **Partner-specifikt**: 82730
  channel-attention **0x240** (mailbox-handshake @F000:2000), 82730 reset(irst) **0x210** (pulses
  TIDLIGT før command block bygges — må IKKE mappes som CA, ellers for tidlig attention → garbage
  cmd 0x0c → hang). Uafklarede Partner-porte: **0x40-0x46** (4 registre, sandsynligvis WD1797 FDC
  — driverens 0x280 er Mistrals forkerte gæt), 0x34/0x36, 0x200, 0x220. FDC/0x280 blev ALDRIG rørt.
- **82730 video kører**: init → MODE SET → LOAD INTMASK → START DISPLAY (som rc759). Kræver dog
  patch af **i82730 `ca_w` DIP-guard** (`src/devices/video/i82730.cpp` ~L853: `m_initialized ||
  (m_status&DIP)==0`) — MAME-modellen ignorerede ellers kommandoer under aktivt display, så
  selvtestens READ STATUS-poll (cmd 0x08) hang. Patchen brød IKKE rc759 (verificeret: renderer
  stadig "PICCOLINE TEST"). BEHØVER stadig bredere validering mod andre 82730-brugere.

## LØST 2026-09-02: læsbar skærm (font i ROM) — ⚠️ SUPERSEDET af FONT-ARKITEKTUR øverst (0x7f-tabellen var en mindre font; den ægte 9×14-font ligger i pixel-hukommelsen @0xF0000)

- Skærm-char-koder er **ASCII** (lav byte af 16-bit ord, høj byte = attribut), lagret i
  display-buffer @F3000 (list[0] via CBP-kæde F2000->lptr F2054->sptr F3000).
- **Fonten ligger i boot-ROM'en** (ikke i m_vram som rc759). Fundet ved fuld 1 MB RAM-dump
  (`ramdump.lua`) + font-scan: en **tagget tabel ved BIOS-ROM offset 0x7f** (0xE807F i CPU-rum),
  **47 poster à 17 bytes**, koder **0x2a '*' .. 0x5a 'Z'** (kun STORE bogstaver + cifre/tegn;
  huller ved ';' 0x3b og '@' 0x40). Postformat: `[byte0=ASCII-kode][15 scanline-rækker, 7 px
  bred, bit6=venstre][pad]`. Glyf-rækkerne læses `record+1 .. record+15` (lc 0..14). Verificeret
  ved at rendere R,C,7,5,0,A,T,E,S,V og matche "*** TEST, V.4.3 ***"-banneret.
- **Implementering** (rc75x delt kerne): `rc75x_state::init_rom_font(table,records,stride,glyph_off)`
  bygger `m_font_glyph[128]` LUT nøglet på tag-byten (ikke base+code*stride pga. hullerne) og sætter
  `m_use_rom_font=true`. `txt_update_row` forgrener på `m_use_rom_font` FØRST (før rows_per_char>=12
  gfx-heuristikken, som ellers fejl-router 15-scanline-teksten). `rc750_state::machine_start` kalder
  `init_rom_font(memregion("bios")->base()+0x7f, 47, 17, 1)`. Amber P3-farver, cursor reverse --
  genbrugt fra tekst-stien.
- **Celle-pitch = 9 px** (ikke 7 som rc759). 82730 mode-block: line_length=61 (bitmap 61*16=976 px),
  aktivt felt hfldstrt=13..hfldstp=58 => (58-13)*16 = **720 px / 80 kol = 9 px/celle**. Den 7 px brede
  glyf venstre-stilles i 9 px-cellen -> 2 px mellemrum (svarer til 82730 char-box: 7 dot-kolonner + 2
  blanke clocks). Konfigurerbart via `m_text_hpitch` i rc75x (rc750 sætter 9 i machine_start; rc759
  urørt, bruger sin egen 7 px tekst-sti). `screen_update` copybitmap'er content (skrevet fra x=0) til
  feltets origo (destx = hfldstrt*16).
- Status: **tekst renderer korrekt med korrekt tegn-afstand** (snapshot pixel-nøjagtigt mod
  ROM-bitmap). Selvtesten viser "ERROR 00035" i statuslinjen (forventet: ingen floppy/HD monteret).
  Ikke committet endnu. Diff: rc75x.h + rc75x.cpp (ROM-font-sti + pitch) + rc750.cpp (machine_start
  + CPU 8 MHz) + i82730.cpp (DIP-guard-patch).
- **CPU = 8 MHz** (rettet fra 6 MHz gæt; user 2026-09-02: rc750 har 8 MHz 80186). 82730 char-clock
  (916'500 Hz i add_common_devices) er uafhængig af CPU-klokken.

## Floppy-boot bring-up (2026-09-03) — SW1500 CCP/M-86

Boot-floppy: **datamuseum.dk Bits:30009620** = `SW1500_2.0.imd` (IMAGEDisk, "SW1500 CCP/M 86 (2.0)").
Hentet til `mame/floppies/`. Monteres `-flop1 floppies/SW1500_2.0.imd` (IMD understøttet af
add_mfm_containers). Selvtest-doku: **datamuseum.dk Bits:30002753** (188-siders service-manual PDF
med tekstlag; fejlkode-tabel side 126-127).

Reverse-engineered port-kort (via unidasm x86_16 på flettet ROM):
- **FDC = WD1797 @ 0x200-0x206** (status/cmd, track, sektor, data på lige bytes). Verificeret:
  selvtest poller 0x200 bit0 (BUSY) ved FD72E, skriver Force-Interrupt 0xD8. (0x280 var Piccoline-gæt.)
- **Floppy drive-select/control @ 0x260** (skriv drive-kode, læs bit4="disk present"), **sense @ 0x220**
  (config-jumpere bit6-7, ready bit4, aktiv-lav). Handlers PROVISORISKE (aldrig eksekveret endnu —
  boot når ikke floppy-læsning).
- **SCSI-controller @ 0x30-0x36 + 0x40-0x46** (80186-DMA-baseret transfer-test; IKKE emuleret).

**ERROR 00035 = SCSI-test (dok. side 127), ROOT-CAUSED + FIXET:** fejl-gaten (fa971) er en
poll-løkke (fa978) der venter på **PPI port B bit3** (`in 0x72`, bit 0x08) skal gå LAV med timeout.
`ppi_portb_r()` hardkodede bit3=1 (Piccoline "not used") -> timeout -> ERROR 35. **Fix: bit3=0** i
ppi_portb_r (bit3 = SCSI-handshake-linje på Partneren). Bekræftet: error 35 forsvinder, POST fortsætter.

**CTRL+ALT+SLET (selvtest-skip, dok. side 125) dekodet men GATED under selvtest:** combo =
scancode CTRL 0x1D (kode 29) + ALT 0x37 (**kode 55**, var IPT_UNUSED i MAME — nu mappet til host
LALT/RALT) + SLET 0x0E (Backspace, kode 14). Detekteres i F9999 via tæller [12Fh]>=2; men ISR'en
(f99e3) springer F9999 over når **[13Bh]==0xFF** (sat mens selvtest kører, fb9b1). Så combo'en er en
warm-boot-genvej der er DEAKTIVERET under selvtest — kan ikke skippe SCSI-haltet. Derfor valgt
SCSI-fix-vejen i stedet (user 2026-09-03).

## LØST 2026-09-03: 82730-mailbox-handshake (test 16 "Dataskærm controller")

To MAME-`i82730.cpp`-bugs blokerede POST-videotesten; begge rettet, ingen rc759-regression
(PICCOLINE TEST renderer stadig). Branch `rc750-rom-font-text`.

1. **EONF/SINT fyrede aldrig** → mailboxen blev aldrig opdateret. Fixet allerede skrevet til
   rc759 (MYRESNAK-freeze, `[[reference_82730_channel_attention_myresnak_fix]]`, commit
   `2a4b21cdbdb`) men manglede i dette træ. **Cherry-picked hertil** (e94bd02f856): clamp
   end-of-frame-housekeeping til `screen().height()-1` + div-by-zero-guard på frame_int_count.
   Uden den: intet SINT → SINT-ISR'en (0xFA0F7) kører aldrig → mailbox (m_cbp+20) står stille.
2. **LOAD CBP ryddede forkert bloks busy** (nyt fix, commit `07ff837f61b`): `execute_command()`
   for cmd 5 satte `m_cbp` = ny pointer og ryddede via den fælles afsluttende `write_word` kun
   busy på den NYE blok. Den blok CPU'en pollede (fast mailbox @ F000:2000-området) fik aldrig
   sin busy ryddet → hang. Fix: ryd den oprindelige bloks busy straks pointeren er latchet, load
   + eksekvér ny blok (rydder sin egen busy), `return`.

SINT-ISR'en (0xFA0F7) semantik: lock-xchg busy @F2000 → skriv cmd 0x08 (READ STATUS) @F2001 →
CA 0x240 → læs mailbox+0x14 (m_cbp+20 interrupt-cause); `test ax,64h` (RDC|RCC|DBOR fejl-bit),
`jne` → errorcode 0x10; ellers tæl [135h] op; slut skriv 0x230 (unmapped/harmløst).

**Verifikation (headless, `-video none`, PC-histogram + mailbox-dump via lua):**
- Pre-fix: mailbox-busy stuck **01**, SINT-ISR (FA110/FA14B) kører ALDRIG.
- Post-fix: busy rydder til **00**, SINT-ISR kører+iret hver frame, mailbox-status = 0x0008 (EONF,
  ingen fejl-bit 0x64 → ISR tæller "god frame", sætter IKKE errorcode 0x10). CPU passerer test 16.

**NY NÆSTE BLOCKER — floppy-læsning (WD1797 @ 0x200 + drive-select @ 0x260):** efter test 16
poller POST FDC-status i timeout-løkke (0xFD72E `in 0x200; test al,1; loop`), men floppy-handlerne
er stadig PROVISORISKE (aldrig eksekveret) → ingen boot fra SW1500_2.0.imd. Selftesten kører
stabilt (banner + POST-cyklus), ikke frosset. Probe-scripts: `scratch/rc750_status_probe.lua`,
`rc750_cbp_probe.lua`. Kør: `-flop1 floppies/SW1500_2.0.imd`.

## 2026-09-03 (forts.): POST-fejl dekodet via SERVICE-MANUAL + hardware-modellering

**Strategi (user):** lav nok hardware til at selvtesten LYKKES (ikke spring-over — CTRL+ALT+SLET
virkede ikke). Iterér: kør → læs errcode `[120h]` (**DS=0!** variablene ligger i lav-RAM) →
tilføj hardware → gentag. Probe: `scratch/rc750_decide.lua`.

**Service-manual gemt i projektet:** `rc700-gensmedet/docs/rc750/` (Bits:30002753, OCR'et dan+eng
via Docker `jbarlow83/ocrmypdf` + `dan.traineddata`). **Fejlkode-tabel** ([120h], hex):
`0x13`=19 systemparam-checksum · `0x18/0x19`=24/25 printer port kontrol/data · `0x1A`=26 diskette ·
`0x1B`=27 CRC · `0x1E-0x22`=30-34 Winchester · `0x23`=35 SCSI.

**Rettet (commit `5efba8f24ea`, master):**
- `0x230`=82730 irst (som rc759; ISR ack'er hver frame) — IKKE 0x210 (rettede tidligere fejl-antagelse).
- `0x210`=FDC-kontrol-latch (0x40|bits, readback bit2-3; bruges i disk-læse-sti FD5DD før READ SECTOR).
- `0x250`/`0x260`=Centronics printer data/kontrol readback-latches → printer-test (fejl 24/25) består.
  (Gamle `fdc_drive`@0x260 var fejlnavngivet — det ER printer-kontrol.)
- Resultat: errcode **25→19**. POST forbi printer-testen.

## 2026-09-03 (forts.): NVRAM systemparam-checksum LØST (fejl 19 forbi) → nu fejl 39

**Autoritativ kilde:** `rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.pdf` (284 sider,
tekstlag). §3.2 (s.34-35, Table 3-2 "NVM format"): checksum = sum af NVM **block 0,1,2** (IKKE block 3)
mod 256 == **0AAH**. `mem[0]` er checksum-byten (`nvm_read(block0,offset0)`), justeret så summen holder.
Byte-layout (s.32,34): byte **25 = load device** ('A'..'D' floppy / 'N' net); byte 20=floppy motor-idle,
22=fg-farve, 69=cursor-config, 71-75=MF144, 76-127 reserveret.

**FDBAE afkodet (ROM `FAF52`+`FDBAE`+`FDBD2`=address_block):** hver "byte" al i block b læses som to
nibble-porte `0x80+al*4` (høj) og `+2` (lav); **block b vælges via port 0x70 (PPI port A) bits 6-7**
(FDBD2 RMW). I MAME-modellen = `mem[b*32+al]`, så checksum = `sum(mem[0..95]) mod 256`.

**Bug (root cause):** RC750 vælger NVM-block via **port 0x70/PPI port A** (address_block), men delt
`rc75x` fangede kun banken fra **port C bits 4-5** (Piccoline-wiring). RC750 driver aldrig port C-banken
→ banken sad fast på 2 → checksum-testen læste block 2 (nul) tre gange → sum 0 → fejl 19. Desuden gav den
delte Piccoline-seed sum 0x2A, ikke 0xAA.

**Fix (rc750.cpp, KUN RC750 — rc759/rc75x urørt, RC759 smoke-booter fint):**
- Port A er **OUTPUT-latch** på Partner (selvtest 18 = walking-bit readback på port 0x70 via 8255 output-
  latch — carve IKKE port 0x70 væk fra PPI'en, det brød test 18!). Fang block via `out_pa_callback` →
  `nvm_block_w`: `m_nvram_bank=(data>>6)&3`. Fjernede bank-latch fra `ppi_portc_w`.
- RC750-specifik seed `nvram_init_partner` (sat via `m_nvram->set_custom_handler` efter
  `add_common_devices`): `mem[25]=0x41` ('A'), `mem[0]=0x69` → sum(0..95)=0xAA. Rører ikke delt seed.
- **Resultat:** live checksum=AA, errcode **0x13→0x27**, banner→**11 stjerner**→ERROR 00039.

## 2026-09-03 (forts.): SELVTEST FULDT BESTÅET → BOOTLOADER (fejl 39 løst)

**Fejl 39 (0x27) = lokalnet-kort giver ikke interrupt** (user-indsigt). Testen `fb0ad`: `in 220h; not al;
test al,10h; jne run-LAN-test`. Port 0x220 **bit4=0 = "LAN-kort tilstede"** → armer netværks-interrupt-vent
(via umappet port 0x100, ISR `fb01e`) → timeout → fejl 39. Winchester-testen `fb7f9` er gated af `[12Dh]`
bit 0x800. Port 0x220-bits: **6-7**=monitor-jumpers (f9e17 inverteret), **5-0**=device-presence (fa8fe-scan,
0=installeret).

**Fix (rc750.cpp, commit `66730659f78`): modellér ingen lokalnet + ingen Winchester** →
`fdc_sense_r` returnerer **0xff** (alle presence-bits fravær; monitor-jumpers uændret) i stedet for 0xef.
Selvtesten springer LAN-testen over og kører **fejlfrit (errcode 0)** → boot-ROM viser:
```
BOOTLOADER  VERSION 4.3
LOADMEDIUM: DRIVE A
INSERT DISKETTE
```
Den vælger **DRIVE A** fra den seedede NVM load-device-byte (mem[25]='A') og beder om en boot-diskette.
Issue #46 lukket (løst-ved-config, IKKE port-0x100-modellering). Fra ikke-fungerende driver → fuld POST →
bootloader-prompt.

## 2026-09-03 (forts.): BOOTER CP/M! + skærm-fidelity (mono/intensitet/font)

**RC750 booter nu CP/M fra floppy** (SW1500_2.0.imd i drev A) — bruger menusystemet, `DIR` virker.
Floppy-læsestien (#45) fungerer i praksis. Commits: `66730659f78` (LAN/Winchester absent → BOOTLOADER),
`b8de89b5563` (mono default + intensitet).

**Skærm-fidelity (user-observationer, commit `b8de89b5563`):**
- **Monitor-type**: Partner understøtter BÅDE mono og farve. Default var "Color" (rc750.cpp `config`-port
  bit5 → PPI port B/0x72) → firmware tolker attribut-byte som fg/bg-farve-nibbles → fg=0 usynlig. Sat default
  til **Monochrome** (matcher amber P3-skærm). Farve-dekodning = issue #47.
- **Fed/intensitet**: hver display-word high-byte = char-attribut. Bit 6 (word-bit 14) = høj-intensitet
  ("bold") på mono. Renderes nu som lysere amber `0xff,0xe0,0x60` (normal `0xff,0xb0,0x00`). Banner+menu-titler
  =0x40, hint-linjer =0x60 (bit 5 ekstra).
- **Usynlige tegn (issue #48, hoved-blocker for læsbar CP/M):** RC750-driveren har **ingen char-gen-ROM** —
  kun boot-ROM'erne. `init_rom_font` udtrækker kun 47 diagnostik-glyffer (**ASCII 0x2A-0x5A = kun STORE
  bogstaver**). Små bogstaver (0x61-0x7A) + menu-ramme (0x88/0x89/0x8D) mangler → usynlige. Bevis: menu-buffer
  = "Tryk A1 for specialfunktioner" men kun T/A1 synlige. 82730 pixel-RAM (m_vram @0xD0000) er TOM (CP/M loader
  ingen soft-font). Fix: skaf/dump Partner char-gen-ROM, ELLER find font-upload-stien.

**Usynlige tegn LØST (stopgap, commit `9fb4d7f0d4e`):** udtrak den fulde RC759-soft-font fra Piccolinens
82730 pixel-RAM (boot rc759 m. disk, dump `program:0xD0000`, ASCII 0x20-0x7f, 7px, bit15=leftmost) →
konverteret til Partner-glyph-format (`>>9 & 0x7f`, shift 1) i `src/mame/regnecentralen/rc759_font.ipp`.
`init_rc759_font()` udfylder KUN de glyffer diagnostik-fonten mangler (kaldes efter `init_rom_font`), så POST
beholder native glyffer. **Installations-menuen er nu fuldt læsbar** ("Diskette vedligeholdelse", "Tryk ESC
for at returnere"...). Udtræks-lua: `scratch/rc759_fontextract.lua`. #48 forbliver åben for den ÆGTE
Partner char-gen (ramme-tegn 0x80+ mangler stadig).

## 2026-09-03 (forts.): Partner font-arkitektur afklaret (RcFont-manual)

**RcFont** (SW1435, manual Bits:30002765 gemt i `rc700-gensmedet/docs/RcFont_Brugervejledning_v1.3_30002765.pdf`;
disk-image `mame/floppies/SW1435_RcFont_1.3.imd`) er et font-værktøj der kører på **BÅDE Partner og Piccoline**.
Afgørende fund: Partner bruger **IKKE en hardware char-gen-ROM** — den bruger et **soft-font pixel-lager**
(pixellager) som Piccoline, bare større celle:
- Skærmens tegngenerator = pixel-lager med **4 font-banke** (Standard 1/2, Alternativ 1/2).
- Fonte op til 16×16; **Partner = 9×14** (matcher den høje celle), Piccoline mindre. Derfor sidder RC759-
  backfill-glyfferne lidt højt (de er mindre end den ægte 9×14-font).

**Emulerings-implikation (#48):** vores RC759-style pixel-RAM @`0xD0000` (delt `vram`) forbliver TOM efter
Partner-boot → vi falder tilbage på diagnostik-font + RC759-backfill. Ægte fix: find Partnerens char-gen-
pixel-lager-adresse / font-load-sti (boot-ROM'en kopierer formentlig font fra ROM til pixel-lageret et andet
sted end 0xD0000), map den, og render derfra → ægte 9×14 Partner-font, stopgap kan droppes.
RcFont-disken kan dekodes (IMD→CP/M: RCFONT.CMD, CHARSET.CMD, fonte DK/US/STD/OVH×{88,99,119,710,914},
printer-fonte RC603/604/605) men læses ikke af drev B i MAME (floppy-format #45).

## 2026-09-03 (forts.): font sættes af XIOS, ikke boot-PROM (DK914 = 9×14)

**User-hypotese (bekræftet af fund):** den fulde skærmfont ligger IKKE i boot-PROM'en — det er **XIOS'ens**
(CCP/M-86 BIOS) opgave at loade den i char-gen pixel-lageret ved opstart. Understøttes af:
- Diagnostik-boot-ROM'ens font (0x7f, 55 records) = store bogstaver + cifre + tegnsætning (0x2A-0x5A) +
  **ramme-tegn 0x80-0x83, 0x90-0x93** — INGEN små bogstaver.
- SW1500 har en `XIOS CON`-fil. Med *install-disken* loader XIOS'en åbenbart ikke den fulde font (bruger
  boot-PROM'ens store-font); en *produktions-system-disk* ville loade DK914.
- Emuleret char-gen (m_vram@0xD0000) tom; ingen font i RAM (scan finder kun RAM-testmønstre/display-buffer).

**RcFont-fontnavne = DIMENSIONER:** `DK914`=9×14 (**Partner**), `DK710`=7×10 (Piccoline), `DK88`=8×8,
`DK99`=9×9, `DK119`=11×9. Så **DK914 på RcFont-disken (`mame/floppies/SW1435_RcFont_1.3.imd`) ER den ægte
Partner-skærmfont.** Blind mønster-scanning af disken narres af komprimerede/repeterende sektorer — kræver
ordentlig CP/M-86-directory+extent-parsing + RcFont-font-filformat (dokumenteret i manualen).

**To veje til ægte Partner-font (#48):** (a) ekstrahér DK914 fra RcFont-disken (CP/M-parse + font-format) og
brug som glyph-tabel; (b) find en produktions-system-disk og tracér XIOS'ens char-gen-skrivning for at
modellere den rigtige font-load-sti. Indtil da: RC759-backfill (7×10-agtig, sidder lidt højt) er stopgap.

## 2026-09-03 (forts.): FONT-MEKANISMEN FUNDET — XIOS INT 0x28 / define_font=52

**Kilde:** PolyPascal-kildekode på RcFont-disken (CHARSET, `define_screen_font`), fundet ved at dekode IMD→
CP/M-blob og søge `swint`. Mekanismen (bekræfter user-hypotesen 100%):
```pascal
CONST xios=$28; define_font=52;
  mask:=$FFFF shl (16-cols); ones:=(NOT mask) shr 1;
  FOR i:=1 TO rows DO charfont[i]:=charfont[i] AND mask OR ones;
  reg.ax:=define_font;                          (* XIOS ekstra-funktion 52 *)
  reg.cx:=(destination-1)*256+ORD(character);   (* destination=font-bank 1..4 *)
  reg.dx:=ofs(charfont[1]); reg.ds:=seg(charfont[1]);  (* DS:DX -> rows words, cols MSB-just. *)
  swint(xios,reg);                              (* INT 0x28 *)
```
Så skærmfonten loades **ét tegn ad gangen via INT 0x28, AL=52 (define_font)**: CX=bank×256+tegnkode,
DS:DX→`rows` 16-bit words (`cols` pixels MSB-justeret; Partner 9×14 → mask 0xFF80). INT 0x28-vektor →
dispatcher @phys **0x074A5** (CS=0x0684), indekseret på AL.

**REN FIX (#48):** intercept `INT 0x28 / AL=52` i rc750-driveren → fang hver glyf (DS:DX) i render-glyph-
tabellen ved CX. Renderer den autentiske 9×14-font uanset hvor XIOS'ens char-gen ligger, og dropper RC759-
stopgap'en. Åbent: om SW1500 *install*-disken laver en fuld define_font-sweep (m_vram@0xD0000 tom + ingen
font-grid fundet i RAM → måske bruger den kun boot-ROM'ens store-font). Intercept-hook'en svarer direkte.
DK914-diskfilerne er små partielle sæt (384 B), IKKE den fulde font — ikke brugbar som kilde.

**Metode-note:** blind mønster-scanning af RAM/disk efter fonten narres af strukturerede data (RAM-test,
display-buffer, kode) — brug hellere API-intercept (INT 0x28/52) eller søg efter *kendte* glyf-bytes.

## 2026-09-03 (forts.): FONT-KILDEN LØST — boot-ROM loader soft-font i pixel-lager

**Afgørende eksperiment:** RC759 **uden diskette** (kun boot-ROM POST) har den fulde font (1536 words =
96 tegn × 16 rækker, inkl. store OG små bogstaver) i pixel-lageret **0xD0000**. Så **RC759's boot-ROM
indeholder + loader den fulde soft-font ved opstart** (ingen disk). RC750 med SAMME SW1500-disk: 0xD0000 TOM.
Forskellen er MASKINEN (boot-ROM), ikke disken.

**Konklusion (velbegrundet):**
- **Fonten kommer fra BOOT-ROM'en**, som kopierer den ind i pixel-lager-char-gen'en (0xD0000) ved opstart —
  IKKE en separat font-PROM (user-gæt var tæt, men det er hoved-ROM'en). Bevist på RC759.
- Vores RC750-ROM er **DIAGNOSTIK-ROM'en** (rod398/399, "TEST V.4.3") — en test-ROM der IKKE loader fonten
  (kun 47 store-bogstav-glyffer @0x7f til banneret; 0xD0000 tom; dens XIOS-dispatch har `define_font`=52 NULL).
- En **produktions-RC750-boot-ROM** ville loade den fulde 9×14-font (som RC759 gør). Den har vi ikke.
- **82730-programmering tænd→menu:** MODE SET (geometri) → LOAD INTMASK(0x02) → LOAD CBP=0x52000 (display-
  liste) → START DISPLAY → poll READ STATUS. 82730'eren loader IKKE char-gen'en (ekstern, i dot-clock-stien).

**Konsekvens (#48):** for den ægte Partner-font kræves en **dump af en produktions-RC750-boot-PROM**. Indtil da
er RC759-backfill'en faktisk tæt på autentisk (det ER RC759's egen boot-ROM-font, bare 7×10 vs Partner 9×14).
Intercept-vejen (INT 0x28/52) er blindgyde her: install/diagnostik-XIOS'en implementerer ikke funktionen, og
read-tap fanger ikke 80186-INT/opcode-fetch.

## 2026-09-03 (forts.): ÆGTE PARTNER-FONT LØST — pixel-hukommelse @0xF0000

**RC750-autoritativt** (Partner Programmer's Guide §4.1.2, som jeg gemte): 82730-display-ordet adresserer en
**32-byte blok i 32KB pixel-hukommelsen @F000:0000**; i alfanumerisk mode ER pixel-blokkene tegngeneratoren
(14 rækker, ét 9-px word pr. linje, bit 15=venstre). **Fonten lå der hele tiden** — jeg kiggede på 0xD0000
(RC759's placering, som Partner IKKE bruger). Mit RAM-dump stoppede ved 0xDFFFF, så jeg så den aldrig.

**Fix (commit `2d6549a90d5`):** gav 0xF0000-RAM'en share "pixmem" + `optional_shared_ptr m_pixmem`; render
læser glyffen direkte fra `m_pixmem[(kode&0x3ff)*16 + lc]`, 9px i bit 15..7. Display-ord: bits 0-9=blok/kode,
bits 10-14=palette/intensitet. **Både banner OG CP/M-menu renderer nu den ægte 9×14 Partner-font** med korrekte
små bogstaver + ramme-glyffer. Fjernede RC759-backfill-stopgap'en (rc759_font.ipp, init_rc759_font) — overflødig.
RC759 uændret (bruger m_vram@0xD0000, kommer aldrig i ROM-font-stien).

**Lærdom:** metodisk fejl tidligere — jeg antog RC750=RC759 (char-gen@0xD0000) og drog ugyldige slutninger fra
RC759's opførsel. RC750/RC759 er SØSKENDE, ikke samme maskine. Den RC750-autoritative guide gav det rigtige
svar (0xF0000). Font kom fra firmwaren (uanset CCP/M 2.0-alder — den ER loadet ved boot).

**Rest på #48:** RC-logo-tegnet øverst-venstre ("IE750" i stedet for "RC750") — ramme/logo-glyf-detalje, minor.

**Hvordan 0xF0000 defineres (write-tap-trace):** **boot-ROM'en selv** loader den fulde 9×14-font (inkl. små
bogstaver) ind i pixel-hukommelsen ved POST — rutine ved **ROM-offset 0x1CE2 (kører @F9CE2, ~t=0.85s)**, lige
efter den RAM-tester pixel-hukommelsen (0x55AA/0xAA55-mønstre @F9B71). Font-data ligger i boot-ROM'en (IKKE den
lille 0x7f-tabel — den var en anden/mindre font). CCP/M/XIOS/disken er IKKE involveret i standard-fonten;
INT-28h define_font (AL=52) redigerer den kun ved runtime (soft-fonts / 4 alternative banke, guide §4.3).
Så den ER til stede før banneret og længe før disk-boot; renderen læser den bare tilbage fra m_pixmem.

**FDC-status (2026-09-04):** FDC-kontrol-latch er **0x210**, ikke 0x260. **Bit3 = drev-vælger**
(0=A, 1=B — traced 0x210 under DIR A: vs DIR B:; A=0x46/0x47, B=0x48-0x4b), bit6 = enable/motor,
bit0 = density. `fdc_ctrl_w` var hardkodet til `m_floppy[0]` → FIXET til `m_floppy[BIT(data,3)]`
(commit f4ae4351b33). **Drev A booter nu CCP/M-86 2.0 fra SW1500, DIR A: virker.** **Drev B fejler
stadig:** WD1797-status 0x34/0x36 = **Record Not Found (bit4)** + Lost Data (bit2) på nogle sektorer,
hvor drev A læser SAMME tracks (15, 2) fint → drev-B-enheds-specifikt på læse-niveau. `force_ready(true)`
hjælper ikke. Mistænkte: side-select ikke wired (`ss_w`), eller hoved-/track-register-desync ved
drev-skift. Issue **#49** (fuld trace); #45 er nu paraply for read-path-robusthed (titlen "cannot boot"
forældet — kommenteret).

**NÆSTE:** #49 (drev-B RNF — korrelér fejlende reads' H-bit vs fysisk side); #47 (farve/palette-dekodning
— bits 10-14); #45 (read-path-robusthed).

## Byg/kør
```
cd mame && make SUBTARGET=regnecentralen DEBUG=1 \
  SOURCES="src/mame/regnecentralen/rc759.cpp,src/mame/regnecentralen/rc750.cpp" \
  TOOLS=1 SYMLEVEL=3 SYMBOLS=1 OSD=sdl -j10   # REGENIE=1 ved fil-tilføjelse
./regnecentralend rc750 -rompath roms -window -skip_gameinfo -sound none
```
`-sound none` fjerner SN76489-klik. macOS har ikke `timeout`. Skærm læses fra RAM via lua
(char-koder ASCII). Diff: rc750.cpp (ROM-load, F000-RAM, 0x210=irst) + i82730.cpp (DIP-guard).
Ikke committet/pushet.

## 2026-12-16: v6.0 boot PROM-variant + A/B POST-halt + disk-verifikation

**v6.0-variant tilføjet [verificeret]:** `rc750v6` (ROE114+ROE115, **lineær** 32 KB — ikke to
byte-plane-EPROMs som v4.3; lineær verificeret via reset-vektor `FA EA 00 00 F8 FF` @0x7ff0)
tilføjet som ny `ROM_START` + `COMP` i rc750.cpp + mame.lst. Bygget og boot-testet.

**A/B: POST-halt ikke ROM-/NVM-specifik [verificeret, nuværende binary, samlet disk]:**
- v6.0 (rc750v6) frisk NVM → trace `00→55→AA→00→48`, stop t≈29 s, bitbang 0x13.
- v4.3 (rc750) frisk NVM → identisk.
- v4.3 (rc750) rig 02:18-NVM (backup `scratch/rc750_nvm_backup_20261216_0218.bin`) → identisk.
→ Halt er hverken ROM-version- eller NVM-tilstandsspecifik.

**NVM-checksum-akse [verificeret i kilde]:** Partner-selftest kræver sum(NVM-block 0+1+2, 96 B)
mod 256 == **0xAA** (Partner Guide 3.2). `nvram_init_partner` (rc750.cpp:377) keeder byte0=0x69 +
byte25=0x41 ('A'-loaddevice) = 0xAA — gyldigt. rc75x-base keeder Piccoline-billede sum **0x2A** —
derfor overstyrer rc750 (:442). @ravn's rc75x-WIP (byte0 0xdf→0x5f) påvirker **rc759, ikke rc750**.
*[Uafklaret: rc75x.cpp-kommentar hævder 0xdf→0xAA, i modstrid med rc750.cpp:140 "Piccoline sum = 0x2A".]*

**Disk-verifikation [verificeret]:** `SW1500_2.0.imd` (Partner-bootdisk, jf.
`reference_rc7xx_mame_boot_disks.md`) er integritet — working copy
`mame/rc750_re/SW1500_2.0.imd` byte-identisk med kilde `mame/floppies/SW1500_2.0.imd` (cmp),
uændret siden 3. sep. (da den bootede).

** åbnt (uafklaret):** (1) **0x48-betydning** — ikke NVM-checksum-fejl (ERR 19, separat fixet via
port-A block-latch); v6.0-ROM's "error: NN"-tabel dækker kun 41-47. **2026-12-16 disasm [V]:**
ROM's fejlvariabel er offset `[0120]`; den skrives med en POST-trin-/fejlsekvens af immediater
(01, 05, 0A, 0C-0F, 12-17, 19-1E, 23-28) + 00 (reset) + dynamisk `AL`/`DL`;
`MOV BYTE [0120], 13` @307Fh bekræfter 0x13 = ERR 19 (samme som probe-kommentaren). **0x48 skrives
ALDRIG som imm** -> 0x48 er dynamisk beregnet, ikke en kodet fejlmenu-post. **Overraskelse
[uafklaret]:** probeen (læser *fysisk* 0x120) så `00→55→AA→00→48`, hvilket **ikke** matcher
trin-sekvensen 01..28; desuden ligger fysisk 0x120 = 4×0x48 inde i IVT-området (0x000-0x3FF).
Om probeen læser det rigtige sted (DS=0? IVT genplaceret?), eller om 55/AA/48 stammer fra
dynamiske writes / anden memory-aktivitet (RAM-test-mønstre?), er **UAFKLARET** — statisk
dekodning er udtømt. Afrunding: MAME-debugger med write-breakpoint på ROM's `[0120]`-writes
(kræver @ravn's godkendelse; ikke påbegyndt). (2) **Sept→nu-regresion** — september nåede
errcode 0 → CCP/M-86 2.0-boot (overfor); nu halt 0x48 i POST (t≈29, før floppy). Cause ukendt —
men se (1): probeens "errcode"-tolkning er ikke pålidelig endnu, så både Sept- og nu-værdierne
bør revurderes med debugger. (3) **"@ravn: disken er forkert åbenbart"** — ambigu; disk
verificeret integritet (byte-identisk) OG launcher-verificeret (correct `SW1500_2.0.imd` på
`flop1`/A:); `myresnak.sh` er Piccoline (ikke Partner); @ravn utilgængelig for opklaring.

**Status:** rc750.cpp + mame.lst = deliverable, **upcommitted** (mame-repo bærer @ravn's WIP:
rc759.cpp RAM 384K→512K + rc75x.cpp display-revert/nvram byte0 — må ikke committes sammen).
Ingen PR/push (afventer eksplicit go-ahead).

---

## 2026-12-16 (segment: snapshot-bevis + pivot til boot-PROM-RE)

**Boot-bevis [V]:** Lua PNG-snapshots (`scratch/rc750_snap_probe.lua` → `scratch/rc750_snaps/`)
viser at Partner-maskinen **booter helt til CP/M-86 `A>` prompten** (t=62). "0x48-halt t≈29s"
fra A/B-entryen ovenfor var en **probe-mislysning**: probeen læser *fysisk* 0x120, som ligger
inde i IVT/RAM-området — i overensstemmelse med den uafklarede overraskelse i den entry
(00→55→AA→00→48-tracen matcher ikke POST-trin-sekvensen). A/B-konklusionen "alle grene halt"
er **overhalet**.

**DIR-fejl [V, årsag åben]:** `DIR` på den snapshot-verificerede boot fejler med BDOS-fejl
("File not found", Function=1?) selv om september-noterne siger DIR virkede med samme
`SW1500_2.0.imd` (md5 8e9ced...). Enten ægte regression eller gammel misdiagnose — åbent.
NVM-dump via I/O-vindue (0x080-0x0FF): alt 0F undtagen DF@0, 9F@25, 4F@29; checksum 0x40 ≠ 0xAA
— anormalt ift. `reference_rc759_nvram_map.md`.

**Pivot (bruger): "kunne det give mening at få partner bootprom ind i piccoline bootprom
assembly"** — undersøgelse fuldført:
- **Merge ind i v2.1-asm: NEJ [V]** — rc750-6.0 vs v2.1: 93,7% byte-forskel (30705/32768),
  0 af 66 256 B-kodechunks genfindes, indholds-overlap 7,1% data / 3,8% kode; region-scan
  0 IDENT / 2 FORSKYD / 17 FRAVAER. To uafhængige kode-linjer; ligheden er familie-niveau
  data-asset (fonte, POST-tekster) alene.
- **Søskende-variant via eksisterende pipeline: JA [V]** — `disassemble_rom.py` er generisk
  (kender begge maskiner, ROM_BASE 0xF8000, auto reset-seed); ASM86 via emu2 +
  byte-exakt-orakel findes og er bevist på v2.1.
- **v4.3-rekonstruktion [V]:** `mame/roms/rc750/ROD398.bin` (lige plan) + `ROD399.bin`
  (ulige) interleaveet → `scratch/rc750_v43_linear.rom` (32768 B, **crc32 731d2f46**).
  **2026-12-17: alle tre filer (ROD398.bin, ROD399.bin, lineær) arkiveret i git under
  `tasks/rc759-bootprom/roms/` + registeret i ROMS (nøgler `rod398`, `rod399`,
  `rc750-4.3`)** — fandt kun i gitignede mapper før; ROD399 fandtes i præcist én kopi.
  Herkomst fortsat udokumenteret (dumps "kom" sept. 2026); committet til det public repo
  på @ravn's instruks om at bevare alt relevant — provenans-noten i `roms/MANIFEST.md`.
  Reset-vektor @7FF0 = `fa ea 00 00 f8 ff` = CLI +
  JMPF FFF8:0000 → seed 0x7F80 (samme template som v6.0; v2.1 = 0x7F88). Strengene matcher
  alle MAME-observationer: "TEST, V.4.3", "BOOTLOADER version 4.3", LOADMEDIUM A:/B:/N:,
  fejl 41-47, "RC750 V24 DOWNLINE LOADER VER. 83.10.06". ROD398 er byte-identisk med
  `rod398-test` i variant-korpusset.
- **Dækning, samme forhold [V]:** automatisk analyse (reset-seed + pointer-scan), nåede
  bytes/32768: **v4.3 52,2% > v6.0 48,3% > v2.1 43,2%**. v2.1's 100% byte-exakte kom af
  manuel annotation (fonte/tabeller/labels) — værktøjerne virker på v4.3 også; resten er
  annoterings-arbejde.
- **Strategisk gafling (afventer @ravn):** (A) fuld byte-exakt buildbar kilde, v2.1-stil
  (stor annoterings-indats) vs (B) målrettet ekstraktion (kun NVM-adgang + diskparametre +
  menu-regioner). Anbefaling: **B først** — svarer direkte på de tre åbne spørgsmål ovenfor
  (NVM-artefakter, DIR/disk-parametre, menu-kort); A senere hvis variant-familie-målet
  vender tilbage. Gevinst undervejs i begge: kilde-niveau NVM-skrive-semantik (forklarer
  0F/DF/9F/4F-resterne), læsbare diskparametre, patchbare ROM-varianter med byte-exakt
  orakel.

**Status opdateret:** MAME-debug-tråden parkeret iflg. pivot; `scripts/rc750_re.sh`
committet; mame-repo urørt (@ravn's WIP ligger stadig ubearbejdet).

## 2026-12-16 (segment): B-ekstraktion udført — NVM-protokol fuldt dekoded

Ekstraktionsdokument: `tasks/rc759-bootprom/variants/rc750-4.3-extraction.md`
(alle detaljer + hexdumps). Disassembler: `variants/rc750-4.3.asm` (14524 linjer).
Kort version:

- **NVM-protokol [V]:** 4 blokke × 32 bytes = 128 NVM-bytes; block-select via PPI
  port A (0x70) bits 6-7 (RMW-hjælpere 5B89/5BD2). Vindue: logisk byte L → high
  nibble @ 0x80+4L, low nibble @ 0x82+4L; ROM bruger kun lige porte. `5BAE` =
  nvm_read (AX=(block<<8)|L), `5E15` = nvm_write med **løbende checksum ved
  NVM[0:0]** (byte0 += gammelt−nyt), `5D92` = verifikation
  **sum(bytes 0..95) == 0xAA** — samme regel som Piccoline-NVM-kortet
  (`reference_rc759_nvram_map.md`). `5DD5` factory-init: ryd alle 4 blokke +
  skriv 0x0A i begge nibbler af byte 0 (=0xAA). Default-image: 126 bytes fra
  ROM ES:1270 → RAM 6493, indeholder binær default-block + "PASSWORD" + "CCPM".
  Config-read-klynge @4324: NVM bytes 1-6→RAM 4B52-4B57, 29/30/31→4B5B/4B5A/4B65,
  43-50→4B76-4B7D (betinget byte43≠0).
- **MAME NVM-fejl [V i MAME-kode]:** `rc75x.cpp` `addr=(bank<<6)|offset` aliaser —
  blok 1 L≥16 rammer samme lager som blok 0 (maskine-ID byte 53 = blok 1 L21!),
  blok 3 L≥16 aliaser internt. Desuden: ROM skriver kun high nibbles → MAMAs
  low nibbler forbliver 0xF (erase) — **forklarer det hele "all-0F" dump**.
  Hardware-vs-MAME afklaring udestår (PCE-tvßtjek) før eventuel MAME-fix.
- **CPU = iAPX186-familie [V]:** selftest-strenge "iAPX186 Timer/DMA/interrupt
  test" + PUSHA/POPA + LOCK-præfiks i PROM + 16-bit porte 0xFF20-0xFF3F/0xFFA0-A8.
  Periferi: LAN 82586 (Ethernet), SIO 8274 (X.21/V24), Winchester/SCSI,
  flexible disk, 82730-display, Centronics.
- **Print-subsystem dekoded [V]:** 183E=cursor, 1959=streng (AX=ofs, CX=længde),
  185D=char, 1938=byte, 5996=disk-kommando (kommandoblok RAM 6), 5CB6=media-check.
  Port 0x02 = watchdog/mode [G] (FB/FD/ED skrives ved test start/slut).
- **FDC/DMA-subsystem dekoded (b3b, 2026-11-28) [V]:** WD1797 @0x200-0x207
  (cmd/stat 0x200, track-readback 0x202, sector 0x204, data 0x206), motor-latch
  0x210 (0x42/45/46/47 = drev+side), sense 0x220. Kommando/status-bit-tabeller
  fra MAME wd_fdc.cpp/.h (authoritative). Driver-rutiner: 55A0=init+recal,
  568C=RESTORE, 56AD=seek-verify (læser 0x202!), 56E5=sector-I/O (10 retries),
  5721/5753=completion-wait (FORCE INTERRUPT 0xD8/D0). **Korrektion:** 5B22 er
  ikke "block move" men DMA-start (magic GO 0xAE66 til [0027]); 5B96=20-bit
  DMA-adresse; 5B89/5BD2=PPI port A window (bit 6-7 NVM, bit 0-2 enable).
  DMA-vinduer: floppy FFC0-CA, enhed 2 FFD0-DA. Geometri 5AB3 fra
  [00ED]/[00DE]/[00E0]/[00E5]/[00E2] → ES:006A-007E. Hoved-flows: 535B
  floppy-boot/test (9C/9E = READ SECTOR, side-compare bit1; PROM udsteder aldrig
  WRITE — se 2026-12-16-segmentet), 53FA enhed-2 (15360 B via port 0x10).
  KLASSE-RETTELSE 2026-12-16: b3b-passens "udekodede" klaser var allerede
  løst i dette nodes september-del (les HELTE noden før konklusioner —
  incidence logget i feedback_check_memory_before_coding): 0x240=82730 CA
  (mailbox @F000:2000, test 16 LØST), 0x250/260=Centronics-printer-
  readback-latches (fejl 24/25=0x18/0x19, IKKE 0x27), 0x100=LAN-interrupt-
  poll (ISR fb01e, fejl 39, gate 0x220 bit4), 0x0030-0x0036+0x40-0x46=SCSI/
  Winchester-controller (ERROR 35 root-causet: PPI bit3-gate @0x72).
  Detaljer: extraction-doc §9.7/§9.8. MAME-gap 0x202: LUKKET 2026-12-16 —
  intet gap: naive 8-port-map + lige-byte-ROM-layout empirisk bevirket på
  rc750 (DIR A:, snapshot 2026-09-04) og rc759 (samme mønster @0x280-286,
  floppy virker); dispatch-mekanisme (units ashift=1-halvering) [G] —
  runtime-orakel outranker kilde-læsning.
- **Menu-kort [V streng-niveau:** main menu @790 (<0>-<4>), snooper @5B6,
  load-medium @EE4 (A:-E:, N:, P:, K:), netconfig @12B1 (<1>-<6>), boot-fejl 41-47
  @DF0-1240. Kontrol-flow udekoded (ligger i unreached regioner).
- **Åbnt:** ~~floppy/Winchester-controller-porte + diskgeometri~~ (b3b DONE
  2026-11-28, klasse-rettelser 2026-12-16 — extraction-doc §9); ~~NVM-entrypoint-callers
  (indirekte/skjult)~~ (DONE 2026-12-16 — extraction-doc §3.4); default-image binære
  del-semantik; 0xFFxx-registerkort.

## 2026-12-16 (segment, forts.): To-checksum-opsplitning + 9C/9E READ + 53FA-lukning

Fortsætter B-ekstraktionen. Extraction-doc opdateret: §1 (segment-mekanisme), §3.3
(to-checksum), §3.4 (caller-inventar), §8 (poster 2 + 11 lukket), §9.2/§9.6 (9C/9E READ
+ 535B/53FA-flow).

- **TO uafhængige checksummer [V] — retter et tidligere udkast, der bandt "Prom checksum
  error" til NVM-tjekket:** (1) *NVM-integritet*: `5D92`/`2F52` summerer NVM[0..95]
  mod 256 == 0xAA → fejl `0x13` "Incorrect checksum" (LIVE: startup-repair `6271`,
  POST `2F52`). (2) *PROM-integritet*: `1AE8` summerer hele 32 K PROMen (offset
  0x8000-0xFFFF, ES=F000) i to uafhængige 8-bit-akkumulatorer (lige-adresse-byte→AL,
  ulige→AH) og kræver begge ≡ 0 mod 256 → fejl `0x01` "Prom checksum error". v4.3-
  imaget opfylder PROM-tjekket (Σlige=0x00, Σulige=0x00) [V]. `1AE8` er den ENESTE
  skriver af fejlkode 1 (@ `1B1E`), men har INGEN direkte CALL/JMP-caller; lige så lidt
  har direktiv-print-stubbet `1B2F` (BX=048F → 16C6 UART-printer). → kode-1-stien er
  i v4.3 vestigiel/indirekte (reachability OPEN [G]; mulig jump-tabel @ `252C`). Det
  *live* boot-tjek er NVM-tjekket, som fejler ved **stillet at genoprette defaults**
  (§3.4 startup-repair), ikke ved at skrive "Prom checksum error".
- **NVM-caller-inventar bekræftet [V]** (byte-niveau rel-target-scan — listing-tekst-grep
  mister nogle; extraction-doc §3.4-tabel): `5E15` nås kun via `5D88`; `5D92` kun via
  `6271`; `5BAE` 12 callers, `5BD2` 8, `5E06` 4, etc. Startup-repair `6271`:
  verify → (CLC/OK) `5D55` load mirror / (CF) `5DD5` factory-init + `5DBE` defaults +
  `5D72` writeback + `5D55` load. Config-save `6128` kalder `5D72`.
- **9C/9E er READ SECTOR, ikke WRITE [V fra MAME `wd_fdc.cpp`]:** upper nibble 0x9 →
  `read_sector_start` (`do_cmd_w` cases 0x80/0x90); PROMen udsteder ALDRIG WRITE
  SECTOR/WRITE TRACK/format — FDC behandles som read-only. Bit1 (0x02) = side-compare
  enable (`(command&2)==0` → side-tjek springes over): `9C` (bit1=0) = side-permissive,
  `9E` (bit1=1) = side-compare. 535B two-phase track-read [V]: 9C (count =
  bytes/track − bytes/sector) → `ADD [001A],BX` → `[0002]=1` → 9E (count = bytes/track).
- **53FA enhed-2 boot-sti fuldt decod [V]:** vælges af boot-device-dispatch @ `3AA6`
  (selector-byte 1 → 535B floppy, device-kode 1; 0 → 53EA; ellers → 53FA, device-kode
  0x10 gemt i ES:[BX]). Flow: STI → `5784` init (sætter FFD0-DA vindue) → `5CB6`
  **machine-type-streng-tjek: sammenligner [00CC] mod "RC750 " / "RC75X "** (jb →
  `5453`: print streng @ 0xE28) → `5B96` linear-address-setup → `5B22(AX=0010, CX=3C00)`
  = **15360 B (0x3C00) DMA via port 0x10** → kommandoblok @ [0006] ([7]=0,[8]=0,[9]=1,
  [10]=0x1E) → `5996` command-issuer (OUT 0x76,5; exec via 584B; success = [0019]==4 &&
  [0016]&3==0) → gem [0031]←[00F4], [0033]←[00F0], [002A]=FF. Backend = DMA-blok-enhed
  bag FFD0-DA-vinduet; identitet (Winchester/SCSI vs RAM-disk) [G] — "Winchester disk:"-
  banner + 0x0030-36/0x0040-46 SCSI-cluster taler for Winchester/SCSI. Den sporede
  kommandoprotokol er **custom**: `5996`/`59D9` udsender opcodes `8`/`0xC`/`0xC2`
  via PPI-handshake (0x72 klar → 0x10 data → 0x76 faser 5/7/6/4), eksekveret af
  584B [V] — matcher hverken SCSI- eller ATA-komandosættet, så chip-identitet
  kræver controller-datasheet [G].
- **5886 skriver port 0x00, ikke 0x20 — PIC-IMR-forklaringen var en misdecode [V]:**
  extraction-doc §9.1/§9.4 rettet. 5886 (enhed-2 DMA-handler) gør `OUT 0x00,0x20` +
  `OUT FF22,0x8000` (råbytes `ba 00 00 b0 20 ee` = MOV DX,0; OUT DX,AL) — samme
  interrupt-end-sekvens som LAN-ISR @ `0x412E` (IN 0x100 → OUT 0x00,0x20 → OUT
  FF22,0x8000 → IRET). En fuld immediate+DX-scan finder **INGEN OUT til 0x20/0x21**
  i hele PROMen; 0x20 bliver kun IN-læst (`0x4CE6` delay-loop, `0x19DF`, `0x1E55`).
  Den gamle doc-line "0x20/0x21 = 8259 PIC, 5886 skriver IMR" var derfor forkert —
  port 0x00 er skrive-kontrollen (chip/funktion [G]).
  5886 er **også selve backend-kommando-engine**: en multi-faset ISR (én fase pr.
  interrupt, nøgle `IN 0x72`: write `0x18` / read `0x08` / status `0x1C` / done
  `0x1E` / error ellers) der driver kommandoblokken `[0006]` via pointer `[0017]`
  og data-port `0x10`, og sætter `[0019]`-fasekode (0 idle/1 write/2 read/3 status/
  4 success/5 error) + `[0016]`-status + `[0005]=0xFF` ved done/error. Det lukker
  loopet med `5996` (issue opcode) og `5AA6` (spin på `[0005]==0xFF`). Detaljer:
  extraction-doc §9.4.
- **Segment-mekanisme præciseret (§1) [V]:** `0x1510` = 2-entry segment-tabel:
  [CS:0000]=0xF800 (PROM data/string-segment), [CS:0002]=0x0000 (RAM variable-segment).
  Streng-printere loader DS=CS:[0000]=F800 (f.eks. `1959`; PROM-tjek-fejlstien gør det
  også før hex-printer `16F2`), så en streng-offset som 0x48F mapper til fysisk F848F;
  fejl-variablerne [0120]/[0125] ligger i DS=0 (RAM)-segmentet i stedet.

## 2026-12-16 (segment): Backend-chip IDENTIFICERET via Partner-manual (ANSVARSER)

User pegede på "en teknisk partner manual i projektet". Fundet og udbyttet:
`rc700-gensmedet/docs/PARTNER_Programmers_Guide_v3_jun1986.{pdf,txt}` (Partner
Programmer's Guide v3, jun 1986). Uafhængig af PROMen; **løser de [G]-identiteter**
fra tidligere segmenter og bekræfter §9-deoden. Detaljer: extraction-doc **§10** (ny).

- **Backend = Partner SCSI-interface -> winchester-controller [V]:** Hverken RAM-disk
  eller en kommerciel SCSI/ATA-chip. "Partner SCSI (ANSI X3T9.2/82-2 Rev.3)" er et
  **bræt-interface**: data-port `0x10`, bus-status `0x72` (C/D, BSY, I/O, MSG, RST),
  flip-flops `0x76` (SEL/EXP/ATN/RST), DMA-kanal 0 (request-kilde 0 = "SCSI bus
  controller"). Bag SCSI-bussen sidder **winchester-controlleren**, NVM-konfigureret
  (Table 3-1, SCSI-bit-vektor pr. adresse): **DTC510B/OMTI201C** (addr 0/2/4) eller
  **XEBEC S1410/WD1002SHD** (addr 1/3/5); 6/7 reserveret. Reference-konfiguration:
  **DTC510B + NEC-disk**. Kommandoer er **6-byte CDB'er** (byte 4-5
  controller-afhængige) — matcher blokken `5996`/`53FA` bygger i `[0006]`. Det "custom"
  handshake der "matcher hverken SCSI eller ATA" er det dokumenterede bræt-interface;
  det ægte komandosæt ligger bag bussen. **SUPERSEDER** sidste segments "chip-identitet
  kræver controller-datasheet [G]". Konsistent med §9.8's splittede fejl-koder
  (0x1E-0x22 = Winchester, 0x23 = SCSI).
- **8259A ligger på 0x00/0x02, ikke 0x20/0x21 [V]:** manual §2.1 — PIC-kommandoporre er
  `0x00` (initialization) og `0x02` (operation: ICW2-4/IMR). IR2 = **SCSI interface** ->
  bekræfter `5886` som SCSI-ISR. **Forklarer** "ingen OUT til 0x20/0x21"-scan-fundet og
  omtyder ISR'ens `OUT 0x00,0x20` som PIC-EOI [G-værdi; port + ISR-position er V].
  **SUPERSEDER** "port 0x00 er skrive-kontrollen (chip/funktion [G])". **Bemærk:** doc
  §5's "watchdog/mode port 0x02" konfliktterer nu med manualens 8259A-operation-word —
  skal reconciliers [G].
- **FDC = WD1797 [V §8.2]:** porte 0x200 (status/kommando), 0x202 (track), 0x204 (sector),
  0x206 (data), 0x210 (FCR) — **bekræfter uafhængigt** §9.1/§9.2 FDC-port-map + WD179x-deode.
- **Øvrigt [V]:** LAN = Intel 82586; serial = Intel 8274 (INT1/INTA); 3×16-bit timere
  internt i iAPX186; DMA-request-ruting via `0x70` (bits 0-2 = ch1-kilde, 3-5 = ch0-kilde);
  `0x76`=0x0A/0x0B = DMA-bus-prioritet (§2.2.3); NVM windowes via `0x70` block-select (§3.2).
- **Doc opdateret:** extraction-doc §9.1 port-tabel (0x00/0x02/0x70/0x72/0x76/0x10), §9.6
  identitet ([G]->[V]), ny §10 (manual-baseret verifikation). Commitget.

### 2026-12-16 (segment): Port 0x02 reconcilieret — IMR, ikke watchdog (ANSVARSER)

Lukker den åbne konflikt fra manual-segmentet: doc §5's "watchdog/mode port 0x02"
er **trukket tilbage [V]**. Port `0x02` er 8259A-operation-porten, og **alle** PROM-
writes til den deoder som 8259A-standarder mod manualens IR-map:

- **Udtømmende `ba 02 00`-scan (12 sites):** init `0x158C` (ICW2=0x20, ICW3=0,
  ICW4=0x1D — manualens præcise eksempelværdi — efterfulgt af IMR=0xED); IMR-writes
  `0xED`/`0xFB`/`0xFD`/`0xF9`/`0xCF`/`0xE9`/`0xDF` ved test-dispatcher, test-start/
  -slut og LAN-init. Hver værdi = maske-bit pr. IR (0xFB = kun IR2/SCSI levne,
  0xFD = kun IR1/tastatur, 0xED = IR1+IR3, 0xDF = kun IR5/NET ...). Mønsteret er
  lærebog-intråkmasking, ikke watchdog.
- **PROM'en kører manualens PIC-sekvens selv** @ `0x1586`-`0x1598` (nås fra reset
  stub `0x7F80` via `ljmp 0xF951:4`): ICW1=0x19, ICW2=**0x20** (IKKE manualens
  0x48-eksempel), ICW3=0, ICW4=0x1D, IMR=0xED. Reset stubben rører **aldrig**
  port 0x02 — §5's "reset stub 0x02"-write kann reproduceres ikke i v4.3-image
  [V fravær; misattributions].
- **Uafhængig korroboration af vektor-basen:** dispatch-hjelperen `0x2199` (OCW3
  0x0B -> læs ISR -> scan sat-bits -> `vektor = IRn + 0x20` -> EOI 0x20) bekræfter
  ICW2=0x20 internt i PROMen. Tidligere "0x0B @0x219E"-gåde er nu identifieret
  (OCW3 read-ISRR). EOI-værdien 0x20 = standard non-specific EOI (OCW2) — doc
  §9.1/§10.1 opgraderet til [V].
- **IMR read-modify-write lukket:** `0x3130` IN IMR + PUSH (gem) -> maske 0xDF ->
  restore-helper `0x327C` (POP AX; OUT DX,AL; RET). Mange kritiske sektioner parer
  IMR-write med `OUT FF22,0x8000` (186-periferi-register; 0x8000 mening [G]).
- **Doc opdateret:** §5 omskrevet (fuld site-tabel + init-sekvens + tilbagetagelse),
  §9.1 0x00/0x02-rækker [V], åben pkt. 5 + 8 opdateret, §10.1 PROM-side-bekræftelse
  + "first vector 0x28" claim rettet (manualens ICW2-kommentar er OCR-garbled;
  Appendix C dækker 186'ens egne vektorer, ikke 8259A's), §10.4 konflikt lukket.

### 2026-12-16 (segment): Manuel region-sweep — alle 69 regioner deodet + R-reach-bruddet løst

Efter probe-tool-gennemgang af alle 69 markerede regioner (56 UKLAR + ~13 "intet nået"):
**65 KODE / 4 DATA / 0 ubesvarede**. UKLAR-flag i kode-halvdelen er klassifikator-artefakter
(16-B-vinduer + brudt R-nåbarhed), ikke data. Skrevet som doc §11 + §8-pkt.8 opdateret.

- **⭐ R-reach-bruddet @ `0x157C` er løst — det er et `JMP DI`-chain, ikke et rigtigt brud.**
  Blokken @ `0x1538`-`0x157C` er en 4-trins config-write-ramp: `OUT 0x70,0x1B` (NVM-index),
  derefter fire arme `(AL,DI)` = `(9F,35)/(BF,3C)/(DF,43)/(FF,6E)` med fælles writer @ `0x155A`
  (`XCHG AL,AH; IN 56; OUT 5C,00; OUT 5A,byte; OUT 56,byte` + forsinkelser). **Nøglen: DI-værdierne
  er IP-rum inden for CS=F951, hvis base er fil `0x1510`** (doc §1: `JMPF F951:0004` -> fil `0x1514`,
  altså `IP = fil − 0x1510`). Rebased: `35→0x1545` (arm 2), `3C→0x154C` (arm 3), `43→0x1553` (arm 4),
  `6E→0x157E` (lige efter `JMP DI`). Kæden self-linker: arm 4 fortsætter ved `0x157E` (FDC FCR
  `OUT 0x210,0x47`, PIC-init @ `0x1586` = §10.1, FF50/52/54, FF56 bit-5-poll). **Tool-regel:
  indirekte spring-mål skal rebases +0x1510 før de mappes til fil-offsets; den flade IP=fil-model
  gælder kun relative spring.** R-reach "dør" altså kun fordi sweepen ikke kan følge `JMP DI`.
- **Filens første 128 byte er DATA, ikke kode** — probe--dommen "ubesvaret 0000-001F" supersederet:
  `0x0000`-`0x001B` = to 14-B-recorder (samme familie som 4F20-tabellen), `0x001C`-`0x007F` =
  small-word parameter-tabel (7-B `FF`-run @ `0x39`-`0x3F`). [V hexdump; formål G]
- **Per-byte-effekt af rampen:** `OUT 0x5C=00` ×4; `OUT 0x5A`/`0x56` = `9F,BF,DF,FF` (bit 6/5/4
  sættes progressivt). [V bytes] Formål [G]: config/wait-state-enable-ramp på extern latch; porte
  `0x56/0x5A/0x5C` findes ikke i manualens port-kort.
- **Nye [0120]-statuskoder uden for §9.8-tabelten** (dækker kun `0x13`-`0x27`): `0x0C`/`0x0D`
  (result-dispatcher @ `0x2E80`, sentinel `[0139]=FFFF`), `0x11` (checksum `[0065]≠0xAA` -> `[0125]=sum`),
  `0x0E` (SIO-check fail, porte `0x34`/`0x36`), `0x25`/`0x28` (@ `0x32A8`/`0x32B0`). [V bytes; semantik G]
- **Disk-I/O-primitiv @ `0x5B22`/`0x5B54`:** alle OUT-portadresser indlæses fra RAM-parameterblokken
  `[001A]`-`[0027]` (DS=0) — ét primitiv styrer forskellige controllere (FDC/SCSI/winchester) alt efter
  parameterblok. Kalderes fra `392F/5415/56F2/57EF/5A7D` (->5B22) + `5A23` (->5B54). Lukker §8-pkt.8's
  "DX-mediated disk I/O"-formulering. [V]
- **Lost-sync `0x5E68`-`0x5F4B` kalder diagnostik-dump `0x61D3`** (xrefs `5E6B`/`5F17`); `0x61D3`-`0x621F`
  = dump af hukommelse (print-stubs `183E`/`1959`, XLAT-tabel `3A00:002B`, `'A'`/`','`-format, `[005D]`-flag).
- **Memory-allocator @ `0x4140`-`0x41FF`:** `[00F6]` hint, `[00F8]` cursor/segment, `[00FC]` block-list-head;
  header-flags +2; free-list heads `[4B37]/[4B39]/[4B3B]`; atomar XCHG-liste-operation under PUSHF/CLI
  @ `0x3B40`-`0x3B5F`; RAM-data `0x4B00`-`0x4BFF`. [V struktur; semantik G]
- **Descriptor-builder @ `0x3FE0`:** entries `{0001, 00F6, seg<<4, seg<<12}` -> `0x3A00:6000` + `0x3000:FFE0`
  (page/frame-descriptor, 82730 eller 82586 [G]); forklarer klassøatorens MOV=89 %. `0x3A00` = scratch/
  descriptor-segment (builder 3FE0, copy-kilde 37C0, diag-tabel 61C0, SIO-params 4F49). [V]
- **Uafhængig korroboration:** LAN-ISR @ `0x4120`-`0x4139` ender `OUT 00,0x20` (non-specific EOI, PIC@0x00
  = §10.1); SCSI-polling @ `0x58B0`-`0x58DF` (`IN 72; IN 10; [0016]/[0019]` = §10.2). [V]
- **Indirekte dispatch kan ikke enumereres statisk** (§11.5): register-indirekte `JMP AX @03A3`,
  `JMP DI @157C` (løst), `JMP BX @1681`, `JMP DI @16F0/@1741`; hukommelse-indirekte `CALL [ES:DI+0890] @2BC9`,
  `CALL [CS:DI] @3A26`, `JMPF [0031] @3A38`, `CALL [CS:BX+261E] @3BD1`, `JMPF [ES:4B9D] @4D4E`,
  `CALL [CS:BX+4A5E] @5F67`. De to RAM-baserede far-jumps loader mål fra variabel/scratch-segmenter køretid.
- **Content-grænse:** sidste kode `62A0`-`62A4` (`JMP 39A2`-stub); `62A5`-`62AF` FF-pad; TOM `62B0`-`7F7F`;
  reset-stub `7F80`-`7FFF`. [V]
- **Doc:** ny §11 (11.1 metode/dækning, 11.2 JMP DI-kæden + IP-rebase, 11.3 19 fund, 11.4 DATA-regioner,
  11.5 låste punkter + hvad der låser dem), §8-pkt.8 mest-lukket. Probe-tool + report slettet (temp).

## Guide-gennemanalyse 2026-12-16 (Programmer's Guide v3)
- **Appendix B fundet** (guide-linjer ~7740-7790) = guidens autoritative I/O-port Kort over address 0x00-0x240.
  Retter tre gamle klassifikationer [V]: 0x30-0x36 = 8274 ch A/B (ikke "SIO"), 0x40-0x46 = 8254 (ikke "SCSI"),
  0x180-0x19F = palette (ikke wait-state). 0x210 er retnings-multiplexet: write = WD1797-control, read = 8274
  modem-signal (bit2 CI-A, bit3 DSR-A, bit4 CI-B, bit5 DSR-B) — løser §11.3-fund 11's AND AL,0C.
- **Sound-silence løst [V]:** guidens §6 `silence:`-routine (9F/BF/DF/FF) er byte-for-byte PROM's config-ramp
  @0x1538-0x157C; WR @0x155A er identisk med RC759 XIOS int28_fn_12_sound (hardware.inc SOUND=0x56,
  RTC_ADDR=0x5C, RTC_DATA=0x5A). Rampen er lyd-init (mute alle kilder), ikke config-write.
- **ICW2-discrepanans flagget [V, åben]:** guide-example ICW1=19/ICW2=48 ("first vector 0:120H")/ICW3=0/ICW4=1D;
  PROM hex-dekodet @0x1584-0x1598: ICW1/3/4 matcher, **ICW2=0x20** + IMR=0xED (kun IR0 floppy + IR4 CRT åbne).
  ×4-vektorskalering bekræftet to uafhængigt (8274 0x40->0x100; guide 0x48->0x120), men PROM's dispatch @0x2199
  beregner IRn+0x20. Statisk uforenelig; [G] PROM ejer IVT indtil OS re-init. Kræver MAME INTA-trace.
- **Doc:** §12 tilføjet extraction-doc (12.1 App. B-tabel, 12.2 sound-silence, 12.3 lyd-formater, 12.4 0x76-værdier,
  12.5 PCB FFxx, 12.6 0x210-mux, 12.7 8274, 12.8 NVM-layout, 12.9 interrupts+ICW2, 12.10 corrections-ledger);
  16 pladsrettelser i §9/§11. Ny åbne punkter: ICW2-scaling, FF56/FF5E bit-5-poll, Timer 1/2-formål, 0x72 "+Comm".

## Byte-overlap vs søskene-PROMs 2026-12-16
- **Værktøj:** `tasks/rc759-bootprom/tools/rom_overlap_scan.py` (unikke maksimale fællesbytes >=16B,
  entropifilter, hver blok direkte byte-verificeret).
- **Resultat [V]:** v4.3 deler 29,2% (v1-2.1), 35,0% (v1-5.1/v2-4.0/v2-5.1) og **63,1% (v6.0)** byte-identisk indhold
  med søskende-PROM'erne — men ved forskellige offsets (omlinket, ikke omskrevet). v6.0 bevarer endda den lave
  adresse-layout (0x0002/0x068C/0x09DA/0x0DE2/0x0CA1 identiske offsets) + tre store blokke: 0x150F (5159 B, H=6.8 —
  dækker sound-silence-writer + PIC-init + 82730-bringup), 0x2F60 (1947 B), 0x2938 (1574 B).
- **§12.2 opgraderet:** sound-writer-primitiven @0x155A verificeret byte-identisk i selve søskene-ROM'erne
  (v1-2.1 @0x387B; v1-5.1/v2-4.0/v2-5.1 @0x3894; v6.0 @0x165A) — ikke kun XIOS-rekonstruktionen.
- Doc: §12.11 til extraction-doc. Earlier "merge ind i v2.1-asm = NEJ" stands (listing-merge, ikke byte-merge).
- **Delta-forensik (§12.11-udbygning) [V]:** RC759 = 136-144 forskellige offsets-deltas pr. version (per-region
  relink + 1-2 B kilde-rettelser mellem versioner, clusters ±1-3 B) — samme kilde, forskellige link-placering.
  RC750 v6.0 = ét dominerende delta +0x100 (37 blokke, 9868 B) + delta 0 (3.9 KB i low-layout): v6.0 er v4.3 +
  256 B-insertion + inkrementel rebuild, IKKE en relink. Cross-decode: søskendens decode overføres per-blok via
  delta (scan'en emitterer begge offsets).
- **Fælles include-filer [V, 2026-12-19]:** `tasks/rc759-bootprom/common/` fastholder de 224 blokke
  (40 DATA + 182 KODE + 2 RES = treqs-kernen) der er byte-identiske på tværs af RC759 v2.1 +
  RC750 v4.3 + v6.0: `shared-data.inc` (iAPX186-diagnostik-strenge + binær data, læsbart indhold) +
  `shared-code.inc` (position-uafhængig kode + reset-stub, bytes + provenans) + README (metode +
  inventar) + reproducérbar generator `tools/gen_common_includes.py` (assert'er byte-identitet mod
  alle tre PROMs under kørsel). Standalone-dokumentations-artfakter — inkluderes IKKE af
  build-oraklerne (bootrom.a86 / rc750v43.a86 / rc750v60.a86 forbliver byte-eksakte og urørte);
  følger font-.inc-praksis (assembly-syntaks, annoteret, ikke en build-input).

## v4.3->v6.0 "+256 B" dekkomponeret 2026-12-16 (§12.12)
- **Spørgsmål:** kan 256 B-insertionen modelles med ét IF-DB-ENDIF (crtdata.asm HAS_CCPM31-idiomet)? **Svar: nej [V/G].**
- **Diff (difflib, zone 0x0FB0-0x1560) [V]:** netto +0x100 = **5 edit-punkter**, ikke én insertion:
  +6 B config-ord @0x0FF7; +166 B **CCP/M-fejlbeskeder ind i midten af strengtabel** @0x126F
  ("LOADMEDIUM: DRIVE BAD FILE HEADER IN FILE: CCPM.SYS", "FLOPPY CONTROLLER ERROR", "NOT ENOUGH MEMORY",
  "NO FILE = CCPM.SYS", "OEM ERROR, BAD DISK FORMAT", "CCPM SYSRc", " Dos X");
  +32 B nul-padding @0x12A2; +60 B inkl. strengen **"new multicast address"** @0x1417; -8 B (0xFF-run 8->1) @0x1508.
  6+166+32+60-8 = 256 præcist. Punkterne 2/4 ligger **inde i** existing tables — ikke append-blobs.
- **Data er ikke hele diffen [V]:** zone 0x3400-0x5400 netto +512 B = 679 små relink-replacements (1-8 B) +
  ~10 rigtige kode-ændringer: ny kode der skriver RAM-flag @**0x5B7A** + testere det (multicast: `rep movsb`
  af 6 ord bag flag-guard — matcher "new multicast address"-strengen), ny port-I/O-sekvens, omstruktureret
  call/vector-tabel, +402 B-insertion @0x5400.
- **Konklusion for konsolideringen [G]:** v6.0 = **descendant-gren med rigtige features** (multicast, CCP/M-fejlstier),
  ikke en config-variant af v4.3. Ét IF-DB-ENDIF (endda fem) kan ikke fange det.

## Strengtabel-godsekken: IKKE RAM-gods [V, 2026-12-16]
- Hypotese testet ("uinitialiseret hukommelse tilfældigvis gemt"): **forkastet** med 5 uafhængige linjer:
  (1) proveniens = ÆGTE EPROM-dump (ROE114/ROE115-stempler i rc700.dk-filnavn) — RAM-gods kan ikke ligge i EPROM;
  (2) strenge ligger i velforminget CRLF-"error: NN"-tabel med fast-bredde-padding ligesom v4.3-naboer;
  (3) Besked-familien (LOADMEDIUM/NOT ENOUGH MEMORY) findes i ALLE 6 ROMs (v4.3 @0x0EC6-0x0EEC, 759er @0x31A6-0x31E9) — v6.0 udvider familien med CCPM.SYS-beskeder;
  (4) **AFGØRENDE**: fire velforminge ~42B handler-blokke @0x61E2-0x6234 loader de nye strenge (`mov ax,<streng>; mov cx,0FFFF; call`) og kalder print-hjaelpere @0x193E/0x1A59 *inde i den delte blok*; reference @0x1289 er mid-i-besked (koden komponerer "LOADMEDIUM: DRIVE "-præfix); v4.3 bruger samme idiomet om sine egne strenge (@0x60A4);
  (5) strengeko-varians med <7>-multicast-menu + 0x5B7A-flag + rep movsb. (Menu-strenge uden direkte reference er NORMAL — v4.3's <1>/<3> har dem heller ikke.)
- Ubekendt fragment [G]: "CCPM     SYSRc Dos X" før 0xFF-pad (afkodet ikke; "CCPM    " forekommer også som fast-bredde-felt @0x1344 ved PASSWORD).
- Doc: §12.12-addendum. Lektie: streng-i-PROM = altid tjek (a) proveniens, (b) tabelstruktur, (c) code refs, (d) lineage på tværs af ROMs — 2-minutters scans der afklarer intention vs. gods.

### Delhypotese (2026-12-16): "master-filen er bygget paa en maskine med uinitialiseret RAM"
Brugeren paapeger at provenansen (punkt 1) kun stoetter paa filnavnsstemplet —
vi kan ikke verificere hvordan rc700.dk lavede .rom-filen fra ROE114/115.
Aevidnet: punkt 1 nedgraderes til "konsistent, ubelagt" over for denne variant,
men konklusionen holder uendret fordi punkt 2-5 er proveniensuhaengige:
lineage (samme ASCII byte for byte i alle 6 ROM fra forskellige maskiner/tider)
kan ikke opstaa af én maskines RAM-leak; de fire handler-blokke dekoder som
velordnede 80186-kode peger bevidst paa strengene og kalder haelpere i det delte
v4.3/v6.0-blok; uinitialiseret RAM ser ud som FF/00 eller tilfaeldige rester,
ikke kohaerent CRLF-termineret fast-bredde-ASCII indskudt midt i en tabel;
og de lange byte-identiske loeb paa kryds med v4.3/RC759-familien (§12.11)
er praeg af trofast optagelse af programmeret indhold. Skrevet ind som
sub-addendum i §12.12 i rc750-4.3-extraction.md.

### Merge-vurdering: "merge rc750 4.3 med rc759 xios" (2026-12-16)
@ravn's onske om at merge rc750 4.3 med rc759-xios-kilden er testet kvantitativt.
Kodemaesse-merge giver IKKE mening — der er intet at merge [verificeret med
rom_overlap_scan.scan(), minlen=16, hoy-entropi-filter]:
- v4.3-PROM vs rc759 XIOS1.CON v2.3 + ccpm.sys: hoejeste felles loeb 38 B
  (tilfaeldigheds-noej), 0 delte ASCII-strenge (undtagen generisk "PASSWORD").
- v4.3-PROM vs ALLE 6 Partner-XIOS-orakler (v1.0/r2.1/r2.2/r3.2/r3.3 i
  scratch/rc759-xios/partner-xios/): hoejeste loeb 52 B, 0 delte strenge.
  Samme loeb-laengder gaar igen paa tvaers af unrelated filer = stoej.
- Positiv kontrol: v4.3 vs v6.0 deler 70 loeb >=32 B (soeste 5159 B) — vaerktoejet
  fanger reale familie-loeb, sa fravaere her er meningsfyldt.
Aarsag: forskellige software på forskellige busser — 32 KB boot-PROM
(F8000-FFFFF: boot/netboot/V24-downline-loader) vs XIOS som MEMIF-modul loadet
af CCP/M-86. Engang Partnerens egen boot-PROM og egen XIOS ikke deler kode.
Hvad GIVER mening: (1) hardwarevidens-merge — v4.3-RE's verificerede hardware-fund
(82730-init + 32 KB pixmem @F0000, POST-fontload ROM 0x1CE2, FDC-latch 0x210,
port-kort, NVRAM-kort) er praecist det Partner-XIOS' hardware-driver-RE
(plan-partner-hardware-re-2026-12-16.md) har brug for som ground truth;
(2) projektsammenfaejtning koerer via plan-dokumentet — rc/rc750/ forbliver
README indtil Partner-XIOS-kilden eksisterer. Der findes ingen byte-eksakt
4.3-rekonstruktion (kun statistisk disassemblering), sa 4.3.asm kan ikke
ind i build_uasm.sh. tasks/rc75x-ccpm/* er @ravn's WIP — laes kun.

### Gensporgsel: "merge rc750 4.3 med rc759 bootprom" (2026-12-16)
@ravn spurte igen (praeciseret: bootprom, ikke xios). Vurderingen er uendret
og nu fuldt kvantificeret [V, §12.11]: **NEJ som kilde-/listing-merge** —
v4.3 deler kun 29-35 % indhold med RC759-ROMerne, blokkene ligger ved
forskellige offsets med 136-144 distinkte deltas (per-region relink + 1-3 B
-edits, ikke-en parameteriserbar build), og v2.1-asm's byte-eksakte
ASM86-orakel ville gaa tabt ved at blande omlinket fremmed kode ind.
**JA som cross-decode** (allerede vedtaget strategi: soeskende-variant-dækning
paa 52,2 %) og **v4.3+v6.0 er det eneste realistisk mergebare par**
(63 % faelles, enkelt +0x100-delta, hele lave layout bevaret) — menoeven
kraever stadig de 5 edit-punkter + obzone-aendringer fra §12.12.
Projektniveau: allerede foldet — alle 6 ROM i et arkiv, et toolchaen,
reference_rom_variants.md + §12.

## Source-level mapping v4.3<->v6.0 (2026-12-18, §12.13) [V]

@ravn: "kodeforskydninger kan skjule ens blokke, pga forskellige adresser.
Derfor mapningen tilbage til assembler." Svaret er kvantificeret i
`tools/map_v43_v60.py` + extractions-doc §12.13: kodemodulerne deler ET
linje-parallel skellet — 93,1 % af v6.0's 9656 normaliserede linjer er
streng-identiske (61,7 %) eller relinked (31,4 %; kun +0x100-adresser/
labelnavne anderledes). De tre store §12.11-blokke (8680 B) rammer
SAMME lininterval i begge filer (L1-L2566, L2567-L3315, L3316-L4225).
Ingen reale kildeforskelle under ROM 0x3A5C; v6.0's netop +564 linjer
akkumuleres fra L5026, domineret af en 470-liners v6.0-only-block ved
0x5F12-0x6370 (L8513-L8982). Data-diff'ene ligger i
besked/feltpromptbåndet 0xFF8-0x1608 (v4.3: "Operating System too big"/
"PASSWORD"/"Local node id" vs v6.0: "NDOS error (buffer)"/"Ethernet
controller"/"Server node id") + enkeltlinjer ved 0x668/0x688/0x9D8/0xDD8.
Faldgrube i værktøjet: `[xxxxh]-kommentarer i KODE-moduler er
segment-offsets (CODE_F951:2626h = flat 3B36h), ikke flat — proovenans
skal parses pr. modulformat (kode: [Fxxxx:..], data: [xxxxh]), ellers
korruptes block-mapping (9037 ankre, 0 inversioner efter fix).
Merge-konklusion uændret: fælles basismodul + lille v6.0-delta er den
eneste form der bevarer byte-identisk oracle.

## 2026-12-18 (segment): v4.3+v6.0 mergede i fælles basismoduler — byte-identisk [V]

- 4 basismoduler (`rc750_{code,data,reset_stub,reset_vector}_base.a86`)
  med `IF RC750_V60`/ELSE/ENDIF-regioner; 8 tynde INCLUDE-drivere;
  mains (`rc750v43.a86`/`rc750v60.a86`) sætter layout-EQUUer og flaget.
  Generator: `tools/gen_rc750_base.py` (læser pre-merge-originals via
  `git show` c0950b6; `--write` skriver base+wrappers). Struktur,
  statistik-tabel, de tre label-beskyttelsesmekanismer og forbehold:
  §12.14 i `variants/rc750-4.3-extraction.md`.
- Orakler [V]: v4.3 CRC32 731d2f46 + v6.0 32d220c0, begge BYTE-EKSAKTE
  (32768 B); RC759-sanity 3a777d56 uændret.
- Vigtigste fund: SequenceMatcher falsk-ven-parring af bare defs ved
  2 steder (L5672/L57EE/L57F1 + L5D55/L5F12/L6369) — forklarer de
  sidste 5 v6.0-mismatch-byte; fix = `rebind_def_inserts` post-pass.
  Lærdommen ligger som egen node: `reference_merge_false_friend_def_pairing.md`.
- `tools/map_v43_v60.py` er nu include-bevidst (resolver INCLUDE
  rekursivt + evaluerer RC750_V60-regioner for ønsket version) —
  §12.13-mappingen forbliver reproducerbar efter merge.
- **2026-12-19 (forfremmelse til kanonisk kilde):** @ravn pensionerede
  ASM86-stien (`uasm/` er nu eneste vedligeholdte byggesti). De 4
  basismoduler (`rc750_*_base.a86`) er nu kanonisk håndredigeret kilde
  INCLUDEt direkte af `rc750v43.a86`/`rc750v60.a86`; de 8 tynde wrappers
  er fjernet, og `gen_rc750_base.py` samt de gamle ASM86-kilder er
  arkiveret i `archive/`.
- **2026-12-19 (RAMSEG + 55 navngivne labels):**
  - `uasm -bin` understøtter `RAMSEG SEGMENT AT 0000h` uden at udgive bytes
    til `.bin`; `ASSUME CS:PROMSEG, DS:RAMSEG` giver typede `DB ?`/`DW ?`-
    variabler (også med `ES:ram_...`-override) -> `rc750_ram_vars.a86`
    med 8 DS=0-variabler (`00120h`, `00121h`, `0012Dh`, `0012Fh`,
    `00132h`, `00133h`, `00135h`, `0013Bh`).
  - `ram_selftest_state` (`0012Dh`): lav byte = testnummer (`0..10` POST /
    `0..14` menu), høj byte = 8 mode-/statusflag (`1000h` POST, `2000h`
    SPACE, `4000h` gentag, `0800h` subtest-gate m.fl.).
  - `print_error_detail_field` (`0x27BE`) læser 5-byte kædet felt-tabel
    @`0x086D` -> bekræfter `0121h`=addr/lev/reg, `0123h`=exp,
    `0125h`=rec/stat, `0127h`=segm.
  - Faldgrube: `00123h`, `00125h`, `00130h`, `0013Ch` bruges også under et
    andet `DS` i disk-/BPB-koden (L10540-L10920) -> må ikke globalt
    erstattes med `RAMSEG`-symboler.
  - 55 verificerede labels navngivet i `rc750_code_base.a86` (audit
    fangede fejlnavngivne RC759-labels som `L2199`, `L2B2E`, `L5CE6`,
    `L5CFD`, `L5E15`; `selftest_poll_devices` rettet til
    `selftest_run_test_step` og `selftest_countdown_loop` til
    `selftest_main_loop`).
- **2026-12-19 (konsolidering & RC-Net-dokumentationsissue):**
  - Kollapset 394 + 27 = **421 mekaniske `IF RC750_V60`-regioner** i
    `rc750_code_base.a86` (471 -> **50** tilbage, strict-identiske
    kodelinjer 87,3 % -> **93,4 %**) via 4 `V60_*_DELTA`-konstanter og
    29 navngivne tabeller/strenge i `rc750_data_base.a86` (udredt halestykke
    fra `0FF8h` + læsbare ASCII-strenge, 814 -> 416 linjer).
  - Tilføjet `LANWORK` og `DISKWORK` (`SEGMENT AT 3A00h`) i
    `rc750_ram_vars.a86` (nu 26 typede variabler på tværs af 3 segmenter).
  - Navngivet **124 rutiner** i `rc750_code_base.a86` (**91,7 %** af alle
    direkte `CALL`-steder: 656 / 715), inkl. RCLLC/NVRAM-felter verificeret
    mod `PARTNER_Programmers_Guide_v3_jun1986.txt` (§3.2, §10.4.3).
  - Oprettet issue `ravn/rc7xx-work#26` for at dokumentere RC-Net /
    RCLLC + NDOS netboot-protokollen.
  - Afkodet **V24 Downline Loader (VER. 83.10.06)** (`P: SIO CHANNEL A`):
    initialiserer 8254 (`0x40`/`0x42`, divisor `001Ah` ≈ 9600 baud) og
    8274 ch A (`0x30`/`0x34`), installerer en 60-indgangs CP/M-86
    mini-BDOS (`CL <= 3Bh`, `@3ABBh` v4.3 / `@3B1Eh` v6.0) over en
    7-kommando seriel værtsprotokol (`01h` Open, `02h` File Size, `03h` Read
    Sequential 128B+checksum, `05h` Close, `06h` Read Console Buffer, `07h`
    ConIn, samt ConOut+echo), svarer `1430h` på `CL=0Ch`, og loader `.CMD`-programmer
    via `CL=3Bh` (`v24_rx_cmd_header`, `cmd_find_group_dl`,
    `cpm_init_zero_page`). Dokumenteret i `rc750-4.3-extraction.md` §12.15.
  - **2026-12-20 (`uasm -omf` + `wlink` & symbolske tabeller):**
    - Skiftet `build_and_verify_rc750.py` til `uasm -omf` + Open Watcom `wlink` (`output raw offset=0xf8000`, `option fillchar=0xff`, `.map`-filer).
    - Opdelt `PROMSEG` i 4 rigtige segmenter (`DATASEG`, `CODESEG`, `RESETSEG`, `VECSEG`) og fjernet al manuel `0FFh`-padding.
    - Bruger nu native `DD isr_...` (44 IVT-indgange), `JMP FAR PTR` i `reset_stub`/`reset_vector`, samt symbolske tabeller for selvtest, boot-medium, V24 BDOS og cfg_menu (`IF RC750_V60`-blokke reduceret til `26` i code, `8` i data, `0` i reset_stub/reset_vector). Byte-eksakt `731d2f46` / `32d220c0`.
