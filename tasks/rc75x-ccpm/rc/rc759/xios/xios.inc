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
; Parametre for XIOS1 og XIOS4
; =============================================================================
ZORDER_LIST_SIZE EQU (1 SHL NUM_VIR_CONS)	; 2^N kombinationer (2 i XIOS1, 16 i XIOS4)
CON_STATE_BUF_SIZE EQU 01C8h		; 456 bytes pr. konsol-tilstandsbuffer
CLIP_MAP_SIZE EQU (80 * 24)		; 0x0780 = 1920 bytes (80x24 klippekort i XIOS4)
DRI_CCB_SIZE EQU 2Ch			; 44 bytes pr. DRI CCB-post i SYSDAT

IF NUM_VIR_CONS EQ 4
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
AUTOCONF_MAIN_MEM_SIZE equ 00h		; Dword: Primær RAM-størrelse i bytes (main memory size)
AUTOCONF_TOTAL_MEM_SIZE equ 04h		; Dword: Total RAM i bytes inkl. CRT pixel/VRAM hukommelse
AUTOCONF_CRT_BUF_OFFSET equ 08h		; Word: Offset for CRT hardware display buffer (reserveret i manual)
AUTOCONF_CRT_BUF_SEG equ 0Ah		; Word: Segment for CRT hardware display buffer (reserveret i manual)
AUTOCONF_RTC_PRESENT equ 0Ch		; Byte: 0xFF hvis RTC 1-sekunds kilde er installeret, ellers 0
AUTOCONF_LAN_INSTALLED equ 0Dh		; Byte: 0xFF hvis Lokalnet (LAN) controller er installeret, ellers 0
AUTOCONF_ISBX_INSTALLED equ 0Eh		; Byte: 0xFF hvis iSBX modul er installeret, ellers 0
AUTOCONF_DPA_INSTALLED equ 0Fh		; Byte: 0xFF hvis Disk/Printer Adaptor (DPA/DPC) er installeret, ellers 0
AUTOCONF_RESERVED_16 equ 10h		; Word: Reserveret
AUTOCONF_MONITOR_TYPE equ 12h		; Byte: Monitortype (0=15.6kHz farve, 1=15.6kHz mono, 2=22kHz farve, 3=22kHz mono)
AUTOCONF_DISPLAY_MODE equ 12h		; Byte: Alias for monitor type (bit 0: 0=farve, 1=monokrom)
AUTOCONF_NUM_FLOPPIES equ 13h		; Byte: Antal tilkoblede floppydrev (0..4)
AUTOCONF_RESERVED_20 equ 14h		; Word: Reserveret
AUTOCONF_KBD_NATIONALITY equ 16h	; Byte: Tastatur nationalitetskode / dip switch (0..15)
AUTOCONF_SYS_TYPE equ 17h		; Byte: Systemtype
AUTOCONF_SYS_RC759 equ 50h		; Systemtype: RC759 Piccoline (basis, bit 5 = variant-flag)
AUTOCONF_SYS_VARIANT equ 20h		; Bit 5: systemtype-variantflag (nulstilles før sammenligning)

; =============================================================================
; Piccoline Non-Volatile Memory (NVRAM) Layout (INT 28h Func 3 / xios_nvram_table)
; Reference: Piccoline Programmer's Guide v2, §3.2 (p. 16-19)
;   https://rc700.dk/files/documentation/PICCOLINE_Programmers_Guide_v2.pdf#page=26
; 256x4 bit batteribackup CMOS RAM. Konfigureres af KONFIG/OKONFIG / KDEF.SYS.
; =============================================================================
NVM_CHECKSUM equ 00h			; Byte 0: Checksum over NVRAM indhold
NVM_TYPE_NUM equ 01h			; Byte 1-2: Maskinens typenummer
NVM_SERIAL_NUM equ 05h			; Byte 5-6: Serienummer
NVM_ISBX_BAUD_MODE equ 0Dh		; Byte 13: iSBX351/V24 baudrate (high nibble) og kanal-funktion (low)
NVM_STOP_PARITY equ 0Eh			; Byte 14: Stopbits og paritet for seriel port
NVM_RTS_INITIAL equ 0Fh			; Byte 15: Initial værdi for RTS linie
NVM_CHAR_BITS equ 11h			; Byte 17: Databits pr. tegn (bits 6-7: 0=5, 1=6, 2=7, 3=8)
NVM_SCROLL_MODE equ 12h			; Byte 18: High nibble = CRT scroll mode (0=jump, 1=soft scroll)
NVM_CURSOR_REPR equ 13h			; Byte 19: High nibble = cursor højde (1..10), low = blink (0=fast, 1=blink)
NVM_FLOPPY_TIMEOUT equ 14h		; Byte 20: Inaktive sekunder før floppy motor stopper / release (min. 2)
NVM_DEFAULT_FG_COLOR equ 16h		; Byte 22: Standard forgrundsfarve (bit 0=blå, 1=gul, 2=rød, 3=intensitet)
NVM_LAST_POWER_MONTH equ 17h		; Byte 23: Sidste tænding: Måned (BCD 0x01..0x12)
NVM_CURRENT_YEAR equ 18h		; Byte 24: Nuværende år (BCD 0x78..0x99, f.eks. 0x84 = 1984)
NVM_BOOT_DEVICE equ 19h			; Byte 25: Boot-enhed ('A', 'B', 'N'=Netværk, 'P'=PROM)
NVM_DISK_BUFFERS equ 1Ah		; Byte 26: Antal diskbuffere allokeret (0..255)
NVM_MDISK_SIZE equ 1Bh			; Byte 27: M-disk (RAM-disk) størrelse (0=0KB, 1=64KB, 2=128KB, 3=192KB, 4=256KB)
NVM_PRINTER_TYPE equ 1Ch		; Byte 28: Printertype (0=filtrér uprintbare, 1=transparent 8-bit)

; =============================================================================
; Digital Research CCP/M-86 Process Descriptor (PD) Offsets
; Reference: DRI xios.a86 p. 7 (CCP/M Formats — Process Descriptor Format)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86)
; =============================================================================
PD_FLAG equ 06h				; Process status flags      (p_flag)
PD_NAME equ 08h				; Process name (8 ASCII)    (p_name)
PD_UDA equ 10h				; User Data Area segment    (p_uda)
PD_CNS equ 20h				; Default console index     (p_cons)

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
CCB_EXTRA_LINE equ 34h			; rw 1: Extra display line used when scrolling
CCB_CON_IDX equ 34h			; rb 1: Virtual console number (0..3)
CCB_ACTIVE equ 35h			; rb 1: Internal XIOS semaphore / active flag
CCB_WIN_LEFT equ 36h			; rb 1: Left column of window
CCB_WIN_RIGHT equ 37h			; rb 1: Right column of window (adjacent to CCB_WIN_LEFT)
CCB_WIN_TOP equ 38h			; rb 1: Top row of window
CCB_WIN_BOTTOM equ 39h			; rb 1: Bottom row of window (adjacent to CCB_WIN_TOP)
CCB_LAST_TOP_LEFT equ 3Ah		; rw 1: Last top-left corner
CCB_LAST_BOT_RIGHT equ 3Ch		; rw 1: Last bottom-right corner
CCB_ROWS equ 42h			; rb 1: Actual number of rows (f.eks. 24)
CCB_COLS equ 44h			; rb 1: Actual number of columns (f.eks. 80)
CCB_SCROLL_BOTTOM equ 48h		; Window scroll bottom row limit
CCB_MASK equ 4Bh			; Console bitmask (1 << con_index)
CCB_TRACKING_MODE equ 4Ch		; Window cursor tracking mode (0=fixed, non-zero=tracking)
CCB_WRAP_COL equ 4Dh			; Window wrap-around column (WW_WRAP_COLUMN)
CCB_ESC_HANDLER equ 5Eh			; Escape sequence dispatch vector
CCB_LINE_TABLE equ 62h			; Line display table pointer
CCB_COL equ 64h				; Current cursor column (0-based)
CCB_ROW equ 66h				; Current cursor row (0-based)
CCB_ATTR equ 6Ah			; Cursor / display attribute byte
CCB_ATTR_UNDERLINE equ 01h		; Bit 0: Understregning (ESC g / ESC h)
CCB_ATTR_ALT_CHARSET equ 02h		; Bit 1: Alternativt tegnsæt (ESC P / ESC Q)
CCB_ATTR_BLINK equ 04h			; Bit 2: Blinkende tekst (ESC s / ESC t)
CCB_ATTR_COLOR_MASK equ 0F8h		; Bits 3-7: Farvepalet-indeks (indeks = attr >> 3)
CCB_FLAGS equ 6Bh			; Console control & mode flags
CCB_DISP_MODE equ 70h			; Display-tilstand byte
CCB_DISP_TEXT equ 0Dh			; CCB_DISP_MODE: tekst-tilstand (normal)
CCB_DISP_GFX equ 0Ch			; CCB_DISP_MODE: grafik/vindue-tilstand
CCB_SCROLL_MODE equ 71h			; Console scroll / line mode
CCB_CURSOR_LINES equ 72h		; Cursor start scanline (word 0x72 = start/end scanlines)
CCB_CURSOR_HEIGHT equ 73h		; Cursor end scanline / height
CCB_BLINK_FLAG equ 74h			; Cursor blink / 82730 MPTR40 source (duty_cyc/char_blink)
CCB_SCAN_CTRL equ 75h			; 82730 MPTR44 source byte (abs_line_count/underline/invisible)
CCB_LINK equ 5Ah			; CCB-kæde link-pointer (+0x5A-0x5B, 0xFFFF = kæde-afslutning)
CCB_DRI_CCB_SYSDAT equ 5Ch		; SYSDAT-offset til konsolens DRI CCB (0x0D49, 0x0D75…)
CCB_VIDEO_MODE equ 7Fh			; Background color / video mode
CCB_CHAR_ATTR equ 80h			; Character attribute byte
CCB_BLANK_TIMEOUT equ 83h		; Screen blanking timeout in minutes (0=disabled, 1..15 min)
CCB_MAX_COL equ 60h			; Maksimal kolonne (f.eks. 79 i 80-kolonnetilstand)
CCB_SAVED_COL equ 68h			; Gemt cursorposition ved ESC j / ESC k
CCB_SAVED_FLAGS equ 6Dh			; Gemte konsolflag ved ESC 2 / ESC 3
CCB_SAVED_ATTR equ 6Fh			; Gemt tegnattribut ved ESC 2 / ESC 3
CCB_FKEY_TABLE equ 76h			; Funktionstast-tabel (pointer til fkey-definitioner)
CCB_ESC_PARAM_CNT equ 7Ah		; ESC-sekvens resterende parameter-tæller (nedtæller til 0)
CCB_ESC_PARAM_FN equ 7Bh		; Escape-sekvens parameter handler/funktion
CCB_SCROLL_PIXEL equ 7Ch		; Pixel-scroll-offset for blød rulning (adderes/subtraheres med 4)
CCB_ESC_PARAM_BUF equ 7Dh		; Escape-sekvens parameter-buffer
CCB_PALETTE_SIZE equ 81h		; Antal aktive palet-indgange (word, initialiseret til 2, max 16)
CCB_PALETTE equ 84h			; Farvepalet / attribut-tabel for konsol
CCB_SIZEOF equ 94h			; Samlet størrelse af XIOS CCB-struktur i bytes

; =============================================================================
; Digital Research CCP/M-86 SYSDAT Structure Offsets
; Reference: DRI xios.a86 p. 6 (CCP/M Formats — SYSDAT Format)
;   http://www.cpm.z80.de/download/ccpmv31.zip  (xios/xios.a86, kern/sysdat.a86)
; =============================================================================
SYSDAT_TOD_DAY equ 7Eh			; Word: Antal dage siden 1/1/1978 (CP/M-86 epoch)
SYSDAT_TOD_HR equ 80h			; Byte: Timer (00-23 BCD)
SYSDAT_TOD_MIN equ 81h			; Byte: Minutter (00-59 BCD)
SYSDAT_TOD_SEC equ 82h			; Byte: Sekunder (00-59 BCD)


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
	db 0Ah				; +0x71 CCB_SCROLL_MODE: scroll mode 10
	db 00h				; +0x72 CCB_CURSOR_LINES: cursor start = scanline 0
	db 01h				; +0x73 CCB_CURSOR_HEIGHT: cursor højde = 1 scanline
	db 0F8h				; +0x74 CCB_BLINK_FLAG: blink aktiveret
	dw p5
	db 9 dup (0)			; +0x77 CCB_VIDEO_MODE/CCB_ESC_PARAM_FN/CCB_ESC_PARAM_BUF (nul ved init)
	db 02h, 00h, 0Fh		; +0x80 CCB_CHAR_ATTR=0x02 (alt.tegnsæt), +0x81=0, +0x82 skærmblanknings-timeout=15 min
	db 16 dup (0)			; +0x83 CCB_BLANK_TIMEOUT..CCB_PALETTE+n (nul ved init)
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

