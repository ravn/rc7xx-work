.186
OPTION CASEMAP:NONE

; ===========================================================================
; Regnecentralen RC759 Piccoline -- SCROLL.A86
; Resident System Process (RSP) til bloed skaermrulning via Intel 82730
; Samles med DRI RASM-86 v1.2 og linkes med LINK-86 [DATA[ORIGIN[0]]]
;
; TEKNISK BESKRIVELSE AF BLOED RULNING (SMOOTH SCROLLING):
; ---------------------------------------------------------------------------
; Paa RC759 Piccoline styres skaermen af en Intel 82730 Text Coprocessor.
; Hvor standard CP/M hopper en hel tekstlinje ad gangen (16 scanlines paa een gang),
; udfoerer Piccoline hardware-assisteret bloed rulning i del-trin af 2-4 scanlines.
;
; Rulningen afvikles som en 6-trins tilstandsmaskine styret af SCROLL.RSP:
;   Trin 0: XIOS forbereder linjedeskriptorer og saetter scanline-offset til 2.
;   Trin 1: Scanline-offset saettes til 4; DMA-linjebuffere ombyttes.
;   Trin 2: Scanline-offset oeges med 4 (til 8 scanlines).
;   Trin 3: Scanline-offset oeges med 4 (til 12 scanlines).
;   Trin 4: Fuld opdatering af skaermlinjer til den nye tekstlinjeposition.
;   Trin 5: Afslutning: rullelaas fjernes og hardwaremarkoeren genplaceres.
;
; Mellem hvert trin kaldes yield_cpu (BDOS func 141, delay 0 ticks), saa
; Intel 82730-chippen naar at scanne den mellemliggende del-ramme ud paa skaermen
; ved skaermens vertikale opdateringsfrekvens (62.5 Hz / 16 ms pr. frame).
; Hermed glider teksten jaevnt og ubesvaeret over ca. 80-100 ms.
;
; DMA-MUTEX (MXdma0):
; For at forhindre at diskette-DMA (FDC) eller netvaerks-DMA (82586) kolliderer
; med 82730 linjebuffer-swaps, laases DMA-koeen 'MXdma0' under kritiske trin,
; men frigives midlertidigt mellem trin 1 og trin 3, saa systemet forbliver
; fuldt responsivt.
; ===========================================================================
; Systemflags anvendt til synkronisering med XIOS
FLAG_SCROLL_TRIGGER	equ	4	; XIOS signalerer behov for rulning
FLAG_SCROLL_STEP	equ	9	; SCROLL.RSP signalerer udfoert del-trin
FLAG_SCROLL_IDLE	equ	10	; SCROLL.RSP er i hviletilstand / klar

; BDOS funktionskoder (Digital Research CCP/M-86 modfunc.def)
f_flagwait		equ	84h	; 132: Wait on Flag
f_flagset		equ	85h	; 133: Set Flag
f_qopen			equ	87h	; 135: Open Queue
f_qread			equ	89h	; 137: Read Queue (blokerende laas)
f_qwrite		equ	8bh	; 139: Write Queue (frigivelse af laas)
f_delay			equ	8dh	; 141: Delay / Yield CPU

; XIOS INT 28h funktionskode
XIOS_SCROLL_STEP	equ	2	; INT 28h Func 2: Udfoer eet del-trin i XIOS

CODE SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:CODE, DS:DATA
scroll_process_main:
	mov dx, offset mxdma0_queue_parameter_block
	mov cl, f_qopen			; Aabn koeen 'MXdma0' til DMA-gensidig udelukkelse
	call bdos_system_call
	jmp short scroll_wait_trigger

scroll_done_release_mutex:
	call unlock_dma_mutex		; Frigiv MXdma0 ved afslutning

scroll_wait_trigger:
	call signal_scroll_idle		; Signaler Flag 10: SCROLL.RSP er klar/ledig
	call wait_scroll_trigger	; Vent paa Flag 4: XIOS anmoder om rulning
	call lock_dma_mutex		; Laas MXdma0 foer rulning paabegyndes

scroll_step_sequence:
	call invoke_xios_scroll_step	; Trin 0: Opsaet linjer, scanline-offset = 2
	mov dx, FLAG_SCROLL_STEP
	call set_flag_dx		; Signaler Flag 9: Trin 0 paabegyndt
	call yield_cpu_timeslice	; Afgiv CPU saa 82730 kan scanne ramme 0
	call step_and_yield_frame	; Trin 1: Scanline-offset = 4 + yield CPU
	call unlock_dma_mutex		; Frigiv midlertidigt MXdma0 til andre DMA-opgaver
	call step_and_yield_frame	; Trin 2: Scanline-offset = 8 + yield CPU
	call lock_dma_mutex		; Genaktiver DMA-laas for MXdma0
	call step_and_yield_frame	; Trin 3: Scanline-offset = 12 + yield CPU
	call step_and_yield_frame	; Trin 4: Fuld linjeopdatering (16 scanlines) + yield CPU
	call invoke_xios_scroll_step	; Trin 5: Afslutning i XIOS (AL = rest-trin)
	or al, al
	jz scroll_done_release_mutex	; Hvis AL = 0 (fuldfoert) -> frigiv laas og hvil
	call signal_scroll_idle		; Signaler Flag 10
	call wait_scroll_trigger	; Vent paa naeste anmodning
	jmp short scroll_step_sequence

signal_scroll_idle:
	mov dx, FLAG_SCROLL_IDLE

set_flag_dx:
	mov cl, f_flagset		; BDOS func 133: Set Flag DX
	jmp short bdos_system_call

wait_scroll_trigger:
	mov cl, f_flagwait		; BDOS func 132: Wait on Flag 4
	mov dx, FLAG_SCROLL_TRIGGER
	jmp short bdos_system_call

lock_dma_mutex:
	mov dx, offset mxdma0_queue_parameter_block
	mov cl, f_qread			; BDOS func 137: Read Queue / laas 'MXdma0'
	jmp short bdos_system_call

unlock_dma_mutex:
	mov dx, offset mxdma0_queue_parameter_block
	mov cl, f_qwrite		; BDOS func 139: Write Queue / frigiv 'MXdma0'
	jmp short bdos_system_call

step_and_yield_frame:
	call invoke_xios_scroll_step

yield_cpu_timeslice:
	mov cl, f_delay			; BDOS func 141: Delay 0 ticks / Yield CPU
	mov dx, 0

bdos_system_call:
	int 0e0h			; CCP/M-86 BDOS software interrupt
	ret

invoke_xios_scroll_step:
	mov al, XIOS_SCROLL_STEP	; XIOS sub-funktion 2: scroll step
	int 28h				; XIOS video subsystem software interrupt
	ret

CODE ENDS

DATA SEGMENT WORD PUBLIC 'DATA'
; ===========================================================================
; RSP Header (16 bytes, offset 0x0000 - 0x000F)
; Reference: Digital Research CCP/M-86 kern/rsp.def
; Forventes direkte ved DSEG:0000 af GENCCPM.CMD
; ===========================================================================
rsp_header_start:
rsp_header_link:
	dw 0				; rsp_link: klyngepeger til naeste RSP (saettes af GENSYS)
rsp_header_sdatvar:
	dw 0				; rsp_sdatvar: SYSDAT variabel for antal kopier (0 = fast)
rsp_header_ncopies:
	db 0				; rsp_ncopies: antal kopier / aktiv kopi
rsp_header_reserved:
	db 0				; rsp_reserved: ubenyttet
rsp_header_mem_desc:
	dw 0				; rsp_md: Memory Descriptor pointer
rsp_header_code_seg:
	dw 0				; rsp_cs: faelles kodesegment for flerkopierede RSPs
rsp_header_padding:
	db 0, 0, 0, 0, 0, 0		; rsp_res2: reserveret polstring (6 bytes)

; ===========================================================================
; Process Descriptor (PD) (offset 0x0010 - 0x003F)
; Reference: Digital Research CCP/M-86 kern/pd.def
; ===========================================================================
process_descriptor_start:
pd_link_field:
	dw 0				; p_link: linkfelt i systemlister (RLR, DLR)
pd_thread_field:
	dw 0				; p_thread: linkfelt i traadliste
pd_process_status:
	db 0				; p_stat: procesaktivitet (0 = ps_run)
pd_priority:
	db 0b0h				; p_prior: prioritet (176 / 0xB0 = skraem-scroller)
pd_process_flag:
	dw 2				; p_flag: procesflag (0002h = pf_keep)
pd_process_name:
	db 'SCROLL  '			; p_name: 8-tegns ASCII procesnavn
pd_uda_paragraph_offset:
	dw 4				; p_uda: UDA offset i paragraffer (4 para = 0x0040)
pd_default_disk:
	db 0				; p_dsk: standarddrev (0 = A:)
pd_default_user:
	db 0				; p_user: standard brugernummer (0)
pd_loaded_disk:
	db 0				; p_ldsk: indlaest drev
pd_loaded_user:
	db 0				; p_luser: indlaest bruger
pd_memory_descriptor:
	dw 0				; p_mem: pointer til Memory Descriptor liste
pd_compatibility_mode:
	db 0				; p_cmod: kompatibilitetstilstand (F1..F4)
pd_temp_keep_counter:
	db 0				; p_tkcnt: tempkeep taeller
pd_wait_parameter:
	dw 0				; p_wait: venteparameter
pd_network_node:
	dw 0				; p_org / p_net: netvaerksknuder
pd_parent_process_descriptor:
	dw 0				; p_parent: foraelder Process Descriptor
pd_default_console:
	db 0				; p_cns: standard konsol
pd_abort_return_code:
	db 0				; p_abort: abort fejlreturkode
pd_console_mode:
	dw 0				; p_conmode: konsoltilstand
pd_default_list:
	db 0				; p_lst: standard printer
pd_reserved_bytes:
	db 0, 0, 0			; reserveret
pd_reserved_words:
	dw 0, 0				; reserveret
pd_program_return_code:
	dw 0				; p_pret: returkode ved terminering
pd_dispatcher_scratch_word:
	dw 0				; p_scratch: midlertidigt registerord for dispatcher

; Polstring til UDA (52 bytes nul-polstring)
process_descriptor_padding:
	db 52 dup (0)

; ===========================================================================
; User Data Area (UDA) & Stak (offset 0x0074 - ...)
; Reference: Digital Research CCP/M-86 kern/uda.def, kern/uda.fmt
; ===========================================================================
user_data_area_start:
uda_stack_pointer:
	dw offset scroll_stack_top	; initial stack pointer (offset 0x013A)
uda_register_save_area:
	db 42 dup (0)
uda_in_system_call:
	db 1				; u_insys: i systemkald
uda_saved_status:
	db 0				; u_stat_sav
uda_stack_guard_words:
	dw 0cccch, 0cccch, 0cccch	; stak-vagtord (6 bytes)

; ===========================================================================
; Queue Parameter Block (QPB) for MXdma0 (offset 0x00A8 - 0x00B7)
; Refereret af SCROLL koden via: mov dx, offset mxdma0_queue_parameter_block
; BDOS funktion 135 (Open Queue), 137 (Read Queue), 139 (Write Queue)
; Reference: Digital Research CCP/M-86 kern/qd.def (QPB struktur)
; ===========================================================================
mxdma0_queue_parameter_block:
qpb_flags:
	db 0				; qpb_flgs: kontrolflag
qpb_network_node:
	db 0				; qpb_net: netvaerksknude (0 = lokal)
qpb_queue_address:
	dw 0				; qpb_qaddr: koeens ID / adresse (udfyldes af BDOS)
qpb_message_count:
	dw 0				; qpb_nmsgs: antal beskeder
qpb_buffer_pointer:
	dw 0				; qpb_buffptr: offset til data-buffer
qpb_queue_name:
	db 'MXdma0  '			; qpb_name: 8-tegns ASCII koenavn

; Stak- og beskedbufferomraade (130 bytes 0xCC)
scroll_stack_bottom:
	db 130 dup (0CCh)
scroll_stack_top:

DATA ENDS
END

