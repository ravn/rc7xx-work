; =============================================================================
; RC759 Piccoline CCP/M-86 XIOS v3.1 — Dynamisk M-disk allokering (INT 28h fn 43)
; =============================================================================
; Inkluderes fra disk.asm under IF HAS_V31_EXT.
; Gør det muligt at ændre M-diskens størrelse dynamisk ved at allokere/frigive
; 16 KB-blokke fra CCP/M-86 frihukommelseslisten i SYSDAT.

int28_fn_43:
	cmp ah, 0FFh
	jne mdisk_resize_start
	mov ax, cs:[fdc_dpb_m_param]
	test ax, ax
	jz mdisk_query_ret
	inc ax
mdisk_query_ret:
	ret

mdisk_resize_start:
	mov byte ptr cs:[mdisk_resize_need_merge], 0
	mov al, ah
	rol al, 1
	rol al, 1
	xor ah, ah
	mov cl, 4
	shl ax, cl
	mov bx, cs:[fdc_dpb_m_param]
	inc bx
	cmp ax, bx
	jne mdisk_resize_check_flags
	jmp near ptr mdisk_resize_unchanged

mdisk_resize_check_flags:
	test word ptr cs:[sysdat_nlstdev], 1000h
	jz mdisk_resize_check_zero
	mov ax, 4
	jmp near ptr mdisk_resize_fail

mdisk_resize_check_zero:
	db 3Dh, 00h, 00h				; cmp ax, 0
	je mdisk_free_all_blocks
	jmp near ptr mdisk_resize_nonzero

mdisk_free_all_blocks:
	mov cl, 0Ch
	mov dl, 1
	call io_seldsk
	mov ax, cs:[fdc_dpb_m_param]
	db 3Dh, 00h, 00h				; cmp ax, 0
	jne mdisk_free_loop_init
	ret

mdisk_free_loop_init:
	inc ax
	mov cl, 6
	shl ax, cl
	mov cs:[mdisk_tmp_paras], ax

mdisk_free_loop:
	cmp word ptr cs:[mdisk_tmp_paras], 0
	je mdisk_free_done
	call mdisk_find_mfl_tail
	push bx
	mov bx, cs:[mdisk_list_prev]
	mov word ptr es:[bx], 0
	call mdisk_find_md_tail
	pop ax
	mov word ptr es:[bx], ax
	mov bx, ax
	mov word ptr es:[bx], 0
	mov ax, cs:[fdc_dma_buf_seg]
	mov word ptr es:[bx + 2], ax
	mov word ptr es:[bx + 4], 400h
	sub word ptr cs:[mdisk_tmp_paras], 400h
	add word ptr cs:[fdc_dma_buf_seg], 400h
	jmp near ptr mdisk_free_loop

mdisk_free_done:
	mov word ptr cs:[fdc_dpb_m_param], 0
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Ch], 0
	mov di, offset dph_drive_m
	mov byte ptr [di + 5], 0FFh
	mov byte ptr cs:[xt_door], 0FFh
	mov bx, offset dph_drive_m
	mov byte ptr [bx + 6], 0
	mov ax, 0
	ret

mdisk_resize_nonzero:
	mov cs:[mdisk_req_blocks], ax
	mov cl, 6
	shl ax, cl
	mov cs:[mdisk_alloc_rem], ax
	mov ax, cs:[fdc_dpb_m_param]
	test ax, ax
	jz mdisk_resize_cur_zero
	inc ax
	mov cl, 6
	shl ax, cl
mdisk_resize_cur_zero:
	cmp ax, cs:[mdisk_alloc_rem]
	jae mdisk_resize_shrink_or_alloc
	sub cs:[mdisk_alloc_rem], ax
	mov ax, cs:[fdc_dma_buf_seg]
	sub ax, cs:[mdisk_alloc_rem]
	mov cs:[mdisk_target_seg], ax
	mov ax, cs:[sysdat_endseg]
	add ax, 800h
	add ax, cs:[mdisk_alloc_rem]
	cmp ax, cs:[fdc_dma_buf_seg]
	mov ax, 2
	jb mdisk_resize_check_mem
	jmp near ptr mdisk_resize_fail

mdisk_resize_check_mem:
	call mdisk_find_largest_mfl
	call mdisk_check_mfl_overlap
	mov ax, 1
	jnc mdisk_resize_check_md
	jmp near ptr mdisk_resize_fail

mdisk_resize_check_md:
	call mdisk_check_md_empty
	mov ax, 2
	jnc mdisk_resize_shrink_or_alloc
	jmp near ptr mdisk_resize_fail

mdisk_resize_shrink_or_alloc:
	call mdisk_free_all_blocks
	cmp byte ptr cs:[mdisk_resize_need_merge], 0FFh
	jne mdisk_do_alloc
	call mdisk_insert_mfl_sorted

mdisk_do_alloc:
	call mdisk_alloc_from_md
	cmp byte ptr cs:[mdisk_resize_need_merge], 0FFh
	je mdisk_alloc_merged
	jmp near ptr mdisk_format_dpb

mdisk_alloc_merged:
	call mdisk_find_md_tail
	test bx, bx
	mov ax, 3
	jnz mdisk_split_md_node
	jmp near ptr mdisk_resize_fail

mdisk_split_md_node:
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0
	mov di, cs:[mdisk_mfl_node]
	mov ax, es:[bx + 2]
	mov es:[di + 2], ax
	mov ax, es:[bx + 4]
	mov es:[di + 4], ax
	xor ax, ax
	mov es:[di + 6], ax
	push bx
	call mdisk_find_mfl_tail
	pop di
	mov es:[bx], di
	xor ax, ax
	mov es:[di], ax
	push ds
	push es
	push es
	pop ds
	mov bx, cs:[mdisk_mfl_node]
	mov ax, [bx + 2]
	mov es, ax
	cld
	xor di, di
	mov al, 1Fh
	stosb
	xor al, al
	mov cx, 4
	rep stosb
	mov ax, [bx + 2]
	db 05h, 0Ah, 00h				; add ax, 000Ah
	stosw
	mov ax, [bx + 4]
	db 2Dh, 0Ah, 00h				; sub ax, 000Ah
	stosw
	mov ax, 1
	stosb
	mov ax, [bx + 2]
	add ax, [bx + 4]
	stosw
	mov cx, 64h
	xor al, al
	rep stosb
	pop es
	pop ds
	mov bx, cs:[mdisk_mfl_parent]
	mov di, cs:[mdisk_mfl_node]
	mov ax, es:[di + 2]
	db 05h, 0Ah, 00h				; add ax, 000Ah
	mov es:[bx + 2], ax
	mov ax, es:[di + 4]
	db 2Dh, 0Ah, 00h				; sub ax, 000Ah
	mov es:[bx + 4], ax

mdisk_format_dpb:
	mov ax, cs:[mdisk_req_blocks]
	dec ax
	mov cs:[fdc_dpb_m_param], ax
	cmp byte ptr cs:[mdisk_resize_need_merge], 0FFh
	je mdisk_format_deferred
	mov ax, cs:[fdc_dma_buf_seg]
	mov es, ax
	mov ax, 0E5E5h
	xor di, di
	mov cx, 2000h
	cld
	rep stosw

mdisk_format_set_flags:
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + 0Ch], 0C0h
	mov bx, offset dph_drive_m
	mov byte ptr [bx + 6], 0
	xor ax, ax
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0
	ret

mdisk_resize_fail:
	ret

mdisk_format_deferred:
	call mdisk_format_set_flags
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0FFh
	ret

mdisk_lazy_clear:
	cmp byte ptr cs:[mdisk_lazy_clear_flag], 0FFh
	jne mdisk_lazy_clear_done
	push ax
	push es
	push di
	push cx
	mov ax, cs:[fdc_dma_buf_seg]
	mov es, ax
	mov ax, 0E5E5h
	xor di, di
	mov cx, 2000h
	cld
	rep stosw
	pop cx
	pop di
	pop es
	pop ax
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0
mdisk_lazy_clear_done:
	ret

mdisk_find_md_tail:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], 5Ah
	mov bx, es:[bx + 5Ah]
mdisk_find_md_tail_loop:
	cmp word ptr es:[bx], 0
	je mdisk_find_md_tail_done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx]
	jmp near ptr mdisk_find_md_tail_loop
mdisk_find_md_tail_done:
	ret

mdisk_find_mfl_tail:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], 58h
	mov bx, es:[bx + 58h]
	mov word ptr cs:[mdisk_list_prev], 0
mdisk_find_mfl_tail_loop:
	cmp word ptr es:[bx], 0
	je mdisk_find_mfl_tail_done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx]
	jmp near ptr mdisk_find_mfl_tail_loop
mdisk_find_mfl_tail_done:
	ret

mdisk_find_largest_mfl:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, es:[bx + 68h]
	mov bx, es:[bx + 16h]
	mov cs:[mdisk_mfl_parent], bx
	mov bx, es:[bx + 8]
	mov cs:[mdisk_mfl_node], bx
	mov ax, es:[bx + 2]
	mov cs:[mdisk_mfl_start], ax
	mov ax, es:[bx + 4]
	mov cs:[mdisk_mfl_len], ax
	ret

mdisk_insert_mfl_sorted:
	call mdisk_find_mfl_tail
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0
	mov di, cs:[mdisk_mfl_node]
	mov ax, es:[di + 2]
	mov es:[bx + 2], ax
	mov ax, es:[di + 4]
	mov es:[bx + 4], ax
	mov di, bx
	call mdisk_find_md_insert_pos
	push bx
	mov bx, cs:[mdisk_list_prev]
	mov es:[bx], di
	pop bx
	mov es:[di], bx
	ret

mdisk_find_md_insert_pos:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	xor bx, bx
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], 5Ah
	mov bx, es:[bx + 5Ah]
mdisk_find_md_insert_loop:
	test bx, bx
	jz mdisk_find_md_insert_done
	mov ax, es:[bx + 2]
	cmp cs:[mdisk_mfl_start], ax
	jb mdisk_find_md_insert_done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx]
	jmp near ptr mdisk_find_md_insert_loop
mdisk_find_md_insert_done:
	ret

mdisk_check_md_empty:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	xor bx, bx
	mov bx, es:[bx + 5Ah]
	test bx, bx
	jz mdisk_check_md_empty_check_seg
mdisk_check_md_empty_ok:
	clc
	ret
mdisk_check_md_empty_check_seg:
	mov ax, cs:[mdisk_mfl_start]
	cmp cs:[mdisk_target_seg], ax
	ja mdisk_check_md_empty_ok
	stc
	ret

mdisk_check_mfl_overlap:
	mov byte ptr cs:[mdisk_resize_need_merge], 0
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, es:[bx + 76h]
mdisk_check_mfl_overlap_loop:
	mov ax, es:[bx + 2]
	add ax, es:[bx + 4]
	cmp ax, cs:[mdisk_target_seg]
	ja mdisk_check_mfl_overlap_hit
mdisk_check_mfl_overlap_next:
	mov bx, es:[bx]
	test bx, bx
	jnz mdisk_check_mfl_overlap_loop
	clc
	ret
mdisk_check_mfl_overlap_hit:
	mov byte ptr cs:[mdisk_resize_need_merge], 0FFh
	mov ax, es:[bx + 2]
	cmp cs:[mdisk_mfl_start], ax
	je mdisk_check_mfl_overlap_next
	stc
	ret

mdisk_alloc_from_md:
	mov ax, cs:[mdisk_req_blocks]
	mov cl, 6
	shl ax, cl
	mov cs:[mdisk_alloc_rem], ax
mdisk_alloc_from_md_loop:
	call mdisk_find_md_tail
	test bx, bx
	jz mdisk_alloc_from_md_fail
	mov ax, es:[bx + 4]
	cmp ax, cs:[mdisk_alloc_rem]
	ja mdisk_alloc_from_md_partial
	sub cs:[mdisk_alloc_rem], ax
	sub cs:[fdc_dma_buf_seg], ax
	add cs:[mdisk_tmp_paras], ax
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0
	mov word ptr es:[bx + 2], 0
	mov word ptr es:[bx + 4], 0
	push bx
	call mdisk_find_mfl_tail
	pop di
	mov es:[bx], di
	jmp near ptr mdisk_alloc_from_md_loop

mdisk_alloc_from_md_partial:
	sub ax, cs:[mdisk_alloc_rem]
	mov es:[bx + 4], ax
	mov ax, cs:[mdisk_alloc_rem]
	sub cs:[fdc_dma_buf_seg], ax
	add cs:[mdisk_tmp_paras], ax
	mov word ptr cs:[mdisk_alloc_rem], 0
	clc
	ret

mdisk_alloc_from_md_fail:
	stc
	ret

mdisk_resize_unchanged:
	mov ax, 0
	ret

mdisk_list_prev         dw 0
mdisk_tmp_paras         dw 0
mdisk_mfl_node          dw 0
mdisk_mfl_parent        dw 0
mdisk_mfl_start         dw 0
mdisk_mfl_len           dw 0
mdisk_req_blocks        dw 0
mdisk_alloc_rem         dw 0
mdisk_target_seg        dw 0
mdisk_resize_need_merge db 0
mdisk_lazy_clear_flag   db 0
