; =============================================================================
; RC759 Piccoline CCP/M-86 XIOS v3.1 — Dynamisk M-disk allokering (INT 28h fn 43)
; =============================================================================
; Inkluderes fra disk.asm under IF HAS_V31_EXT.
; Gør det muligt at ændre M-diskens størrelse dynamisk ved at allokere/frigive
; 16 KB-blokke fra CCP/M-86 frihukommelseslisten (SYSDAT.mfl).
;
; Fejlkoder returneret i AX ved oprettelse/størrelsesændring:
;   0 = OK
;   1 = M-disk målområde overlapper en anden proces' hukommelsesblok (MAU)
;   2 = For lidt fri brugerhukommelse (< 32 KB over sysdat_endseg / tom MFL)
;   3 = Ingen ledig MFL-node til genopbygning af kalderens MAU
;   4 = Åbne filer på drev M (SYSDAT openvec bit 12 sat)

DRIVE_M                 equ 0Ch			; Drevindeks for M-disk (0=A .. 12=M)
MDISK_OPEN_BIT          equ 1000h		; Bit 12 i SYSDAT openvec for drev M
MDISK_CHUNK_PARAS       equ 400h		; 16 KB i paragraffer (1024 * 16 = 16384 B)
MDISK_MIN_USER_PARAS    equ 800h		; Min. 32 KB fri bruger-RAM over sysdat_endseg
MDISK_EMPTY_PATTERN     equ 0E5E5h		; CP/M tomt directory-mønster
MDISK_CLEAR_WORDS       equ 2000h		; 16 KB i words (directory-nulstilling)

MDISK_ERR_OK            equ 0
MDISK_ERR_OTHER_MAU     equ 1
MDISK_ERR_LOW_MEM       equ 2
MDISK_ERR_NO_MFL_NODE   equ 3
MDISK_ERR_OPEN_FILES    equ 4

; INT 28h fn 43 — Hent eller ændr M-disk størrelse.
; Indgang: AH = 0FFh -> returnér aktuel størrelse i KB (AX)
;          AH != 0FFh -> ønsket størrelse i 16 KB enheder (roteret 2 bits)
int28_fn_43_mdisk_resize:
	cmp ah, 0FFh				; if (ah == 0xFF) {
	jne mdisk_resize_start
	mov ax, cs:[fdc_dpb_m_param]		;   return (dsm == 0) ? 0 : dsm + 1;
	test ax, ax
	jz mdisk_query_ret
	inc ax
mdisk_query_ret:
	ret					; }

mdisk_resize_start:
	mov byte ptr cs:[mdisk_caller_overlaps], 0
	mov al, ah
	rol al, 1				; afkod størrelse til KB:
	rol al, 1				;   ax = ((ah & 3Fh)*64) + ((ah >> 6)*16)
	xor ah, ah
	mov cl, 4
	shl ax, cl
	mov bx, cs:[fdc_dpb_m_param]
	inc bx
	cmp ax, bx				; if (req_kb == cur_dsm + 1)
	jne mdisk_resize_check_flags
	jmp near ptr mdisk_resize_unchanged	;   return 0;

mdisk_resize_check_flags:
	test word ptr cs:[sysdat_nlstdev], MDISK_OPEN_BIT
	jz mdisk_resize_check_zero		; if (openvec & bit12)
	mov ax, MDISK_ERR_OPEN_FILES
	jmp near ptr mdisk_resize_fail		;   return ERR_OPEN_FILES;

mdisk_resize_check_zero:
	db 3Dh, 00h, 00h			; cmp ax, 0 (3-byte form for byte-match)
	je mdisk_free_all_blocks		; if (req_kb == 0) return free_all();
	jmp near ptr mdisk_resize_nonzero

; Frigiv alle allokerede 16 KB blokke fra M-disk tilbage til SYSDAT.mfl.
mdisk_free_all_blocks:
	mov cl, DRIVE_M
	mov dl, 1
	call io_seldsk				; flush/markér drev M via io_seldsk(M, 1)
	mov ax, cs:[fdc_dpb_m_param]
	db 3Dh, 00h, 00h			; cmp ax, 0 (3-byte form for byte-match)
	jne mdisk_free_loop_init		; if (dsm == 0) return 0;
	ret

mdisk_free_loop_init:
	inc ax
	mov cl, 6
	shl ax, cl				; tmp_paras = (dsm + 1) << 6;
	mov cs:[mdisk_tmp_paras], ax

mdisk_free_loop:
	cmp word ptr cs:[mdisk_tmp_paras], 0	; while (tmp_paras != 0) {
	je mdisk_free_done
	call mdisk_find_mdul_tail		;   node = pop_tail(SYSDAT.mdul);
	push bx
	mov bx, cs:[mdisk_list_prev]
	mov word ptr es:[bx], 0
	call mdisk_find_mfl_tail		;   tail = find_tail(SYSDAT.mfl);
	pop ax
	mov word ptr es:[bx], ax		;   tail->link = node;
	mov bx, ax
	mov word ptr es:[bx].MEM_DESC.link, 0
	mov ax, cs:[fdc_dma_buf_seg]
	mov es:[bx].MEM_DESC.start_seg, ax	;   node->start_seg = fdc_dma_buf_seg;
	mov es:[bx].MEM_DESC.len_paras, MDISK_CHUNK_PARAS
	sub word ptr cs:[mdisk_tmp_paras], MDISK_CHUNK_PARAS
	add word ptr cs:[fdc_dma_buf_seg], MDISK_CHUNK_PARAS
	jmp near ptr mdisk_free_loop		; }

mdisk_free_done:
	mov word ptr cs:[fdc_dpb_m_param], 0	; dsm = 0;
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + DRIVE_M], FDC_UNIT_NONE
	mov di, offset dph_drive_m
	mov [di].DPH.mf, 0FFh			; dph_m.mf = 0xFF (mediaskift)
	mov byte ptr cs:[xt_door], 0FFh
	mov bx, offset dph_drive_m
	mov [bx].DPH.lsn, 0			; dph_m.lsn = 0
	mov ax, MDISK_ERR_OK
	ret

; Allokér/udvid eller nedskalér M-disk til AX (> 0) KB.
mdisk_resize_nonzero:
	mov cs:[mdisk_req_blocks], ax
	mov cl, 6
	shl ax, cl				; alloc_rem = req_kb << 6 (paragraffer)
	mov cs:[mdisk_alloc_rem], ax
	mov ax, cs:[fdc_dpb_m_param]
	test ax, ax
	jz mdisk_resize_cur_zero		; cur_paras = dsm ? ((dsm+1) << 6) : 0
	inc ax
	mov cl, 6
	shl ax, cl
mdisk_resize_cur_zero:
	cmp ax, cs:[mdisk_alloc_rem]		; if (cur_paras >= req_paras)
	jae mdisk_resize_shrink_or_alloc	;   kan nedskaleres uden ny RAM-kontrol
	sub cs:[mdisk_alloc_rem], ax		; delta_paras = req_paras - cur_paras
	mov ax, cs:[fdc_dma_buf_seg]
	sub ax, cs:[mdisk_alloc_rem]
	mov cs:[mdisk_target_seg], ax		; target_seg = fdc_dma_buf_seg - delta
	mov ax, cs:[sysdat_endseg]
	add ax, MDISK_MIN_USER_PARAS
	add ax, cs:[mdisk_alloc_rem]
	cmp ax, cs:[fdc_dma_buf_seg]		; if (endseg + 32KB + delta >= dma_buf_seg)
	mov ax, MDISK_ERR_LOW_MEM
	jb mdisk_resize_check_mem
	jmp near ptr mdisk_resize_fail		;   return ERR_LOW_MEM;

mdisk_resize_check_mem:
	call mdisk_get_caller_mau		; hent kalderens MS/MAU
	call mdisk_check_mal_overlap		; tjek alle allokerede MAU'er i SYSDAT.mal
	mov ax, MDISK_ERR_OTHER_MAU
	jnc mdisk_resize_check_md		; if (anden proces overlapper)
	jmp near ptr mdisk_resize_fail		;   return ERR_OTHER_MAU;

mdisk_resize_check_md:
	call mdisk_check_mfl_empty		; er SYSDAT.mfl ikke-tom eller target > caller?
	mov ax, MDISK_ERR_LOW_MEM
	jnc mdisk_resize_shrink_or_alloc
	jmp near ptr mdisk_resize_fail		;   return ERR_LOW_MEM;

mdisk_resize_shrink_or_alloc:
	call mdisk_free_all_blocks		; frigiv eksisterende M-disk til mfl
	cmp byte ptr cs:[mdisk_caller_overlaps], 0FFh
	jne mdisk_do_alloc			; if (caller_overlaps)
	call mdisk_insert_caller_mau_to_mfl	;   læg kalderens MAU midlertidigt i mfl

mdisk_do_alloc:
	call mdisk_alloc_from_mfl		; allokér req_paras fra toppen af mfl
	cmp byte ptr cs:[mdisk_caller_overlaps], 0FFh
	je mdisk_alloc_merged
	jmp near ptr mdisk_format_dpb

; Når kalderens egen MAU overlappede M-disk-målet: genopbyg MAU + SAT fra resten i mfl.
mdisk_alloc_merged:
	call mdisk_find_mfl_tail		; hent højeste resterende node i mfl
	test bx, bx
	mov ax, MDISK_ERR_NO_MFL_NODE
	jnz mdisk_rebuild_caller_mau
	jmp near ptr mdisk_resize_fail		; if (!node) return ERR_NO_MFL_NODE;

mdisk_rebuild_caller_mau:
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0			; fjern node fra mfl
	mov di, cs:[mdisk_caller_mau]
	mov ax, es:[bx].MEM_DESC.start_seg
	mov es:[di].MEM_DESC.start_seg, ax	; caller_mau->m_start = node->start_seg
	mov ax, es:[bx].MEM_DESC.len_paras
	mov es:[di].MEM_DESC.len_paras, ax	; caller_mau->m_length = node->len_paras
	xor ax, ax
	mov es:[di].MEM_DESC.m_plist, ax	; caller_mau->m_plist = 0
	push bx
	call mdisk_find_mdul_tail		; returnér node til mdul
	pop di
	mov es:[bx], di
	xor ax, ax
	mov es:[di].MEM_DESC.link, ax
	; Byg ny CCP/M-86 Sub-Allocation Table (SAT) ved caller_mau->m_start:0000
	push ds
	push es
	push es
	pop ds
	mov bx, cs:[mdisk_caller_mau]
	mov ax, [bx].MEM_DESC.start_seg
	mov es, ax
	cld
	xor di, di
	mov al, 1Fh				; SAT0.ents = 31 poster
	stosb
	xor al, al
	mov cx, 4
	rep stosb				; SAT0 resten = 0
	mov ax, [bx].MEM_DESC.start_seg
	db 05h, 0Ah, 00h			; add ax, 000Ah (3-byte form; 10 paragraffer til SAT)
	stosw					; SAT1.sat_start = m_start + 0Ah
	mov ax, [bx].MEM_DESC.len_paras
	db 2Dh, 0Ah, 00h			; sub ax, 000Ah (3-byte form)
	stosw					; SAT1.sat_length = m_length - 0Ah
	mov ax, 1
	stosb					; SAT1.sat_nall = 1
	mov ax, [bx].MEM_DESC.start_seg
	add ax, [bx].MEM_DESC.len_paras
	stosw					; SAT2.sat_start = m_start + m_length
	mov cx, 64h
	xor al, al
	rep stosb				; nulstil resterende 100 SAT-bytes
	pop es
	pop ds
	; Opdatér kalderens p_mem MS-deskriptor så P_TERM frigiver det indskrænkede område
	mov bx, cs:[mdisk_caller_ms]
	mov di, cs:[mdisk_caller_mau]
	mov ax, es:[di].MEM_DESC.start_seg
	db 05h, 0Ah, 00h			; add ax, 000Ah (3-byte form)
	mov es:[bx].MEM_DESC.start_seg, ax
	mov ax, es:[di].MEM_DESC.len_paras
	db 2Dh, 0Ah, 00h			; sub ax, 000Ah (3-byte form)
	mov es:[bx].MEM_DESC.len_paras, ax

mdisk_format_dpb:
	mov ax, cs:[mdisk_req_blocks]
	dec ax
	mov cs:[fdc_dpb_m_param], ax		; dsm = req_kb - 1
	cmp byte ptr cs:[mdisk_caller_overlaps], 0FFh
	je mdisk_format_deferred		; udskyd 0E5E5h-fyld hvis kalder overlapper
	mov ax, cs:[fdc_dma_buf_seg]
	mov es, ax
	mov ax, MDISK_EMPTY_PATTERN
	xor di, di
	mov cx, MDISK_CLEAR_WORDS
	cld
	rep stosw				; fyld første 16 KB med 0E5E5h

mdisk_format_set_flags:
	mov bx, offset fdc_drive_unit_map
	mov byte ptr [bx + DRIVE_M], FDC_UNIT_MDISK
	mov bx, offset dph_drive_m
	mov [bx].DPH.lsn, 0			; dph_m.lsn = 0
	xor ax, ax
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0
	ret

mdisk_resize_fail:
	ret

mdisk_format_deferred:
	call mdisk_format_set_flags
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0FFh
	ret

; Udskudt directory-nulstilling: kaldes ved første M-disk read/write i disk.asm.
mdisk_lazy_clear:
	cmp byte ptr cs:[mdisk_lazy_clear_flag], 0FFh
	jne mdisk_lazy_clear_done
	push ax
	push es
	push di
	push cx
	mov ax, cs:[fdc_dma_buf_seg]
	mov es, ax
	mov ax, MDISK_EMPTY_PATTERN
	xor di, di
	mov cx, MDISK_CLEAR_WORDS
	cld
	rep stosw				; fyld første 16 KB med 0E5E5h
	pop cx
	pop di
	pop es
	pop ax
	mov byte ptr cs:[mdisk_lazy_clear_flag], 0
mdisk_lazy_clear_done:
	ret

; Find sidste MEM_DESC-node i SYSDAT.mfl (5Ah); returnerer BX=node (0 hvis tom), ES=sysdat.
mdisk_find_mfl_tail:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], SYSDAT.mfl
	mov bx, es:[bx].SYSDAT.mfl		; bx = sysdat.mfl (via [bx+5Ah])
mdisk_find_mfl_tail__loop:
	cmp es:[bx].MEM_DESC.link, 0
	je mdisk_find_mfl_tail__done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx].MEM_DESC.link
	jmp near ptr mdisk_find_mfl_tail__loop
mdisk_find_mfl_tail__done:
	ret

; Find sidste MEM_DESC-node i SYSDAT.mdul (58h); returnerer BX=node, ES=sysdat.
mdisk_find_mdul_tail:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], SYSDAT.mdul
	mov bx, es:[bx].SYSDAT.mdul		; bx = sysdat.mdul (via [bx+58h])
	; Original quirk: nulstiller list_prev før løkken (bevaret for byte-match)
	mov word ptr cs:[mdisk_list_prev], 0
mdisk_find_mdul_tail__loop:
	cmp es:[bx].MEM_DESC.link, 0
	je mdisk_find_mdul_tail__done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx].MEM_DESC.link
	jmp near ptr mdisk_find_mdul_tail__loop
mdisk_find_mdul_tail__done:
	ret

; Hent kaldende proces' MS og MAU via sysdat.rlr -> pd.p_mem -> ms.ms_mau.
mdisk_get_caller_mau:
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, es:[bx].SYSDAT.rlr		; bx = sysdat.rlr (via [bx+68h])
	mov bx, es:[bx].PROC_DESC.p_mem		; bx = rlr->p_mem
	mov cs:[mdisk_caller_ms], bx
	mov bx, es:[bx].MEM_DESC.ms_mau		; bx = p_mem->ms_mau
	mov cs:[mdisk_caller_mau], bx
	mov ax, es:[bx].MEM_DESC.start_seg
	mov cs:[mdisk_caller_mau_start], ax
	mov ax, es:[bx].MEM_DESC.len_paras
	mov cs:[mdisk_caller_mau_len], ax
	ret

; Kopiér kaldende proces' MAU til en ny MD fra mdul og indsæt sorteret i SYSDAT.mfl.
mdisk_insert_caller_mau_to_mfl:
	call mdisk_find_mdul_tail		; pop fra mdul
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0
	mov di, cs:[mdisk_caller_mau]
	mov ax, es:[di].MEM_DESC.start_seg
	mov es:[bx].MEM_DESC.start_seg, ax
	mov ax, es:[di].MEM_DESC.len_paras
	mov es:[bx].MEM_DESC.len_paras, ax
	mov di, bx
	call mdisk_find_mfl_insert_pos		; find sorteret plads i mfl
	push bx
	mov bx, cs:[mdisk_list_prev]
	mov es:[bx], di				; prev->link = node
	pop bx
	mov es:[di].MEM_DESC.link, bx		; node->link = next
	ret

; Find indsættelsesposition i SYSDAT.mfl sorteret stigende efter start_seg.
mdisk_find_mfl_insert_pos:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	xor bx, bx
	mov cs:[mdisk_list_prev], bx
	add word ptr cs:[mdisk_list_prev], SYSDAT.mfl
	mov bx, es:[bx].SYSDAT.mfl
mdisk_find_mfl_insert_pos__loop:
	test bx, bx
	jz mdisk_find_mfl_insert_pos__done
	mov ax, es:[bx].MEM_DESC.start_seg
	cmp cs:[mdisk_caller_mau_start], ax
	jb mdisk_find_mfl_insert_pos__done
	mov cs:[mdisk_list_prev], bx
	mov bx, es:[bx].MEM_DESC.link
	jmp near ptr mdisk_find_mfl_insert_pos__loop
mdisk_find_mfl_insert_pos__done:
	ret

; Kontrollér om SYSDAT.mfl har frie blokke eller om target_seg > caller_mau_start (CF=0 OK).
mdisk_check_mfl_empty:
	mov es, word ptr cs:[xios_sysdat_segment_val]
	xor bx, bx
	mov bx, es:[bx].SYSDAT.mfl
	test bx, bx
	jz mdisk_check_mfl_empty__check_seg
mdisk_check_mfl_empty__ok:
	clc
	ret
mdisk_check_mfl_empty__check_seg:
	mov ax, cs:[mdisk_caller_mau_start]
	cmp cs:[mdisk_target_seg], ax		; if (target_seg > caller_mau_start) ok;
	ja mdisk_check_mfl_empty__ok
	stc
	ret

; Gennemløb SYSDAT.mal (76h) for overlap med target_seg (CF=1 hvis anden proces rammes).
mdisk_check_mal_overlap:
	mov byte ptr cs:[mdisk_caller_overlaps], 0
	xor bx, bx
	mov es, word ptr cs:[xios_sysdat_segment_val]
	mov bx, es:[bx].SYSDAT.mal		; bx = sysdat.mal (via [bx+76h])
mdisk_check_mal_overlap__loop:
	mov ax, es:[bx].MEM_DESC.start_seg
	add ax, es:[bx].MEM_DESC.len_paras
	cmp ax, cs:[mdisk_target_seg]		; if (mau->start + mau->len > target_seg)
	ja mdisk_check_mal_overlap__hit
mdisk_check_mal_overlap__next:
	mov bx, es:[bx].MEM_DESC.link
	test bx, bx
	jnz mdisk_check_mal_overlap__loop
	clc
	ret
mdisk_check_mal_overlap__hit:
	mov byte ptr cs:[mdisk_caller_overlaps], 0FFh
	mov ax, es:[bx].MEM_DESC.start_seg
	cmp cs:[mdisk_caller_mau_start], ax	; tillad kun hvis det er kalderens egen MAU
	je mdisk_check_mal_overlap__next
	stc
	ret

; Allokér mdisk_req_blocks << 6 paragraffer fra toppen (halen) af SYSDAT.mfl.
mdisk_alloc_from_mfl:
	mov ax, cs:[mdisk_req_blocks]
	mov cl, 6
	shl ax, cl
	mov cs:[mdisk_alloc_rem], ax		; alloc_rem = req_kb << 6;
mdisk_alloc_from_mfl__loop:
	call mdisk_find_mfl_tail		; node = tail(SYSDAT.mfl)
	test bx, bx
	jz mdisk_alloc_from_mfl__fail		; if (!node) return CF=1;
	mov ax, es:[bx].MEM_DESC.len_paras
	cmp ax, cs:[mdisk_alloc_rem]
	ja mdisk_alloc_from_mfl__partial	; if (node->len > alloc_rem) trim hale;
	sub cs:[mdisk_alloc_rem], ax		; ellers forbrug hele noden
	sub cs:[fdc_dma_buf_seg], ax
	add cs:[mdisk_tmp_paras], ax
	mov di, cs:[mdisk_list_prev]
	mov word ptr es:[di], 0			; fjern fra mfl
	mov es:[bx].MEM_DESC.start_seg, 0
	mov es:[bx].MEM_DESC.len_paras, 0
	push bx
	call mdisk_find_mdul_tail		; returnér node til mdul
	pop di
	mov es:[bx], di
	jmp near ptr mdisk_alloc_from_mfl__loop

mdisk_alloc_from_mfl__partial:
	sub ax, cs:[mdisk_alloc_rem]
	mov es:[bx].MEM_DESC.len_paras, ax	; node->len -= alloc_rem;
	mov ax, cs:[mdisk_alloc_rem]
	sub cs:[fdc_dma_buf_seg], ax		; fdc_dma_buf_seg -= alloc_rem;
	add cs:[mdisk_tmp_paras], ax
	mov word ptr cs:[mdisk_alloc_rem], 0
	clc
	ret

mdisk_alloc_from_mfl__fail:
	stc
	ret

mdisk_resize_unchanged:
	mov ax, MDISK_ERR_OK
	ret

; Lokal tilstand for M-disk allokering (20 bytes)
mdisk_list_prev         dw 0			; Forrige link-felt ved kædegennemløb
mdisk_tmp_paras         dw 0			; Midlertidig paragraf-tæller
mdisk_caller_mau        dw 0			; Kalderens MAU-deskriptor i mal
mdisk_caller_ms         dw 0			; Kalderens p_mem MS-deskriptor
mdisk_caller_mau_start  dw 0			; Kalderens MAU startsegment
mdisk_caller_mau_len    dw 0			; Kalderens MAU længde (paragraffer)
mdisk_req_blocks        dw 0			; Ønsket M-disk størrelse i KB
mdisk_alloc_rem         dw 0			; Resterende paragraffer der mangler
mdisk_target_seg        dw 0			; Mål-startsegment for udvidet M-disk
mdisk_caller_overlaps   db 0			; 0FFh hvis kalderens egen MAU overlapper
mdisk_lazy_clear_flag   db 0			; 0FFh = udskudt 0E5E5h-fyld ved første I/O
