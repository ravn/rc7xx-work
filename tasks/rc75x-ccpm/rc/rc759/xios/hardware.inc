; =============================================================================
; RC759 Piccoline — Hardware I/O Ports and System Definitions
; References:
;   - PICCOLINE Programmer's Guide v2 (Appendix B & C)
;   - Intel 80186 / 8259A / 8255A / 82730 / WD2797 Datasheets
; =============================================================================

IFNDEF _HARDWARE_INC_
_HARDWARE_INC_ EQU 1

; -----------------------------------------------------------------------------
; Interrupt Vector Table (IVT) byte-offsets (= interrupt_number × 4)
; Piccoline RC759 interrupt-tildelinger:
IVT_NMI                 equ 08h		; INT 0x02: NMI → xios_nmi_handler
IVT_INT3                equ 0Ch		; INT 0x03: Breakpoint → xios_int3_handler
IVT_IRQ2                equ 28h		; INT 0x0A: IRQ2 (FDC INT10) → fdc_int10_handler
IVT_IRQ3                equ 2Ch		; INT 0x0B: IRQ3 (FDC INT11) → fdc_int11_handler
IVT_IRQ5                equ 34h		; INT 0x0D: IRQ5 (SIO serial) → xios_serial_isr
IVT_IRQ7                equ 3Ch		; INT 0x0F: IRQ7 (timer/clock) → xios_timer_isr
IVT_INT25               equ 94h		; INT 0x25: Netværksdriver-vektor (8087 FPU / LAN)
IVT_INT31               equ 0C4h	; INT 0x31: 8087 FPU-fejlvektor
IVT_INT20               equ 80h		; INT 0x20: FDC overførsels-ISR → fdc_transfer_isr
IVT_INT22               equ 88h		; INT 0x22: CRT-ISR → xios_crt_isr
IVT_INT23               equ 8Ch		; INT 0x23: Tick-ISR → xios_tick_isr

; Master Interrupt Controller (Intel 8259A PIC)
; -----------------------------------------------------------------------------
PORT_PIC_CMD            equ 0000h	; ICW1, OCW2 (EOI), OCW3
PORT_PIC_IMR            equ 0002h	; ICW2-4, OCW1 (Interrupt Mask Register)

; -----------------------------------------------------------------------------
; Keyboard Interface
; -----------------------------------------------------------------------------
PORT_KBD_DATA           equ 0020h	; Read keyboard scancode / ASCII

; -----------------------------------------------------------------------------
; Sound Generator (TI SN76494 / SN76489A)
; -----------------------------------------------------------------------------
PORT_SOUND              equ 0056h	; Sound frequency & attenuation write

; -----------------------------------------------------------------------------
; Real Time Clock (MM58167A)
; -----------------------------------------------------------------------------
PORT_RTC_DATA           equ 005Ah	; RTC data write
PORT_RTC_ADDR           equ 005Ch	; RTC address write / data read

; MM58167A Internal Register Map (0x00 - 0x1F)
RTC_REG_MSEC_1_10       equ 00h		; Milliseconds (1/1000 & 1/100 sec, BCD)
RTC_REG_MSEC_100        equ 01h		; Milliseconds (1/10 & tenths sec, BCD)
RTC_REG_SEC             equ 02h		; Seconds (00-59, BCD)
RTC_REG_MIN             equ 03h		; Minutes (00-59, BCD)
RTC_REG_HOUR            equ 04h		; Hours (00-23, BCD)
RTC_REG_DAY_OF_WEEK     equ 05h		; Day of week (1-7)
RTC_REG_DAY             equ 06h		; Day of month (01-31, BCD)
RTC_REG_MONTH           equ 07h		; Month (01-12, BCD)
; MM58167A Latch/compare registers (0x08-0x0F) — spejl af 0x00-0x07, kan læses og skrives frit
; Reference: RC759 CPU Reference Manual s.24: "the clock contains a latch chain of same length
;   and format as the counter. Both the latch and the counter may be read and loaded at any time."
RTC_REG_LATCH_BASE      equ 08h		; Latch-registers 0x08..0x0F (spejler tæller 0x00..0x07)
RTC_REG_LATCH_MSEC_1_10 equ 08h		; Latch: Millisekunder (1/1000 & 1/100 sek)
RTC_REG_LATCH_MSEC_100  equ 09h		; Latch: Millisekunder (1/10 sek)
RTC_REG_LATCH_SEC       equ 0Ah		; Latch: Sekunder
RTC_REG_LATCH_MIN       equ 0Bh		; Latch: Minutter
RTC_REG_LATCH_HOUR      equ 0Ch		; Latch: Timer
RTC_REG_LATCH_DOW       equ 0Dh		; Latch: Ugedag
RTC_REG_LATCH_DAY       equ 0Eh		; Latch: Dag i måneden
RTC_REG_LATCH_MONTH     equ 0Fh		; Latch: Måned (bit 7 = skudårs-flag i tæller-reg 0x07)
; MM58167A Control registers (A4=1, adresser 0x10-0x17)
; Reference: RC759 CPU Board Reference Manual (RCSL-99-0-00825) §5, s.22-27
RTC_REG_STATUS          equ 10h		; alias: Interrupt Status (R) — bevaret for kompatibilitet
RTC_REG_INT_STATUS      equ 10h		; Interrupt Status (R): hvilke hændelser er pending
RTC_REG_CTL             equ 11h		; Interrupt Control (W): aktivér interrupt-kilder (D0-D7)
					;   D0=rollover, D1=1/10s, D2=sek, D3=min, D4=time
					;   D5=ugedag, D6=dag, D7=måned
RTC_REG_CRESET          equ 12h		; Counter Reset (W): nulstil tæller(e) via bit-maske D0-D7
RTC_REG_LRESET          equ 13h		; Latch Reset (W): nulstil latch(er) via bit-maske D0-D7
RTC_REG_STATUS_BIT      equ 14h		; Status bit (R): D0=1 hvis tæller ændret under læsning (gates D0)
RTC_REG_GO              equ 15h		; GO Command (W): nulstil sekund+brøkdel-tæller præcist
RTC_REG_STANDBY_INT     equ 16h		; Standby Interrupt (W): D0=1 aktivér standby-interrupt
RTC_REG_TEST            equ 17h		; Test mode (kun fabriksbrug)

; RC759 RTC I/O protokol (RC759 CPU Ref. Manual s.22-23):
;   Bit 7:5 af PORT_RTC_ADDR styrer operationstype:
;     Læsning:  bit7=1, bit6=0, bit5=0/1/0 (sæt adresse / aktiver read-puls / fjern read-puls)
;     Skrivning: bit7=0, bit6=0/1/0, bit5=0 (sæt adresse / aktiver write-puls / fjern write-puls)
;   Bits 4:0 = register-adresse (A4:A0, 0x00-0x1F)
;
;   Læse-sekvens (rtc_read_reg):
;     1. OUT PORT_RTC_ADDR, (0x80 | reg)       ; bit 7=1, read-mode, sæt adresse
;     2. OUT PORT_RTC_ADDR, (0xA0 | reg)       ; bit 7=1, bit 5=1 → read-puls ON
;     3. vent 1μs (4× NOP @ 8MHz)
;     4. IN al, PORT_RTC_ADDR                  ; læs data
;     5. OUT PORT_RTC_ADDR, (0x80 | reg)       ; bit 5=0 → read-puls OFF
;
;   Skrive-sekvens (rtc_write_reg):
;     1. OUT PORT_RTC_ADDR, (reg & 0x1F)       ; bit 7=0, write-mode, sæt adresse
;     2. OUT PORT_RTC_DATA, data               ; data-byte til 0x5A
;     3. OUT PORT_RTC_ADDR, (0x40 | reg)       ; bit 6=1 → write-puls ON
;     4. vent 1μs (4× NOP @ 8MHz)
;     5. OUT PORT_RTC_ADDR, (reg & 0x1F)       ; bit 6=0 → write-puls OFF
RTC_ADDR_READ_MODE      equ 80h		; Bit 7 af PORT_RTC_ADDR: 1 = læse-mode (sættes ved alle read-trin)
RTC_ADDR_RPULSE         equ 20h		; Bit 5 af PORT_RTC_ADDR: 1 = aktivér internal read-puls
RTC_ADDR_WPULSE         equ 40h		; Bit 6 af PORT_RTC_ADDR: 1 = aktivér internal write-puls
RTC_ADDR_REG_MASK       equ 1Fh		; Bits 4:0 af PORT_RTC_ADDR: register-adresse (A4:A0)

; -----------------------------------------------------------------------------
; Intel 82730 Text Coprocessor (CRT)
; -----------------------------------------------------------------------------
PORT_CRT_CTRL           equ 0060h	; CRT control write
PORT_PALETTE_BASE       equ 0180h	; 16 IRGB farvepalet-indgange, 2 på hinanden flg. ligetal-adresser pr. indgang (0x180-0x1BE)
PORT_CRT_RESET          equ 0230h	; Intel 82730 System Reset (IRST)
PORT_CRT_CA             equ 0240h	; Intel 82730 Channel Attention (CA)

; -----------------------------------------------------------------------------
; Programmable Peripheral Interface (Intel 8255A PPI)
; -----------------------------------------------------------------------------
PORT_PPI_PORTA          equ 0070h	; Port A: Cassette in, RAM ident, iSBX status
PORT_PPI_PORTB          equ 0072h	; Port B: Monitor type, sound ready, net ident
PORT_PPI_PORTC          equ 0074h	; Port C: Keyboard en, GFX, NVM bank, motor
PORT_PPI_CTRL           equ 0076h	; PPI Control word register
PPI_CTRL_INIT           equ 92h		; Initial mode: Port A=in, Port B=in, Port C low=out, high=out

; PPI Port A bit masks (IOBASE+0x70, input)
PPI_PORTA_CAS_DATA      equ 01h		; Bit 0: CASSETTE DATA IN (seriel data fra bånd)
PPI_PORTA_MPST          equ 02h		; Bit 1: /MPST — 0 hvis iSBX modul installeret
PPI_PORTA_OPT0          equ 04h		; Bit 2: OPTION0 — iSBX-specifik statussignal
PPI_PORTA_OPT1          equ 08h		; Bit 3: OPTION1 — iSBX-specifik statussignal
PPI_PORTA_nMEMID0       equ 10h		; Bit 4: /MEM IDENT0 — RAM-konfiguration (se tabel)
PPI_PORTA_nMEMID1       equ 20h		; Bit 5: /MEM IDENT1 — RAM-konfiguration
PPI_PORTA_nDPC          equ 40h		; Bit 6: /DPC CONNECT — 0 hvis ekstern diskette/printer boks

; PPI Port B bit masks (IOBASE+0x72, input)
; Ref.: RC759 CPU Reference Manual s.45 (Port B diagram, bits 7-0)
PPI_PORTB_22KHZ         equ 02h		; Bit 1: 22KHZ — 1 hvis skærm kører 22kHz linjefrekvens
PPI_PORTB_MONO          equ 04h		; Bit 2: MONOCHROME — 1 hvis monokrom skærm tilsluttet
PPI_PORTB_nSOGE         equ 08h		; Bit 3: /SOGE — 0 hvis lydgenerator er til stede
PPI_PORTB_nRTC_SEC      equ 10h		; Bit 4: /RTC SEC SOURCE — 0 hvis RCA CDP1879 bruges som RTC
PPI_PORTB_nNETID        equ 20h		; Bit 5: /NET IDENT — 0 hvis MICRONET controller er monteret
					; Bit 6-7: ikke brugt
; PPI Port C bit masks
PPI_PORTC_CAS_EN        equ 01h		; Bit 0: Enable cassette interface
PPI_PORTC_CAS_MOTOR_OFF equ 02h		; Bit 1: Cassette motor off (1=off, 0=on)
PPI_PORTC_DRQ_MASK      equ 0Ch		; Bit 2-3: DMA request routing mask
PPI_PORTC_NVM_BANK_MASK equ 30h		; Bit 4-5: NVRAM bank select mask
PPI_PORTC_nGRAPHIC      equ 40h		; Bit 6: /GRAPHIC — 0=grafik-tilstand, 1=alfanumerisk (aktiv-lav)
PPI_PORTC_KBD_EN        equ 80h		; Bit 7: Keyboard receive enable

; -----------------------------------------------------------------------------
; Non-Volatile RAM (256x4 CMOS RAM, 4 banks of 64 nibbles)
; -----------------------------------------------------------------------------
PORT_NVRAM_BASE         equ 0080h	; Even I/O addresses 0x80 - 0xFE

; -----------------------------------------------------------------------------
; Local Centronics Parallel Printer Interface
; -----------------------------------------------------------------------------
PORT_PRN_DATA           equ 0250h	; Centronics 8-bit printer data
PORT_PRN_CTRL           equ 0260h	; Centronics control / status

; -----------------------------------------------------------------------------
; Floppy Disk Controller (Western Digital WD2797)
; -----------------------------------------------------------------------------
PORT_FDC_CMD            equ 0280h	; WD2797 Command write / Status read
PORT_FDC_STATUS         equ 0280h	; WD2797 Status read
PORT_FDC_TRACK          equ 0282h	; WD2797 Track register
PORT_FDC_SECTOR         equ 0284h	; WD2797 Sector register
PORT_FDC_DATA           equ 0286h	; WD2797 Data register
PORT_FDC_CTRL           equ 0288h	; Drive/Side/Motor/Clock/Density control

; WD2797 Status Register bit masks (port 0x0280, læses ved statusforespørgsel)
FDC_ST_BUSY             equ 01h		; Bit 0: Kommando aktiv (BUSY)
FDC_ST_INDEX            equ 02h		; Bit 1: Indekspuls registreret (Type I)
FDC_ST_DRQ              equ 02h		; Bit 1: Data Request (Type II/III)
FDC_ST_TRACK0           equ 04h		; Bit 2: Hoved på spor 0 (Type I)
FDC_ST_LOST_DATA        equ 04h		; Bit 2: Datatab / DRQ ikke behandlet (Type II/III)
FDC_ST_CRC_ERR          equ 08h		; Bit 3: CRC-fejl
FDC_ST_SEEK_ERR         equ 10h		; Bit 4: Seek Error (Type I)
FDC_ST_RNF              equ 10h		; Bit 4: Record Not Found (Type II/III)
FDC_ST_HEAD_LOADED      equ 20h		; Bit 5: Hoved indkoblet (Type I)
FDC_ST_WRITE_FAULT      equ 40h		; Bit 6: Skrivefejl / skrivebeskyttet
FDC_ST_NOT_READY        equ 80h		; Bit 7: Drev ikke klar
FDC_ST_ERR_MASK         equ 99h		; Fejlmaske: NOT_READY|SEEK_ERR|CRC_ERR|BUSY

; FDC Control Register (0x0288) bit masks
FDC_CTRL_DRIVE_B        equ 01h		; Bit 0: 0 = Drive A, 1 = Drive B
FDC_CTRL_MOTOR_A        equ 02h		; Bit 1: Motor on for Drive A
FDC_CTRL_MOTOR_B        equ 04h		; Bit 2: Motor on for Drive B
FDC_CTRL_PRECOMP_EN     equ 08h		; Bit 3: Write precompensation enable
FDC_CTRL_PRECOMP_TIME   equ 10h		; Bit 4: Precomp timing (125/250 ns)
FDC_CTRL_nDD            equ 20h		; Bit 5: /DD — 0=dual density (MFM), 1=single density (FM)
FDC_CTRL_CLOCK_2MHZ     equ 40h		; Bit 6: 0 = 1 MHz (5.25"), 1 = 2 MHz (8")
FDC_CTRL_FORCE_READY    equ 80h		; Bit 7: Force Ready signal to WD2797

; WD2797 Command bytes (skrives til PORT_FDC_CMD / 0x0280)
FDC_CMD_RESTORE         equ 0Ch		; Restore (Type I): spor til 0
FDC_CMD_SEEK            equ 1Ch		; Seek (Type I): spor til DR
FDC_CMD_READ_SECT       equ 88h		; Read Sector (Type II): 1000 1000b (side-compare)
FDC_CMD_WRITE_SECT      equ 0A8h	; Write Sector (Type II): 1010 1000b (side-compare)
FDC_CMD_READ_ADDR       equ 0C4h	; Read Address (Type III): 1100 0100b
FDC_CMD_FORCE_INT       equ 0D0h	; Force Interrupt (Type IV): afbryd kommando

; fdc_drive_unit_map enheds-type koder (tabel indekseret af drevnummer)
FDC_UNIT_NONE           equ 00h		; Ingen enhed / drev ikke installeret
FDC_UNIT_FLOPPY         equ 01h		; Standard diskette (5.25" eller 8")
FDC_UNIT_MDISK          equ 0C0h	; M-disk (RAM-disk, drev 0xC=12); sættes ved boot
FDC_UNIT_WDISK          equ 0D0h	; Winchester harddisk (multi-sektor overførsel)

; -----------------------------------------------------------------------------
; DPC (Disk/Printer-Adaptor) Shared Peripheral Control
; -----------------------------------------------------------------------------
PORT_DPC_PRN_DATA       equ 028Ah	; DPC external printer data
PORT_DPC_PRN_CTRL       equ 028Ch	; DPC external printer control/status
PORT_FDC_RESERVE        equ 028Eh	; Floppy reserve (W) / ACK (R)
PORT_FDC_RELEASE        equ 0290h	; Floppy release (W)
PORT_PRN_RESERVE        equ 0292h	; Printer reserve (W) / ACK (R)
PORT_PRN_RELEASE        equ 0294h	; Printer release (W)

; -----------------------------------------------------------------------------
; iSBX Multimodule Expansion Bus
; -----------------------------------------------------------------------------
PORT_ISBX_MCS0_BASE     equ 0300h	; iSBX MCS0 I/O space (0x300 - 0x30E)
PORT_ISBX_MCS0_02       equ 0302h	; iSBX MCS0 register 2 (e.g. 8251 USART)
PORT_ISBX_MCS1_BASE     equ 0310h	; iSBX MCS1 I/O space (0x310 - 0x31E)
PORT_ISBX_MCS1_04       equ 0314h	; iSBX MCS1 register 4 (e.g. 8253 timer)
PORT_ISBX_MCS1_06       equ 0316h	; iSBX MCS1 register 6 (e.g. 8253 timer)
PORT_ISBX_DMA_ACK       equ 0320h	; iSBX DMA Acknowledge
PORT_ISBX_TC            equ 0330h	; iSBX Terminal Count
PORT_MULTI_ISBX_ID0     equ 0332h	; Multi-iSBX modul-ID port 0 (0332h/0334h/0336h, 2 nibbles pr. port)
PORT_MULTI_ISBX_CTRL    equ 0338h	; Multi-iSBX kanalswitch-kontrolport

; Intel 8274 MPSC / Z80 SIO Write Register-numre & WR5-bits (NVRAM-konfigurationsformat)
SIO_WR1                 equ 1		; WR1: Interrupt / DMA-tilstand
SIO_WR2                 equ 2		; WR2: Interrupt-vektor (kanal B) / DMA-mode (kanal A)
SIO_WR3                 equ 3		; WR3: RX kontrol (bits 7:6 = databits/tegn, bit 0 = RxEN)
SIO_WR4                 equ 4		; WR4: Rammeformat (bits 3:2 = stopbits, bits 1:0 = paritet)
SIO_WR5                 equ 5		; WR5: TX kontrol (DTR, Send Break, TxEN, RTS)
SIO_WR5_DTR             equ 80h		; WR5 bit 7: DTR aktiv
SIO_WR5_SBRK            equ 10h		; WR5 bit 4: Send Break
SIO_WR5_TX_EN           equ 08h		; WR5 bit 3: TX enable
SIO_WR5_RTS             equ 02h		; WR5 bit 1: RTS aktiv

; Intel 8253 PIT & 8251A USART på iSBX 351 multimodul
PIT_CW_C2_MODE3         equ 0B6h	; 8253 Control Word: Counter 2 | LSB+MSB | Mode 3 (Square Wave) | Binary
USART8251_MODE_BAUD16X  equ 02h		; 8251A Mode Instruction: asynkron ×16 baudrate-faktor (bits 1:0 = 10b)
USART8251_CMD_TX_EN     equ 01h		; 8251A Command bit 0: TxEN (Transmit Enable)
USART8251_CMD_DTR       equ 02h		; 8251A Command bit 1: DTR
USART8251_CMD_SBRK      equ 08h		; 8251A Command bit 3: Send Break
USART8251_CMD_ERR_RST   equ 10h		; 8251A Command bit 4: Error Reset (PE/OE/FE)
USART8251_CMD_RTS       equ 20h		; 8251A Command bit 5: RTS
USART8251_CMD_IR        equ 40h		; 8251A Command bit 6: Internal Reset (tilbage til Mode-ventetilstand)
USART8251_ST_TXRDY      equ 01h		; 8251A Status bit 0: TxRDY (klar til næste byte)
USART8251_ST_PE         equ 08h		; 8251A Status bit 3: Parity Error
USART8251_ST_OE         equ 10h		; 8251A Status bit 4: Overrun Error
USART8251_ST_FE         equ 20h		; 8251A Status bit 5: Framing Error
USART8251_ST_ERR_MASK   equ 38h		; 8251A Status bits 5:3: samlet fejlmaske (FE|OE|PE)
USART8251_ST_DSR        equ 80h		; 8251A Status bit 7: DSR (Data Set Ready)

; INT 28h fn 68 (Modem Control) fejlkoder (Partner Guide v3, App. A p. 215)
MODEM_ERR_OK            equ 0
MODEM_ERR_NOT_INST      equ 1		; Modem ikke installeret / DPC optaget
MODEM_ERR_NO_TONE       equ 2		; Ingen summetone (ready-tone)
MODEM_ERR_UNSTABLE_TONE equ 3		; Ustabil summetone (< 1,2 s)
MODEM_ERR_DIGIT_EXP     equ 4		; Ciffer forventet
MODEM_ERR_ILLEGAL_KEY   equ 5		; Ugyldigt ciffer i telefonnummer
MODEM_ERR_MODE          equ 6		; Ugyldig modem-mode ('M0'..'M3')
MODEM_ERR_NO_ANS        equ 7		; Ingen svartone (carrier)
MODEM_ERR_UNSTABLE_ANS  equ 8		; Ustabil svartone (< 1,5 s)
MODEM_ERR_SYNTAX        equ 9		; Syntaksfejl i kommandostreng
MODEM_ERR_TIMEOUT       equ 8000h	; Bit 15: timeout udløbet

; -----------------------------------------------------------------------------
; Intel 80186 On-Chip Peripheral Control Block (PCB at 0xFF00 - 0xFFFF)
; -----------------------------------------------------------------------------
PORT_PCB_EOI            equ 0FF22h	; End Of Interrupt register
PCB_EOI_NONSPEC         equ 8000h	; 80186 PCB: Non-specific EOI (bit 15 = kvitter højest prioritet)
PIC_EOI_NONSPEC         equ 20h		; 8259A PIC: Non-specific EOI (OCW2 bit 5)
PORT_PCB_POLL           equ 0FF24h	; Poll register
PORT_PCB_POLLST         equ 0FF26h	; Poll status register
PORT_PCB_IMR            equ 0FF28h	; Interrupt Mask Register
PORT_PCB_PMR            equ 0FF2Ah	; Priority Mask Register
PORT_PCB_ISR            equ 0FF2Ch	; In-Service Register
PORT_PCB_IRR            equ 0FF2Eh	; Interrupt Request Register

PORT_PCB_T0_CNT         equ 0FF50h	; Timer 0 Count register
PORT_PCB_T0_MAXA        equ 0FF52h	; Timer 0 Max Count A
PORT_PCB_T0_MAXB        equ 0FF54h	; Timer 0 Max Count B
PORT_PCB_T0_CON         equ 0FF56h	; Timer 0 Mode / Control register (se PCB_TCR_* nedenfor)

PORT_PCB_T1_CNT         equ 0FF58h	; Timer 1 Count register
PORT_PCB_T1_MAXA        equ 0FF5Ah	; Timer 1 Max Count A
PORT_PCB_T1_MAXB        equ 0FF5Ch	; Timer 1 Max Count B
PORT_PCB_T1_CON         equ 0FF5Eh	; Timer 1 Mode / Control register

PORT_PCB_T2_CNT         equ 0FF60h	; Timer 2 Count register
PORT_PCB_T2_MAXA        equ 0FF62h	; Timer 2 Max Count A
PORT_PCB_T2_CON         equ 0FF66h	; Timer 2 Mode / Control register

; 80186 PCB Timer Control Register bit-definitioner (Timers 0 og 1, Fig. 56 iAPX186 HW Ref. Manual)
; Reference: 270788-001 iAPX 80186/80188 Hardware Reference Manual, s. 6-2
PCB_TCR_EN              equ 8000h	; bit 15: Timer Enable (1=kørende)
PCB_TCR_INH             equ 4000h	; bit 14: Inhibit: 1=skriv til EN er effektivt
PCB_TCR_INT             equ 2000h	; bit 13: Interrupt Enable (1=interrupt ved max count)
PCB_TCR_RIU             equ 1000h	; bit 12: Register In Use (read-only statusbit)
PCB_TCR_MC              equ 0020h	; bit 5:  Max Count: 0=MAXA, 1=MAXA+MAXB alternerende
PCB_TCR_RTG             equ 0010h	; bit 4:  Retrigger enable
PCB_TCR_P               equ 0008h	; bit 3:  Prescale (1=÷4 ekstra)
PCB_TCR_EXT             equ 0004h	; bit 2:  External CLK (1=ekstern tasterpin)
PCB_TCR_ALT             equ 0002h	; bit 1:  Alternate: 0=brug MAXA, 1=brug MAXB
PCB_TCR_CONT            equ 0001h	; bit 0:  Continuous (1=genstart automatisk)
; 0xC013 = PCB_TCR_EN|PCB_TCR_INH|PCB_TCR_RTG|PCB_TCR_ALT|PCB_TCR_CONT
;        = Timer kørende, internt ur (CPU÷4), retriggerable, bruger MAXB, continuous
;        = Bruges til kassettebånd bit-bredde-måling (MAXA=MAXB=0xFFFF)

PORT_PCB_DMA0_SRCLO     equ 0FFC0h	; DMA 0 Source Address (low)
PORT_PCB_DMA0_SRCHI     equ 0FFC2h	; DMA 0 Source Address (high)
PORT_PCB_DMA0_DSTLO     equ 0FFC4h	; DMA 0 Destination Address (low)
PORT_PCB_DMA0_DSTHI     equ 0FFC6h	; DMA 0 Destination Address (high)
PORT_PCB_DMA0_CNT       equ 0FFC8h	; DMA 0 Transfer Count register
PORT_PCB_DMA0_CON       equ 0FFCAh	; DMA 0 Control word register

PORT_PCB_DMA1_SRCLO     equ 0FFD0h	; DMA 1 Source Address (low)
PORT_PCB_DMA1_SRCHI     equ 0FFD2h	; DMA 1 Source Address (high)
PORT_PCB_DMA1_DSTLO     equ 0FFD4h	; DMA 1 Destination Address (low)
PORT_PCB_DMA1_DSTHI     equ 0FFD6h	; DMA 1 Destination Address (high)
PORT_PCB_DMA1_CNT       equ 0FFD8h	; DMA 1 Transfer Count register
PORT_PCB_DMA1_CON       equ 0FFDAh	; DMA 1 Control word register

; -----------------------------------------------------------------------------
; ISO-646-DK (Dansk 7-bit tegnsæt til RC759 Piccoline)
; -----------------------------------------------------------------------------
; Standard tegn-ækvivalenter:
;   æ -> { (0x7B)
;   ø -> | (0x7C)
;   å -> } (0x7D)
;   Æ -> [ (0x5B)
;   Ø -> \ (0x5C)
;   Å -> ] (0x5D)
;
; db_dk konverterer automatisk en UTF-8 streng til 7-bit ISO-646-DK koder:
; Eksempel:
;   db_dk 'Blåbærgrød på Rømø'
; -----------------------------------------------------------------------------
db_dk MACRO str_arg
    LOCAL pos, slen
    slen SIZESTR <str_arg>
    pos = 2
    WHILE pos LT slen
        _dk_ch1 SUBSTR <str_arg>, pos, 1
        IF (pos + 1) LT slen
            _dk_pair SUBSTR <str_arg>, pos, 2
            IFIDN _dk_pair, <æ>
                db 07Bh
                pos = pos + 2
            ELSEIFIDN _dk_pair, <ø>
                db 07Ch
                pos = pos + 2
            ELSEIFIDN _dk_pair, <å>
                db 07Dh
                pos = pos + 2
            ELSEIFIDN _dk_pair, <Æ>
                db 05Bh
                pos = pos + 2
            ELSEIFIDN _dk_pair, <Ø>
                db 05Ch
                pos = pos + 2
            ELSEIFIDN _dk_pair, <Å>
                db 05Dh
                pos = pos + 2
            ELSE
                _dk_stmt CATSTR <db '>, _dk_ch1, <'>
                %_dk_stmt
                pos = pos + 1
            ENDIF
        ELSE
            _dk_stmt CATSTR <db '>, _dk_ch1, <'>
            %_dk_stmt
            pos = pos + 1
        ENDIF
    ENDM
ENDM

; -----------------------------------------------------------------------------
; db_pstr konverterer en UTF-8 streng til en Pascal-streng i 7-bit ISO-646-DK
; med automatisk foranstillet længdebyte:
; Eksempel:
;   db_pstr 'Venter på fælles skriver'  ->  db 24, "Venter p} f{lles skriver"
; -----------------------------------------------------------------------------
db_pstr MACRO str_arg
    LOCAL _pstr_start, _pstr_end
    db (_pstr_end - _pstr_start)
_pstr_start:
    db_dk str_arg
_pstr_end:
ENDM

ENDIF					; _HARDWARE_INC_


