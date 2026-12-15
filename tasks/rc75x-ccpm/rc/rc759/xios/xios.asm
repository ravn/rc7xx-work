; =============================================================================
; RC759 Piccoline XIOS — Hovedfil (XIOS1.CON / XIOS4.CON)
; Samler de 11 del-filer via INCLUDE til én enkelt OMF-objektfil for LINK-86.
; =============================================================================

.186
OPTION CASEMAP:NONE

IFNDEF XIOS_VER
XIOS_VER EQU 230
ENDIF

INCLUDE hardware.inc
INCLUDE xios.inc

XIOS SEGMENT BYTE PUBLIC 'CODE'
XIOS ENDS
XIOS_COMMAND_BLOCK SEGMENT WORD PUBLIC 'CODE'
XIOS_COMMAND_BLOCK ENDS
XIOS_INT3 SEGMENT PARA PUBLIC 'CODE'
XIOS_INT3 ENDS
XIOS_GRP GROUP XIOS, XIOS_COMMAND_BLOCK, XIOS_INT3

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP

    INCLUDE header.asm
IF HAS_CCPM31
    INCLUDE keyboard.asm
    INCLUDE display.asm
    INCLUDE window.asm
    INCLUDE mouse.asm
    INCLUDE disk.asm
    INCLUDE serial.asm
    INCLUDE rtc.asm
    INCLUDE init.asm
    INCLUDE cassette.asm
ELSE
    INCLUDE display_v10.asm
    INCLUDE disk_v10.asm
    INCLUDE serial_v10.asm
    INCLUDE rtc_v10.asm
    INCLUDE init_v10.asm
ENDIF

XIOS ENDS

XIOS_COMMAND_BLOCK SEGMENT WORD PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP

    INCLUDE crtdata.asm

XIOS_COMMAND_BLOCK ENDS

XIOS_INT3 SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP

xios_int3_padding       db 256 dup (0CCh)		; int3 padding (16-byte aligned for init.asm)

XIOS_INT3 ENDS

END
