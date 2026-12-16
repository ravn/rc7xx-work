; =============================================================================
; RC759 XIOS Fælles Konstanter, Offsets og Datamakroer
; =============================================================================

IFNDEF NUM_VIR_CONS
NUM_VIR_CONS EQU 1
ENDIF

IF (NUM_VIR_CONS NE 1) AND (NUM_VIR_CONS NE 4)
    .ERR <NUM_VIR_CONS skal vaere 1 eller 4>
ENDIF

; =============================================================================
; Maskin-akse: SW1400 (RC759 Piccoline) vs. SW1500 (RC750 Partner)
;
; Én kildetekst kompileret pr. maskine (plan §3, Partner-verdi 2026-12-15).
; Maskinvalget styrer hardware-INCLUDE-modulerne (82730 display-lister for
; BEGGE maskiner - Partner er ogsaa 82730 med pixel-RAM @F000:0000, IKKE
; 6845/frame-buffer [RETTELSE 2026-12-16, se plan-partner-hardware-re
; -2026-12-16.md §1]; FDC WD2797 vs WD1797; SIO 8251 vs 8274) samt
; maskinkonditionerede stier. Verificeret eksempel på maskinkonditioneret kilde (mod4_xios.asm
; 0BFCB-0BFD8, spejlet i estaadens init.asm): autoconfig.sys_type (+0x17)
; maskes for variant-bit (and 0xDF) og sammenlignes med AUTOCONF_SYS_RC759
; (0x50); kun paa RC759/Piccoline reserveres 24 KB lav-hukommelse:
;   cmp byte [bx+0x17],0x50 (RC759) -> mov word [cs:0x593d],0x18
;   (= xios_mx_low_mem_reserve; fradraget total RAM-KB i 0C0C9 / init.asm).
;   Partner-XIOS.CON indeholder ikke denne reservation (byte-scan).
;
;   0 = SW1400 / RC759 Piccoline  (default; byte-identisk med alle 7 orakler)
;   1 = SW1500 / RC750 Partner    (hardware-moduler endnu ikke ekstraheret)
; Parametres via -DMACHINE=<n>, samme mekanisme som XIOS_VER / NUM_VIR_CONS.
; Afledte flags (tilfojes naar Partner-moduler lander): IS_PARTNER,
; HAS_WD1797_FDC, ... (bemærk: det hidtidige forslag "HAS_6845_CRTC" er
; forkert - Partner har 82730 [RETTELSE 2026-12-16])
; =============================================================================
IFNDEF MACHINE
MACHINE EQU 0
ENDIF

IF (MACHINE NE 0) AND (MACHINE NE 1)
    .ERR <MACHINE skal vaere 0 (SW1400/Piccoline) eller 1 (SW1500/Partner)>
ENDIF

HAS_CCPM31 EQU (XIOS_VER GE 220)		; CCP/M-86 3.1+ (vinduesstyring, INT 28h 0..53+, 9 CCB'er)
HAS_V31_EXT EQU (XIOS_VER GE 310)		; v3.1+ udvidelser (Multi-iSBX, Drev L, Illegal-trap)

; =============================================================================
; Parametre for XIOS1 og XIOS4
; =============================================================================
ZORDER_LIST_SIZE EQU (1 SHL NUM_VIR_CONS)	; 2^N kombinationer (2 i XIOS1, 16 i XIOS4)
IF HAS_V31_EXT
CON_STATE_BUF_SIZE EQU 0294h		; 660 bytes pr. konsol-tilstandsbuffer (v3.1)
ELSE
CON_STATE_BUF_SIZE EQU 01C8h		; 456 bytes pr. konsol-tilstandsbuffer
ENDIF
CLIP_MAP_SIZE EQU (80 * 24)		; 0x0780 = 1920 bytes (80x24 klippekort i XIOS4)
DRI_CCB_SIZE EQU 2Ch			; 44 bytes pr. DRI CCB-post i SYSDAT

IF NOT HAS_CCPM31
	XT_ALLOC_PARAS EQU 0404h	; 1028 paragraffer i v1.0 (CCP/M-86 2.0)
ELSEIF NUM_VIR_CONS EQ 4
	XT_ALLOC_PARAS EQU 0500h	; 1280 paragraffer unlinked bufferplads til 4 konsoller
ELSE
	XT_ALLOC_PARAS EQU 01F4h	; 500 paragraffer unlinked bufferplads til 1 konsol
ENDIF

; =============================================================================
; Keyboard Shift and Lock Bitmasks (kbd_shift_state / kbd_lock_state)
; Reference: Piccoline Programmer's Guide v2, §4.1 Tastatur (p. 42-45)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=52
; =============================================================================
KBD_RELEASE_BIT equ 80h			; Bit 7 i scan-kode: 1 = tast sluppet (key-up event)
KBD_SCAN_MAX equ 62h			; Maksimal gyldig scan-kode (98 — 99 entries, 0..98)
KBD_SCAN_ALT equ 63h			; Alt-tast scan-kode (0x63; + 0x80 = 0xE3 ved key-up)
KBD_SHIFT_CTRL equ 02h			; Control key active
KBD_SHIFT_LEFTSHIFT equ 04h		; Left shift active
KBD_SHIFT_RIGHTSHIFT equ 08h		; Right shift active
KBD_SHIFT_SHIFTS equ 0Ch		; Any shift active (Left | Right)
KBD_SHIFT_ALT equ 10h			; Alt key active
KBD_LOCK_CAPS equ 20h			; Caps Lock active

; RC759 Piccoline udvidede tastekoder (returneres i omsætningstabellerne)
KBD_KEY_NONE equ 0FFh			; Ingen oversættelse / udefineret
KBD_KEY_F1 equ 80h			; F1
KBD_KEY_F2 equ 81h			; F2
KBD_KEY_F3 equ 82h			; F3
KBD_KEY_F4 equ 83h			; F4
KBD_KEY_F5 equ 84h			; F5
KBD_KEY_F6 equ 85h			; F6
KBD_KEY_F7 equ 86h			; F7
KBD_KEY_F8 equ 87h			; F8
KBD_KEY_F9 equ 88h			; F9
KBD_KEY_F10 equ 89h			; F10
KBD_KEY_F11 equ 8Ah			; F11
KBD_KEY_F12 equ 8Bh			; F12
KBD_KEY_HOME equ 8Ch			; Home
KBD_KEY_END equ 8Dh			; End
KBD_KEY_UP equ 8Eh			; Pil op
KBD_KEY_DOWN equ 8Fh			; Pil ned
KBD_KEY_LEFT equ 90h			; Pil venstre
KBD_KEY_PGUP equ 91h			; Page Up
KBD_KEY_RIGHT equ 92h			; Pil højre
KBD_KEY_PGDN equ 93h			; Page Down
KBD_KEY_INS equ 94h			; Insert
KBD_KEY_DEL equ 95h			; Delete
KBD_KEY_NUMDOT equ 96h			; Numerisk punktum
KBD_KEY_NUMLK equ 97h			; Num Lock
KBD_KEY_NUMENT equ 98h			; Numerisk Enter
KBD_KEY_SF1 equ 0FBh			; Shift+F1 (ctrl-tabel variant)
KBD_KEY_SF2 equ 0FAh			; Shift+F2 (ctrl-tabel variant)
KBD_KEY_SF3 equ 0FDh			; Shift+F3 (ctrl-tabel variant)
KBD_KEY_SF6 equ 0FEh			; Shift+F6 (ctrl-tabel variant)
KBD_KEY_CTRL_BRK equ 0C1h		; Ctrl+Break
; Shift+F-taster (shift-tabel)
KBD_KEY_SHF1 equ 0ADh			; Shift+F1
KBD_KEY_SHF2 equ 0AEh			; Shift+F2
KBD_KEY_SHF3 equ 0AFh			; Shift+F3
KBD_KEY_SHF4 equ 0B0h			; Shift+F4
KBD_KEY_SHF5 equ 0B1h			; Shift+F5
KBD_KEY_SHF6 equ 0B2h			; Shift+F6
KBD_KEY_SHF7 equ 0B3h			; Shift+F7
KBD_KEY_SHF8 equ 0B4h			; Shift+F8
KBD_KEY_SHF9 equ 0B5h			; Shift+F9
KBD_KEY_SHF10 equ 0B6h			; Shift+F10
KBD_KEY_SHF11 equ 9Fh			; Shift+F11
KBD_KEY_SHF12 equ 0A0h			; Shift+F12
KBD_KEY_SHUP equ 99h			; Shift+Pil op
KBD_KEY_SHDOWN equ 9Ah			; Shift+Pil ned
KBD_KEY_SHPGDN equ 9Bh			; Shift+Page Down
KBD_KEY_SHINS equ 9Ch			; Shift+Insert
; Ctrl+F-taster (ctrl-tabel)
KBD_KEY_CTF1 equ 0B7h			; Ctrl+F1
KBD_KEY_CTF2 equ 0B8h			; Ctrl+F2
KBD_KEY_CTF3 equ 0B9h			; Ctrl+F3
KBD_KEY_CTF4 equ 0BAh			; Ctrl+F4
KBD_KEY_CTF5 equ 0BBh			; Ctrl+F5
KBD_KEY_CTF6 equ 0BCh			; Ctrl+F6
KBD_KEY_CTF7 equ 0BDh			; Ctrl+F7
KBD_KEY_CTF8 equ 0BEh			; Ctrl+F8
KBD_KEY_CTF9 equ 0BFh			; Ctrl+F9
KBD_KEY_CTF10 equ 0C0h			; Ctrl+F10
KBD_KEY_CTF11 equ 0A1h			; Ctrl+F11
KBD_KEY_CTF12 equ 0A2h			; Ctrl+F12

; =============================================================================
; Piccoline Auto Configuration Map (INT 28h Func 4 / xios_autoconfig_table)
; Reference: Piccoline Programmer's Guide v2, §3.1 (p. 15-16)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=25
; Initialiseres af Boot-EPROM ved 0000:0050h og kopieres til xios_autoconfig_table ved boot.
; =============================================================================
AUTOCONF STRUCT 1
	main_mem_size   dd 0		; +0x00 Primær RAM-størrelse i bytes (main memory size)
	total_mem_size  dd 0		; +0x04 Total RAM i bytes inkl. CRT pixel/VRAM hukommelse
	crt_buf_offset  dw 0		; +0x08 Offset for CRT hardware display buffer
	crt_buf_seg     dw 0		; +0x0A Segment for CRT hardware display buffer
	rtc_present     db 0		; +0x0C 0xFF hvis RTC 1-sekunds kilde er installeret, ellers 0
	lan_installed   db 0		; +0x0D 0xFF hvis Lokalnet (LAN) controller er installeret, ellers 0
	isbx_installed  db 0		; +0x0E 0xFF hvis iSBX modul er installeret, ellers 0
	dpa_installed   db 0		; +0x0F 0xFF hvis Disk/Printer Adaptor (DPA/DPC) er installeret, ellers 0
	reserved_10     dw 0		; +0x10 Reserveret
	monitor_type    db 0		; +0x12 Monitortype (bit 0: 0=farve, 1=mono; 0..3)
	num_floppies    db 0		; +0x13 Antal tilkoblede floppydrev (0..4)
	reserved_14     dw 0		; +0x14 Reserveret
	kbd_nationality db 0		; +0x16 Tastatur nationalitetskode / dip switch (0..15)
	sys_type        db 0		; +0x17 Systemtype
AUTOCONF ENDS

AUTOCONF_SYS_RC759 equ 50h		; Systemtype: RC759 Piccoline (basis, bit 5 = variant-flag)
AUTOCONF_SYS_VARIANT equ 20h		; Bit 5: systemtype-variantflag (nulstilles før sammenligning)

; =============================================================================
; Piccoline Non-Volatile Memory (NVRAM) Layout (INT 28h Func 3 / xios_nvram_table)
; Reference: Piccoline Programmer's Guide v2, §3.2 (p. 16-19)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=26
; Partner (RC750) NVM §3.2 (PDF s. 31):
;   https://github.com/ravn/rc700-gensmedet/blob/main/docs/PARTNER_Programmers_Guide_v3_jun1986.pdf
; 256x4 bit batteribackup CMOS RAM. Konfigureres af KONFIG/OKONFIG / KDEF.SYS.
; =============================================================================
NVRAM STRUCT 1
	checksum        db 0		; +0x00 Checksum over NVRAM indhold
	type_num        dw 0		; +0x01 Maskinens typenummer
	pad_03          db 2 dup (0)	; +0x03
	serial_num      dw 0		; +0x05 Serienummer
	chan_b_baud     db 0		; +0x07 Kanal B baudrate-indeks
	pad_08          db 0		; +0x08
	chan_b_stop_parity db 0		; +0x09 Kanal B stopbits og paritet
	chan_b_rts_initial db 0		; +0x0A Kanal B initial RTS
	chan_b_wr1      db 0		; +0x0B Kanal B WR1 / interrupt-tilstand
	chan_b_char_bits db 0		; +0x0C Kanal B databits pr. tegn
	isbx_baud_mode  db 0		; +0x0D iSBX351/V24 baudrate (high nibble) og kanal-funktion (low)
	stop_parity     db 0		; +0x0E Stopbits og paritet for seriel port
	rts_initial     db 0		; +0x0F Initial værdi for RTS linie
	chan_a_wr1      db 0		; +0x10 Kanal A WR1 / interrupt-tilstand
	char_bits       db 0		; +0x11 Databits pr. tegn (bits 6-7: 0=5, 1=6, 2=7, 3=8)
	scroll_mode     db 0		; +0x12 High nibble = CRT scroll mode (0=jump, 1=soft scroll)
	cursor_repr     db 0		; +0x13 High nibble = cursor højde (1..10), low = blink (0=fast, 1=blink)
	floppy_timeout  db 0		; +0x14 Inaktive sekunder før floppy motor stopper / release (min. 2)
	pad_15          db 0		; +0x15
	default_fg_color db 0		; +0x16 Standard forgrundsfarve (bit 0=blå, 1=gul, 2=rød, 3=intensitet)
	last_power_month db 0		; +0x17 Sidste tænding: Måned (BCD 0x01..0x12)
	current_year    db 0		; +0x18 Nuværende år (BCD 0x78..0x99, f.eks. 0x84 = 1984)
	boot_device     db 0		; +0x19 Boot-enhed ('A', 'B', 'N'=Netværk, 'P'=PROM)
	disk_buffers    db 0		; +0x1A Antal diskbuffere allokeret (0..255)
	mdisk_size      db 0		; +0x1B M-disk (RAM-disk) størrelse (0=0KB..4=256KB)
	printer_type    db 0		; +0x1C Printertype (0=filtrér uprintbare, 1=transparent 8-bit)
	net_node_id     db 0		; +0x1D DR Net lokalt node-ID (0..254)
	net_server_id   db 0		; +0x1E DR Net standard server node-ID (0..254)
	autologon_mask  db 0		; +0x1F Bit 0..3: konsol 0..3 autologon
	net_reserved    dw 0		; +0x20 Reserveret til netværk
	net_password    db 8 dup (0)	; +0x22 DR Net server-password (8 ASCII)
	pad_2a          db 0		; +0x2A Reserveret
	net_boot_file   db 8 dup (0)	; +0x2B DR Net boot-filnavn (8 ASCII)
	isbx_module_id  db 0		; +0x33 iSBX-modul (0=intet, 1=iSBX 351, 2=iSBX 488)
	sys_disk_num    db 0		; +0x34 Systemdisk-nummer (0=A:, 1=B:, ...)
	machine_type_id db 0		; +0x35 0xFF=RC759 Piccoline, 0x00=RC750 Partner
	pad_36          db 0Bh dup (0)	; +0x36..+0x40 Reserveret
	sio_buf_sizes   db 0		; +0x41 iSBX351 bufferstørrelser (høj nibble=Rx, lav=Tx i 2^n paragraffer)
	pad_42          db 0Ah dup (0)	; +0x42..+0x4B Reserveret
	ldisk_mode      db 0		; +0x4C Lagerdisk-tilstand (RAM vs CP/M-disk)
	fpu_installed   db 0		; +0x4D 8087 FPU aktiveret (1=ja)
	pad_4e          db 12h dup (0)	; +0x4E..+0x5F Reserveret (checksum-dækket)
	user_block3     db 20h dup (0)	; +0x60..+0x7F Blok 3 fri brugerdata (ej checksum-dækket)
NVRAM ENDS

IF (SIZEOF NVRAM) NE 80h
    .ERR <SIZEOF NVRAM skal vaere 80h (128 bytes)>
ENDIF

; =============================================================================
; Digital Research CCP/M-86 Disk Parameter Block (DPB) — 17 bytes
; Reference: CP/M-86 System Guide §6.1 Table 6-2 (PDF s. 76) & DRI BDOS DATA.BDO
;   https://github.com/ravn/open-watcom-v2-ccpm86/blob/cpm86-aux-lib/contrib/ravn/CPM-86_System_Guide_Jun83.pdf
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/DATA.BDO#L153
; =============================================================================
DPB STRUCT 1
	spt             dw ?		; +0x00 Sektorer/track (128-byte logiske)
	bsh             db ?		; +0x02 Block shift
	blm             db ?		; +0x03 Block mask = 2^bsh - 1
	exm             db ?		; +0x04 Extent mask
	dsm             dw ?		; +0x05 Blokantal - 1
	drm             dw ?		; +0x07 Directory-indgange - 1
	al0             db ?		; +0x09 Allokering 0
	al1             db ?		; +0x0A Allokering 1
	cks             dw ?		; +0x0B Checksum-vektor størrelse
	off             dw ?		; +0x0D Reserverede tracks
	psh             db ?		; +0x0F Fysisk sektorskift
	pmk             db ?		; +0x10 Fysisk sektormask = 2^psh - 1
DPB ENDS

; =============================================================================
; Digital Research CCP/M-86 Process Descriptor (PD)
; Reference: DRI xios.a86 p. 7 (CCP/M Formats — Process Descriptor Format)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/PD.DEF#L57
; =============================================================================
PROC_DESC STRUCT 1
	pad_00          db 6 dup (?)	; +0x00
	flag            dw ?		; +0x06 Process status flags (p_flag)
	proc_name       db 8 dup (?)	; +0x08 Process name (8 ASCII, p_name)
	uda             dw ?		; +0x10 User Data Area segment (p_uda)
	pad_12          db 4 dup (?)	; +0x12..+0x15
	p_mem           dw ?		; +0x16 Pointer til proces' Memory Segment (p_mem)
	pad_18          db 8 dup (?)	; +0x18..+0x1F
	cns             db ?		; +0x20 Default console index (p_cons)
PROC_DESC ENDS

; =============================================================================
; Console Control Block Flags Bitmasks (CCB_FLAGS / c_state)
; Reference: DRI xios.a86 p. 8 (CCB state flags: csm_buffered, csm_background …)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; RC759-specifikke bitmønstre: Piccoline Programmer's Guide v2, §4.6 (p. 61-63)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=71
; =============================================================================
CCB_FLG_SCROLL_LOCK equ 0001h		; Bit 0: Scroll-lås / bufferopdatering aktiv
CCB_FLG_INACTIVE equ 0002h		; Bit 1: Baggrundskonsol (1=inaktiv/skjult, 0=aktiv)
CCB_FLG_WINDOW equ 0004h		; Bit 2: Virtuelt vindue aktivt (1=vindue, 0=fuld skærm)
CCB_FLG_ATTR_DIRTY equ 0008h		; Bit 3: Attribut ændret (afventer genberegning)
CCB_FLG_CLIPPED equ 0010h		; Bit 4: Vindue mindre end fuld skærm (clippet)
CCB_FLG_NOWRAP equ 0100h		; Bit 8: Kassér tegn ved linjeslut (ESC w / ESC v)
CCB_FLG_CUR_OFF equ 0200h		; Bit 9: Cursor skjult/deaktiveret (ESC f / ESC e)
CCB_FLG_REVERSE equ 0400h		; Bit 10: Invers video aktiv (ESC p / ESC q)
CCB_FLG_CHARCONV equ 0800h		; Bit 11: Funktionstast oversættelse (ESC 6 / ESC 7)
CCB_FLG_NONDISP equ 1000h		; Bit 12: Non-display mode / skjult tekst (ESC i / ESC x)

; =============================================================================
; Digital Research CCP/M-86 & RC759 Console Control Block (CCB / vc structure)
; DRI standard CCB (44 bytes): ccb.def + xios.a86 p. 8 + p. 63
;   http://www.cpm.z80.de/download/ccpmv31.zip  (kern/ccb.def, xios/xios.a86)
; RC759-specifikke felter (offset 0x2C+): Piccoline Programmer's Guide v2, §4.6 (p. 61-63)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=71
; =============================================================================
XIOS_CCB STRUCT 1
	pad_00          db 32h dup (?)	; +0x00 DRI-felter / reserveret
	extra_line_ptr  dw ?		; +0x32 Ekstra linje-pointer ved scroll
	con_idx         db ?		; +0x34 Virtual console number (0..3)
	active          db ?		; +0x35 Internal XIOS semaphore / active flag
	win_left        db ?		; +0x36 Left column of window
	win_right       db ?		; +0x37 Right column of window
	win_top         db ?		; +0x38 Top row of window
	win_bottom      db ?		; +0x39 Bottom row of window
	last_top_left   dw ?		; +0x3A Last top-left corner
	last_bot_right  dw ?		; +0x3C Last bottom-right corner
	pad_3e          dw ?		; +0x3E
	view_offset     dw ?		; +0x40 Vindues-visnings-offset (ww_cursor_view)
	rows            db ?		; +0x42 Actual number of rows (f.eks. 24)
	pad_43          db ?		; +0x43
	cols            db ?		; +0x44 Actual number of columns (f.eks. 80)
	pad_45          db ?		; +0x45
	vram_origin     dw ?		; +0x46 VRAM-startoffset for konsolens vindue
	scroll_bottom   dw ?		; +0x48 Window scroll bottom row limit
	view_col        db ?		; +0x4A Vindues-visningskolonne (scroll/view)
	mask_bit        db ?		; +0x4B Console bitmask (1 << con_index)
	tracking_mode   db ?		; +0x4C Window cursor tracking mode
	wrap_col        db ?		; +0x4D Window wrap-around column
	con_mask        db ?		; +0x4E Konsol-bitmaske til klippekort
	pad_4f          db 9 dup (?)	; +0x4F..+0x57
	span_list_ptr   dw ?		; +0x58 Pointer til synlige spans i klippekort
	link            dw ?		; +0x5A CCB-kæde link-pointer (0xFFFF = slut)
	dri_ccb_sysdat  dw ?		; +0x5C SYSDAT-offset til konsolens DRI CCB
	esc_handler     dw ?		; +0x5E Escape sequence dispatch vector
	max_col         dw ?		; +0x60 Maksimal kolonne (f.eks. 79)
	line_table      dw ?		; +0x62 Line display table pointer
	col             dw ?		; +0x64 Current cursor column (0-based)
	row             dw ?		; +0x66 Current cursor row (0-based)
	saved_col       dw ?		; +0x68 Gemt cursorposition ved ESC j / ESC k
	attr            db ?		; +0x6A Cursor / display attribute byte
	flags           dw ?		; +0x6B Console control & mode flags
	saved_flags     dw ?		; +0x6D Gemte konsolflag ved ESC 2 / ESC 3
	saved_attr      db ?		; +0x6F Gemt tegnattribut ved ESC 2 / ESC 3
	disp_mode       db ?		; +0x70 Display-tilstand byte
	scroll_mode     db ?		; +0x71 Console scroll / line mode
	cursor_lines    db ?		; +0x72 Cursor start scanline
	cursor_height   db ?		; +0x73 Cursor end scanline / height
	blink_flag      db ?		; +0x74 Cursor blink / 82730 MPTR40 source
	scan_ctrl       db ?		; +0x75 82730 MPTR44 source byte
	fkey_table      dw ?		; +0x76 Funktionstast-tabel pointer
	fkey_ptr        dw ?		; +0x78 Aktiv funktionstast-streng pointer
	esc_param_cnt   db ?		; +0x7A ESC-sekvens resterende parameter-tæller
	esc_param_fn    db ?		; +0x7B Escape-sekvens parameter handler/funktion
	scroll_pixel    db ?		; +0x7C Pixel-scroll-offset for blød rulning
	esc_param_buf   dw ?		; +0x7D Escape-sekvens parameter-buffer
	video_mode      db ?		; +0x7F Background color / video mode
	char_attr       db ?		; +0x80 Character attribute byte
	palette_size    dw ?		; +0x81 Antal aktive palet-indgange
	blank_timeout   db ?		; +0x83 Screen blanking timeout in minutes
	palette         db 16 dup (?)	; +0x84 Farvepalet / attribut-tabel
IF HAS_V31_EXT
	fkey_term       db ?		; +0x94 ESC F0 funktionstast-terminator
	fill_char       db ?		; +0x95 ESC / fn 61 fill-tegn
ENDIF
XIOS_CCB ENDS

CCB_SIZEOF equ (SIZEOF XIOS_CCB)		; 94h (148 B) i v1-v2; 96h (150 B) i v3.1+
IF (HAS_V31_EXT AND (CCB_SIZEOF NE 96h)) OR ((NOT HAS_V31_EXT) AND (CCB_SIZEOF NE 94h))
    .ERR <CCB_SIZEOF stemmer ikke med XIOS_VER>
ENDIF

CCB_ATTR_UNDERLINE equ 01h		; Bit 0: Understregning (ESC g / ESC h)
CCB_ATTR_ALT_CHARSET equ 02h		; Bit 1: Alternativt tegnsæt (ESC P / ESC Q)
CCB_ATTR_BLINK equ 04h			; Bit 2: Blinkende tekst (ESC s / ESC t)
CCB_ATTR_COLOR_MASK equ 0F8h		; Bits 3-7: Farvepalet-indeks (indeks = attr >> 3)
CCB_DISP_TEXT equ 0Dh			; CCB_DISP_MODE: tekst-tilstand (normal)
CCB_DISP_GFX equ 0Ch			; CCB_DISP_MODE: grafik/vindue-tilstand

; =============================================================================
; Digital Research CCP/M-86 SYSDAT Structure Offsets
; Reference: DRI xios.a86 p. 6 (CCP/M Formats — SYSDAT Format)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86, kern/sysdat.a86)
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/SYSDAT.A86
; =============================================================================
SYSDAT STRUCT 1
	pad_00          db 58h dup (?)	; +0x00..+0x57
	mdul            dw ?		; +0x58 Memory Descriptor Unused List
	mfl             dw ?		; +0x5A Memory Free List
	pad_5c          db 0Ch dup (?)	; +0x5C..+0x67
	rlr             dw ?		; +0x68 Ready List Root (kørende proces)
	pad_6a          db 0Ch dup (?)	; +0x6A..+0x75
	mal             dw ?		; +0x76 Memory Allocation List
	pad_78          db 6 dup (?)	; +0x78..+0x7D
	tod_day         dw ?		; +0x7E Antal dage siden 1/1/1978 (CP/M-86 epoch)
	tod_hr          db ?		; +0x80 Timer (00-23 BCD)
	tod_min         db ?		; +0x81 Minutter (00-59 BCD)
	tod_sec         db ?		; +0x82 Sekunder (00-59 BCD)
SYSDAT ENDS


CSM_BACKGROUND equ 0002h		; c_state: baggrundskonsol (inaktiv)

; RTM Service Codes (XIOS <-> RTM)
RTM_SVC_FLAG_WAIT equ 83h		; Vent til flag DL er sat af anden proces
RTM_SVC_TIMER_WAIT equ 84h		; Vent DX timer-ticks (passivér processen)
RTM_SVC_SET_FLAG equ 85h		; Sæt RTM hændelse-flag DX
RTM_SVC_MX_INIT equ 86h			; Initialiser mutex QCB fra DX (opsætning)
RTM_SVC_MX_ATTACH equ 87h		; Tilknyt MSG til MX-kø / ikke-blokerende kø-modtagelse
RTM_SVC_MX_REQUEST equ 89h		; Anmod om mutex (blokerende) / send til kø
RTM_SVC_MX_RELEASE equ 8Bh		; Frigiv mutex efter brug / signal
RTM_SVC_SLEEP equ 8Dh			; Sæt proces i dvale DX ticks
RTM_SVC_YIELD equ 8Eh			; Giv CPU-slice tilbage (omplan uden at vente)
RTM_SVC_PROC_READY equ 8Fh		; Markér process som klar (PD_FLAG=0 sat inden kald)
RTM_SVC_DEV_ACQUIRE equ 0A0h		; Optag device (printer/konsol) DL
RTM_SVC_DEV_RELEASE equ 0A1h		; Frigiv device (printer/konsol)

; DRI CCB (Console Control Block) — 44 bytes pr. post
; Parametre: konsolnummer, c_mimic, c_state, c_maxbufsiz, næste CCB-offset
DRI_CCB MACRO p1, p2, p3, p4, p5
	dw 0000h			; +0x00 c_owner = ingen
	db 6 dup (0)			; +0x02 reserveret
	dw p2				; +0x08 c_mimic (0xFFFF = ingen list device mimic)
	db 00h				; +0x0A reserveret
	db p1				; +0x0B konsolnummer (RC759-specifik)
	dw 0000h			; +0x0C reserveret
	dw p3				; +0x0E c_state
	dw p4				; +0x10 c_maxbufsiz
	db 22 dup (0)			; +0x12 reserveret
	dw p5				; +0x28 næste CCB i kæde (0 = slut)
	dw 0000h			; +0x2A reserveret
ENDM

; DRI LCB (List Control Block) — 10 bytes pr. post
DRI_LCB MACRO
	dw 0000h			; +0x00 l_owner = ingen
	db 6 dup (0)			; +0x02 reserveret
	dw 0FFFFh			; +0x08 l_mimic (0xFFFF = ingen konsolmimic)
ENDM

def_ccb MACRO p1, p2, p3, p4, p5
	db 34h dup (0)
	db p1
	db 3 dup (0)
	; +0x38: initial vinduesgeometri (fuld 80×24 skærm)
	db 80-1, 24-1			; +0x38 win_right=79, win_bottom=23
	dw 0000h			; +0x3A CCB_LAST_TOP_LEFT = (0,0)
	db 80-1, 24-1			; +0x3C CCB_LAST_BOT_RIGHT = (col 79, row 23)
	db 80, 24			; +0x3E vinduesdimensioner (cols=80, rows=24)
	dw 0000h			; +0x40 reserveret
	db 24, 0			; +0x42 CCB_ROWS=24, padding
	db 80, 0			; +0x44 CCB_COLS=80, padding
	dw 0000h			; +0x46 reserveret
	db 24, 0			; +0x48 CCB_SCROLL_BOTTOM=24, padding
	dw 0000h			; +0x4A reserveret
	db 0, 80			; +0x4C padding, +0x4D CCB_WRAP_COL=80
	db p2
	db 0Bh dup (0)
	dw 0FFFFh			; +0x5A CCB link-pointer (0xFFFF = kæde-afslutning)
	dw p3				; +0x5C SYSDAT-offset til konsolens DRI CCB (0x0D49, 0x0D75, … pr. konsol)
	dw crt_char_handler		; +0x5E CCB_ESC_HANDLER: standard ESC-sekvens dispatcher
	db 4Fh				; +0x60 CCB_MAX_COL=79 (kolonne 0–79 i 80-kolonne display)
	db 9 dup (0)			; +0x61 CCB_LINE_TABLE/CCB_COL/CCB_ROW/CCB_SAVED_COL (nul ved init)
	dw p4				; +0x6A CCB_ATTR (lo) | CCB_FLAGS (hi): initial attribut og flags
	db 4 dup (0)			; +0x6C CCB_SAVED_FLAGS/CCB_SAVED_ATTR (nul ved init)
	db 0Dh, 01h			; +0x6F-0x70: reserveret
IF HAS_V31_EXT
	dw crt_v31_geom_params + 1	; +0x71..+0x72 pointer til v3.1 skærmgeometri
ELSE
	db 0Ah				; +0x71 CCB_SCROLL_MODE: scroll mode 10
	db 00h				; +0x72 CCB_CURSOR_LINES: cursor start = scanline 0
ENDIF
	db 01h				; +0x73 CCB_CURSOR_HEIGHT: cursor højde = 1 scanline
	db 0F8h				; +0x74 CCB_BLINK_FLAG: blink aktiveret
	dw p5
	db 9 dup (0)			; +0x77 CCB_VIDEO_MODE/CCB_ESC_PARAM_FN/CCB_ESC_PARAM_BUF (nul ved init)
	db 02h, 00h, 0Fh		; +0x80 CCB_CHAR_ATTR=0x02 (alt.tegnsæt), +0x81=0, +0x82 skærmblanknings-timeout=15 min
	db 16 dup (0)			; +0x83 CCB_BLANK_TIMEOUT..CCB_PALETTE+n (nul ved init)
IF HAS_V31_EXT
	db 00h, 20h			; +0x94 fkey_term=0, +0x95 fill_char=' '
ENDIF
ENDM

; spt, bsh, blm, exm, dsm, drm, al0, al1, cks, off, psh, pmk
RC759_DPB MACRO p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12
	dw p1				; spt  (sektorer/track, 128-byte logiske)
	db p2				; bsh  (block shift)
	db p3				; blm  (block mask = 2^bsh - 1)
	db p4				; exm  (extent mask)
	dw p5				; dsm  (blokantal - 1)
	dw p6				; drm  (directory-indgange - 1)
	db p7				; al0  (allokering 0)
	db p8				; al1  (allokering 1)
	dw p9				; cks  (checksum-vektor størrelse)
	dw p10				; off  (reserverede tracks)
	db p11				; psh  (fysisk sektorskift)
	db p12				; pmk  (fysisk sektormask = 2^psh - 1)
ENDM

; RTM_MX_QCB: 28-byte Mutual Exclusion deskriptor (type=3, count=1, flags=0)
RTM_MX_QCB MACRO p1			; p1 = 8-tegns procesnavn (string literal)
	dw 0000h, 0000h			; +0x00 link=nil, reserveret
	dw 0003h			; +0x04 type=3 (MX)
	db p1				; +0x06 procesnavn (8 bytes)
	dw 0000h			; +0x0E flags
	dw 0001h			; +0x10 count=1
	db 10 dup (0)			; +0x12 reserveret
ENDM					; Total: 28 bytes

; RTM_Q_QCB: 26-byte Queue deskriptor (type=2) — efterfølges af dw buffer_ptr
RTM_Q_QCB MACRO p1, p2, p3		; p1 = 8-tegns navn, p2 = flags (word), p3 = count (word)
	dw 0000h, 0000h			; +0x00 link=nil, reserveret
	dw 0002h			; +0x04 type=2 (Queue)
	db p1				; +0x06 procesnavn (8 bytes)
	dw p2				; +0x0E flags
	dw p3				; +0x10 count
	db 8 dup (0)			; +0x12 reserveret
ENDM					; Total: 26 bytes + efterfølgende dw buffer_ptr

; RTM_MX_MSG: 16-byte message-buffer header
RTM_MX_MSG MACRO p1			; p1 = 8-tegns procesnavn
	db 8 dup (0)			; +0x00 besked-data (nul ved init)
	db p1				; +0x08 procesnavn (8 bytes)
ENDM					; Total: 16 bytes

; =============================================================================
; SIO Kanal-kontrolblok (41 bytes = 0x29, bruges af serial.asm via BX)
; =============================================================================
SIO_CHAN STRUCT 1
	rx_buf_seg      dw 0		; +0x00 Rx ringbuffer segment
	rx_buf_size     dw 0		; +0x02 Rx ringbuffer størrelse (potens af 2)
	rx_head         dw 0		; +0x04 Rx læseindeks
	rx_tail         dw 0		; +0x06 Rx skriveindeks (ISR)
	rx_free         dw 0		; +0x08 Rx ledige bytes (= rx_buf_size når tom)
	tx_buf_seg      dw 0		; +0x0A Tx ringbuffer segment
	tx_buf_size     dw 0		; +0x0C Tx ringbuffer størrelse (potens af 2)
	tx_head         dw 0		; +0x0E Tx læseindeks (ISR)
	tx_tail         dw 0		; +0x10 Tx skriveindeks
	tx_free         dw 0		; +0x12 Tx ledige bytes (= 0 når fuld)
	rx_flag_num     dw 0		; +0x14 RTM-flag ved Rx-data (0x000D)
	tx_flag_num     dw 0		; +0x16 RTM-flag ved Tx-plads (0x000E)
	ctrl_flag_num   dw 0		; +0x18 RTM-flag ved kontrol/XON-XOFF (0x0011)
	rx_flags        db 0		; +0x1A Rx-flag (bit 2: venter på Rx-flag)
	tx_flags        db 0		; +0x1B Tx-flag (b0=ready, b1=XOFF, b2=wait, b3=imm, b4=send XOFF, b5=send XON)
	tx_imm_char     db 0		; +0x1C Umiddelbar tegn-byte (f.eks. XON/XOFF)
	xon_xoff_mode   db 0		; +0x1D 1 = XON/XOFF flow control aktiv
	ext_status      db 0		; +0x1E SIO RR0 ekstern status
	rx_err_status   db 0		; +0x1F SIO RR1 special receive condition
	pad_20          db 0		; +0x20 Reserveret / init-byte 0 (7Fh)
	pad_21          db 0		; +0x21 Reserveret / init-byte 1 (14h)
	pad_22          db 0		; +0x22 Reserveret / init-byte 2 (00h)
	port_data       dw 0		; +0x23 SIO dataregister I/O-port (A=0300h, B=02FEh)
	port_ctrl       dw 0		; +0x25 SIO kontrolregister I/O-port (A=0302h, B=0300h)
	port_status     dw 0		; +0x27 SIO statusregister I/O-port (A=0302h, B=0300h)
SIO_CHAN ENDS


; =============================================================================
; BDOS IO_READ / IO_WRITE Stack-ramme (sat via mov bp, sp i disk.asm)
; Reference: DRI BDOSIF.BDO (+2 bytes for near call fra xios_fn_dispatch_entry)
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/BDOSIF.BDO#L622
; =============================================================================
DISK_IO_FRAME STRUCT 1
	disp_ret        dw ?		; +0x00 Near returadresse til xios_fn_dispatch_entry
	ret_off         dw ?		; +0x02 Far returadresse offset (BDOS)
	ret_seg         dw ?		; +0x04 Far returadresse segment (BDOS)
	dma_off         dw ?		; +0x06 DMA-buffer offset (cur_dma)
	dma_seg         dw ?		; +0x08 DMA-buffer segment (cur_dma_seg)
	sector          dw ?		; +0x0A Sektornummer
	track           dw ?		; +0x0C Spornummer
	drive           db ?		; +0x0E Drevnummer (curdsk: 0=A, 1=B, ..., 12=M)
	mult_cnt        db ?		; +0x0F Antal sektorer (mult_sec)
DISK_IO_FRAME ENDS

; =============================================================================
; INT 28h Stack-ramme (sat via mov bp, sp i display.asm, disk.asm og rtc.asm)
; Reference: Piccoline Programmer's Guide v2, App. A (Int-28h Function Interface)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=193
; =============================================================================
INT28_FRAME STRUCT 1
	disp_ret        dw ?		; +0x00 Near returadresse til int28_handler
	caller_ds       dw ?		; +0x02 Callerens DS (gemt af int28_handler)
	iret_ip         dw ?		; +0x04 INT 28h retur IP
	iret_cs         dw ?		; +0x06 INT 28h retur CS
	iret_flags      dw ?		; +0x08 INT 28h gemte FLAGS
	buf_off         dw ?		; +0x0A Parameter-/buffer-offset (fn 10, 11, 24)
	buf_seg         dw ?		; +0x0C Parameter-/buffer-segment (fn 10, 11, 24)
	byte_count      dw ?		; +0x0E DMA-længde i bytes (fn 10, 11)
	pad_10          dw ?		; +0x10
	density         db ?		; +0x12 0=FM (single density), !=0=MFM (double density)
	pad_13          db ?		; +0x13
	drive           db ?		; +0x14 Drevnummer (fn 5, 8, 10, 11)
INT28_FRAME ENDS

; =============================================================================
; Digital Research CCP/M-86 Disk Parameter Header (DPH) — 20 bytes
; Reference: CP/M-86 System Guide §6.1 (PDF s. 75)
;   https://github.com/ravn/open-watcom-v2-ccpm86/blob/cpm86-aux-lib/contrib/ravn/CPM-86_System_Guide_Jun83.pdf
; =============================================================================
DPH STRUCT 1
	xlt             dw ?		; +0x00 Sektor-oversættelsestabel (0 = ingen)
	pad_02          db 3 dup (?)	; +0x02..+0x04 Reserveret (BDOS scratch)
	mf              db ?		; +0x05 Media flag (0FFh = mediaskift)
	lsn             db ?		; +0x06 Login sequence number (0 = ej logget)
	pad_07          db ?		; +0x07
	dpb             dw ?		; +0x08 Pointer til DPB
	csv             dw ?		; +0x0A Checksum-vektor pointer
	alv             dw ?		; +0x0C Allokeringsvektor pointer
	dirbcb          dw ?		; +0x0E Directory BCB-kæde
	dtabcb          dw ?		; +0x10 Data BCB-kæde
	hash_or_mdisk   dw ?		; +0x12 Hash-tabel / M-disk segmentbase
DPH ENDS

; =============================================================================
; Digital Research CCP/M-86 Console Control Block (DRI_CCB_T) — 44 bytes
; Matcher DRI_CCB-makroen i header.asm
; Reference: DRI kernel VCCB.DEF
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/VCCB.DEF
; =============================================================================
DRI_CCB_T STRUCT 1
	c_owner         dw ?		; +0x00 Ejer-PD (0 = fri)
	pad_02          db 6 dup (?)	; +0x02
	c_mimic         db ?		; +0x08 Mimic list device
	c_msource       db ?		; +0x09 Mimic source
	pad_0a          db ?		; +0x0A
	c_con_idx       db ?		; +0x0B Konsolnummer (RC759)
	pad_0c          dw ?		; +0x0C
	c_state         dw ?		; +0x0E Konsoltilstand (csm_* bitmaske)
	c_maxbufsiz     dw ?		; +0x10 Max bufferstørrelse
	pad_12          db 12h dup (?)	; +0x12..+0x23
	c_ext_24        db ?		; +0x24 RC759 udvidet statusbyte
	pad_25          db 3 dup (?)	; +0x25..+0x27
	c_next          dw ?		; +0x28 Næste CCB i kæde
	pad_2a          dw ?		; +0x2A
DRI_CCB_T ENDS

; =============================================================================
; 80186 DMA-deskriptor (12 bytes)
; Reference: Intel 80186/80188 Hardware Reference Manual (DMA Control Block)
;   http://www.bitsavers.org/components/intel/80186/270788-001_80186_80188_80C186_80C188_Hardware_Reference_Manual_1990.pdf
; =============================================================================
DMA_DESC STRUCT 1
	src_lo          dw ?		; +0x00 Kilde 20-bit adresse (lav 16 bit)
	src_hi          dw ?		; +0x02 Kilde 20-bit adresse (høj 4 bit)
	dst_lo          dw ?		; +0x04 Destination 20-bit adresse (lav 16 bit)
	dst_hi          dw ?		; +0x06 Destination 20-bit adresse (høj 4 bit)
	count           dw ?		; +0x08 Overførselsantal
	ctrl            dw ?		; +0x0A DMA kontrolord
DMA_DESC ENDS

; =============================================================================
; NMI / INT 3 Crash Register-dump (30 bytes i disk.asm)
; =============================================================================
NMI_REG_DUMP STRUCT 1
	ax_reg          dw ?		; +0x00 AX
	dx_reg          dw ?		; +0x02 DX
	cx_reg          dw ?		; +0x04 CX
	bx_reg          dw ?		; +0x06 BX
	bp_reg          dw ?		; +0x08 BP
	si_reg          dw ?		; +0x0A SI
	di_reg          dw ?		; +0x0C DI
	sp_reg          dw ?		; +0x0E SP
	cs_reg          dw ?		; +0x10 CS
	ds_reg          dw ?		; +0x12 DS
	ss_reg          dw ?		; +0x14 SS
	es_reg          dw ?		; +0x16 ES
	ip_reg          dw ?		; +0x18 IP
	flags_reg       dw ?		; +0x1A FLAGS
	err_code        dw ?		; +0x1C Fejlkode
NMI_REG_DUMP ENDS

; =============================================================================
; Digital Research CCP/M-86 Memory Descriptor (MEM_DESC) — 6 bytes (SYSDAT mdul)
; Reference: DRI kernel MEM.DEF
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/MEM.DEF#L8
; =============================================================================
MEM_DESC STRUCT 1
	link            dw ?		; +0x00 Næste post i kæde (0 = slut)
	start_seg       dw ?		; +0x02 Start-segment (paragraffer) / MS ms_start
	len_paras       dw ?		; +0x04 Længde (paragraffer) / MS ms_length
	m_plist         dw ?		; +0x06 MAU process list / MS ms_flags
	ms_mau          dw ?		; +0x08 MS -> MAU deskriptor i mal
MEM_DESC ENDS

; v3.1 Printer-deskriptor (11 bytes for parallelle, 6 bytes for seriel)
PRN_DESC STRUCT 1
	out_fn          dw ?		; +0x00 Output-handler
	abort_timer     db ?		; +0x02 10 s fejlundertrykkelses-nedtæller
	status_fn       dw ?		; +0x03 Status-handler
	port_data       dw ?		; +0x05 Dataport (kun parallel; aux_dev byte for seriel)
	port_ctrl       dw ?		; +0x07 Kontrolport (kun parallel)
	rtm_flag_num    dw ?		; +0x09 RTM ACK-flag (000Ch lokal / 0019h DPC)
PRN_DESC ENDS

; =============================================================================
; Digital Research CCP/M-86 Buffer Control Block Header & Post (BCB_HDR / BCB)
; Reference: DRI BDOS FILE1.BDO (get_bcb / BCB-kæde)
;   https://github.com/ravn/rc7xx-work/blob/main/tasks/rc75x-ccpm/dri/src/FILE1.BDO#L863
; =============================================================================
BCB_HDR STRUCT 1
	first           dw ?		; +0x00 Pointer til første BCB
	count           db ?		; +0x02 Antal allokerede BCB-poster
BCB_HDR ENDS

BCB STRUCT 1
	drv             db ?		; +0x00 Drevnummer (0xFF = fri)
	pad_01          db 9 dup (?)	; +0x01..+0x09
	buf_seg         dw ?		; +0x0A Sektorbuffer-segment
	link            dw ?		; +0x0C Næste BCB i kæde (0 = slut)
	pad_0e          dw ?		; +0x0E
BCB ENDS

; =============================================================================
; INT 28h fn 24 (iSBX Init) Parameterblok
; Reference: Piccoline Programmer's Guide v2, App. A Function 24 (p. 201)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=201
; =============================================================================
ISBX_INIT_CH_B STRUCT 1
	wr1_reg         db ?		; +0x0A WR1 register-nr (1)
	wr1_val         db ?		; +0x0B WR1 værdi (chan_b_wr1)
	wr3_reg         db ?		; +0x0C WR3 register-nr (3)
	wr3_val         db ?		; +0x0D WR3 værdi (chan_b_char_bits)
ISBX_INIT_CH_B ENDS

ISBX_INIT_CH_A STRUCT 1
	wr2_reg         db ?		; +0x0A WR2 register-nr (2)
	wr2_val         db ?		; +0x0B WR2 værdi (40h)
	wr1_reg         db ?		; +0x0C WR1 register-nr (1)
	wr1_val         db ?		; +0x0D WR1 værdi (chan_a_wr1)
	wr3_reg         db ?		; +0x0E WR3 register-nr (3)
	wr3_val         db ?		; +0x0F WR3 værdi (char_bits)
ISBX_INIT_CH_A ENDS

ISBX_INIT_PARM STRUCT 1
	chan_cfg        db ?		; +0x00 Kanalnummer (0=kanal B, 1=kanal A / iSBX351)
	baud_mode       db ?		; +0x01 Baud-tilstand (0 for kanal B; isbx_baud_mode & 0Fh)
	xon_xoff        db ?		; +0x02 XON/XOFF-tilstand
	rx_baud         db ?		; +0x03 RX baudrate-indeks (øvre 4 bits)
	tx_baud         db ?		; +0x04 TX baudrate-indeks (nedre 4 bits / kopi)
	reg_count       db ?		; +0x05 Antal (WR-reg, val)-par efterfølgende ved +0x06
	wr4_reg         db ?		; +0x06 Par 0: WR4 register-nr (4)
	wr4_val         db ?		; +0x07 Par 0: WR4 værdi (stop_parity)
	wr5_reg         db ?		; +0x08 Par 1: WR5 register-nr (5)
	wr5_val         db ?		; +0x09 Par 1: WR5 værdi (rts_initial)
	UNION
		ch_b    ISBX_INIT_CH_B <>
		ch_a    ISBX_INIT_CH_A <>
	ENDS
ISBX_INIT_PARM ENDS
IF (SIZEOF ISBX_INIT_PARM) NE 16
	.ERR <ISBX_INIT_PARM size mismatch (expected 16)>
ENDIF
