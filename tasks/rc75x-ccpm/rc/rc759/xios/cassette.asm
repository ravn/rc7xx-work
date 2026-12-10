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
int28_fn_26_cas_read_hdr:		; Båndoptager læs filhoved
	call stack_swap_context
	mov bx, dx
	mov word ptr cs:[xios_cas_block_num], 0
	mov byte ptr cs:[xios_cas_state], 1
	mov word ptr cs:[xios_cas_byte_count], cx
	call cas_stop_motor_and_timer
	xchg bx, dx
	xchg bx, cx
	ret

; INT 28H Function 27 — Write file header on cassette tape (Manual p. 202)
; Entry:  AL=27, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_27_cas_write_hdr:		; Båndoptager skriv filhoved
	call stack_swap_context
	mov bx, dx
	mov word ptr cs:[xios_cas_block_num], 0
	mov word ptr cs:[xios_cas_byte_count], cx
	mov byte ptr cs:[xios_cas_state], 1
	call cas_write_leader_and_header
	mov dx, bx
	ret

; INT 28H Function 28 — Read next data record from cassette tape (Manual p. 203)
; Entry:  AL=28, CX=max bytes to read, DX=input buffer offset, [SP+0]=buffer segment
; Return: AL=0 ok / 1 CRC err / 2 no data / 3 no leader / 4 wrong rec# / 5 EOF
;         CX=bytes read, DX=next byte offset; AH, BX undefined; stack unchanged
int28_fn_28_cas_read_data:		; Båndoptager læs datablok
	call stack_swap_context
	mov bx, dx
	mov byte ptr cs:[xios_cas_state], 2
	inc word ptr cs:[xios_cas_block_num]
	mov word ptr cs:[xios_cas_byte_count], cx
	call cas_stop_motor_and_timer
	xchg bx, dx
	xchg bx, cx
	ret

; INT 28H Function 29 — Write next data record on cassette tape (Manual p. 204)
; Entry:  AL=29, CX=bytes to write, DX=output buffer offset, [SP+0]=buffer segment
; Return: AX,CX=0, BX undefined, DX=next byte offset; stack unchanged
int28_fn_29_cas_write_data:		; Båndoptager skriv datablok
	call stack_swap_context
	mov bx, dx
	mov byte ptr cs:[xios_cas_state], 2
	mov word ptr cs:[xios_cas_byte_count], cx
	inc word ptr cs:[xios_cas_block_num]
	call cas_write_leader_and_header
	mov dx, bx
	ret

; INT 28H Function 40 — Write end of file record on cassette tape (Manual p. 208)
; Entry:  AL=40
; Return: AX=0
int28_fn_40_cas_write_eof:		; Båndoptager skriv EOF-blok
	call stack_swap_context
	mov bx, dx
	mov byte ptr cs:[xios_cas_state], 3
	mov word ptr cs:[xios_cas_byte_count], 0
	inc word ptr cs:[xios_cas_block_num]
	call cas_write_leader_and_header
	mov dx, bx
	ret

; Stop kassettebåndmotor, synkroniser RTC til SYSDAT og re-enable interrupts.
cas_stop_motor_and_timer:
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

cas_stop_motor_and_timer__cas_stop_poll:
	in al, PORT_PPI_PORTA
	and al, 1
	mov byte ptr cs:[xios_cas_last_bit], al
	mov dx, 3F7Ah

cas_stop_motor_and_timer__cas_stop_turn_off:
	dec dx
	jne cas_stop_motor_and_timer__cas_stop_check_motor
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_type_check

cas_stop_motor_and_timer__cas_stop_check_motor:
	call cas_read_bit_period
	jcxz cas_stop_motor_and_timer__cas_stop_turn_off
	mov cx, 512h
	mov dx, 465h

cas_stop_motor_and_timer__cas_stop_done:
	push cx
	call cas_read_bit_period
	or cx, cx
	pop cx
	je cas_stop_motor_and_timer__cas_stop_poll
	cmp dx, bx
	jcxz cas_stop_motor_and_timer__cas_read_header_loop
	jae cas_stop_motor_and_timer__cas_stop_poll
	loop cas_stop_motor_and_timer__cas_stop_done

cas_stop_motor_and_timer__cas_read_header_loop:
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
	mov ah, al
	call cas_read_byte
	cmp ax, word ptr cs:[xios_cas_block_num]
	mov al, 4
	push ax
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	pop ax
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	cmp ax, cx
	jae cas_stop_motor_and_timer__cas_read_record_block
	mov cx, ax

cas_stop_motor_and_timer__cas_read_record_block:
	push cx

cas_stop_motor_and_timer__cas_read_record_retry:
	mov ax, 0
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh
	mov dx, PORT_NVRAM_BASE

cas_stop_motor_and_timer__cas_read_record_loop:
	call cas_read_byte
	jb cas_stop_motor_and_timer__cas_read_error_eof
	jcxz cas_stop_motor_and_timer__cas_read_record_next
	mov byte ptr [bx], al
	inc bx
	dec cx

cas_stop_motor_and_timer__cas_read_record_next:
	dec dx
	jg cas_stop_motor_and_timer__cas_read_record_loop
	call cas_read_byte
	mov ah, al
	call cas_read_byte
	not ax
	cmp word ptr cs:[xios_cas_timeout_counter], 1D0Fh
	mov al, 0
	jne cas_stop_motor_and_timer__cas_read_crc_error
	jcxz cas_stop_motor_and_timer__cas_read_success_ret
	jmp near ptr cas_stop_motor_and_timer__cas_read_record_retry

cas_stop_motor_and_timer__cas_read_error_eof:
	mov al, 1

cas_stop_motor_and_timer__cas_read_crc_error:
	inc al

cas_stop_motor_and_timer__cas_read_success_ret:
	pop dx
	sub dx, cx
	push ax
	test al, 3
	jne cas_stop_motor_and_timer__cas_read_hdr_done
	call cas_read_byte
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_done

cas_stop_motor_and_timer__cas_read_data_record:
	dec si
	je cas_stop_motor_and_timer__cas_read_record_type_check
	jmp near ptr cas_stop_motor_and_timer__cas_stop_poll

cas_stop_motor_and_timer__cas_read_record_type_check:
	mov al, 3
	jmp near ptr cas_stop_motor_and_timer__cas_read_hdr_crc_ok

cas_stop_motor_and_timer__cas_read_valid_header:
	cmp byte ptr cs:[xios_cas_state], 1
	je cas_stop_motor_and_timer__cas_read_data_record
	mov al, 5

cas_stop_motor_and_timer__cas_read_hdr_crc_ok:
	pop si
	pop cx
	pop bx
	sub dx, dx
	push ax

cas_stop_motor_and_timer__cas_read_hdr_done:
	mov ax, 3
	out PORT_PPI_CTRL, ax
	pop ax
	cmp ah, 1
	cmc
	call rtc_sync_sysdat_clock
	sti
	ret

; Læs 1 byte (8 bit) fra kassettebånd via kant-perioder og opdatér CRC (CF=1 ved fejl).
cas_read_byte:
	push bx
	push cx
	push ax
	mov cl, 8

cas_read_byte__cas_read_bits_loop:
	push cx
	call cas_read_bit_period
	jcxz cas_read_byte__cas_read_bit_done
	push bx
	call cas_read_bit_period
	pop ax
	jcxz cas_read_byte__cas_read_bit_done
	add bx, ax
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
	mov al, ch
	clc

cas_read_byte__cas_read_bit_one:
	pop cx
	pop bx
	ret

cas_read_byte__cas_read_bit_done:
	pop cx
	pop ax
	stc
	jmp near ptr cas_read_byte__cas_read_bit_one

; Mål tid mellem to flanker på kassette-indgang (PPI Port A bit 0) via Timer 0 -> BX.
cas_read_bit_period:
	mov cx, 190h
	mov ah, byte ptr cs:[xios_cas_last_bit]

cas_read_bit_period__wait_edge:
	in al, PORT_PPI_PORTA
	and al, 1
	cmp al, ah
	loope cas_read_bit_period__wait_edge
	mov byte ptr cs:[xios_cas_last_bit], al
	push dx
	mov dx, PORT_PCB_T0_CNT
	in ax, dx
	pop dx
	mov bx, ax
	mov ax, word ptr cs:[xios_cas_buf_ptr]
	mov word ptr cs:[xios_cas_buf_ptr], bx
	sub bx, ax
	ret

; Skriv synk-leader, blokhoved, datablokke og CRC til kassettebånd via Timer 0.
cas_write_leader_and_header:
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

cas_write_leader_and_header__cas_write_leader_pulses:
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
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	mov ax, word ptr cs:[xios_cas_byte_count]
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_block_loop:
	mov word ptr cs:[xios_cas_timeout_counter], 0FFFFh
	mov dx, PORT_NVRAM_BASE

cas_write_leader_and_header__cas_write_byte_loop:
	mov al, byte ptr [bx]
	call cas_write_byte
	jcxz cas_write_leader_and_header__cas_write_next_byte
	inc bx
	dec cx

cas_write_leader_and_header__cas_write_next_byte:
	dec dx
	jg cas_write_leader_and_header__cas_write_byte_loop
	mov ax, word ptr cs:[xios_cas_timeout_counter]
	not ax
	push ax
	xchg ah, al
	call cas_write_byte
	pop ax
	call cas_write_byte
	or cx, cx
	jne cas_write_leader_and_header__cas_write_block_loop
	push cx
	mov cx, 20h

cas_write_leader_and_header__cas_write_trailer_bits:
	stc
	call cas_write_bit
	loop cas_write_leader_and_header__cas_write_trailer_bits
	pop cx
	jmp near ptr cas_write_leader_and_header__cas_write_finish_ports

cas_write_leader_and_header__cas_write_error_exit:
	pop cx
	pop bx

cas_write_leader_and_header__cas_write_finish_ports:
	mov ax, 0
	out PORT_PPI_CTRL, ax
	mov ax, 3
	out PORT_PPI_CTRL, ax
	sub ax, ax
	call rtc_sync_sysdat_clock
	sti
	ret

; Skriv 1 byte (MSB først) til kassettebånd og opdatér løbende CRC.
cas_write_byte:
	push cx
	push ax
	mov ch, al
	mov cl, 8

cas_write_byte__cas_write_bits_loop:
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

; Moduler 1 bit (CF=1 -> 1-puls, CF=0 -> 0-puls) via PCB Timer 0 MAXA/MAXB.
cas_write_bit:
	mov ax, 5DCh
	jb cas_write_bit__cas_write_bit_zero
	mov ax, 2EEh

cas_write_bit__cas_write_bit_zero:
	push dx
	push ax

cas_write_bit__cas_write_bit_toggle:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h
	je cas_write_bit__cas_write_bit_toggle
	in ax, dx
	and ax, word ptr 0FFDFh
	out dx, ax
	pop ax
	push ax
	mov dx, PORT_PCB_T0_MAXA
	out dx, ax

cas_write_bit__cas_write_bit_done:
	mov dx, PORT_PCB_T0_CON
	in ax, dx
	and ax, word ptr 20h
	je cas_write_bit__cas_write_bit_done
	in ax, dx
	and ax, word ptr 0FFDFh
	out dx, ax
	pop ax
	mov dx, PORT_PCB_T0_MAXB
	out dx, ax
	pop dx
	ret

; Opdatér 16-bit CRC (polynomium 0x0810) for én bit i CF.
cas_calc_crc_step:
	mov ax, word ptr cs:[xios_cas_timeout_counter]
	rcr ax, 1
	rcl ax, 1
	clc
	jno cas_calc_crc_step__cas_crc_done
	xor ax, 810h
	stc

cas_calc_crc_step__cas_crc_done:
	rcl ax, 1
	mov word ptr cs:[xios_cas_timeout_counter], ax
	ret

; Tænd kassettemotor (PPI bit 1) og vent fast opstartsforsinkelse.
cas_delay_motor_settle:
	mov ax, 2
	out PORT_PPI_CTRL, ax
	mov bl, 96h

cas_delay_motor_settle__cas_delay_loop:
	mov cx, 0FA0h

cas_delay_motor_settle__cas_delay_inner_loop:
	loop cas_delay_motor_settle__cas_delay_inner_loop
	dec bl
	jne cas_delay_motor_settle__cas_delay_loop
	ret

; Læs sekund/minut/time fra RTC og opdatér SYSDAT's TOD-felter.
rtc_sync_sysdat_clock:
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

; Hent callers DS-segment fra stakken og bevar returadresse/BX (bruges af INT 28h fn 26-29).
stack_swap_context:
	pop ax
	pop bx
	pop ds
	push ds
	push bx
	push ax
	ret

xios_prn_reserve_flag   db 00h
xios_prn_reserve_timer  db 00h
xios_fdc_reserve_flag   db 00h
xios_prn_client_mode    db 00h
xios_fdc_client_mode    db 00h
xios_prn_pending_flag   db 00h

; Skriv besked (CS:SI længde-præfikset) til 80-tegns statuslinje-buffer og vis den.
vmenu_clear_line_buffer:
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
	mov cl, al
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
int28_fn_41_dpc_parallel:		; Reserver/frigiv DPC interface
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

; Reserver delt DPC-printer; venter via RTM flag 2 og viser statuslinje hvis optaget.
dpc_reserve_printer:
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

dpc_reserve_printer__prn_reserve_poll:
	cmp byte ptr cs:[xios_prn_pending_flag], 0FFh
	mov byte ptr cs:[xios_prn_pending_flag], 0
	mov byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 0Ah
	jne dpc_reserve_printer__prn_reserve_ok
	ret

dpc_reserve_printer__prn_reserve_ok:
	xor ax, ax
	ret

; Håndter AH=2 (frigiv klient-reservation af DPC-printer); ellers fejl -1.
dpc_prn_reserve_wait:
	cmp ah, 2
	jne dpc_prn_reserve_done
	mov byte ptr cs:[xios_prn_client_mode], 0
	ret

; Returner AX=0FFFFh ved ukendt underfunktion eller manglende delt hardware.
dpc_prn_reserve_done:
	mov ax, 0FFFFh
	ret

; Frigiv DPC-printeren når nedtælleren udløber (hvis ikke klient-låst).
dpc_release_printer:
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
	xor ax, ax
	mov byte ptr cs:[xios_prn_reserve_flag], 0
	mov byte ptr cs:[xios_prn_reserve_timer], 0
dpc_release_printer__ret:
	ret

; INT 28H Function 42 — Reserve/release shared disk (Manual p. 209)
; Entry: AL=42, AH=1 (reserver) eller AH=2 (frigiv)
; Return: Undefined
int28_fn_42_shared_disk:		; Reserver/frigiv delt disk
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

; Reserver delt DPC-diskettecontroller (FDC); venter via RTM flag 1 hvis optaget.
dpc_reserve_fdc:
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
dpc_reserve_fdc__ret:
	ret

; Håndter AH=2 (frigiv klient-reservation af delt disk); ellers fejl -1.
shared_disk_client_mode:
	cmp ah, 2
	jne shared_disk_error_ret
	mov byte ptr cs:[xios_fdc_client_mode], 0
	ret

; Returner AX=0FFFFh ved fejl i delt disk-kald.
shared_disk_error_ret:
	mov ax, 0FFFFh
	ret

; Frigiv delt FDC hvis reserveret og ingen åbne netværks-/låse-enheder blokerer.
dpc_check_fdc_release:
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

; Periodisk oprydning: frigiv både delt FDC og delt printer hvis klar.
dpc_release_shared_devices:
	call dpc_check_fdc_release
	call dpc_release_printer
	ret

XIOS ENDS
END
