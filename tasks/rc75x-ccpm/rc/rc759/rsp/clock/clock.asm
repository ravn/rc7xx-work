.186
OPTION CASEMAP:NONE

; ===========================================================================
; Regnecentralen RC759 Piccoline -- CLOCK.A86
; Resident System Process (RSP) til tids- og datostyring via system-tick
; Samles med DRI RASM-86 v1.2 og linkes med LINK-86 [DATA[ORIGIN[0]]]
; ===========================================================================
; Systemflags anvendt til synkronisering med kernen
FLAG_SYSTEM_CLOCK_TICK		equ	2	; Flag 2: 1-sekunds system-tick fra timer

; BDOS funktionskoder (Digital Research CCP/M-86 modfunc.def)
f_flagwait			equ	84h	; 132: Wait on Flag

; SYSDAT offset-adresser i CCP/M-86 kernen
sysdat_segment_base		equ	0000h	; Offset 0000h: SYSDAT segmentreference
sysdat_poll_device_routine	equ	0028h	; Offset 0028h: Rutine til polling af enheder
sysdat_running_list_root	equ	0068h	; Offset 0068h: rlr (Running List Root / aktiv proces PD)
sysdat_time_of_day_structure	equ	007eh	; Offset 007Eh: TOD (Time of Day: dato, timer, min, sek)
sysdat_console_device_count	equ	009fh	; Offset 009Fh: ncondev (Antal tilsluttede konsoller)

; Strukturoffsets i Process Descriptor (PD)
pd_uda_offset			equ	10h	; Offset 10h i PD: p_uda (paragraf-offset til UDA)

; Strukturoffsets i Time of Day (TOD) strukturen
tod_date_days			equ	0	; Offset 0 (word): Dage siden 1. jan 1978
tod_hour_bcd			equ	2	; Offset 2 (byte): Timer (BCD 00-23)
tod_minute_bcd			equ	3	; Offset 3 (byte): Minutter (BCD 00-59)
tod_second_bcd			equ	4	; Offset 4 (byte): Sekunder (BCD 00-59)

CODE SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:CODE, DS:DATA
bdos_system_call:
	int 0e0h			; CCP/M-86 BDOS software interrupt
	ret

clock_process_entry:
	mov ds, word ptr ds:[sysdat_segment_base]
	mov dl, byte ptr ds:[sysdat_console_device_count]
	mov si, word ptr ds:[sysdat_running_list_root]
	mov es, word ptr [si + pd_uda_offset]

clock_tick_loop:
	push dx
	mov cx, f_flagwait		; BDOS func 132: f_flagwait (Wait on Flag 2)
	mov dx, FLAG_SYSTEM_CLOCK_TICK
	call bdos_system_call
	pop dx

	mov ax, 8
	xor cx, cx
	cmp dl, 0
	jnz decrement_console_index
	mov dl, byte ptr ds:[sysdat_console_device_count]

decrement_console_index:
	dec dl
	push dx
	call dword ptr ds:[sysdat_poll_device_routine]
	pop dx

	mov bx, sysdat_time_of_day_structure
	clc
	mov al, byte ptr [bx + tod_second_bcd]
	inc al
	daa
	mov byte ptr [bx + tod_second_bcd], al
	cmp al, 60h
	jnc update_minute_counter
	jmp near ptr clock_tick_loop

update_minute_counter:
	mov byte ptr [bx + tod_second_bcd], 0
	clc
	mov al, byte ptr [bx + tod_minute_bcd]
	inc al
	daa
	mov byte ptr [bx + tod_minute_bcd], al
	cmp al, 60h
	jnc update_hour_counter
	jmp near ptr clock_tick_loop

update_hour_counter:
	mov byte ptr [bx + tod_minute_bcd], 0
	clc
	mov al, byte ptr [bx + tod_hour_bcd]
	inc al
	daa
	mov byte ptr [bx + tod_hour_bcd], al
	cmp al, 24h
	jnc update_day_counter
	jmp near ptr clock_tick_loop

update_day_counter:
	mov byte ptr [bx + tod_hour_bcd], 0
	inc word ptr [bx + tod_date_days]
	jmp near ptr clock_tick_loop

CODE ENDS

DATA SEGMENT WORD PUBLIC 'DATA'
; ===========================================================================
; RSP Header (16 bytes, offset 0x0000 - 0x000F)
; Reference: Digital Research CCP/M-86 kern/rsp.def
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
	db 190				; p_prior: prioritet (190 / 0xBE = baggrunds-timer)
pd_process_flag:
	dw 2				; p_flag: procesflag (0002h = pf_keep)
pd_process_name:
	db 'CLOCK   '			; p_name: 8-tegns ASCII procesnavn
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
	dw offset clock_stack_top	; initial stack pointer (offset 0x013A)
uda_register_save_area:
	db 42 dup (0)
uda_in_system_call:
	db 1				; u_insys: i systemkald
uda_saved_status:
	db 0				; u_stat_sav
uda_stack_guard_words:
	db 152 dup (0CCh)
clock_initial_stack_frame:
clock_stack_top:
	dw 3				; initial flags
	dw 0, 0				; initial IP/CS

DATA ENDS
END

