; probe10: tving explict disp16=0 for CS:-override mem-operander.
; Kan uasm tvinges til 2E 8B 97 00 00 (mod=10+disp16) i steden for
; 2E 8B 17 (mod=00)?
        .286
        .model tiny
        .code
        org 100h
N1:     MOV DX, CS:WORD PTR [BX]
N2:     MOV DX, CS:WORD PTR [BX+00000h]
N3:     MOV DX, CS:WORD PTR [BX+0]
N4:     MOV DX, WORD PTR [BX+00000h]
N5:     CALL CS:WORD PTR [DI]
N6:     CALL CS:WORD PTR [DI+00000h]
N7:     MOV DX, CS:WORD PTR [BX+SI]
N8:     MOV DX, CS:WORD PTR [BX+SI+00000h]
