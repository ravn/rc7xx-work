;=============================================================================
; BOOTPROM_UASM.ASM -- RC759 Piccoline Boot PROM v2.1 (32 KB)
; Assembler: uasm v2.60 (MASM-kompatibel), 80186-tilstand (-1)
;
; Kanonisk kilde -- redigeres direkte. Bootstrapget oprindeligt fra
; ASM86-kilden via port_from_asm86.py (regler R1-R11, se README); det
; filter er taget af drift og filen fjernet (git-history).
;
; Layout: enkelt segment, ORG = flad ROM-offset. Modulerne dækker
; kontinuert 0000h-7FFFh (ingen huller), sa -bin-output er et fladt
; 32768-byte-billede der skal vaere byte-identisk med PROM CRC32 3a777d56.
;
; Moduler (dækning):
;   display_init_uasm  ORG 0000h    158 B  ROM-signatur, i82730-blokke
;   fontdata_uasm      ORG 009Eh   8388 B  50/60 Hz skaermfonte
;   tables_uasm        ORG 2162h   5854 B  Tabeller, strenge, IVT-prototype
;   code_uasm          ORG 3840h  18248 B  Primaer kode (FB84:0000h-)
;   reset_stub_uasm    ORG 7F88h    104 B  80186 reset-entry (FFF8:0008h)
;   reset_vector_uasm  ORG 7FF0h     16 B  CPU-reset + 82730 SCP
;
; Build+verificer:  python3 build_and_verify.py
;=============================================================================

PROMSEG SEGMENT PARA PUBLIC 'CODE'
        ASSUME CS:PROMSEG

        INCLUDE display_init_uasm.asm
        INCLUDE fontdata_uasm.asm
        INCLUDE tables_uasm.asm
        INCLUDE code_uasm.asm
        INCLUDE reset_stub_uasm.asm
        INCLUDE reset_vector_uasm.asm

PROMSEG ENDS

        END