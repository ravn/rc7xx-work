;=============================================================================
; RESET_STUB.ASM -- RC759 Piccoline 80186 reset-entry
; Assembler: DR ASM86 v1.1 (CP/M-86)
;
; Daekning: FFF8:0008h (7F88h-7FEFh, ~104 bytes)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;=============================================================================

        CSEG    07F80h
        ORG     07F88h

; Target for initial far jump from reset vector (FFFF:0000h)
; Konfigurerer 80186 integrerede Peripheral Control Block (PCB) chip-selects
; ============================================================================

reset_entry_fff8_0008:
    CLI  ; [F7F88: FA]
    MOV      SP, 00001h  ; [F7F89: BC 01 00]
    MOV      BP, 09000h  ; [F7F8C: BD 00 90]
    JNC      reset_config_pcb_chips  ; [F7F8F: 73 24]
    OR       BP, 00200h  ; [F7F91: 81 CD 00 02]
reset_check_test_lock:
    MOV      AL, 00001h  ; [F7F95: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F7F97: F0 26 86 07]
    CMP      AL, 00001h  ; [F7F9B: 3C 01]
    JZ       reset_check_test_lock  ; [F7F9D: 74 F6]
    MOV      ES:BYTE PTR 00001h[BX], 00003h  ; [F7F9F: 26 C6 47 01 03]
    MOV      DX, 00240h  ; [F7FA4: BA 40 02]
    OUT      DX, AX  ; [F7FA7: EF]
    MOV      AX, 00000h  ; [F7FA8: B8 00 00]
    MOV      DS, AX  ; [F7FAB: 8E D8]
    MOV      DI, 00058h  ; [F7FAD: BF 58 00]
    MOV      WORD PTR [DI], BX  ; [F7FB0: 89 1D]
    MOV      WORD PTR 00002h[DI], ES  ; [F7FB2: 8C 45 02]
reset_config_pcb_chips:
    MOV      DX, 0FFA0h  ; [F7FB5: BA A0 FF]
    MOV      AX, 0F838h  ; [F7FB8: B8 38 F8]
    OUT      DX, AX  ; [F7FBB: EF]
    MOV      AX, 0003Ah  ; [F7FBC: B8 3A 00]
    MOV      DX, 0FFA4h  ; [F7FBF: BA A4 FF]
    OUT      DX, AX  ; [F7FC2: EF]
    MOV      AX, 090BAh  ; [F7FC3: B8 BA 90]
    MOV      DX, 0FFA8h  ; [F7FC6: BA A8 FF]
    OUT      DX, AX  ; [F7FC9: EF]
    MOV      DX, 0FFA6h  ; [F7FCA: BA A6 FF]
    MOV      AX, 001F8h  ; [F7FCD: B8 F8 01]
    OUT      DX, AX  ; [F7FD0: EF]
    MOV      DX, 0FFA2h  ; [F7FD1: BA A2 FF]
    MOV      AX, 03FF8h  ; [F7FD4: B8 F8 3F]
    OUT      DX, AX  ; [F7FD7: EF]
    DB  0EAh  ; [F7FD8: EA 04 00 84 FB]
    DW  00004h, 0FB84h

; ----------------------------------------------------------------------------
; Reset Stub Padding (ROM 7FDDh - 7FEFh, 19 bytes)
; ----------------------------------------------------------------------------
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh

; ============================================================================

        END
