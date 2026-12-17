; ============================================================================
; PROBE 9 - praecise oevergraense for positve vaerdier paa arithmetic-
; opcodes (ADD/CMP/SUB/ADC/SBB), + SBB-kontrol + mem-form + acc-kontrol.
; PROM's maks kortede positiv indtil nu: 84 (ADD DX).
; Resultat: +84..+127 -> 83 (kortet), +128 -> 81 (imm16) paa samtlige
; arithmetic-opcodes; WORD PTR mem foelger reg; AND/OR/XOR korter
; ALDRI (kortlagt i probe 7/8 -- ikke emne for denne probe).
; ============================================================================

        ORG 00000h

; --- ADD DX: positiv oevergraense -----------------------------------------
        ADD     DX, 00054h          ; +84  kontrol (SKAL kortes)
        ADD     DX, 00055h          ; +85
        ADD     DX, 0005Fh          ; +95
        ADD     DX, 00060h          ; +96
        ADD     DX, 00064h          ; +100
        ADD     DX, 0007Fh          ; +127 oevergraense-kandidat
        ADD     DX, 00080h          ; +128 kontrol (SKAL IKKE kortes)
; --- CMP/SUB/SBB/ADC: stikproever ------------------------------------------
        CMP     DX, 00055h          ; +85
        CMP     DX, 0007Fh          ; +127
        CMP     DX, 00080h          ; +128
        SUB     DX, 00055h          ; +85
        SUB     DX, 0007Fh          ; +127
        SBB     DX, 00055h          ; +85
        SBB     DX, 0007Fh          ; +127
        SBB     DX, 00080h          ; +128
        SBB     DX, 0FFFEh          ; -2   SBB negativ-kontrol
        SBB     DX, 0FF80h          ; -128 SBB negativ-kontrol
        ADC     DX, 0007Fh          ; +127
        ADC     DX, 00080h          ; +128
; --- mem-operander (ASKM86-dorthand: .NNNNN h) -----------------------------
        CMP     WORD PTR .00000h, 0007Fh   ; +127 mem
        CMP     WORD PTR .00000h, 00080h   ; +128 mem
        ADD     WORD PTR .00000h, 00002h   ; +2 mem (shorter eller ej?)
        AND     WORD PTR .00000h, 00001h   ; +1 mem (logisk: aldrig?)
        OR      WORD PTR .00000h, 0007Fh   ; +127 mem (logisk)
        XOR     WORD PTR .00000h, 0007Fh   ; +127 mem (logisk)
; --- accumulator-kontroller -------------------------------------------------
        ADD     AX, 0007Fh          ; +127 AX (vent 05 7F 00)
        CMP     AX, 0007Fh          ; +127 AX (vent 3D 7F 00)
        ADD     AL, 07Fh            ; +127 AL (vent 04 7F)
        ADD     AH, 07Fh            ; +127 AH (vent 80 C4 7F)

        END
