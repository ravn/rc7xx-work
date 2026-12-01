;=============================================================================
; BOOTPROM.ASM -- RC759 Piccoline Boot PROM v2.1 (32 KB)
; Assembler: DR ASM86 v1.1 (CP/M-86)
;
; Master-fil der inkluderer alle 6 kildefils-moduler i korrekt raekkefoelge.
; ASM86 er en absolut assembler -- den producerer en flad H86-fil.
; Resultatet er byte-eksakt identisk med PROM CRC32 3a777d56.
;
; Moduler:
;   display_init.asm  DSEG 0000h    158 B  ROM-signatur, i82730 blokke
;   fontdata.asm      DSEG 009Eh   8388 B  50/60 Hz skærmfonte
;   tables.asm        DSEG 2162h   5854 B  Tabeller, strenge, IVT-prototype
;   code.asm          CSEG 3840h  18248 B  Primær kode (FB84:0000h-)
;   reset_stub.asm    CSEG 7F80h    104 B  80186 reset-entry (FFF8:0008h)
;   reset_vector.asm  CSEG 7FF0h     16 B  CPU-reset + 82730 SCP
;
; Bemærk: ASM86-syntax 'INCLUDE' (ikke '%include' som NASM).
; CP/M 8.3 filnavne bruges; asm86_run.py haandterer CRLF og 8.3-mapping.
;=============================================================================

; 8.3-navne (cpm83-regler: kun A-Z0-9, maks 8+3 tegn)
INCLUDE displayi.asm
INCLUDE fontdata.asm
INCLUDE tables.asm
INCLUDE code.asm
INCLUDE resetstu.asm
INCLUDE resetvec.asm

        END
