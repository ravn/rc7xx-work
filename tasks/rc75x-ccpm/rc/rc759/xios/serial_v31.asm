; =============================================================================
; RC759 Piccoline XIOS v3.1 — Modul SERIAL
; =============================================================================

io_auxin:
	mov al, 01Ah
	ret
io_auxout_loop:
	cmp dl, byte ptr cs:[00C12h]
	jc L_4A36
	mov al, 01Ah
	ret
L_4A36:
	mov dl, 005h
	call L_4A41
	ret
	dw L_4A41, L_4A41
	ret
L_4A41:
	cli
	call sio_check_rx_status
	jnz L_4A53
L_4A47:
	push bx
	or byte ptr [BX+01Ah], 004h
	mov dx, word ptr [BX+014h]
	call rtm_timer_wait
	pop bx
L_4A53:
	mov ax, word ptr [BX+002h]
	cmp word ptr [BX+008h], ax
	jz L_4A47
	db 2Dh, 0Ah, 00h				; sub ax, 000Ah
	cmp word ptr [BX+008h], ax
	jnz L_4A76
	cmp byte ptr [BX+01Dh], 001h
	jnz L_4A76
	or byte ptr [BX+01Bh], 020h
	test byte ptr [BX+01Bh], 001h
	jz L_4A76
	call L_4B4E
L_4A76:
	mov si, word ptr [BX+004h]
	push es
	mov es, word ptr [BX]
	mov al, byte ptr es:[SI]
	pop es
	mov ah, 000h
	inc word ptr [BX+004h]
	mov dx, word ptr [BX+002h]
	dec dx
	and word ptr [BX+004h], dx
	inc word ptr [BX+008h]
	sti
	ret
sio_check_rx_status:
	call L_4C9A
	mov ax, word ptr [BX+002h]
	cmp word ptr [BX+008h], ax
	mov ax, 00000h
	jz L_4AA2
	mov ax, 000FFh
L_4AA2:
	or ax, ax
	ret
	ret
	dec ax
	ret
io_auxout:
	ret
io_conout_aux_route:
	cmp dl, byte ptr cs:[00C12h]
	jc L_4AB1
	ret
L_4AB1:
	mov dl, 005h
	call L_4ABB
	ret
	dw L_4ABB, L_4ABB
L_4ABB:
	call L_4C9A
	pushf
	cli
	cmp word ptr [BX+012h], +000h
	jnz L_4AD4
	push bx
	push cx
	or byte ptr [BX+01Bh], 004h
	mov dx, word ptr [BX+016h]
	call rtm_timer_wait
	pop cx
	pop bx
L_4AD4:
	mov si, word ptr [BX+010h]
	push es
	mov es, word ptr [BX+00Ah]
	mov byte ptr es:[SI], cl
	pop es
	inc word ptr [BX+010h]
	mov ax, word ptr [BX+00Ch]
	dec ax
	and word ptr [BX+010h], ax
	dec word ptr [BX+012h]
	test byte ptr [BX+01Bh], 001h
	jz L_4AF5
	call L_4B4E
L_4AF5:
	popf
	ret
int28_fn_25_reserved:
	cmp dl, byte ptr cs:[00C12h]
	jnc L_4B05
	mov dl, 005h
	mov bx, 00001h
	jmp short L_4B06
L_4B05:
	ret
L_4B06:
	call L_4C9A
	pushf
	cli
	mov byte ptr [BX+01Ch], cl
	or byte ptr [BX+01Bh], 008h
	test byte ptr [BX+01Bh], 001h
	jz L_4B1B
	call L_4B4E
L_4B1B:
	mov dx, word ptr [BX+018h]
	call rtm_timer_wait
	popf
	ret
L_4B23:
	call xios_switch_to_priv_stack
	mov bx, offset serial_cb
	mov dx, word ptr [BX+025h]
	call L_4C92
	call L_4B4E
	cmp word ptr [BX+012h], +000h
	jz L_4B4B
	test byte ptr [BX+01Bh], 004h
	jz L_4B4B
	and byte ptr [BX+01Bh], 0FBh
	mov dx, word ptr [BX+016h]
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch
L_4B4B:
	jmp near ptr xios_isr_exit_iret
L_4B4E:
	test byte ptr [BX+01Bh], 008h
	jz L_4B67
	mov al, byte ptr [BX+01Ch]
	call L_4BBB
	and byte ptr [BX+01Bh], 0F7h
	push bx
	mov dx, word ptr [BX+018h]
	call rtm_set_flag
	pop bx
	ret
L_4B67:
	test byte ptr [BX+01Bh], 010h
	jz L_4B77
	mov al, 013h
	call L_4BBB
	and byte ptr [BX+01Bh], 0EFh
	ret
L_4B77:
	test byte ptr [BX+01Bh], 020h
	jz L_4B87
	mov al, 011h
	call L_4BBB
	and byte ptr [BX+01Bh], 0DFh
	ret
L_4B87:
	test byte ptr [BX+01Bh], 002h
	jz L_4B92
	or byte ptr [BX+01Bh], 001h
	ret
L_4B92:
	mov ax, word ptr [BX+012h]
	cmp ax, word ptr [BX+00Ch]
	jnz L_4B9F
	or byte ptr [BX+01Bh], 001h
	ret
L_4B9F:
	mov si, word ptr [BX+00Eh]
	push es
	mov es, word ptr [BX+00Ah]
	mov al, byte ptr es:[SI]
	pop es
	inc word ptr [BX+00Eh]
	mov dx, word ptr [BX+00Ch]
	dec dx
	and word ptr [BX+00Eh], dx
	inc word ptr [BX+012h]
	call L_4BBB
	ret
L_4BBB:
	mov dx, word ptr [BX+023h]
	out dx, al
	and byte ptr [BX+01Bh], 0FEh
	ret
L_4BC4:
	call L_4C92
	jmp near ptr xios_isr_exit_iret
L_4BCA:
	mov dx, word ptr [BX+027h]
	in al, dx
	test al, 038h
	jnz L_4BD3
	ret
L_4BD3:
	test al, 020h
	jz L_4BDC
	inc byte ptr cs:[L_4CD9]
L_4BDC:
	test al, 010h
	jz L_4BE5
	inc byte ptr cs:[L_4CDB]
L_4BE5:
	test al, 008h
	jz L_4BEE
	inc byte ptr cs:[L_4CDA]
L_4BEE:
	mov al, byte ptr cs:[L_4CD7]
	or al, 010h
	mov dx, word ptr [BX+025h]
	out dx, al
	ret
L_4BF9:
	call xios_switch_to_priv_stack
	mov bx, offset serial_cb
	mov dx, word ptr [BX+023h]
	in al, dx
	push ax
	call L_4C92
	call L_4BCA
	pop ax
	cmp byte ptr [BX+01Dh], 001h
	jnz L_4C59
	push ax
	db 25h, 7Fh, 00h				; and ax, 007Fh
	cmp al, 013h
	pop ax
	jnz L_4C21
	or byte ptr [BX+01Bh], 002h
L_4C1E:
	jmp near ptr xios_isr_exit_iret
L_4C21:
	cmp al, 011h
	jnz L_4C3A
	test byte ptr [BX+01Bh], 002h
	jz L_4C1E
	and byte ptr [BX+01Bh], 0FDh
	test byte ptr [BX+01Bh], 001h
	jz L_4C1E
	call L_4B4E
	jmp short L_4C1E
L_4C3A:
	cmp word ptr [BX+008h], +021h
	jnz L_4C59
	or byte ptr [BX+01Bh], 010h
	test byte ptr [BX+01Bh], 001h
	jz L_4C59
	push ax
	push dx
	mov dx, 00302h
L_4C4F:
	in al, dx
	and al, 001h
	jz L_4C4F
	pop dx
	call L_4B4E
	pop ax
L_4C59:
	cmp word ptr [BX+008h], +000h
	ja L_4C66
	inc byte ptr cs:[01233h]
	jmp short L_4C1E
L_4C66:
	mov si, word ptr [BX+006h]
	push es
	mov es, word ptr [BX]
	mov byte ptr es:[SI], al
	pop es
	inc word ptr [BX+006h]
	mov ax, word ptr [BX+002h]
	dec ax
	and word ptr [BX+006h], ax
	dec word ptr [BX+008h]
	test byte ptr [BX+01Ah], 004h
	jz L_4C1E
	mov dx, word ptr [BX+014h]
	push bx
	call rtm_set_flag
	pop bx
	and byte ptr [BX+01Ah], 0FBh
	jmp near ptr xios_isr_exit_dispatch
L_4C92:
	mov dx, 0FF22h
	mov ax, 08000h
	out dx, ax
	ret
L_4C9A:
	mov dx, 00002h
	mov bx, offset serial_cb
	ret
int28_fn_18_reserved:
	mov bx, offset serial_cb
	pushf
	cli
	mov byte ptr [BX+01Dh], dl
	call serial_reset_buffers_4849
	popf
	ret
; --- Data 4CAEh..4CDCh (serial_cb & status) ---
sio_chan_a_ctrl_block LABEL SIO_CHAN
serial_cb:
	db 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h, 000h
	db 000h, 000h, 000h, 000h, 00Dh, 000h, 00Eh, 000h, 011h, 000h, 001h, 001h, 000h, 000h, 000h, 000h
	db 07Fh, 014h, 000h, 000h, 003h, 002h, 003h, 002h, 003h
L_4CD7:
	db 000h, 000h
L_4CD9:
	db 000h
L_4CDA:
	db 000h
L_4CDB:
	db 000h
L_4CDC:
	pop ax
	pop ds
	push ds
	push ax
	mov word ptr cs:[L_528B], dx
	mov word ptr cs:[L_528D], dx
	mov word ptr cs:[L_528F], ds
	call L_5077
	jnc L_4CFA
	mov si, 00000h
	jmp near ptr L_4D27
L_4CFA:
	mov word ptr cs:[L_52A4], 00000h
	mov word ptr cs:[L_5299], 00000h
	mov word ptr cs:[L_5295], 00000h
	call L_504C
	cmp al, 000h
	jz L_4D1C
	mov bx, offset L_5213
	jmp near ptr L_5010
L_4D1C:
	mov si, word ptr cs:[L_528D]
	dec si
	sub si, word ptr cs:[L_528B]
L_4D27:
	mov ax, word ptr cs:[L_52A4]
	or ax, word ptr cs:[L_5299]
	ret
L_4D31:
	mov word ptr cs:[L_52A4], 00009h
	jmp near ptr L_4D1C
L_4D3B:
	call L_50E7
	mov dx, 003E8h
	call L_5154
	jmp near ptr L_4CFA
L_4D47:
	call L_50F1
	mov dx, 003E8h
	call L_5154
	jmp near ptr L_4CFA
L_4D53:
	mov dx, 00006h
	call L_51D5
L_4D59:
	mov cx, 0000Ah
L_4D5C:
	mov dx, 00064h
	call L_5154
	call L_50A2
	test al, 004h
	jnz L_4D7D
	loop L_4D5C
	cmp word ptr cs:[L_5299], +000h
	jz L_4D59
	mov word ptr cs:[L_52A4], 00002h
	jmp near ptr L_4D1C
L_4D7D:
	mov cx, 0000Ch
L_4D80:
	call L_50A2
	test al, 004h
	jz L_4D92
	mov dx, 00064h
	call L_5154
	loop L_4D80
	jmp near ptr L_4CFA
L_4D92:
	cmp word ptr cs:[L_5299], +000h
	jz L_4D59
	mov word ptr cs:[L_52A4], 00003h
	jmp near ptr L_4D1C
L_4DA4:
	call L_50A9
	jmp near ptr L_4CFA
L_4DAA:
	mov dx, 00014h
	call L_51D5
	call L_516D
	jnc L_4DB8
	jmp near ptr L_4D1C
L_4DB8:
	jmp near ptr L_4CFA
L_4DBB:
	call L_504C
	mov bx, offset L_5240
	jmp near ptr L_5010
L_4DC4:
	mov byte ptr cs:[L_52AC], 0A4h
	jmp near ptr L_4DD6
L_4DCD:
	mov byte ptr cs:[L_52AC], 0A5h
	jmp near ptr L_4DD6
L_4DD6:
	mov byte ptr cs:[L_52B3], 004h
	mov byte ptr cs:[L_52B2], 004h
	jmp near ptr L_4E0F
L_4DE5:
	mov byte ptr cs:[L_52B3], 006h
	mov byte ptr cs:[L_52B2], 000h
	mov byte ptr cs:[L_52AC], 0AFh
	jmp near ptr L_4E0F
L_4DFA:
	mov byte ptr cs:[L_52B3], 000h
	mov byte ptr cs:[L_52B2], 006h
	mov byte ptr cs:[L_52AC], 08Fh
	jmp near ptr L_4E0F
L_4E0F:
	call L_510F
	mov byte ptr cs:[L_529E], 08Ah
	mov byte ptr cs:[L_529F], 001h
	call L_5101
	jmp near ptr L_4CFA
L_4E24:
	mov word ptr cs:[L_52A4], 00006h
	jmp near ptr L_4D1C
L_4E2E:
	mov bx, offset L_5273
	mov dx, offset L_50C6
	jmp short L_4E3C
L_4E36:
	mov bx, offset L_524F
	mov dx, offset L_5129
L_4E3C:
	mov word ptr cs:[L_5293], bx
	mov word ptr cs:[L_5291], dx
	call L_504C
	call L_502C
	jnc L_4E58
	mov word ptr cs:[L_52A4], 00005h
	jmp near ptr L_4D1C
L_4E58:
	cmp al, 000h
	jz L_4E6B
	call dx
	mov bx, word ptr cs:[L_5293]
	mov dx, word ptr cs:[L_5291]
	jmp near ptr L_4E3C
L_4E6B:
	jmp near ptr L_4CFA
	mov word ptr cs:[L_52A4], 00004h
	jmp near ptr L_4D1C
L_4E78:
	call L_51EB
	jg L_4E80
	mov ax, 00001h
L_4E80:
	mov cx, ax
L_4E82:
	mov dx, 003E8h
	call L_5154
	loop L_4E82
	jmp near ptr L_4CFA
L_4E8D:
	mov dx, 00000h
	call L_51D5
	call L_50F1
	mov dx, 003E8h
	call L_5154
	mov al, 000h
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	call L_5060
	mov dx, 00514h
	call L_5154
	cmp word ptr cs:[L_5299], +000h
	jz L_4EB8
	jmp near ptr L_4D1C
L_4EB8:
	jmp near ptr L_4CFA
L_4EBB:
	call L_50E7
	mov dx, 003E8h
	call L_5154
	call L_50E7
	mov byte ptr cs:[L_52AC], 0A5h
	call L_510F
	and byte ptr cs:[L_52AC], 07Fh
	call L_510F
	mov cx, 00037h
L_4EDC:
	mov dx, 00064h
	call L_5154
	loop L_4EDC
	or byte ptr cs:[L_52AC], 080h
	call L_510F
	jmp near ptr L_4CFA
L_4EF0:
	cmp dl, 002h
	jnz L_4F2B
	mov word ptr cs:[L_52A6], 0028Ah
	mov word ptr cs:[L_52A8], 0028Ch
	mov word ptr cs:[L_52AA], 0028Ch
	mov byte ptr cs:[L_529D], 001h
	mov byte ptr cs:[L_52A0], 002h
	mov word ptr cs:[L_52A2], 00019h
	call L_51BF
	jnc L_4F58
	mov byte ptr cs:[L_52A1], 000h
	jmp near ptr L_4F7F
L_4F2B:
	cmp dl, 000h
	jnz L_4F7F
	mov word ptr cs:[L_52A6], 00250h
	mov word ptr cs:[L_52A8], 00260h
	mov word ptr cs:[L_52AA], 00260h
	mov byte ptr cs:[L_529D], 001h
	mov byte ptr cs:[L_52A0], 000h
	mov word ptr cs:[L_52A2], 0000Ch
L_4F58:
	mov byte ptr cs:[L_52AC], 0A4h
	mov byte ptr cs:[L_529E], 000h
	mov byte ptr cs:[L_529F], 000h
	call L_510F
	mov byte ptr cs:[L_52AD], 080h
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	mov byte ptr cs:[L_52A1], 0FFh
L_4F7F:
	ret
L_4F80:
	cmp byte ptr cs:[L_529D], 000h
	jz L_4F91
	cmp dl, byte ptr cs:[L_52A0]
	jnz L_4F91
	clc
	ret
L_4F91:
	stc
	ret
L_4F93:
	cmp word ptr cs:[L_5295], +000h
	jle L_4FC0
	dec word ptr cs:[L_5295]
	jg L_4FC0
	mov word ptr cs:[L_5295], 00000h
	mov word ptr cs:[L_5299], 08000h
	cmp word ptr cs:[L_5297], +000h
	jz L_4FC0
	mov dx, word ptr cs:[L_52A2]
	call rtm_set_flag
L_4FC0:
	ret
L_4FC1:
	mov bx, offset xios_nvram_table
	mov dl, byte ptr [BX+033h]
	cmp dl, 010h
	jl L_4FF2
	mov cl, 004h
	shr dl, cl
	dec dl
	shl dl, 1
	cmp byte ptr cs:[L_529D], 001h
	jnz L_4FEE
	cmp dl, byte ptr cs:[L_52A0]
	jz L_4FF1
	cmp byte ptr cs:[L_52A0], 002h
	jnz L_4FEE
	call L_51CE
L_4FEE:
	call L_4EF0
L_4FF1:
	ret
L_4FF2:
	cmp byte ptr cs:[L_52A0], 002h
	jnz L_4FFD
	call L_51CE
L_4FFD:
	mov byte ptr cs:[L_529D], 000h
	mov byte ptr cs:[L_52A0], 0FFh
	mov byte ptr cs:[L_52A1], 000h
	ret
L_5010:
	test al, 040h
	jz L_5016
	and al, 0DFh
L_5016:
	mov ah, byte ptr cs:[BX]
	cmp ah, 0FFh
	jz L_5028
	cmp al, ah
	jz L_5028
	add bx, +003h
	jmp near ptr L_5016
L_5028:
	jmp word ptr cs:[BX+001h]
L_502C:
	test al, 040h
	jz L_5032
	and al, 0DFh
L_5032:
	mov ah, byte ptr cs:[BX]
	cmp ah, 0FFh
	jz L_504A
	cmp al, ah
	jz L_5044
	add bx, +002h
	jmp near ptr L_5032
L_5044:
	mov al, byte ptr cs:[BX+001h]
	clc
	ret
L_504A:
	stc
	ret
L_504C:
	lds si, dword ptr cs:[L_528D]
L_5051:
	lodsb
	cmp al, 000h
	jz L_505A
	cmp al, 020h
	jle L_5051
L_505A:
	mov word ptr cs:[L_528D], si
	ret
L_5060:
	mov word ptr cs:[L_5297], 000FFh
	mov dx, word ptr cs:[L_52A2]
	call rtm_timer_wait
	mov word ptr cs:[L_5297], 00000h
	ret
L_5077:
	cmp byte ptr cs:[L_529D], 000h
	jz L_5099
	cmp byte ptr cs:[L_52A0], 002h
	jnz L_5097
	cmp byte ptr cs:[L_52A1], 0FFh
	jz L_5097
	call L_51BF
	jc L_5099
	call L_4F58
L_5097:
	clc
	ret
L_5099:
	mov word ptr cs:[L_52A4], 00001h
	stc
	ret
L_50A2:
	mov dx, word ptr cs:[L_52AA]
	in al, dx
	ret
L_50A9:
	mov al, byte ptr cs:[L_52AD]
	or al, 008h
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	mov dx, 003E8h
	call L_5154
	mov al, byte ptr cs:[L_52AD]
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	ret
L_50C6:
	mov cl, al
	xor ch, ch
L_50CA:
	push cx
	call L_50F1
	mov dx, 00040h
	call L_5154
	call L_50E7
	mov dx, 00020h
	call L_5154
	pop cx
	loop L_50CA
	mov dx, 001D0h
	call L_5154
	ret
L_50E7:
	mov byte ptr cs:[L_529E], 080h
	call L_5101
	ret
L_50F1:
	mov byte ptr cs:[L_529E], 000h
	mov byte ptr cs:[L_529F], 000h
	call L_5101
	ret
L_5101:
	mov ax, offset L_52AF
	push cs
	push ax
	mov ax, 00018h
	int 028h
	add sp, +004h
	ret
L_510F:
	mov dx, word ptr cs:[L_52A6]
	mov al, byte ptr cs:[L_52AC]
	out dx, al
	mov al, byte ptr cs:[L_52AD]
	or al, 001h
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	xor al, 001h
	out dx, al
	ret
L_5129:
	mov dx, word ptr cs:[L_52A6]
	out dx, al
	mov al, byte ptr cs:[L_52AD]
	or al, 002h
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	mov dx, 00050h
	call L_5154
	mov al, byte ptr cs:[L_52AD]
	and al, 0FDh
	mov dx, word ptr cs:[L_52A8]
	out dx, al
	mov dx, 00078h
	call L_5154
	ret
L_5154:
	push cx
	mov ax, dx
	mov cl, byte ptr cs:[crt_v31_geom_params + 0Eh]
	xor ch, ch
	mul cx
	mov cx, 003E8h
	div cx
	mov dx, ax
	mov cl, 08Dh
	int 0E0h
	pop cx
	ret
L_516D:
	mov byte ptr cs:[L_52AC], 08Fh
	call L_510F
L_5176:
	mov cx, 0000Ah
L_5179:
	call L_50A2
	test al, 010h
	jnz L_519A
	mov dx, 00064h
	call L_5154
	loop L_5179
	cmp word ptr cs:[L_5299], +000h
	jz L_5176
	mov word ptr cs:[L_52A4], 00007h
	jmp near ptr L_51BD
L_519A:
	mov cx, 0000Fh
L_519D:
	call L_50A2
	test al, 010h
	jz L_51AE
	mov dx, 00064h
	call L_5154
	loop L_519D
	clc
	ret
L_51AE:
	cmp word ptr cs:[L_5299], +000h
	jz L_5176
	mov word ptr cs:[L_52A4], 00008h
L_51BD:
	stc
	ret
L_51BF:
	mov dx, 00292h
	mov al, 0FFh
	out dx, al
	in al, dx
	test al, 080h
	jnz L_51CC
	clc
	ret
L_51CC:
	stc
	ret
L_51CE:
	push dx
	mov dx, 00294h
	out dx, al
	pop dx
	ret
L_51D5:
	mov word ptr cs:[L_5295], dx
	call L_51EB
	jle L_51E3
	mov word ptr cs:[L_5295], ax
L_51E3:
	mov word ptr cs:[L_5299], 00000h
	ret
L_51EB:
	mov bx, 00000h
L_51EE:
	call L_504C
	cmp al, 030h
	jl L_5208
	cmp al, 039h
	jg L_5208
	sub al, 030h
	xor ah, ah
	xchg ax, bx
	mul word ptr cs:[L_529B]
	add bx, ax
	jmp near ptr L_51EE
L_5208:
	mov ax, bx
	dec word ptr cs:[L_528D]
	db 3Dh, 00h, 00h		; cmp ax, 0 (lang 3-byte form)
	ret
; --- Data 5213h..52B9h (serial/printer tables) ---
L_5213:
	db 04Ch
	dw L_4D3B
	db 04Bh
	dw L_4D53
	db 021h
	dw L_4DA4
	db 053h
	dw L_4DAA
	db 051h
	dw L_4D47
	db 04Dh
	dw L_4DBB
	db 054h
	dw L_4E36
	db 050h
	dw L_4E2E
	db 057h
	dw L_4E78
	db 052h
	dw L_4E8D
	db 041h
	dw L_4EBB
	db 03Ch
	dw L_4CFA
	db 03Eh
	dw L_4CFA
	db 044h
	dw L_4CFA
	db 0FFh
	dw L_4D31
L_5240:
	db 030h
	dw L_4DC4
	db 031h
	dw L_4DCD
	db 032h
	dw L_4DE5
	db 033h
	dw L_4DFA
	db 0FFh
	dw L_4E24
L_524F:
	db 030h, 028h, 031h, 011h, 032h, 021h, 033h, 041h, 034h, 012h, 035h, 022h, 036h, 042h, 037h, 014h
	db 038h, 024h, 039h, 044h, 041h, 081h, 042h, 082h, 043h, 084h, 044h, 088h, 02Ah, 018h, 023h, 048h
	db 02Eh, 000h, 0FFh, 000h
L_5273:
	db 030h, 00Ah, 031h, 001h, 032h, 002h, 033h, 003h, 034h, 004h, 035h, 005h, 036h, 006h, 037h, 007h
	db 038h, 008h, 039h, 009h, 02Eh, 000h, 0FFh, 000h
L_528B:
	db 000h, 000h
L_528D:
	db 000h, 000h
L_528F:
	db 000h, 000h
L_5291:
	db 000h, 000h
L_5293:
	db 000h, 000h
L_5295:
	db 000h, 000h
L_5297:
	db 000h, 000h
L_5299:
	db 000h, 000h
L_529B:
	db 00Ah, 000h
L_529D:
	db 000h
L_529E:
	db 000h
L_529F:
	db 000h
L_52A0:
	db 0FFh
L_52A1:
	db 000h
L_52A2:
	db 000h, 000h
L_52A4:
	db 000h, 000h
L_52A6:
	db 000h, 000h
L_52A8:
	db 000h, 000h
L_52AA:
	db 000h, 000h
L_52AC:
	db 000h
L_52AD:
	db 000h, 000h
L_52AF:
	db 001h, 000h, 000h
L_52B2:
	db 000h
L_52B3:
	db 000h, 002h, 003h, 000h, 005h, 000h
io_poll:
	call L_4F80
	jnc L_52DF
	cmp dl, 002h
	jnz L_52E6
	cmp byte ptr cs:[xios_prn_abort_flag], 0FFh
	jz L_52D8
	push dx
	mov dx, 00292h
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 080h
	pop dx
	jnz L_52DF
L_52D8:
	mov al, 0FFh
	mov bl, al
	jmp near ptr L_5303
L_52DF:
	mov al, 000h
	mov bl, al
	jmp near ptr L_5303
L_52E6:
	cmp dl, 001h
	jnz L_5303
	push dx
	mov dx, 0028Eh
	mov al, 0FFh
	out dx, al
	in al, dx
	and al, 080h
	pop dx
	jnz L_52FF
	mov al, 0FFh
	mov bl, al
	jmp near ptr L_5303
L_52FF:
	mov al, 000h
	mov bl, al
L_5303:
	ret
io_list:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[BX+L_5492]
	cmp dl, 002h
	jnz L_5321
	cmp byte ptr cs:[xios_prn_abort_flag], 0FFh
	jnz L_5321
	mov byte ptr [BX+002h], 00Ah
	ret
L_5321:
	push cx
	push bx
	call word ptr [BX+003h]
	pop bx
	pop cx
	or ax, ax
	jz L_532E
	jmp word ptr [BX]
L_532E:
	cmp byte ptr [BX+002h], 000h
	jz L_5339
	mov byte ptr [BX+002h], 00Ah
	ret
L_5339:
	push cx
	push bx
	mov si, word ptr cs:[00068h]
	mov es, word ptr [SI+010h]
	mov si, offset boot_msg_printer_retry
	call con_puts
	pop bx
	pop cx
	cmp al, 031h
	jz L_5321
	cmp al, 032h
	jnz L_5321
	mov byte ptr [BX+002h], 00Ah
	ret
L_5358:
	mov byte ptr [BX+002h], 000h
	mov dl, byte ptr [BX+005h]
	jmp near ptr L_4ABB
L_5362:
	mov byte ptr [BX+002h], 000h
	mov al, cl
	mov dx, word ptr [BX+005h]
	out dx, al
	mov al, 089h
	mov dx, word ptr [BX+007h]
	out dx, al
	mov al, 088h
	out dx, al
	mov cx, 00003h
L_5378:
	loop L_5378
	mov al, 008h
	out dx, al
	mov dx, word ptr [BX+009h]
	cmp dx, +019h
	jnz L_538B
	mov byte ptr cs:[xios_prn_busy_flag], 0FFh
L_538B:
	call rtm_timer_wait
	ret
io_listst:
	call L_4F80
	jc L_5397
	xor ax, ax
	ret
L_5397:
	mov bl, dl
	xor bh, bh
	shl bx, 1
	mov bx, word ptr cs:[BX+L_5492]
	cmp dl, 002h
	jnz L_53B6
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz L_53B6
	mov byte ptr [BX+002h], 00Ah
	jmp near ptr L_53D9
L_53B6:
	jmp word ptr [BX+003h]
L_53B9:
	mov dl, byte ptr [BX+005h]
	jmp near ptr con_status_poll
L_53BF:
	mov dl, 000h
	call L_4F80
	jc L_53C9
	xor ax, ax
	ret
L_53C9:
	mov dx, word ptr [BX+007h]
	in al, dx
	test al, 010h
	jnz L_53D9
	test al, 008h
	jz L_53D9
	mov ax, 0FFFFh
	ret
L_53D9:
	xor ax, ax
	ret
L_53DC:
	mov dl, 002h
	call L_4F80
	jc L_53E6
	xor ax, ax
	ret
L_53E6:
	push bx
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	jz L_5408
	mov byte ptr cs:[xios_prn_pending_flag], 0FFh
	call dpc_reserve_printer + 0Eh
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz L_5408
	pop bx
	xor ax, ax
	mov byte ptr [BX+002h], 00Ah
	ret
L_5408:
	call L_543F
	pop bx
	jmp near ptr L_53C9
L_540F:
	push bx
	cli
	cmp byte ptr cs:[xios_prn_reserve_flag], 0FFh
	mov byte ptr cs:[xios_prn_reserve_timer], 064h
	sti
	jz L_5435
	push cx
	call dpc_reserve_printer + 0Eh
	pop cx
	cmp byte ptr cs:[xios_prn_abort_flag], 000h
	jz L_5435
	pop bx
	xor ax, ax
	mov byte ptr [BX+002h], 00Ah
	ret
L_5435:
	pop bx
	call L_5362
	push bx
	call L_543F
	pop bx
	ret
L_543F:
	cli
	push ds
	mov ds, word ptr cs:[00C06h]
	mov bx, offset xios_nvram_table
	mov al, byte ptr [BX+014h]
	cmp al, 00Ah
	jnc L_5452
	mov al, 00Ah
L_5452:
	mov cs:[xios_prn_reserve_timer], al
	pop ds
	sti
	ret
con_status_poll:
	mov dx, 00302h
	in al, dx
	test al, 080h
	mov ax, 0FFFFh
	jnz L_5465
	inc ax
L_5465:
	ret
prn_strobe_isr:
	call xios_switch_to_priv_stack
	mov bx, offset L_5498
	jmp short L_5480
xios_crt_isr:
	call xios_switch_to_priv_stack
	mov bx, offset L_54A9
	mov byte ptr cs:[xios_prn_busy_flag], 000h
	mov byte ptr cs:[xios_prn_reserve_timer], 00Ah
L_5480:
	mov al, 080h
	mov dx, word ptr [BX+007h]
	out dx, al
	call eoi_helper
	mov dx, word ptr [BX+009h]
	call rtm_set_flag
	jmp near ptr xios_isr_exit_dispatch
; --- Data 5492h..54B4h (printer config descriptors) ---
L_5492:
	dw L_5498
	dw L_54A3
	dw L_54A9
L_5498:
	dw L_5362
	db 000h
	dw L_53BF
	db 050h, 002h, 060h, 002h, 00Ch, 000h
L_54A3:
	dw L_5358
	db 000h
	dw L_53B9
	db 005h
L_54A9:
	dw L_540F
	db 000h
	dw L_53DC
	db 08Ah, 002h, 08Ch, 002h, 019h, 000h
xios_serial_isr EQU L_4BF9
xios_timer_isr EQU L_4B23
