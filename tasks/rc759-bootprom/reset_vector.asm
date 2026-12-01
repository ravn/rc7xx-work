;=============================================================================
; RESET_VECTOR.ASM -- RC759 Piccoline CPU-reset + 82730 SCP
; Assembler: DR ASM86 v1.1 (CP/M-86)
;
; Daekning: FFFF:0000h (7FF0h-7FFFh, 16 bytes)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;=============================================================================

        CSEG    07FF0h
        ORG     07FF0h

; Fysisk adresse 0xFFFF0 (CPU opstartsadresse efter hardware RESET)
; ============================================================================

reset_vector_ffff_0000:
    CLI  ; [F7FF0: FA]
    DB  0EAh  ; [F7FF1: EA 08 00 F8 FF]
    DW  00008h, 0FFF8h

; ----------------------------------------------------------------------------
; Intel 82730 System Configuration Pointer (SCP)
; Fast placering i toppen af hukommelsen (fysisk 0xFFFF6 - 0xFFFFFh).
; Intel 82730 Text Coprocessor læser denne blok ved RESET / initial Channel
; Attention (CA-puls på port 0240h) for at bestemme busbredde og finde IBP/SCB.
; ----------------------------------------------------------------------------
i82730_system_configuration_pointer DB  001h  ; [0006: 01] SYSBUS: 16-bit system bus mode (bit 0 = 1)
    DB  0FFh, 000h, 000h, 000h, 000h  ; [0007: FF 00 00 00 00] Reserveret / padding
    DW  06000h  ; [000C: 00 60] IBP base address lav word
    DW  0000Dh  ; [000E: 0D 00] IBP base address høj word -> fysisk 0D6000h (D000:6000h)

        END

        END
