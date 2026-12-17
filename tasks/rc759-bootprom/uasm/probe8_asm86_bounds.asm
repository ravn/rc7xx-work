; ============================================================================
; PROBE 8 - taet laegning af ASM86's kortingsgraenser.
;  Del A: positive vaerdier (AND DX) 1..127 -> find praecise oevergraense.
;  Del B: negative vaerdier -1..-128 paa alle syv gruppe-opcodes (reg DX)
;         -> find praecise undersgraense per opcode.
; Lsaes direkte paa listingens 83/81-former.
; ============================================================================

        ORG 00000h

; Del A: positiv oevergraense
        AND     DX, 00001h          ; +1
        AND     DX, 00002h          ; +2
        AND     DX, 00003h          ; +3
        AND     DX, 00004h          ; +4
        AND     DX, 00007h          ; +7
        AND     DX, 00008h          ; +8
        AND     DX, 0000Fh          ; +15
        AND     DX, 00010h          ; +16
        AND     DX, 00011h          ; +17
        AND     DX, 0001Fh          ; +31
        AND     DX, 00020h          ; +32
        AND     DX, 00021h          ; +33
        AND     DX, 0003Fh          ; +63
        AND     DX, 00040h          ; +64
        AND     DX, 00041h          ; +65
        AND     DX, 0004Fh          ; +79
        AND     DX, 00050h          ; +80
        AND     DX, 00051h          ; +81
        AND     DX, 00054h          ; +84
        AND     DX, 00055h          ; +85
        AND     DX, 00056h          ; +86
        AND     DX, 0005Fh          ; +95
        AND     DX, 00060h          ; +96
        AND     DX, 00061h          ; +97
        AND     DX, 0006Fh          ; +111
        AND     DX, 00070h          ; +112
        AND     DX, 0007Eh          ; +126
        AND     DX, 0007Fh          ; +127

; Del B: negativ undersgraense per opcode
; --- CMP DX ---
        CMP     DX, 0FFFFh          ; -1
        CMP     DX, 0FFFEh          ; -2
        CMP     DX, 0FFFDh          ; -3
        CMP     DX, 0FFFCh          ; -4
        CMP     DX, 0FFF9h          ; -7
        CMP     DX, 0FFF8h          ; -8
        CMP     DX, 0FFF1h          ; -15
        CMP     DX, 0FFF0h          ; -16
        CMP     DX, 0FFEFh          ; -17
        CMP     DX, 0FFE1h          ; -31
        CMP     DX, 0FFE0h          ; -32
        CMP     DX, 0FFDFh          ; -33
        CMP     DX, 0FFC1h          ; -63
        CMP     DX, 0FFC0h          ; -64
        CMP     DX, 0FF81h          ; -127
        CMP     DX, 0FF80h          ; -128

; --- AND DX ---
        AND     DX, 0FFFFh          ; -1
        AND     DX, 0FFFEh          ; -2
        AND     DX, 0FFFDh          ; -3
        AND     DX, 0FFFCh          ; -4
        AND     DX, 0FFF9h          ; -7
        AND     DX, 0FFF8h          ; -8
        AND     DX, 0FFF1h          ; -15
        AND     DX, 0FFF0h          ; -16
        AND     DX, 0FFEFh          ; -17
        AND     DX, 0FFE1h          ; -31
        AND     DX, 0FFE0h          ; -32
        AND     DX, 0FFDFh          ; -33
        AND     DX, 0FFC1h          ; -63
        AND     DX, 0FFC0h          ; -64
        AND     DX, 0FF81h          ; -127
        AND     DX, 0FF80h          ; -128

; --- OR DX ---
        OR      DX, 0FFFFh          ; -1
        OR      DX, 0FFFEh          ; -2
        OR      DX, 0FFFDh          ; -3
        OR      DX, 0FFFCh          ; -4
        OR      DX, 0FFF9h          ; -7
        OR      DX, 0FFF8h          ; -8
        OR      DX, 0FFF1h          ; -15
        OR      DX, 0FFF0h          ; -16
        OR      DX, 0FFEFh          ; -17
        OR      DX, 0FFE1h          ; -31
        OR      DX, 0FFE0h          ; -32
        OR      DX, 0FFDFh          ; -33
        OR      DX, 0FFC1h          ; -63
        OR      DX, 0FFC0h          ; -64
        OR      DX, 0FF81h          ; -127
        OR      DX, 0FF80h          ; -128

; --- XOR DX ---
        XOR     DX, 0FFFFh          ; -1
        XOR     DX, 0FFFEh          ; -2
        XOR     DX, 0FFFDh          ; -3
        XOR     DX, 0FFFCh          ; -4
        XOR     DX, 0FFF9h          ; -7
        XOR     DX, 0FFF8h          ; -8
        XOR     DX, 0FFF1h          ; -15
        XOR     DX, 0FFF0h          ; -16
        XOR     DX, 0FFEFh          ; -17
        XOR     DX, 0FFE1h          ; -31
        XOR     DX, 0FFE0h          ; -32
        XOR     DX, 0FFDFh          ; -33
        XOR     DX, 0FFC1h          ; -63
        XOR     DX, 0FFC0h          ; -64
        XOR     DX, 0FF81h          ; -127
        XOR     DX, 0FF80h          ; -128

; --- ADD DX ---
        ADD     DX, 0FFFFh          ; -1
        ADD     DX, 0FFFEh          ; -2
        ADD     DX, 0FFFDh          ; -3
        ADD     DX, 0FFFCh          ; -4
        ADD     DX, 0FFF9h          ; -7
        ADD     DX, 0FFF8h          ; -8
        ADD     DX, 0FFF1h          ; -15
        ADD     DX, 0FFF0h          ; -16
        ADD     DX, 0FFEFh          ; -17
        ADD     DX, 0FFE1h          ; -31
        ADD     DX, 0FFE0h          ; -32
        ADD     DX, 0FFDFh          ; -33
        ADD     DX, 0FFC1h          ; -63
        ADD     DX, 0FFC0h          ; -64
        ADD     DX, 0FF81h          ; -127
        ADD     DX, 0FF80h          ; -128

; --- SUB DX ---
        SUB     DX, 0FFFFh          ; -1
        SUB     DX, 0FFFEh          ; -2
        SUB     DX, 0FFFDh          ; -3
        SUB     DX, 0FFFCh          ; -4
        SUB     DX, 0FFF9h          ; -7
        SUB     DX, 0FFF8h          ; -8
        SUB     DX, 0FFF1h          ; -15
        SUB     DX, 0FFF0h          ; -16
        SUB     DX, 0FFEFh          ; -17
        SUB     DX, 0FFE1h          ; -31
        SUB     DX, 0FFE0h          ; -32
        SUB     DX, 0FFDFh          ; -33
        SUB     DX, 0FFC1h          ; -63
        SUB     DX, 0FFC0h          ; -64
        SUB     DX, 0FF81h          ; -127
        SUB     DX, 0FF80h          ; -128

; --- ADC DX ---
        ADC     DX, 0FFFFh          ; -1
        ADC     DX, 0FFFEh          ; -2
        ADC     DX, 0FFFDh          ; -3
        ADC     DX, 0FFFCh          ; -4
        ADC     DX, 0FFF9h          ; -7
        ADC     DX, 0FFF8h          ; -8
        ADC     DX, 0FFF1h          ; -15
        ADC     DX, 0FFF0h          ; -16
        ADC     DX, 0FFEFh          ; -17
        ADC     DX, 0FFE1h          ; -31
        ADC     DX, 0FFE0h          ; -32
        ADC     DX, 0FFDFh          ; -33
        ADC     DX, 0FFC1h          ; -63
        ADC     DX, 0FFC0h          ; -64
        ADC     DX, 0FF81h          ; -127
        ADC     DX, 0FF80h          ; -128

        END
