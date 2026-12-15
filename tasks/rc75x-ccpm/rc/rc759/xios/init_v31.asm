; =============================================================================
; RC759 Piccoline XIOS v3.1 — Modul INIT udvidelse (6BD7h..7136h)
; =============================================================================
; Inkluderes fra init.asm under IF HAS_V31_EXT.
; Udfører v3.1 hardware-opsætning (FDC, L-disk, RAM/CPU-rapport, DPH-tabeller,
; iSBX351 Rx/Tx-buffere, DTABCB/DIRBCB-reservation, M-disk, MFL-afkortning,
; Multi-iSBX 6-kanal scanning, modem, 8087 FPU og LAN) før hop til
; init_v31_bcb_setup, som opbygger BCB-kæderne når init_v31.asm er færdig.

	; 1. FDC-init og DPC printer-frigivelse (hvis modem ikke bruger DPC-port 2)
	mov al, byte ptr cs:[fdc_active_drive_fcr]
	mov dx, PORT_FDC_CTRL
	out dx, al
	mov dx, PORT_FDC_CMD
	in al, dx
	cmp byte ptr cs:[modem_prn_num], 002h	; if (modem_prn_num != 2)
	jz init_v31_mark_floppies
	mov dx, PORT_PRN_RELEASE
	out dx, al				;   frigiv DPC-printerlås

init_v31_mark_floppies:
	mov bx, offset xios_autoconfig_table
	mov cl, [bx].AUTOCONF.num_floppies	; cl = antal installerede floppydrev
	mov bx, 00000h
init_v31_mark_floppies_loop:
	cmp cl, 000h				; for (i = 0; i < num_floppies; i++)
	jz init_v31_banner_and_mem
	mov byte ptr cs:[bx + fdc_drive_unit_map], FDC_UNIT_FLOPPY
	inc bx
	dec cl
	jmp short init_v31_mark_floppies_loop

	; 2. L-disk init, hovedlager (i paragraffer i v3.1), CPU MHz & floppy-rapport
init_v31_banner_and_mem:
	call ldisk_init				; detektér lagerdisk
	mov bx, offset xios_autoconfig_table
	les di, dword ptr [bx].AUTOCONF.main_mem_size
	mov ax, es
	mov cl, 006h
	shl ax, cl
	mov cl, 00Ah
	shr di, cl
	add ax, di				; ax = main_mem_kb
	push ax
	mov cl, 006h
	shl ax, cl				; xios_mx_mem_avail = main_mem_kb << 6 (paragraffer)
	mov cs:[xios_mx_mem_avail], ax
	pop ax
	mov di, offset boot_msg_main_memory
	call boot_format_dec
	mov si, offset xios_boot_banner
	call boot_print_str			; udskriv XIOS v3.1 banner + hovedlager
	mov ax, cs:[xios_cpu_mhz]
	mov di, offset boot_msg_mhz_cpu
	call boot_format_dec
	mov si, offset boot_msg_mhz_cpu
	call boot_print_str			; udskriv "6 Mhz CPU" / "8 Mhz CPU"
	mov bx, offset xios_autoconfig_table
	mov al, [bx].AUTOCONF.num_floppies
	xor ah, ah
	or al, al
	jz init_v31_setup_dph_tables		; if (num_floppies > 0) {
	cmp al, 001h
	jnz init_v31_print_floppies		;   if (num_floppies == 1)
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 001h], FDC_UNIT_NONE	;     fdc_drive_unit_map[B:] = NONE;
init_v31_print_floppies:
	mov di, offset boot_msg_floppy_drives
	call boot_format_dec
	mov si, offset boot_msg_floppy_drives
	call boot_print_str			; }

	; 3. Systemdisk og DPH CSV/Hash/ALV-allokering (drev 15..0)
init_v31_setup_dph_tables:
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.sys_disk_num
	mov cs:[sysdat_srchdisk], al
	mov cs:[sysdat_tempdisk], al
	mov word ptr cs:[fdc_dpb_m_param], 000FFh	; midlertidig max M-disk for ALV/Hash
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 00Ch], FDC_UNIT_MDISK
	mov cx, 00010h				; for (drive = 15; drive >= 0; drive--) {
init_v31_dph_loop:
	push cx
	dec cl
	mov dl, 000h
	call io_seldsk				;   dph = io_seldsk(drive, 0);
	or bx, bx
	jz init_v31_dph_next			;   if (!dph) continue;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].DPH.csv, ax			;   dph->csv = alloc_ptr;
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.cks
	and ax, 07FFFh				;   if ((dpb->cks & 7FFFh) == 0)
	pop bx
	jnz init_v31_dph_alloc_csv
	mov [bx].DPH.csv, 00000h		;     dph->csv = 0;
	jmp short init_v31_dph_alloc_hash_alv
init_v31_dph_alloc_csv:
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.drm
	mov cl, 002h
	shr ax, cl
	inc ax
	add word ptr cs:[xios_mx_alloc_ptr], ax	;   alloc_ptr += (dpb->drm >> 2) + 1;
	pop bx
init_v31_dph_alloc_hash_alv:
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.drm
	inc ax
	mov cl, 002h
	shl ax, cl
	add ax, 003FFh
	mov cl, 004h
	shr ax, cl				;   hash_paras = ((drm+1)*4 + 3FFh) >> 4
	sub word ptr cs:[xios_mx_mem_avail], ax	;   mem_avail -= hash_paras;
	pop bx
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov [bx].DPH.hash_or_mdisk, ax		;   dph->hash_or_mdisk = mem_avail;
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].DPH.alv, ax			;   dph->alv = alloc_ptr;
	push bx
	mov bx, [bx].DPH.dpb
	mov ax, [bx].DPB.dsm
	pop bx
	mov cl, 003h
	shr ax, cl
	inc ax
	shl ax, 1
	add word ptr cs:[xios_mx_alloc_ptr], ax	;   alloc_ptr += ((dpb->dsm >> 3) + 1) * 2;
init_v31_dph_next:
	pop cx
	dec cx
	jz init_v31_alloc_sio_bufs
	jmp near ptr init_v31_dph_loop		; }

	; 4. Seriel (iSBX351 / Multi-iSBX) Rx/Tx ringbuffer-allokering
init_v31_alloc_sio_bufs:
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_module_id
	test al, 001h				; if (isbx_module_id & 1) { /* 1=iSBX351, 3=Multi */
	jz init_v31_calc_dtabcb
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bx, offset xios_nvram_table
	mov cl, [bx].NVRAM.sio_buf_sizes	;   rx_log2 = sio_buf_sizes >> 4;
	shr cl, 1
	shr cl, 1
	shr cl, 1
	shr cl, 1
	mov dx, 00001h
	shl dx, cl				;   rx_paras = 1 << rx_log2;
	sub ax, dx
	mov cs:[serial_cb].SIO_CHAN.rx_buf_seg, ax
	mov cl, 004h
	shl dx, cl				;   rx_bytes = rx_paras << 4;
	mov cs:[serial_cb].SIO_CHAN.rx_buf_size, dx
	mov cs:[serial_cb].SIO_CHAN.rx_free, dx
	mov cl, [bx].NVRAM.sio_buf_sizes
	and cl, 00Fh				;   tx_log2 = sio_buf_sizes & 0Fh;
	mov dx, 00001h
	shl dx, cl				;   tx_paras = 1 << tx_log2;
	sub ax, dx
	mov cs:[serial_cb].SIO_CHAN.tx_buf_seg, ax
	mov cl, 004h
	shl dx, cl				;   tx_bytes = tx_paras << 4;
	mov cs:[serial_cb].SIO_CHAN.tx_buf_size, dx
	mov cs:[serial_cb].SIO_CHAN.tx_free, dx
	mov cs:[xios_mx_mem_avail], ax		; }

	; 5. Reservation af disk-databuffere (DTABCB) og katalogbuffere (DIRBCB)
init_v31_calc_dtabcb:
	mov bx, offset xios_autoconfig_table
	mov dl, byte ptr cs:[rtc_time_buf_val]	; dl = min antal databuffere
	mov word ptr cs:[xios_mx_mem_limit], 00420h
	mov bx, offset xios_nvram_table
	mov cl, [bx].NVRAM.disk_buffers		; cx = ønsket antal fra NVRAM
	mov ch, 000h
	mov bx, word ptr cs:[sysdat_endseg]
	mov ax, word ptr cs:[xios_mx_mem_avail]
	sub ax, bx
	sub ax, 01000h				; reserver 64 KB (1000h paras) brugerlager
	push cx
	mov cl, 006h
	shr ax, cl				; ax = max antal 1KB buffere
	pop cx
init_v31_dtabcb_clamp_max:
	cmp cx, ax				; clamp cx < max
	jc init_v31_dtabcb_chk_min
	dec cx
	jmp short init_v31_dtabcb_clamp_max
init_v31_dtabcb_chk_min:
	cmp cl, dl				; if (cl < min) cl = min;
	jc init_v31_dtabcb_set_min
	jmp short init_v31_dtabcb_reserve
init_v31_dtabcb_set_min:
	mov cl, dl
init_v31_dtabcb_reserve:
	push cx
	mov ax, cx
	mov cl, 006h
	shl ax, cl
	sub word ptr cs:[xios_mx_mem_avail], ax
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cs:[xios_mx_mem_free], ax		; startsegment for 1KB databuffere
	pop cx
	mov bx, offset fdc_dtabcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].BCB_HDR.first, ax
	mov [bx].BCB_HDR.count, cl
	or cl, cl
	jz init_v31_dtabcb_done
init_v31_dtabcb_reserve_loop:
	push ax
	mov ax, word ptr cs:[xios_mx_free_ptr]
	sub ax, word ptr cs:[xios_mx_alloc_ptr]
	cmp ax, word ptr cs:[xios_mx_mem_limit]	; stop hvis < 0420h fri op til DIRBCB-bund
	pop ax
	jc init_v31_dtabcb_done
	add word ptr cs:[xios_mx_alloc_ptr], +010h
	mov bx, ax
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	loop init_v31_dtabcb_reserve_loop
init_v31_dtabcb_done:
	mov bx, offset fdc_dtabcb_drive_a
	sub [bx].BCB_HDR.count, cl		; faktisk reserveret DTABCB-antal
	mov al, [bx].BCB_HDR.count
	xor ah, ah
	or ax, ax
	jz init_v31_setup_mdisk
	mov di, offset boot_msg_data_buffers
	call boot_format_dec
	mov si, offset boot_msg_data_buffers
	call boot_print_str
	mov bx, offset fdc_dirbcb_drive_a
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	mov [bx].BCB_HDR.first, ax
	mov cl, 000h
init_v31_dirbcb_reserve_loop:
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	add ax, 00410h				; 16B BCB + 1024B dir-buffer pr. post
	cmp ax, word ptr cs:[xios_mx_free_ptr]
	ja init_v31_dirbcb_done
	mov bx, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], +010h
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	add word ptr cs:[xios_mx_alloc_ptr], 00400h
	mov ax, word ptr cs:[xios_mx_alloc_ptr]
	inc cl
	jmp short init_v31_dirbcb_reserve_loop
init_v31_dirbcb_done:
	mov bx, offset fdc_dirbcb_drive_a
	mov [bx].BCB_HDR.count, cl
	mov al, cl
	xor ah, ah
	mov di, offset boot_msg_dir_buffers
	call boot_format_dec
	mov si, offset boot_msg_dir_buffers
	call boot_print_str

	; 6. M-disk (RAM-disk) allokering og formatering
init_v31_setup_mdisk:
	mov word ptr cs:[fdc_dpb_m_param], 00000h
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 00Ch], FDC_UNIT_NONE
	mov bx, offset xios_nvram_table
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov bl, [bx].NVRAM.mdisk_size
	mov bh, 000h
	mov cl, 003h
	rol bl, cl				; paragraffer = (mdisk_size rol 3) << 9
	mov cl, 009h
	shl bx, cl
	sub ax, bx
	mov bx, word ptr cs:[sysdat_endseg]
	add bx, 01000h				; kræv min. 64 KB brugerlager tilbage
	cmp ax, bx
	ja init_v31_mdisk_alloc
	mov si, offset boot_msg_mdisk_low_mem
	call boot_print_str
	jmp near ptr init_v31_trim_mfl
init_v31_mdisk_alloc:
	mov cs:[xios_mx_mem_avail], ax
	push es
	mov word ptr cs:[fdc_dma_buf_seg], ax
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.mdisk_size
	or al, al
	jz init_v31_mdisk_pop_es		; if (mdisk_size != 0) {
	xor ah, ah
	mov cl, 003h
	rol al, cl
	mov cl, 003h
	shl ax, cl				;   kb = (mdisk_size rol 3) << 3;
	dec ax
	mov cs:[fdc_dpb_m_param], ax		;   dsm = kb - 1;
	inc ax
	mov di, offset boot_msg_mdisk_kbytes
	call boot_format_dec
	mov si, offset boot_msg_mdisk_kbytes
	call boot_print_str
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 00Ch], FDC_UNIT_MDISK
	mov ax, word ptr cs:[fdc_dma_buf_seg]
	mov es, ax
	xor di, di
	mov ax, 0E5E5h
	cld
	mov cx, 01000h
	rep stosw				;   fyld første 8 KB med 0E5E5h; }
init_v31_mdisk_pop_es:
	pop es

	; 7. Afkortning af SYSDAT Memory Free List (MFL), brugerlager & L-disk status
init_v31_trim_mfl:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	mov cx, ax				; cx = øvre fri grænse (paragraffer)
	mov bx, SYSDAT.mfl
init_v31_mfl_loop:
	mov si, bx
	mov bx, [bx].MEM_DESC.link
	test bx, bx
	jz init_v31_print_user_mem
	mov ax, [bx].MEM_DESC.start_seg
	add ax, [bx].MEM_DESC.len_paras
	cmp ax, cx				; if (md->start + md->len <= cx) continue;
	jbe init_v31_mfl_loop
	mov ax, [bx].MEM_DESC.start_seg
	sub cx, ax
	jbe init_v31_mfl_unlink_all		; if (md->start < cx) {
	mov [bx].MEM_DESC.len_paras, cx		;   md->len = cx - md->start;
	mov si, [bx].MEM_DESC.link
	test si, si
	jz init_v31_print_user_mem
	mov [bx].MEM_DESC.link, 00000h		;   klip resten af kæden
	mov bx, si
	jmp short init_v31_mfl_free_tail
init_v31_mfl_unlink_all:			; } else {
	mov word ptr [si], 00000h		;   klip fra prev->link
	mov si, bx
init_v31_mfl_free_tail:				; }
	mov di, bx
	mov bx, [bx].MEM_DESC.link
	test bx, bx
	jnz init_v31_mfl_free_tail
	mov ax, word ptr cs:[sysdat_mdul]	; hægt afklippede MD'er på sysdat_mdul
	mov word ptr cs:[sysdat_mdul], si
	mov [di].MEM_DESC.link, ax
init_v31_print_user_mem:
	mov ax, word ptr cs:[xios_mx_mem_avail]
	sub ax, word ptr cs:[sysdat_endseg]
	mov cl, 006h
	shr ax, cl				; user_kb = (mem_avail - sysdat_endseg) >> 6
	mov di, offset boot_msg_user_memory
	call boot_format_dec
	mov si, offset boot_msg_user_memory
	call boot_print_str
	call ldisk_print_status

	; 8. iSBX / Multi-iSBX / V24 / Modem detektion og opsætning
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_module_id
	and al, 00Fh
	cmp al, 003h				; if ((isbx_module_id & 0Fh) == 3)
	jz init_v31_multi_isbx
	jmp near ptr init_v31_single_isbx
init_v31_multi_isbx:
	mov si, offset boot_msg_multi_isbx
	call boot_print_str
	mov dx, PORT_MULTI_ISBX_CTRL
	mov al, 000h
	out dx, al				; nulstil Multi-iSBX kanalswitch
	xor cx, cx
	mov dx, PORT_MULTI_ISBX_ID0
init_v31_multi_isbx_loop:			; for (ch = 0..5; dx = 332h,334h,336h) {
	in al, dx
	mov ah, al
	and al, 00Fh				;   lav nibble = kanal 2*i
	call init_v31_print_isbx_chan
	call init_v31_setup_isbx_chan
	inc cx
	mov al, ah
	push cx
	mov cl, 004h
	shr al, cl				;   høj nibble = kanal 2*i + 1
	pop cx
	call init_v31_print_isbx_chan
	call init_v31_setup_isbx_chan
	add dx, +002h
	inc cx
	cmp cx, +006h
	jc init_v31_multi_isbx_loop		; }
	mov al, 000h
	mov dx, PORT_MULTI_ISBX_CTRL
	out dx, al				; vælg kanal 0 som aktiv
	mov cx, 00000h
	call multi_isbx_copy_vecs		; læg kanal 0's IRQ5/IRQ7 vektorer i IVT
	jmp near ptr init_v31_check_fpu

; Subrutine: udskriv "   Kanal X: <modulnavn>" hvis ID er 1..4.
init_v31_print_isbx_chan:
	cmp al, 000h
	jz init_v31_print_isbx_chan_ret
	cmp al, 004h
	ja init_v31_print_isbx_chan_ret
	push ax
	push cx
	push dx
	db 081h, 0E1h, 00Fh, 000h		; and cx, 000Fh (4-byte form)
	add cx, +030h
	mov byte ptr cs:[boot_msg_isbx_chan_num], cl
	mov si, offset boot_msg_isbx_chan
	push ax
	call boot_print_str
	pop ax
	xor ah, ah
	shl ax, 1
	mov si, ax
	mov si, word ptr cs:[si + boot_msg_isbx_table]
	call boot_print_str
	pop dx
	pop cx
	pop ax
init_v31_print_isbx_chan_ret:
	ret

; Subrutine: udfyld 8-byte IRQ5/IRQ7 vektorpar i multi_isbx_irq_vecs; init iSBX351/modem hvis ID==1.
init_v31_setup_isbx_chan:
	push ax
	push bx
	push cx
	push dx
	push es
	push cx
	mov bx, cx
	mov cl, 003h
	shl bx, cl
	mov di, offset multi_isbx_irq_vecs
	add di, bx				; di = &multi_isbx_irq_vecs[ch * 8]
	mov bx, cs
	mov es, bx
	mov cl, al
	cld
	cmp cl, 001h				; ID==1 -> iSBX351 Rx ISR, ellers spurious
	mov ax, offset xios_v31_serial_isr_entry
	jnz init_v31_isbx_store_irq5
	mov ax, offset xios_serial_isr
	mov byte ptr cs:[multi_isbx_351_present], 0FFh
init_v31_isbx_store_irq5:
	stosw
	mov ax, bx
	stosw
	cmp cl, 001h				; ID==1 -> iSBX351 Tx ISR, ellers spurious
	mov ax, offset xios_v31_serial_isr_entry
	jnz init_v31_isbx_store_irq7
	mov ax, offset xios_timer_isr
init_v31_isbx_store_irq7:
	stosw
	mov ax, bx
	stosw
	pop ax
	cmp cl, 001h
	jnz init_v31_setup_isbx_chan_ret
	push ax
	mov bx, offset xios_nvram_table
	mov dl, [bx].NVRAM.isbx_module_id
	call init_v31_check_modem
	pop ax
	mov ah, al
	mov cl, 003h
	shl ah, cl
	or al, ah				; vælg kanal (ch | (ch << 3)) på Multi-iSBX
	mov dx, PORT_MULTI_ISBX_CTRL
	out dx, al
	call init_v31_reset_isbx351
init_v31_setup_isbx_chan_ret:
	pop es
	pop dx
	pop cx
	pop bx
	pop ax
	ret

; Subrutine: nulstil iSBX351 og gem initial 8251A-status i serial_cb.ext_status.
init_v31_reset_isbx351:
	mov dl, 005h
	call int28_fn_50_isbx_reset
	mov bx, offset serial_cb
	mov dx, PORT_ISBX_MCS0_02
	in al, dx
	mov [bx].SIO_CHAN.ext_status, al
	ret

; Subrutine: tjek høj nibble i NVRAM.isbx_module_id for modem; returnér CF=1 hvis aktivt.
init_v31_check_modem:
	cmp dl, 010h				; signed < 10h -> intet modem (el. bit 7 sat)
	jl init_v31_no_modem
	mov cl, 004h
	shr dl, cl
	dec dl
	shl dl, 1				; dl = skriver 0 eller 2
	mov al, dl
	add al, 030h
	mov byte ptr cs:[boot_msg_modem_prn_num], al
	mov byte ptr cs:[xt_nccbs], 009h
	mov byte ptr cs:[sysdat_nccb], 009h
	call modem_init_port			; initialisér modem-port
	stc
	ret
init_v31_no_modem:
	mov byte ptr cs:[xt_nccbs], 008h
	mov byte ptr cs:[sysdat_nccb], 008h
	clc
	ret

; Enkelt iSBX351 (ID & 0Fh == 1) eller intet iSBX-kort.
init_v31_single_isbx:
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.isbx_module_id
	mov dl, al
	and al, 00Fh
	cmp al, 001h
	jnz init_v31_no_isbx
	call init_v31_check_modem
	pushf
	call init_v31_reset_isbx351
	popf
	jnc init_v31_print_v24
	mov si, offset boot_msg_modem_prn
	call boot_print_str
	jmp short init_v31_check_fpu
init_v31_print_v24:
	mov si, offset boot_msg_v24
	call boot_print_str
	jmp short init_v31_check_fpu
init_v31_no_isbx:
	cld
	push es
	xor ax, ax
	mov es, ax
	mov bx, cs
	mov ax, offset xios_v31_serial_isr_entry
	mov di, IVT_IRQ5
	stosw
	mov ax, bx
	stosw
	mov ax, offset xios_v31_serial_isr_entry
	mov di, IVT_IRQ7
	stosw
	mov ax, bx
	stosw
	pop es

	; 9. NVRAM-nulstilling, 8087 FPU-opsætning, LAN-rapport og hop til init_v31_bcb_setup
init_v31_check_fpu:
	mov bx, offset xios_nvram_table
	mov byte ptr [bx].NVRAM.net_reserved, 000h
	mov byte ptr [bx].NVRAM.net_reserved + 1, 000h
	mov [bx].NVRAM.pad_2a, 000h
	mov bx, offset xios_nvram_table
	mov al, [bx].NVRAM.fpu_installed
	cmp al, 001h
	mov ax, 000A0h				; default PIC IMR (IRQ5+IRQ7 maskeret)
	jnz init_v31_check_lan
	db 90h, 0DBh, 0E3h			; fninit (8087 reset)
	xor ax, ax
	mov word ptr cs:[init_v31_fpu_cw], ax
	wait
	db 2Eh, 0D9h, 3Eh
	dw offset init_v31_fpu_cw		; fstcw word ptr cs:[init_v31_fpu_cw]
	mov ax, 03FFh
	cmp ax, word ptr cs:[init_v31_fpu_cw]	; (original: intet betinget hop)
	xor ax, ax
	mov es, ax
	mov di, IVT_INT25
	mov ax, offset xios_v31_int94_stub
	stosw
	mov ax, cs
	stosw
	mov di, IVT_INT31
	mov ax, offset xios_fpu_err_isr
	stosw
	mov ax, cs
	stosw
	mov word ptr cs:[sysdat_openvec], 00000h
	mov word ptr cs:[sysdat_int_vec], 00000h
	mov word ptr cs:[sysdat_abort_vec], IVT_INT31
	mov word ptr cs:[sysdat_err_intercept_seg], cs
	mov word ptr cs:[sysdat_err_intercept], offset xios_fpu_err_isr
	mov si, offset boot_msg_crlf_fpu
	call boot_print_str
	mov ax, 00080h				; unmasker IRQ5 for 8087 FPU
init_v31_check_lan:
	push ax					; PIC IMR på stakken til init_v31_bcb_setup
	mov bx, offset xios_autoconfig_table
	cmp [bx].AUTOCONF.lan_installed, 0FFh
	jnz init_v31_finish
	mov si, offset boot_msg_crlf_lan
	call boot_print_str
init_v31_finish:
	jmp near ptr init_v31_bcb_setup

init_v31_fpu_cw         dw 0			; 8087 control word (fstcw)
xios_net_buf_seg        dw 0			; INT 28h fn 67: netværksbuffer-segment
xios_net_buf_cnt        dw 0			; INT 28h fn 67: netværksbuffer-antal

boot_print_str:
	xor dl, dl
boot_print_str_loop:
	mov cl, [si]
	test cl, cl
	jz boot_print_str_done
	push dx
	push si
	call io_conout
	pop si
	pop dx
	inc si
	jmp short boot_print_str_loop
boot_print_str_done:
	ret
