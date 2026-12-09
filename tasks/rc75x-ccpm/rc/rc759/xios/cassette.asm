; =============================================================================
; RC759 Piccoline XIOS — Modul CASSETTE: Kassettebånd-driver, RTC-synk & DPC Reserve/Release
; =============================================================================

.186
OPTION CASEMAP:NONE

INCLUDE hardware.inc
INCLUDE xios.inc

XIOS SEGMENT BYTE PUBLIC 'CODE'
XIOS ENDS
XIOS_CB SEGMENT WORD PUBLIC 'CODE'
XIOS_CB ENDS
XIOS_GRP GROUP XIOS, XIOS_CB

PUBLIC dpc_release_shared_devices
PUBLIC dpc_reserve_fdc
PUBLIC dpc_reserve_printer
PUBLIC int28_fn_26_cas_read_hdr
PUBLIC int28_fn_27_cas_write_hdr
PUBLIC int28_fn_28_cas_read_data
PUBLIC int28_fn_29_cas_write_data
PUBLIC int28_fn_40_cas_write_eof
PUBLIC int28_fn_41_dpc_parallel
PUBLIC int28_fn_42_shared_disk
PUBLIC xios_fdc_reserve_flag
PUBLIC xios_prn_pending_flag
PUBLIC xios_prn_reserve_flag
PUBLIC xios_prn_reserve_timer

XIOS SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:XIOS_GRP, DS:XIOS_GRP
    EXTRN int28_fn_04_get_autoconfig:NEAR
    EXTRN io_statline:NEAR
    EXTRN rtc_read_reg:NEAR
    EXTRN rtm_process_svc_call:NEAR
    EXTRN sysdat_nlstdev:BYTE
    EXTRN sysdat_rlr:WORD
    EXTRN vmenu_line_buffer:BYTE
    EXTRN xios_cas_block_num:BYTE
    EXTRN xios_cas_buf_ptr:BYTE
    EXTRN xios_cas_byte_count:BYTE
    EXTRN xios_cas_last_bit:BYTE
    EXTRN xios_cas_state:BYTE
    EXTRN xios_cas_timeout_counter:BYTE
    EXTRN xios_msg_shared_fdc:NEAR
    EXTRN xios_msg_shared_prn:NEAR
    EXTRN xios_sysdat_segment_val:NEAR

; INT 28H Function 26 — Read file header record from cassette tape (Manual p. 202)
; Entry:  AL=26, CX=max bytes to read, DX=input buffer offset, [SP+0]=buffer segment
; Return: AL=0 ok / 1 CRC err / 2 no data / 3 no leader / 4 wrong rec# / 5 EOF
;         CX=bytes read, DX=next byte offset; AH, BX undefined; stack unchanged
int28_fn_26_cas_read_hdr:		; 0C6B6 (Båndoptager læs filhoved)
	call stack_swap_context
	mov bx, dx			; 0C6B9
	mov word ptr cs:[xios_cas_block_num], 0	; 0C6BB  mov word [cs:0x5b13], 0
	mov byte ptr cs:[xios_cas_state], 1
	mov word ptr cs:[xios_cas_byte_count], cx
	call cas_stop_motor_and_timer
	xchg bx, dx			; 0C6D0  87 DA
	xchg bx, cx			; 0C6D2  87 D9
	ret

; INT 28H Function 27 — Write file header on cassette tape (Manual p. 202)
; Entry:  AL=27, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_27_cas_write_hdr:		; 0C6D5 (Båndoptager skriv filhoved)
	call stack_swap_context
	mov bx, dx			; 0C6D8
	mov word ptr cs:[xios_cas_block_num], 0	; 0C6DA  mov word [cs:0x5b13], 0
	mov word ptr cs:[xios_cas_byte_count], cx
	mov byte ptr cs:[xios_cas_state], 1
	call cas_write_leader_and_header
	mov dx, bx			; 0C6EF
	ret

; INT 28H Function 28 — Read next data record from cassette tape (Manual p. 203)
; Entry:  AL=28, CX=max bytes to read, DX=input buffer offset, [SP+0]=buffer segment
; Return: AL=0 ok / 1 CRC err / 2 no data / 3 no leader / 4 wrong rec# / 5 EOF
;         CX=bytes read, DX=next byte offset; AH, BX undefined; stack unchanged
int28_fn_28_cas_read_data:		; 0C6F2 (Båndoptager læs datablok)
	call stack_swap_context
	mov bx, dx			; 0C6F5
	mov byte ptr cs:[xios_cas_state], 2
	inc word ptr cs:[xios_cas_block_num]
	mov word ptr cs:[xios_cas_byte_count], cx
	call cas_stop_motor_and_timer
	xchg bx, dx			; 0C70A  87 DA
	xchg bx, cx			; 0C70C  87 D9
	ret

; INT 28H Function 29 — Write next data record on cassette tape (Manual p. 204)
; Entry:  AL=29, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_29_cas_write_data:		; 0C70F (Båndoptager skriv datablok)
	call stack_swap_context
	mov bx, dx			; 0C712
	mov byte ptr cs:[xios_cas_state], 2
	mov word ptr cs:[xios_cas_byte_count], cx
	inc word ptr cs:[xios_cas_block_num]
	call cas_write_leader_and_header
	mov dx, bx			; 0C727
	ret

; INT 28H Function 40 — Write end of file record on cassette tape (Manual p. 208)
; Entry:  AL=40
; Return: AX=0
int28_fn_40_cas_write_eof:		; 0C72A (Båndoptager skriv EOF-blok)
	call stack_swap_context
	mov bx, dx			; 0C72D
	mov byte ptr cs:[xios_cas_state], 3
	mov word ptr cs:[xios_cas_byte_count], 0	; 0C735  mov word [cs:0x5b11], 0
	inc word ptr cs:[xios_cas_block_num]
	call cas_write_leader_and_header
	mov dx, bx			; 0C744
	ret

cas_stop_motor_and_timer:		; 0C747
	cli
	push bx
	push cx
	push si
	mov si, 0Ah
	call cas_delay_motor_settle
	mov ax, 0FFFFh
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	mov ax, PCB_TCR_EN OR PCB_TCR_INH OR PCB_TCR_RTG OR PCB_TCR_ALT OR PCB_TCR_CONT	; 0xC013: internt ur, MAXB, continuous
	mov dx, PORT_PCB_T0_CON
	out dx, ax
	mov ax, 1
	out PORT_PPI_CTRL, ax

cas_stop_motor_and_timer__cas_stop_poll:	; 0C768
	in al, PORT_PPI_PORTA
	and al, 1
	mov byte ptr cs:[xios_cas_last_bit], al
	mov dx, 3F7Ah

cas_stop_motor_and_timer__cas_stop_turn_off:	; 0C773
	dec dx
	jne cas_stop_motor_and_timer__cas_stop_check_motor
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_type_check

cas_stop_motor_and_timer__cas_stop_check_motor:	; 0C779
	call cas_read_bit_period
	jcxz cas_stop_motor_and_timer__cas_stop_turn_off
	mov cx, 512h
	mov dx, 465h

cas_stop_motor_and_timer__cas_stop_done:	; 0C784
	push cx
	call cas_read_bit_period
	or cx, cx			; 0C788
	pop cx
	je cas_stop_motor_and_timer__cas_stop_poll
	cmp dx, bx			; 0C78D
	jcxz cas_stop_motor_and_timer__cas_read_header_loop
	jae cas_stop_motor_and_timer__cas_stop_poll
	loop cas_stop_motor_and_timer__cas_stop_done

cas_stop_motor_and_timer__cas_read_header_loop:	; 0C795
	jb cas_stop_motor_and_timer__cas_stop_done
	call cas_read_bit_period
	call cas_read_byte
	cmp al, 3
	je cas_stop_motor_and_timer__cas_read_valid_header
	cmp al, byte ptr cs:[xios_cas_state]
	jne cas_stop_motor_and_timer__cas_read_data_record
	pop si
	pop cx
	pop bx
	call cas_read_byte
	mov ah, al			; 0C7AE
	call cas_read_byte
	cmp ax, word ptr cs:[xios_cas_block_num]
	mov al, 4
	push ax
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	pop ax
	call cas_read_byte
	mov ah, al			; 0C7C1
	call cas_read_byte
	cmp ax, cx			; 0C7C6
	jae cas_stop_motor_and_timer__cas_read_record_block
	mov cx, ax			; 0C7CA

cas_stop_motor_and_timer__cas_read_record_block:	; 0C7CC
	push cx

cas_stop_motor_and_timer__cas_read_record_retry:	; 0C7CD
	mov ax, 0
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh	; 0C7D0  mov word [cs:0x5b0a], 0xffff
	mov dx, PORT_NVRAM_BASE

cas_stop_motor_and_timer__cas_read_record_loop:	; 0C7DA
	call cas_read_byte
	jb cas_stop_motor_and_timer__cas_read_error_eof
	jcxz cas_stop_motor_and_timer__cas_read_record_next
	mov byte ptr [bx], al
	inc bx
	dec cx

cas_stop_motor_and_timer__cas_read_record_next:	; 0C7E5
	dec dx
	jg cas_stop_motor_and_timer__cas_read_record_loop
	call cas_read_byte
	mov ah, al			; 0C7EB
	call cas_read_byte
	not ax
	cmp word ptr cs:[xios_cas_timeout_counter], 1D0Fh	; 0C7F2  cmp word [cs:0x5b0a], 0x1d0f
	mov al, 0
	jne cas_stop_motor_and_timer__cas_read_crc_error
	jcxz cas_stop_motor_and_timer__cas_read_success_ret
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_retry

cas_stop_motor_and_timer__cas_read_error_eof:	; 0C802
	mov al, 1

cas_stop_motor_and_timer__cas_read_crc_error:	; 0C804
	inc al

cas_stop_motor_and_timer__cas_read_success_ret:	; 0C806
	pop dx
	sub dx, cx			; 0C807
	push ax
	test al, 3
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	call cas_read_byte
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_done

cas_stop_motor_and_timer__cas_read_data_record:	; 0C814
	dec si
	je cas_stop_motor_and_timer__cas_read_record_type_check
	jmp near ptr cas_stop_motor_and_timer__cas_stop_poll

cas_stop_motor_and_timer__cas_read_record_type_check:	; 0C81A
	mov al, 3
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_crc_ok

cas_stop_motor_and_timer__cas_read_valid_header:	; 0C81F
	cmp byte ptr cs:[xios_cas_state], 1
	je cas_stop_motor_and_timer__cas_read_data_record
	mov al, 5

cas_stop_motor_and_timer__cas_read_hdr_crc_ok:	; 0C829
	pop si
	pop cx
	pop bx
	sub dx, dx			; 0C82C
	push ax

cas_stop_motor_and_timer__cas_read_hdr_done:	; 0C82F
	mov ax, 3
	out PORT_PPI_CTRL, ax
	pop ax
	cmp ah, 1
	cmc
	call rtc_sync_sysdat_clock
	sti
	ret

cas_read_byte:				; 0C83E
	push bx
	push cx
	push ax
	mov cl, 8

cas_read_byte__cas_read_bits_loop:	; 0C843
	push cx
	call cas_read_bit_period
	jcxz cas_read_byte__cas_read_bit_done
	push bx
	call cas_read_bit_period
	pop ax
	jcxz cas_read_byte__cas_read_bit_done
	add bx, ax			; 0C850
	cmp bx, 8CAh
	cmc
	lahf
	pop cx
	rcl ch, 1
	sahf
	call cas_calc_crc_step
	dec cl
	jne cas_read_byte__cas_read_bits_loop
	pop ax
	mov al, ch			; 0C864
	clc

cas_read_byte__cas_read_bit_one:	; 0C867
	pop cx
	pop bx
	ret

cas_read_byte__cas_read_bit_done:	; 0C86A
	pop cx
	pop ax
	stc
	jmp near ptr cas_read_byte__cas_read_bit_one

cas_read_bit_period:			; 0C870
	mov cx, 190h
	mov ah, byte ptr cs:[xios_cas_last_bit]

cas_read_bit_period__wait_edge:		; 0C878
	in al, PORT_PPI_PORTA
	and al, 1
	cmp al, ah			; 0C87C
	loope cas_read_bit_period__wait_edge
	mov byte ptr cs:[xios_cas_last_bit], al
	push dx
	mov dx, PORT_PCB_T0_CNT
	in ax, dx
	pop dx
	mov bx, ax			; 0C88A
	mov ax, word ptr cs:[xios_cas_buf_ptr]
	mov word ptr cs:[xios_cas_buf_ptr], bx
	sub bx, ax			; 0C895
	ret

cas_write_leader_and_header:		; 0C898
	cli
	push bx
	push cx
	mov ax, PCB_TCR_EN OR PCB_TCR_INH OR PCB_TCR_RTG OR PCB_TCR_ALT OR PCB_TCR_CONT	; 0xC013: internt ur, MAXB, continuous
	mov dx, PORT_PCB_T0_CON
	out dx, ax
	mov ax, 5DCh
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	call cas_delay_motor_settle
	mov ax, 1
	out PORT_PPI_CTRL, ax
	mov cx, 7E8h

cas_write_leader_and_header__cas_write_leader_pulses:	; 0C8B8
	stc
	call cas_write_bit
	loop cas_write_leader_and_header__cas_write_leader_pulses
	clc
	call cas_write_bit
	mov al, byte ptr cs:[xios_cas_state]
	push ax
	call cas_write_byte
	pop ax
	cmp al, 3
	je cas_write_leader_and_header__cas_write_error_exit
	mov ax, word ptr cs:[xios_cas_block_num]
	push ax
	xchg ah, al			; 0C8D4  86 E0
	call cas_write_byte
	pop ax
	call cas_write_byte
	mov ax, word ptr cs:[xios_cas_byte_count]
	push ax
	xchg ah, al			; 0C8E2  86 E0
	call cas_write_byte
	pop ax
	call cas_write_byte
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_block_loop:	; 0C8ED
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh	; 0C8ED  mov word [cs:0x5b0a], 0xffff
	mov dx, PORT_NVRAM_BASE

cas_write_leader_and_header__cas_write_byte_loop:	; 0C8F7
	mov al, byte ptr [bx]
	call cas_write_byte
	jcxz cas_write_leader_and_header__cas_write_next_byte
	inc bx
	dec cx

cas_write_leader_and_header__cas_write_next_byte:	; 0C900
	dec dx
	jg cas_write_leader_and_header__cas_write_byte_loop
	mov ax, word ptr cs:[xios_cas_timeout_counter]
	not ax
	push ax
	xchg ah, al			; 0C90A  86 E0
	call cas_write_byte
	pop ax
	call cas_write_byte
	or cx, cx			; 0C913
	jne cas_write_leader_and_header__cas_write_block_loop
	push cx
	mov cx, 20h

cas_write_leader_and_header__cas_write_trailer_bits:	; 0C91B
	stc
	call cas_write_bit
	loop cas_write_leader_and_header__cas_write_trailer_bits
	pop cx
	jmp near ptr cas_write_leader_and_header__cas_write_finish_ports

cas_write_leader_and_header__cas_write_error_exit:	; 0C925
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_finish_ports:	; 0C927
	mov ax, 0
	out PORT_PPI_CTRL, ax
	mov ax, 3
	out PORT_PPI_CTRL, ax
	sub ax, ax			; 0C931
	call rtc_sync_sysdat_clock
	sti
	ret

cas_write_byte:				; 0C938
	push cx
	push ax
	mov ch, al			; 0C93A
	mov cl, 8

cas_write_byte__cas_write_bits_loop:	; 0C93E
	rcl ch, 1
	pushf
	call cas_write_bit
	popf
	call cas_calc_crc_step
	dec cl
	jne cas_write_byte__cas_write_bits_loop
	pop ax
	pop cx
	ret

cas_write_bit:				; 0C94F
	mov ax, 5DCh
	jb cas_write_bit__cas_write_bit_zero
	mov ax, 2EEh

cas_write_bit__cas_write_bit_zero:	; 0C957
	push dx
	push ax

cas_write_bit__cas_write_bit_toggle:	; 0C959
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h		; 0C95D  25 20 00
	je cas_write_bit__cas_write_bit_toggle
	in ax, dx
	and ax, word ptr 0FFDFh		; 0C963  25 DF FF
	out dx, ax
	pop ax
	push ax
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax

cas_write_bit__cas_write_bit_done:	; 0C96D
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h		; 0C971  25 20 00
	je cas_write_bit__cas_write_bit_done
	in ax, dx
	and ax, word ptr 0FFDFh		; 0C977  25 DF FF
	out dx, ax
	pop ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	pop dx
	ret

cas_calc_crc_step:			; 0C982
	mov ax, word ptr cs:[xios_cas_timeout_counter]
	rcr ax, 1
	rcl ax, 1
	clc
	jno cas_calc_crc_step__cas_crc_done
	xor ax, 810h
	stc

cas_calc_crc_step__cas_crc_done:	; 0C991
	rcl ax, 1
	mov word ptr cs:[xios_cas_timeout_counter], ax
	ret

cas_delay_motor_settle:			; 0C998
	mov ax, 2
	out PORT_PPI_CTRL, ax
	mov bl, 96h

cas_delay_motor_settle__cas_delay_loop:	; 0C99F
	mov cx, 0FA0h

cas_delay_motor_settle__cas_delay_inner_loop:	; 0C9A2
	loop cas_delay_motor_settle__cas_delay_inner_loop
	dec bl
	jne cas_delay_motor_settle__cas_delay_loop
	ret

rtc_sync_sysdat_clock:			; 0C9A9
	push dx
	push ax
	push es
	push bx
	mov ax, word ptr cs:[xios_sysdat_segment_val]
	mov es, ax
	mov bx, 0
	mov al, RTC_REG_SEC
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_SEC], al
	mov al, RTC_REG_MIN
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_MIN], al
	mov al, RTC_REG_HOUR
	call rtc_read_reg
	mov byte ptr es:[bx + SYSDAT_TOD_HR], al
	pop bx
	pop es
	pop ax
	pop dx
	ret

stack_swap_context:			; 0C9D9
	pop ax
	pop bx
	pop ds
	push ds
	push bx
	push ax
	ret

xios_prn_reserve_flag   db 00h		; 0C9E0 (CS:5E40)
xios_prn_reserve_timer  db 00h		; 0C9E1 (CS:5E41)
xios_fdc_reserve_flag   db 00h		; 0C9E2 (CS:5E42)
xios_prn_client_mode    db 00h		; 0C9E3 (CS:5E43)
xios_fdc_client_mode    db 00h		; 0C9E4 (CS:5E44)
xios_prn_pending_flag   db 00h		; 0C9E5 (CS:5E45)

vmenu_clear_line_buffer:		; 0C9E6
	push es
	mov di, offset vmenu_line_buffer
	push di
	push di
	push ds
	pop es
	mov cx, 50h
	mov al, 20h
	rep stosb
	lodsb
	mov cl, al			; 0C9F6
	pop di
	rep movsb
	pop cx
	mov dx, cs
	pop es
	call io_statline
	ret

; INT 28H Function 41 — Reserve/release DPC parallel interface (Manual p. 209)
; Entry: AL=41, AH=1 (reserver) eller AH=2 (frigiv)
; Return: Undefined
int28_fn_41_dpc_parallel:		; 0CA03 (Reserver/frigiv DPC interface)
	push ax
	push es
	call int28_fn_04_get_autoconfig
	add si, AUTOCONF_NUM_FLOPPIES
	mov al, byte ptr [si]
	cmp al, 0
	pop es
	pop ax
	je dpc_prn_reserve_done
	cmp ah, 1
	jne dpc_prn_reserve_wait
	mov byte ptr cs:[xios_prn_client_mode], 0FFh

dpc_reserve_printer:			; 0CA1E
	mov dx, PORT_PRN_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	je dpc_reserve_printer__prn_reserve_poll
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, word ptr cs:[sysdat_rlr]
	mov es, word ptr [si + PD_UDA]
	mov si, offset xios_msg_shared_prn
	call vmenu_clear_line_buffer
	pop dx
	pop cx
	pop es
	pop ds
	mov cl, RTM_SVC_FLAG_WAIT
	mov dl, 2
	call rtm_process_svc_call
	mov byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov cx, 0FFFFh
	call io_statline

dpc_reserve_printer__prn_reserve_poll:	; 0CA54
	cmp byte ptr cs:[xios_prn_pending_flag], 0FFh
	mov byte ptr cs:[xios_prn_pending_flag], 0
	mov byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 0Ah
	jne dpc_reserve_printer__prn_reserve_ok
	ret

dpc_reserve_printer__prn_reserve_ok:	; 0CA6F
	xor ax, ax			; 0CA6F
	ret

dpc_prn_reserve_wait:			; 0CA72
	cmp ah, 2
	jne dpc_prn_reserve_done
	mov byte ptr cs:[xios_prn_client_mode], 0
	ret

dpc_prn_reserve_done:			; 0CA7E
	mov ax, 0FFFFh
	ret

dpc_release_printer:			; 0CA82
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	jne dpc_release_printer__ret
	cmp byte ptr cs:[xios_prn_reserve_timer], 0
	je dpc_release_printer__release
	dec byte ptr cs:[xios_prn_reserve_timer]
	jmp near ptr dpc_release_printer__ret

dpc_release_printer__release:
	cmp byte ptr cs:[xios_prn_client_mode], 0FFh
	je dpc_release_printer__ret
	mov dx, PORT_PRN_RELEASE
	out dx, al
	xor ax, ax			; 0CAA6
	mov byte ptr cs:[xios_prn_reserve_flag], 0
	mov byte ptr cs:[xios_prn_reserve_timer], 0
dpc_release_printer__ret:
	ret

; INT 28H Function 42 — Reserve/release shared disk (Manual p. 209)
; Entry: AL=42, AH=1 (reserver) eller AH=2 (frigiv)
; Return: Undefined
int28_fn_42_shared_disk:		; 0CAB5 (Reserver/frigiv delt disk)
	push ax
	push es
	call int28_fn_04_get_autoconfig
	add si, AUTOCONF_NUM_FLOPPIES
	mov al, byte ptr es:[si]
	cmp al, 0
	pop es
	pop ax
	je shared_disk_error_ret
	cmp ah, 1
	jne shared_disk_client_mode
	mov byte ptr cs:[xios_fdc_client_mode], 0FFh

dpc_reserve_fdc:			; 0CAD1
	mov byte ptr cs:[xios_fdc_reserve_flag], 0
	mov dx, PORT_FDC_RESERVE
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 80h
	je dpc_reserve_fdc__ret
	push ds
	push es
	push cx
	push dx
	push cs
	pop ds
	mov si, word ptr cs:[sysdat_rlr]
	mov es, word ptr [si + PD_UDA]
	mov si, offset xios_msg_shared_fdc
	call vmenu_clear_line_buffer
	pop dx
	pop cx
	pop es
	pop ds
	mov dl, 1
	mov cl, RTM_SVC_FLAG_WAIT
	call rtm_process_svc_call
	mov cx, 0FFFFh
	call io_statline
dpc_reserve_fdc__ret:			; 0CB07
	ret

shared_disk_client_mode:		; 0CB08
	cmp ah, 2
	jne shared_disk_error_ret
	mov byte ptr cs:[xios_fdc_client_mode], 0
	ret

shared_disk_error_ret:			; 0CB14
	mov ax, 0FFFFh
	ret

dpc_check_fdc_release:			; 0CB18
	cmp byte ptr cs:[xios_fdc_reserve_flag], 0FFh
	jne dpc_check_fdc_release__ret
	cmp byte ptr cs:[xios_fdc_client_mode], 0FFh
	je dpc_check_fdc_release__ret
	mov ax, word ptr cs:[sysdat_nlstdev]
	and ax, 0EFFFh
	jne dpc_check_fdc_release__ret

dpc_check_fdc_release__release:
	mov dx, PORT_FDC_RELEASE
	out dx, al
	mov byte ptr cs:[xios_fdc_reserve_flag], 0
dpc_check_fdc_release__ret:
	ret

dpc_release_shared_devices:		; 0CB3C
	call dpc_check_fdc_release
	call dpc_release_printer
	ret

XIOS ENDS
END
