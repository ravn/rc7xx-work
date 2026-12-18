; ============================================================================
; PROBE 7 -- ASM86's kortingsregler for gruppe-instruktioner med
; 16-bit register-operand og hex-immediate.
;
; Doemme (from PROM v2.1, verificeret byte-for-byte):
;   CMP DI, 0FFFEh   -> 83 FF FE   (imm8, -2 KORTET)
;   AND DX, 0FFF0h   -> 81 E2 F0 FF (imm16, -16 IKKE kortet)
;   OR  CX, 08000h   -> 81 C9 00 80 (imm16, -32768 IKKE kortet)
;   CMP AX, 00000h   -> 3D 00 00   (acc imm16, 0 IKKE kortet)
;   ADD DX, 00002h   -> 83 C2 02   (imm8, +2 kortet)
;   AND DX, 000FFh   -> 81 E2 FF 00 (imm16, +255 IKKE kortet)
;
; Sporgsmaal: horer kortning af negative vaerdier til CMP alene? Er
; graensen [-2,-1] vs [-128,-127]? Er det register- eller
; opcode-ahaengig? Prooen daekker hele rummet; ASM86 er dommeren.
; ============================================================================

        ORG 00000h

; --- negative vaerdier, alle otte gruppe-opcodes --------------------------
        CMP     DI, 0FFFEh          ; -2   CMP DI  (PROM-form: 83 FF FE)
        CMP     DI, 0FFFDh          ; -3   CMP DI
        CMP     DI, 0FFF8h          ; -8   CMP DI
        CMP     DI, 0FFF0h          ; -16  CMP DI  (grænse-mod-modelling)
        CMP     DI, 08000h          ; -32768 CMP DI
        AND     DX, 0FFF0h          ; -16  AND DX  (PROM-form: 81 E2 F0 FF)
        OR      CX, 08000h          ; -32768 OR CX (PROM-form: 81 C9 00 80)
        XOR     SI, 0FFF0h          ; -16  XOR SI
        ADD     BX, 0FFFEh          ; -2   ADD BX
        ADC     BP, 0FFFEh          ; -2   ADC BP
        SUB     CX, 0FFFEh          ; -2   SUB CX
        SBB     SP, 0FFFEh          ; -2   SBB SP
; ---CMP med negative, andre registre--------------------------------------
        CMP     BX, 0FFFEh          ; -2   CMP BX
        CMP     DX, 0FFFEh          ; -2   CMP DX
        CMP     SI, 0FFFEh          ; -2   CMP SI
        AND     DI, 0FFF0h          ; -16  AND DI (register-udveksling vs AND DX)
; ---akkumulatorer----------------------------------------------------------
        ADD     AX, 0FFFEh          ; -2   ADD AX
        CMP     AX, 00000h          ; 0    CMP AX  (PROM-form: 3D 00 00)
        ADD     AL, 0FEh            ; -2   ADD AL  (8-bit akkumulator)
        ADD     AH, 0FEh            ; -2   ADD AH
; ---positive kontroller (skal kortes som i PROM)---------------------------
        ADD     DX, 00002h          ; +2   ADD DX  (PROM-form: 83 C2 02)
        CMP     SI, 0000Ah          ; +10  CMP SI
        AND     DX, 0007Fh          ; +127 AND DX (oeverste groense for 83-form)
        AND     DX, 00080h          ; +128 AND DX (forste form der SKAL vaere 81)
        AND     DX, 000FFh          ; +255 AND DX  (PROM-form: 81 E2 FF 00)
        MOV     AX, 0FFFEh          ; MOV imm16-kontrol (B8 FE FF)

        END