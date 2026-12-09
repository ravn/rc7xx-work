; ===========================================================================
; Regnecentralen RC759 Piccoline — NETDRV / NETDRVB (UASM)
; RC-Net Datalink Driver for Intel 82586 Ethernet LAN Controller
; Fælles parametriseret kildekode:
;   -DNETDRV_REV=1 -> NETDRV.RSP  (32 forbindelser, 17.664 B)
;   -DNETDRV_REV=2 -> NETDRVB.RSP (100 forbindelser, 22.784 B)
; ===========================================================================

.186
OPTION CASEMAP:NONE
OPTION NOSIGNEXTEND

IFNDEF NETDRV_REV
NETDRV_REV EQU 1
ENDIF

IF NETDRV_REV EQ 1
    MAX_CONNS       EQU 20h
    CONN_TABLE_PAD  EQU 2614
    CONN_TABLE_SIZE EQU 0960h
    SHIFT           EQU 0
ELSEIF NETDRV_REV EQ 2
    MAX_CONNS       EQU 64h
    CONN_TABLE_PAD  EQU 7714
    CONN_TABLE_SIZE EQU 1D4Ch
    SHIFT           EQU 13ECh
ELSE
    .ERR <NETDRV_REV skal vaere 1 eller 2>
ENDIF

CODE SEGMENT BYTE PUBLIC 'CODE'
    ASSUME CS:CODE, DS:CODE

sap_conn_state_base        equ 1ea5h + SHIFT
timer_tick_counter_1eac    equ 1each + SHIFT
conn_flag_1f0c             equ 1f0ch + SHIFT
conn_flag_1f0d             equ 1f0dh + SHIFT
timer_tick_counter_1f14    equ 1f14h + SHIFT
conn_flag_1f74             equ 1f74h + SHIFT
lan_multicast_table        equ 1f75h + SHIFT
lan_multicast_addr2        equ 1f7bh + SHIFT
lan_multicast_addr3        equ 1f81h + SHIFT
i82586_scb                 equ 1f88h + SHIFT
scb_status                 equ 1f8ah + SHIFT
scb_command                equ 1f8ch + SHIFT
scb_cbl_offset             equ 1f8eh + SHIFT
scb_rfa_offset             equ 1f90h + SHIFT
scb_crc_errs               equ 1f98h + SHIFT
scb_aln_errs               equ 1f9ah + SHIFT
scb_rsc_errs               equ 1f9eh + SHIFT
scb_ovrn_errs              equ 1fa0h + SHIFT
cb_status                  equ 1fa6h + SHIFT
cb_command                 equ 1fa8h + SHIFT
tbd_buffer_addr            equ 1fb0h + SHIFT
lan_hw_config_bytes        equ 2468h + SHIFT
lan_init_ir5_isr           equ 2732h + SHIFT
lan_ia_cmd                 equ 2798h + SHIFT
lan_cfg_cmd                equ 279eh + SHIFT
lan_mc_cmd                 equ 27a4h + SHIFT
lan_rbd_pool               equ 27c2h + SHIFT
timer_short_active         equ 3df4h + SHIFT
timer_short_queue_head     equ 3df5h + SHIFT
timer_long_hdr             equ 3ed6h + SHIFT
timer_long_queue_head      equ 3ed7h + SHIFT
timer_tick_flag            equ 3fb8h + SHIFT
saved_stacks               equ 4239h + SHIFT
saved_bdos_vector          equ 423bh + SHIFT
saved_bdos_segment         equ 423dh + SHIFT
saved_ir5_vector           equ 423fh + SHIFT
saved_ir5_segment          equ 4241h + SHIFT
saved_ds                   equ 4243h + SHIFT
saved_ss                   equ 4245h + SHIFT
saved_sp                   equ 4247h + SHIFT
lan_private_stack_top      equ 42c9h + SHIFT
pending_event_flags        equ 42cbh + SHIFT
pending_rec_flag           equ 42cch + SHIFT
lan_reset_flag             equ 440ch + SHIFT

; RSP Header (16 bytes)
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; ===========================================================================
; Process Descriptor 1: NETDRV (Hovednetvaerksdriver for RC-Net)
; p_link=0, p_thread=0, p_stat=0 (ps_run), p_prior=32 (0x20 = netvaerksdriver)
; p_flag=0003h (pf_sys|pf_keep), p_name='NETDRV  '
; p_uda=0004h (4 paragraffer = 0x0040), standarddrev/bruger=0
; Reference: Digital Research CCP/M-86 kern/pd.def
; ===========================================================================

pd_netdrv:

	db 00h, 00h, 00h, 00h, 00h, 20h, 03h, 00h

IF NETDRV_REV EQ 1
	db 'NETDRV  '
ELSE
	db 'NETDRVB '
ENDIF

	db 04h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; Padding (16 bytes)
	db 16 dup (0)

; UDA NETDRV scratch (52 bytes)
	db 52 dup (0)

; NETDRV u_sp (2 bytes)
	db 5Eh, 01h

; UDA NETDRV scratch (202 bytes)
	db 202 dup (0)

; NETDRV Stack Guard (30 bytes)
	db 30 dup (0CCh)

; NETDRV Initial Stack Registers (SP=0x015E, IP=0x0726) (32 bytes)
	db 26h, 07h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; NETDRV Stack Area (242 bytes)
	db 242 dup (0)

; ===========================================================================
; Process Descriptor 2: REC (Pakke-modtager traad / Receiver Process)
; p_link=04D0h (peger paa XMIT PD), p_thread=0, p_stat=0, p_prior=2 (meget hoej prioritet)
; p_flag=0003h (pf_sys|pf_keep), p_name='REC     '
; p_uda=002Ah (UDA offset i paragraffer for REC traad)
; Reference: Digital Research CCP/M-86 kern/pd.def
; ===========================================================================

pd_rec:

	db 0D0h, 04h, 00h, 00h, 00h, 02h, 03h, 00h, 52h, 45h, 43h, 20h, 20h, 20h, 20h, 20h

	db 2Ah, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; Padding (16 bytes)
	db 16 dup (0)

; UDA REC scratch (52 bytes)
	db 52 dup (0)

; REC u_sp (2 bytes)
	db 0BEh, 03h

; UDA REC scratch (202 bytes)
	db 202 dup (0)

; REC Stack Guard (30 bytes)
	db 30 dup (0CCh)

; REC Initial Stack Registers (SP=0x03BE, IP=0x0E15) (32 bytes)
	db 15h, 0Eh, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; REC Stack Area (242 bytes)
	db 242 dup (0)

; ===========================================================================
; Process Descriptor 3: XMIT (Pakke-afsender traad / Transmitter Process)
; p_link=0, p_thread=0, p_stat=0, p_prior=3 (meget hoej prioritet)
; p_flag=0003h (pf_sys|pf_keep), p_name='XMIT    '
; p_uda=0050h (UDA offset i paragraffer for XMIT traad)
; Reference: Digital Research CCP/M-86 kern/pd.def
; ===========================================================================

pd_xmit:

	db 00h, 00h, 00h, 00h, 00h, 03h, 03h, 00h, 58h, 4Dh, 49h, 54h, 20h, 20h, 20h, 20h

	db 50h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; Padding (16 bytes)
	db 16 dup (0)

; UDA XMIT scratch (52 bytes)
	db 52 dup (0)

; XMIT u_sp (2 bytes)
	db 1Eh, 06h

; UDA XMIT scratch (202 bytes)
	db 202 dup (0)

; XMIT Stack Guard (30 bytes)
	db 30 dup (0CCh)

; XMIT Initial Stack Registers (SP=0x061E, IP=0x0BF8) (32 bytes)
	db 0F8h, 0Bh, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; XMIT Stack Area (232 bytes)
	db 232 dup (0)

; ---------------------------------------------------------------------------
; NETDRV Main Entry & Dispatch Loop
; ---------------------------------------------------------------------------
netdrv_entry:
	cli				; 0726
	mov sp, 264h			; 0727
	mov ax, cs			; 072A
	mov ss, ax			; 072C
	sti				; 072E
	mov word ptr cs:[saved_ds], ds	; 072F
	call lan_init_hardware		; 0734
	mov dx, 0bbeh			; 0737
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	int 0e0h			; 073C
	mov dx, 0baeh			; 073E
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	int 0e0h			; 0743
loc_0745:
	mov cl, 89h			; BDOS func 137: f_qread (Read Queue)
	mov dx, 0baeh			; 0747
	int 0e0h			; 074A
	mov bl, byte ptr cs:[0bd6h]	; 074C
	cmp bl, 9			; 0751
	ja loc_0745			; 0754
	xor bh, bh			; xor bh, bh               ; 0756
	shl bx, 1			; 0758
	add bx, 762h			; 075A
	call word ptr [bx]		; 075E
	jmp short loc_0745		; 0760

; netdrv_req_table
netdrv_req_table:
	dw netdrv_req_activate		; 0x0776
	dw netdrv_req_deactivate	; 0x0823
	dw netdrv_req_udata		; 0x08D4
	dw netdrv_req_udata_ack		; 0x0941
	dw netdrv_req_test		; 0x096B
	dw netdrv_req_data		; 0x09CD
	dw netdrv_req_disconnect_ack	; 0x0AB8
	dw netdrv_req_07		; 0x0B22
	dw netdrv_req_08		; 0x0B35
	dw netdrv_req_09		; 0x0B66

; ---------------------------------------------------------------------------
; NETDRV Request Handlers (Part 1)
; ---------------------------------------------------------------------------
netdrv_req_activate:
	mov bx, 0bd7h			; 0776
	mov al, byte ptr [bx]		; 0779
	cmp al, 0			; 077B
	je loc_0783			; 077D
	cmp al, 3fh			; 077F
	jle loc_0788			; 0781
loc_0783:
	mov al, 8			; 0783
	jmp near ptr loc_0810		; 0785
loc_0788:
	mov cl, 2			; 0788
	shl byte ptr [bx], cl		; 078A
	xor al, al			; xor al, al               ; 078C
	call sap_lookup_by_local_num	; 078E
	jae loc_0798			; 0791
	mov al, 7			; 0793
	jmp near ptr loc_0810		; 0795
loc_0798:
	push si				; 0798
	mov al, byte ptr [bx]		; 0799
	call sap_lookup_by_local_num	; 079B
	pop di				; 079E
	jb loc_07A6			; 079F
	mov al, 6			; 07A1
	jmp near ptr loc_0810		; 07A3
loc_07A6:
	cmp word ptr [bx + 6], 2eh	; 07A6
	jle loc_07B1			; 07AA
	mov al, 9			; 07AC
	jmp near ptr loc_0810		; 07AE
loc_07B1:
	mov si, bx			; mov si, bx               ; 07B1
	mov es, word ptr cs:[saved_ds]	; 07B3
	mov cx, 3			; 07B8
	push di				; 07BB
	pushf				; 07BC
	cli				; 07BD
	rep movsw			; 07BE
	popf				; 07C0
	pop di				; 07C1
	cmp byte ptr [bx + 1], 0	; 07C2
	je loc_07CD			; 07C6
	mov al, 0			; 07C8
	jmp near ptr loc_0810		; 07CA
loc_07CD:
	push ds				; 07CD
	lds si, dword ptr [bx + 8]	; 07CE
	mov al, byte ptr es:[bx]	; 07D1
	mov byte ptr [si], al		; 07D4
	mov byte ptr [si + 1], al	; 07D6
	mov byte ptr [si + 2], 3	; 07D9
	mov byte ptr [si + 3], 0	; 07DD
	mov cx, word ptr es:[bx + 6]	; 07E1
	mov word ptr es:[di + 9], cx	; 07E5
	push di				; 07E9
	add di, 0bh			; 07EA
	push si				; 07ED
	push cx				; 07EE
	rep movsb			; 07EF
	pop cx				; 07F1
	pop si				; 07F2
	mov byte ptr [si + 3], 1	; 07F3
	pop di				; 07F7
	push di				; 07F8
	add di, 39h			; 07F9
	rep movsb			; 07FC
	pop si				; 07FE
	pop ds				; 07FF
	mov dx, 0bbeh			; 0800
	mov di, 0be5h			; 0803
	call sap_increment_tx_seq	; 0806
	mov word ptr [si + 7], 14h	; 0809
	mov al, 0			; 080E
loc_0810:
	les di, dword ptr [bx + 8]	; 0810
	mov byte ptr es:[di + 1], 0	; 0813
	mov byte ptr es:[di + 2], al	; 0818
	mov ax, word ptr [bx + 4]	; 081C
	call q_write_temp_confirm	; 081F
	ret				; 0822
netdrv_req_deactivate:
	mov bx, 0bd7h			; 0823
	les si, dword ptr [bx + 1]	; 0826
	mov byte ptr es:[si + 1], 1	; 0829
	mov byte ptr es:[si + 2], 0	; 082E
	push si				; 0833
	push es				; 0834
	mov cl, 2			; 0835
	shl byte ptr [bx], cl		; 0837
	mov al, byte ptr [bx]		; 0839
	call sap_lookup_by_local_num	; 083B
	jb loc_084E			; 083E
	mov ax, word ptr [si + 4]	; 0840
	push ax				; 0843
	call sap_deactivate_cleanup	; 0844
	pop ax				; 0847
	pop es				; 0848
	pop di				; 0849
	call q_write_temp_confirm	; 084A
	ret				; 084D
loc_084E:
	pop es				; 084E
	pop si				; 084F
	ret				; 0850
sap_deactivate_cleanup:
	pushf				; 0851
	cli				; 0852
	cmp byte ptr [si + 67h], 0ffh	; 0853
	jne loc_0865			; 0857
	popf				; 0859
	push si				; 085A
	mov cl, 8dh			; BDOS func 141: f_delay (Delay / Yield CPU)
	mov dx, 1			; 085D
	int 0e0h			; 0860
	pop si				; 0862
	jmp short sap_deactivate_cleanup	; 0863
loc_0865:
	mov dl, byte ptr [si + 1]	; 0865
	mov di, si			; mov di, si               ; 0868
	mov es, word ptr cs:[saved_ds]	; 086A
	mov cx, 68h			; 086F
	xor al, al			; xor al, al               ; 0872
	rep stosb			; 0874
	cmp dl, 1			; 0876
	je loc_08A2			; 0879
	mov cx, MAX_CONNS		; 087B
	mov di, 1545h			; 087E
loc_0881:
	push di				; 0881
	push si				; 0882
	cmp word ptr [di + 7], si	; 0883
	jne loc_0890			; 0886
	add di, 7			; 0888
	call sap_confirm_write		; 088B
	jmp short loc_089B		; 088E
loc_0890:
	cmp word ptr [di + 29h], si	; 0890
	jne loc_089B			; 0893
	add di, 29h			; 0895
	call sap_confirm_write		; 0898
loc_089B:
	pop si				; 089B
	pop di				; 089C
	add di, 4bh			; 089D
	loop loc_0881			; 08A0
loc_08A2:
	popf				; 08A2
	ret				; 08A3
sap_confirm_write:
	push cx				; 08A4
	push ax				; 08A5
	cmp word ptr [di + 0eh], 0	; 08A6
	jne loc_08B2			; 08AA
	cmp word ptr [di + 0ch], 0	; 08AC
	je loc_08B9			; 08B0
loc_08B2:
	push di				; 08B2
	mov si, di			; mov si, di               ; 08B3
	call timer_dequeue_short	; 08B5
	pop di				; 08B8
loc_08B9:
	cmp word ptr [di + 9], 0	; 08B9
	jne loc_08C5			; 08BD
	cmp word ptr [di + 7], 0	; 08BF
	je loc_08CC			; 08C3
loc_08C5:
	push di				; 08C5
	mov si, di			; mov si, di               ; 08C6
	call timer_dequeue_long		; 08C8
	pop di				; 08CB
loc_08CC:
	pop ax				; 08CC
	mov cx, 22h			; 08CD
	rep stosb			; 08D0
	pop cx				; 08D2
	ret				; 08D3
netdrv_req_udata:
	mov bx, 0bd7h			; 08D4
	mov cl, 2			; 08D7
	shl byte ptr [bx + 1], cl	; 08D9
	shl byte ptr [bx], cl		; 08DC
	mov al, byte ptr [bx + 1]	; 08DE
	call sap_lookup_by_local_num	; 08E1
	jb loc_0922			; 08E4
	cmp byte ptr [si + 1], 1	; 08E6
	jne loc_0927			; 08EA
	cmp word ptr [bx + 8], 434h	; 08EC
	ja loc_0923			; 08F1
	les di, dword ptr [bx + 0ah]	; 08F3
	mov byte ptr es:[di + 1], al	; 08F6
	mov al, byte ptr [bx]		; 08FA
	mov byte ptr es:[di], al	; 08FC
	mov byte ptr es:[di + 2], 3	; 08FF
	mov es, word ptr cs:[saved_ds]	; 0904
	mov di, 0be5h			; 0909
	mov al, 1			; 090C
	stosb				; 090E
	push si				; 090F
	mov si, bx			; mov si, bx               ; 0910
	add si, 2			; 0912
	mov cx, 6			; 0915
	rep movsw			; 0918
	pop si				; 091A
	mov ax, word ptr [si + 4]	; 091B
	stosw				; 091E
	call q_write_xmit_req		; 091F
loc_0922:
	ret				; 0922
loc_0923:
	mov al, 9			; 0923
	jmp short loc_0929		; 0925
loc_0927:
	mov al, 5			; 0927
loc_0929:
	les di, dword ptr [bx + 0ah]	; 0929
	mov ah, byte ptr [bx]		; 092C
	mov byte ptr es:[di], ah	; 092E
	mov byte ptr es:[di + 1], 2	; 0931
	mov byte ptr es:[di + 2], al	; 0936
	mov ax, word ptr [si + 4]	; 093A
	call q_write_temp_confirm	; 093D
	ret				; 0940
netdrv_req_udata_ack:
	mov bx, 0bd7h			; 0941
	mov cl, 2			; 0944
	shl byte ptr [bx + 7], cl	; 0946
	shl byte ptr [bx + 6], cl	; 0949
	mov al, byte ptr [bx + 7]	; 094C
	jb loc_096A			; 094F
	les di, dword ptr [bx + 0ah]	; 0951
	mov al, byte ptr [bx + 6]	; 0954
	mov byte ptr es:[di], al	; 0957
	mov byte ptr es:[di + 1], 3	; 095A
	mov byte ptr es:[di + 2], 0ffh	; 095F
	mov ax, word ptr [si + 4]	; 0964
	call q_write_temp_confirm	; 0967
loc_096A:
	ret				; 096A
netdrv_req_test:
	mov bx, 0bd7h			; 096B
	mov cl, 2			; 096E
	shl byte ptr [bx + 1], cl	; 0970
	shl byte ptr [bx], cl		; 0973
	mov al, byte ptr [bx + 1]	; 0975
	call sap_lookup_by_local_num	; 0978
	jb loc_09B3			; 097B
	cmp word ptr [bx + 8], 434h	; 097D
	ja loc_09B4			; 0982
	les di, dword ptr [bx + 0ah]	; 0984
	mov byte ptr es:[di + 1], al	; 0987
	mov al, byte ptr [bx]		; 098B
	mov byte ptr es:[di], al	; 098D
	mov byte ptr es:[di + 2], 0f3h	; 0990
	mov es, word ptr cs:[saved_ds]	; 0995
	mov di, 0be5h			; 099A
	mov al, 1			; 099D
	stosb				; 099F
	push si				; 09A0
	mov si, bx			; mov si, bx               ; 09A1
	add si, 2			; 09A3
	mov cx, 6			; 09A6
	rep movsw			; 09A9
	pop si				; 09AB
	mov ax, word ptr [si + 4]	; 09AC
	stosw				; 09AF
	call q_write_xmit_req		; 09B0
loc_09B3:
	ret				; 09B3
loc_09B4:
	les di, dword ptr [bx + 0ah]	; 09B4
	mov ah, byte ptr [bx]		; 09B7
	mov byte ptr es:[di], ah	; 09B9
	mov byte ptr es:[di + 1], 4	; 09BC
	mov byte ptr es:[di + 2], 9	; 09C1
	mov ax, word ptr [si + 4]	; 09C6
	call q_write_temp_confirm	; 09C9
	ret				; 09CC
netdrv_req_data:
	mov bx, 0bd7h			; 09CD
	mov cl, 2			; 09D0
	shl byte ptr [bx + 2], cl	; 09D2
	shl byte ptr [bx + 1], cl	; 09D5
	mov al, byte ptr [bx + 2]	; 09D8
	call sap_lookup_by_local_num	; 09DB
	jae loc_09E3			; 09DE
	jmp near ptr loc_0A62		; 09E0
loc_09E3:
	cmp byte ptr [si + 1], 0	; 09E3
	je loc_09EE			; 09E7
	mov al, 4			; 09E9
	jmp near ptr loc_0A63		; 09EB
loc_09EE:
	cmp word ptr [bx + 3], 434h	; 09EE
	jbe loc_09FA			; 09F3
	mov al, 9			; 09F5
	jmp near ptr loc_0A63		; 09F7
loc_09FA:
	mov al, byte ptr [bx]		; 09FA
	call sap_lookup_connection	; 09FC
	jae loc_0A06			; 09FF
	mov al, 1			; 0A01
	jmp near ptr loc_0A63		; 0A03
loc_0A06:
	push bx				; 0A06
	xor bh, bh			; xor bh, bh               ; 0A07
	mov bl, byte ptr [si + 2]	; 0A09
	jmp word ptr cs:[bx + 0a11h]	; 0A0C

; sap_state_table_0a11
sap_state_table_0a11:
	dw 0A24h			; 0x0A24
	dw 0A2Bh			; 0x0A2B
	dw 0A41h			; 0x0A41
	dw 0A1Dh			; 0x0A1D
	dw 0A24h			; 0x0A24
	dw 0A1Dh			; 0x0A1D

; ---------------------------------------------------------------------------
; NETDRV Request Handlers (Part 2)
; ---------------------------------------------------------------------------
	pop bx				; 0A1D
	mov si, word ptr [si]		; 0A1E
	mov al, 2			; 0A20
	jmp short loc_0A63		; 0A22
	pop bx				; 0A24
	mov si, word ptr [si]		; 0A25
	mov al, 1			; 0A27
	jmp short loc_0A63		; 0A29
	pop bx				; 0A2B
	call sap_conn_abort		; 0A2C
	mov word ptr [si + 1dh], di	; 0A2F
	mov word ptr [si + 1fh], es	; 0A32
	mov ax, word ptr [bx + 3]	; 0A35
	mov word ptr [si + 1bh], ax	; 0A38
	mov byte ptr [si + 2], 0ah	; 0A3B
	jmp short loc_0A62		; 0A3F
	pop bx				; 0A41
	call sap_conn_abort		; 0A42
	mov word ptr [si + 15h], di	; 0A45
	mov word ptr [si + 17h], es	; 0A48
	mov ax, word ptr [bx + 3]	; 0A4B
	mov word ptr [si + 13h], ax	; 0A4E
	mov byte ptr [si + 10h], 5	; 0A51
	mov byte ptr [si + 2], 6	; 0A55
	mov dx, 0bbeh			; 0A59
	mov di, 0be5h			; 0A5C
	call sap_deliver_confirm_success	; 0A5F
loc_0A62:
	ret				; 0A62
loc_0A63:
	les di, dword ptr [bx + 5]	; 0A63
	mov cl, 2			; 0A66
	shr byte ptr es:[di], cl	; 0A68
	mov byte ptr es:[di + 2], al	; 0A6B
	mov byte ptr es:[di + 1], 5	; 0A6F
	mov al, byte ptr [bx + 1]	; 0A74
	mov byte ptr es:[di], al	; 0A77
	mov ax, word ptr [si + 4]	; 0A7A
	call q_write_temp_confirm	; 0A7D
	ret				; 0A80
sap_conn_abort:
	les di, dword ptr [bx + 5]	; 0A81
	mov al, byte ptr [bx + 1]	; 0A84
	mov byte ptr es:[di], al	; 0A87
	mov al, byte ptr [bx + 2]	; 0A8A
	mov byte ptr es:[di + 1], al	; 0A8D
	mov byte ptr es:[di + 2], 3	; 0A91
	mov byte ptr es:[di + 3], 3	; 0A96
	mov al, byte ptr [si + 11h]	; 0A9B
	mov byte ptr es:[di + 4], al	; 0A9E
	mov al, byte ptr [si + 4]	; 0AA2
	mov byte ptr es:[di + 5], al	; 0AA5
	cmp byte ptr [si + 11h], 0	; 0AA9
	je loc_0AB4			; 0AAD
	dec byte ptr [si + 11h]		; 0AAF
	jmp short loc_0AB7		; 0AB2
loc_0AB4:
	inc byte ptr [si + 11h]		; 0AB4
loc_0AB7:
	ret				; 0AB7
netdrv_req_disconnect_ack:
	mov bx, 0bd7h			; 0AB8
	mov cl, 2			; 0ABB
	shl byte ptr [bx + 2], cl	; 0ABD
	shl byte ptr [bx + 1], cl	; 0AC0
	mov al, byte ptr [bx + 2]	; 0AC3
	call sap_lookup_by_local_num	; 0AC6
	jb loc_0B21			; 0AC9
	push si				; 0ACB
	push ax				; 0ACC
	mov al, byte ptr [bx]		; 0ACD
	call sap_lookup_connection	; 0ACF
	jb loc_0B07			; 0AD2
	pushf				; 0AD4
	cli				; 0AD5
	cmp byte ptr [si + 2], 8	; 0AD6
	jne loc_0B06			; 0ADA
	mov di, si			; mov di, si               ; 0ADC
	mov es, word ptr cs:[saved_ds]	; 0ADE
	mov cx, 22h			; 0AE3
	xor al, al			; xor al, al               ; 0AE6
	rep stosb			; 0AE8
	popf				; 0AEA
	les di, dword ptr [bx + 5]	; 0AEB
	mov byte ptr es:[di + 1], 6	; 0AEE
	mov byte ptr es:[di + 2], 0	; 0AF3
	pop ax				; 0AF8
	pop si				; 0AF9
	cmp al, 8			; 0AFA
	je loc_0B21			; 0AFC
	mov ax, word ptr [si + 4]	; 0AFE
	call q_write_temp_confirm	; 0B01
	jmp short loc_0B21		; 0B04
loc_0B06:
	popf				; 0B06
loc_0B07:
	pop ax				; 0B07
	pop si				; 0B08
	mov ax, word ptr [si + 4]	; 0B09
	push ax				; 0B0C
	call sap_deactivate_cleanup	; 0B0D
	les di, dword ptr [bx + 5]	; 0B10
	mov byte ptr es:[di + 1], 6	; 0B13
	mov byte ptr es:[di + 2], 0ah	; 0B18
	pop ax				; 0B1D
	call q_write_temp_confirm	; 0B1E
loc_0B21:
	ret				; 0B21
netdrv_req_07:
	mov di, 0bbeh			; 0B22
	mov word ptr [di + 6], 0bd6h	; 0B25
	push di				; 0B2A
	call q_write_xmit_req		; 0B2B
	pop di				; 0B2E
	mov word ptr [di + 6], 0be5h	; 0B2F
	ret				; 0B34
netdrv_req_08:
	mov bx, 0bd7h			; 0B35
	mov cx, MAX_CONNS		; 0B38
	xor al, al			; xor al, al               ; 0B3B
	les di, dword ptr [bx]		; 0B3D
	mov si, 1545h			; 0B3F
	inc di				; 0B42
loc_0B43:
	cmp byte ptr [si], 0		; 0B43
	je loc_0B55			; 0B46
	inc si				; 0B48
	push cx				; 0B49
	mov cx, 3			; 0B4A
	rep movsw			; 0B4D
	sub si, 7			; 0B4F
	pop cx				; 0B52
	inc al				; 0B53
loc_0B55:
	add si, 4bh			; 0B55
	loop loc_0B43			; 0B58
	les di, dword ptr [bx]		; 0B5A
	mov byte ptr es:[di], al	; 0B5C
	mov ax, word ptr [bx + 4]	; 0B5F
	call q_write_temp_confirm	; 0B62
	ret				; 0B65
netdrv_req_09:
	mov bx, 0bd7h			; 0B66
	les di, dword ptr [bx]		; 0B69
	mov si, scb_rfa_offset		; 0B6B
	mov cx, 4			; 0B6E
	rep movsw			; 0B71
	mov ax, word ptr cs:[1541h]	; 0B73
	stosw				; 0B77
	mov ax, word ptr cs:[0e12h]	; 0B78
	stosw				; 0B7C
	mov ax, word ptr cs:[1543h]	; 0B7D
	stosw				; 0B81
	mov ax, word ptr cs:[153fh]	; 0B82
	stosw				; 0B86
	les di, dword ptr [bx]		; 0B87
	mov ax, word ptr [bx + 4]	; 0B89
	call q_write_temp_confirm	; 0B8C
	ret				; 0B8F
q_write_xmit_req:
	mov dx, 0bbeh			; 0B90
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 0B95
	ret				; 0B97
q_write_temp_confirm:
	mov word ptr cs:[0bd0h], ax	; 0B98
	mov word ptr cs:[0bf4h], di	; 0B9C
	mov word ptr cs:[0bf6h], es	; 0BA1
	mov dx, 0bceh			; 0BA6
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 0BAB
	ret				; 0BAD

; Queue Parameter Blocks (74 bytes)
qpb_link_req:
	db 00h, 00h, 00h, 00h, 00h, 00h, 0D6h, 0Bh, 6Ch, 69h, 6Eh, 6Bh, 5Fh, 72h, 65h, 71h
qpb_xmit_req:
	db 00h, 00h, 00h, 00h, 00h, 00h, 0E5h, 0Bh, 58h, 4Dh, 49h, 54h, 5Fh, 52h, 45h, 51h
qpb_temp_confirm:
	db 00h, 00h, 00h, 00h, 00h, 00h, 0F4h, 0Bh, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; ---------------------------------------------------------------------------
; XMIT Main Entry & Dispatch Loop
; ---------------------------------------------------------------------------
xmit_entry:
	cli				; 0BF8
	mov ax, cs			; 0BF9
	mov ss, ax			; 0BFB
	mov sp, 724h			; 0BFD
	sti				; 0C00
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	mov dx, 0de7h			; 0C03
	int 0e0h			; 0C06
loc_0C08:
	mov cl, 89h			; BDOS func 137: f_qread (Read Queue)
	mov dx, 0de7h			; 0C0A
	int 0e0h			; 0C0D
	mov al, byte ptr cs:[0e03h]	; 0C0F
	cmp al, 7			; 0C13
	jg loc_0C08			; 0C15
	xor ah, ah			; xor ah, ah               ; 0C17
	mov si, ax			; mov si, ax               ; 0C19
	shl si, 1			; 0C1B
	mov bx, 0e04h			; 0C1D
	jmp word ptr cs:[si + 0c25h]	; 0C20

; xmit_req_table
xmit_req_table:
	dw xmit_req_00			; 0x0C35
	dw xmit_req_01			; 0x0C98
	dw xmit_req_02			; 0x0CC7
	dw xmit_req_03			; 0x0CDD
	dw xmit_req_04			; 0x0C62
	dw xmit_req_05			; 0x0CEF
	dw loc_0C08			; 0x0C08
	dw xmit_req_07			; 0x0CF5

; ---------------------------------------------------------------------------
; XMIT Transmit Handlers
; ---------------------------------------------------------------------------
xmit_req_00:
	pushf				; 0C35
	cli				; 0C36
	mov si, word ptr [bx]		; 0C37
	cmp byte ptr [si + 21h], 1	; 0C39
	jne loc_0C5E			; 0C3D
	mov al, byte ptr [bx + 2]	; 0C3F
	cmp al, byte ptr [si + 11h]	; 0C42
	jne loc_0C5E			; 0C45
	mov byte ptr [si + 21h], 2	; 0C47
	popf				; 0C4B
	push si				; 0C4C
	call xmit_prepare_frame		; 0C4D
	call xmit_start_tx_dma		; 0C50
	pop si				; 0C53
	call timer_enqueue_short	; 0C54
	mov byte ptr [si + 21h], 1	; 0C57
	jmp near ptr loc_0C08		; 0C5B
loc_0C5E:
	popf				; 0C5E
	jmp near ptr loc_0C08		; 0C5F
xmit_req_04:
	pushf				; 0C62
	cli				; 0C63
	mov si, word ptr [bx]		; 0C64
	cmp byte ptr [si + 21h], 1	; 0C66
	jne loc_0C5E			; 0C6A
	cmp byte ptr [si + 2], 2	; 0C6C
	je loc_0C78			; 0C70
	cmp byte ptr [si + 2], 0ah	; 0C72
	jne loc_0C5E			; 0C76
loc_0C78:
	mov byte ptr [si + 21h], 2	; 0C78
	popf				; 0C7C
	push si				; 0C7D
	call xmit_prepare_frame		; 0C7E
	mov si, tbd_buffer_addr		; 0C81
	mov al, byte ptr [bx + 2]	; 0C84
	mov byte ptr [si + 4], al	; 0C87
	call xmit_start_tx_dma		; 0C8A
	pop si				; 0C8D
	call timer_enqueue_short	; 0C8E
	mov byte ptr [si + 21h], 1	; 0C91
	jmp near ptr loc_0C08		; 0C95
xmit_req_01:
	push bx				; 0C98
	call xmit_dequeue_and_free	; 0C99
	pop bx				; 0C9C
	les si, dword ptr [bx + 8]	; 0C9D
	mov cl, 2			; 0CA0
	shr byte ptr es:[si], cl	; 0CA2
	mov al, byte ptr es:[si + 2]	; 0CA5
	mov byte ptr es:[si + 2], 0	; 0CA9
	cmp al, 3			; 0CAE
	jne loc_0CB9			; 0CB0
	mov byte ptr es:[si + 1], 2	; 0CB2
	jmp short loc_0CBE		; 0CB7
loc_0CB9:
	mov byte ptr es:[si + 1], 4	; 0CB9
loc_0CBE:
	mov ax, word ptr [bx + 0ch]	; 0CBE
	call xmit_queue_write_internal	; 0CC1
	jmp near ptr loc_0C08		; 0CC4
xmit_req_02:
	mov si, bx			; mov si, bx               ; 0CC7
	call xmit_copy_mac_header	; 0CC9
	mov di, tbd_buffer_addr		; 0CCC
	mov cx, 3			; 0CCF
	rep movsw			; 0CD2
	mov cx, 6			; 0CD4
	call xmit_start_tx_dma		; 0CD7
	jmp near ptr loc_0C08		; 0CDA
xmit_req_03:
	push bx				; 0CDD
	call xmit_dequeue_and_free	; 0CDE
	pop bx				; 0CE1
	mov ax, word ptr [bx + 0ch]	; 0CE2
	push ds				; 0CE5
	push ax				; 0CE6
	int 29h				; 0CE7
	add sp, 4			; 0CE9
	jmp near ptr loc_0C08		; 0CEC
xmit_req_05:
	call xmit_dequeue_and_free	; 0CEF
	jmp near ptr loc_0C08		; 0CF2
xmit_req_07:
	push bx				; 0CF5
	mov word ptr cs:[scb_aln_errs], 8005h	; 0CF6
	mov ax, 100h			; 0CFD
	call channel_attention_delay	; 0D00
	mov ax, ds			; 0D03
	add ax, word ptr 0050h		; 0D05
	mov es, ax			; 0D08
	mov dx, 16h			; 0D0A
	call bdos_wait_flag_16		; 0D0D
	pop bx				; 0D10
	les si, dword ptr [bx]		; 0D11
	mov byte ptr es:[si], 7		; 0D13
	mov ax, word ptr cs:[scb_rsc_errs]	; 0D17
	mov word ptr es:[si + 1], ax	; 0D1B
	mov ax, word ptr [bx + 4]	; 0D1F
	call xmit_queue_write_internal	; 0D22
	mov word ptr cs:[scb_rsc_errs], cb_command	; 0D25
	mov word ptr cs:[scb_crc_errs], 0	; 0D2C
	jmp near ptr loc_0C08		; 0D33
xmit_prepare_frame:
	push si				; 0D36
	mov si, word ptr [si + 19h]	; 0D37
	inc si				; 0D3A
	call xmit_copy_mac_header	; 0D3B
	pop si				; 0D3E
	push di				; 0D3F
	push ds				; 0D40
	mov cx, word ptr [si + 13h]	; 0D41
	push cx				; 0D44
	lds si, dword ptr [si + 15h]	; 0D45
	mov di, tbd_buffer_addr		; 0D48
	rep movsb			; 0D4B
	pop cx				; 0D4D
	pop ds				; 0D4E
	pop di				; 0D4F
	ret				; 0D50
xmit_dequeue_and_free:
	mov si, bx			; mov si, bx               ; 0D51
	call xmit_copy_mac_header	; 0D53
	mov di, tbd_buffer_addr		; 0D56
	push di				; 0D59
	push ds				; 0D5A
	mov cx, word ptr [bx + 6]	; 0D5B
	lds si, dword ptr [bx + 8]	; 0D5E
	rep movsb			; 0D61
	pop ds				; 0D63
	pop di				; 0D64
	mov cx, word ptr [bx + 6]	; 0D65
	call xmit_start_tx_dma		; 0D68
	ret				; 0D6B
xmit_copy_mac_header:
	mov es, word ptr cs:[saved_ds]	; 0D6C
	mov di, scb_ovrn_errs		; 0D71
	mov cx, 3			; 0D74
	rep movsw			; 0D77
	ret				; 0D79
xmit_start_tx_dma:
	db 086h, 0cdh			; xchg cl, ch	; xchg ch, cl              ; 0D7A
	mov word ptr cs:[cb_status], cx	; 0D7C
	db 086h, 0cdh			; xchg cl, ch	; xchg ch, cl              ; 0D81
	cmp cx, 2eh			; 0D83
	jae loc_0D8B			; 0D86
	mov cx, 2eh			; 0D88
loc_0D8B:
	or cx, 8000h			; 0D8B
	mov word ptr cs:[cb_command], cx	; 0D8F
	mov word ptr cs:[scb_aln_errs], 8004h	; 0D94
	mov byte ptr cs:[0e14h], 2	; 0D9B
loc_0DA1:
	mov ax, 100h			; 0DA1
	call channel_attention_delay	; 0DA4
	mov ax, ds			; 0DA7
	add ax, word ptr 0050h		; 0DA9
	mov es, ax			; 0DAC
	mov dx, 16h			; 0DAE
	call bdos_wait_flag_16		; 0DB1
	inc word ptr cs:[0e12h]		; 0DB4
	mov ax, word ptr cs:[scb_crc_errs]	; 0DB9
	mov word ptr cs:[scb_crc_errs], 0	; 0DBD
	test ax, 0a000h			; 0DC4
	jne loc_0DD0			; 0DC7
	dec byte ptr cs:[0e14h]		; 0DC9
	jne loc_0DA1			; 0DCE
loc_0DD0:
	ret				; 0DD0
xmit_queue_write_internal:
	mov word ptr cs:[0df9h], ax	; 0DD1
	mov word ptr cs:[0dffh], si	; 0DD5
	mov word ptr cs:[0e01h], es	; 0DDA
	mov dx, 0df7h			; 0DDF
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 0DE4
	ret				; 0DE6

; XMIT Internal Queue & Scratch State (46 bytes)
qpb_xmit_internal:
	db 00h, 00h, 00h, 00h, 00h, 00h, 03h, 0Eh, 58h, 4Dh, 49h, 54h, 5Fh, 52h, 45h, 51h
	db 00h, 00h, 00h, 00h, 00h, 00h, 0FFh, 0Dh, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; ---------------------------------------------------------------------------
; REC Main Entry & Dispatch Loop
; ---------------------------------------------------------------------------
rec_entry:
	cli				; 0E15
	mov ax, cs			; 0E16
	mov ss, ax			; 0E18
	mov sp, 4c4h			; 0E1A
	sti				; 0E1D
	mov dx, 1503h			; 0E1E
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	int 0e0h			; 0E23
loc_0E25:
	pushf				; 0E25
	cli				; 0E26
	mov byte ptr cs:[timer_tick_flag], 0ffh	; 0E27
	mov byte ptr cs:[conn_flag_1f0c], 0	; 0E2D
	mov byte ptr cs:[conn_flag_1f74], 0	; 0E33
	popf				; 0E39
	mov ax, ds			; 0E3A
	add ax, word ptr 002Ah		; 0E3C
	mov es, ax			; 0E3F
	mov dx, 17h			; 0E41
	call bdos_wait_flag_16		; 0E44
	pushf				; 0E47
	cli				; 0E48
	mov byte ptr cs:[timer_tick_flag], 0	; 0E49
	mov byte ptr cs:[conn_flag_1f0c], 0ffh	; 0E4F
	mov byte ptr cs:[conn_flag_1f74], 0ffh	; 0E55
	cmp byte ptr cs:[pending_rec_flag], 0ffh	; 0E5B
	je loc_0E67			; 0E61
	popf				; 0E63
	jmp near ptr loc_0F03		; 0E64
loc_0E67:
	mov byte ptr cs:[pending_rec_flag], 0	; 0E67
	xor cx, cx			; xor cx, cx               ; 0E6D
	xchg word ptr cs:[152eh], cx	; 0E6F
	mov bx, 0			; 0E74
	xchg word ptr cs:[1530h], bx	; 0E77
	mov word ptr cs:[1532h], 0	; 0E7C
	popf				; 0E83
	add word ptr cs:[1541h], cx	; 0E84
	or cx, cx			; or cx, cx                ; 0E89
	je loc_0E90			; 0E8B
	call rec_handle_ack_nak		; 0E8D
loc_0E90:
	cmp byte ptr cs:[1534h], 0	; 0E90
	je loc_0F03			; 0E96
loc_0E98:
	pushf				; 0E98
	cli				; 0E99
	cmp byte ptr cs:[1535h], 0	; 0E9A
	je loc_0EAA			; 0EA0
	cmp byte ptr cs:[153ah], 0	; 0EA2
	jne loc_0EBC			; 0EA8
loc_0EAA:
	cmp byte ptr cs:[pending_rec_flag], 0ffh	; 0EAA
	je loc_0E67			; 0EB0
	popf				; 0EB2
	mov cl, 8dh			; BDOS func 141: f_delay (Delay / Yield CPU)
	mov dx, 1			; 0EB5
	int 0e0h			; 0EB8
	jmp short loc_0E98		; 0EBA
loc_0EBC:
	mov si, word ptr cs:[1536h]	; 0EBC
	mov di, word ptr cs:[153bh]	; 0EC1
	mov word ptr [si + 6], di	; 0EC6
	mov word ptr cs:[scb_cbl_offset], si	; 0EC9
	mov byte ptr cs:[1535h], 0	; 0ECE
	mov word ptr cs:[1536h], 0	; 0ED4
	mov word ptr cs:[1538h], 0	; 0EDB
	mov byte ptr cs:[153ah], 0	; 0EE2
	mov word ptr cs:[153bh], 0	; 0EE8
	mov word ptr cs:[153dh], 0	; 0EEF
	mov byte ptr cs:[1534h], 0	; 0EF6
	popf				; 0EFC
	mov ax, 10h			; 0EFD
	call channel_attention_delay	; 0F00
loc_0F03:
	xor al, al			; xor al, al               ; 0F03
	xchg byte ptr cs:[pending_event_flags], al	; 0F05
	cmp al, 0			; 0F0A
	jne loc_0F11			; 0F0C
	jmp near ptr loc_0E25		; 0F0E
loc_0F11:
	test al, 1			; 0F11
	je loc_0F1A			; 0F13
	push ax				; 0F15
	call rec_check_sap_active	; 0F16
	pop ax				; 0F19
loc_0F1A:
	test al, 2			; 0F1A
	je loc_0F23			; 0F1C
	push ax				; 0F1E
	call rec_validate_connection	; 0F1F
	pop ax				; 0F22
loc_0F23:
	test al, 4			; 0F23
	je loc_0F2F			; 0F25
	push ax				; 0F27
	mov si, sap_conn_state_base	; 0F28
	call rec_update_seq_num		; 0F2B
	pop ax				; 0F2E
loc_0F2F:
	test al, 8			; 0F2F
	je loc_0F39			; 0F31
	mov si, conn_flag_1f0d		; 0F33
	call rec_update_seq_num		; 0F36
loc_0F39:
	jmp near ptr loc_0E25		; 0F39
rec_check_sap_active:
	call timer_check_short_expired	; 0F3C
	or cx, cx			; or cx, cx                ; 0F3F
	jne loc_0F44			; 0F41
	ret				; 0F43
loc_0F44:
	push cx				; 0F44
	mov di, word ptr [si + 0ch]	; 0F45
	push di				; 0F48
	cmp byte ptr [si + 2], 2	; 0F49
	je loc_0F8F			; 0F4D
	cmp byte ptr [si + 2], 0ah	; 0F4F
	je loc_0F8F			; 0F53
	dec byte ptr [si + 10h]		; 0F55
	je loc_0F6A			; 0F58
	mov di, 151fh			; 0F5A
	mov dx, 1503h			; 0F5D
	inc word ptr cs:[1543h]		; 0F60
	call sap_deliver_confirm_success	; 0F65
	jmp short loc_0FA4		; 0F68
loc_0F6A:
	les di, dword ptr [si + 15h]	; 0F6A
	mov cl, 2			; 0F6D
	shr byte ptr es:[di], cl	; 0F6F
	mov byte ptr es:[di + 1], 5	; 0F72
	mov byte ptr es:[di + 2], 1	; 0F77
	push si				; 0F7C
	mov si, word ptr [si]		; 0F7D
	call rec_queue_write_client	; 0F7F
	pop si				; 0F82
	call timer_dequeue_long		; 0F83
	mov byte ptr [si + 2], 8	; 0F86
	call rec_parse_frame_header	; 0F8A
	jmp short loc_0FA4		; 0F8D
loc_0F8F:
	dec byte ptr [si + 10h]		; 0F8F
	je loc_0F9E			; 0F92
	inc word ptr cs:[1543h]		; 0F94
	call sap_deliver_indication_event	; 0F99
	jmp short loc_0FA4		; 0F9C
loc_0F9E:
	call timer_dequeue_long		; 0F9E
	call rec_parse_frame_header	; 0FA1
loc_0FA4:
	pop si				; 0FA4
	pop cx				; 0FA5
	loop loc_0F44			; 0FA6
	ret				; 0FA8
rec_validate_connection:
	call timer_check_long_expired	; 0FA9
	or cx, cx			; or cx, cx                ; 0FAC
	jne loc_0FB1			; 0FAE
	ret				; 0FB0
loc_0FB1:
	push cx				; 0FB1
	mov di, word ptr [si + 7]	; 0FB2
	push di				; 0FB5
	call rec_parse_frame_header	; 0FB6
	mov word ptr [si + 7], 0	; 0FB9
	mov word ptr [si + 9], 0	; 0FBE
	pop si				; 0FC3
	pop cx				; 0FC4
	loop loc_0FB1			; 0FC5
	ret				; 0FC7
rec_parse_frame_header:
	xor bh, bh			; xor bh, bh               ; 0FC8
	mov bl, byte ptr [si + 2]	; 0FCA
	jmp word ptr cs:[bx + 0fd2h]	; 0FCD

; rec_dispatch_table_0fd2
rec_dispatch_table_0fd2:
	dw loc_1017			; 0x1017
	dw loc_1017			; 0x1017
	dw loc_1017			; 0x1017
	dw 0FF9h			; 0x0FF9
	dw loc_1017			; 0x1017
	dw 0FDEh			; 0x0FDE

; ---------------------------------------------------------------------------
; REC Dispatch Handlers
; ---------------------------------------------------------------------------
	les di, dword ptr [si + 1dh]	; 0FDE
	mov cl, 2			; 0FE1
	shr byte ptr es:[di], cl	; 0FE3
	mov byte ptr es:[di + 1], 5	; 0FE6
	mov byte ptr es:[di + 2], 1	; 0FEB
	push si				; 0FF0
	mov si, word ptr [si]		; 0FF1
	call rec_queue_write_client	; 0FF3
	pop si				; 0FF6
	jmp short loc_1017		; 0FF7
	push si				; 0FF9
	call timer_dequeue_short	; 0FFA
	pop si				; 0FFD
	les di, dword ptr [si + 15h]	; 0FFE
	mov cl, 2			; 1001
	shr byte ptr es:[di], cl	; 1003
	mov byte ptr es:[di + 1], 5	; 1006
	mov byte ptr es:[di + 2], 1	; 100B
	push si				; 1010
	mov si, word ptr [si]		; 1011
	call rec_queue_write_client	; 1013
	pop si				; 1016
loc_1017:
	mov byte ptr [si + 2], 8	; 1017
	call get_remote_conn_index	; 101B
	mov byte ptr [si + 4], al	; 101E
	mov byte ptr [si + 3], 0	; 1021
	mov bx, si			; mov bx, si               ; 1025
	add bx, 3			; 1027
	push si				; 102A
	mov si, word ptr [si]		; 102B
	call rec_queue_write_alt	; 102D
	pop si				; 1030
	ret				; 1031
rec_update_seq_num:
	mov dx, 1503h			; 1032
	mov di, 151fh			; 1035
	call sap_increment_tx_seq	; 1038
	ret				; 103B
rec_handle_ack_nak:
	push cx				; 103C
	mov si, word ptr [bx + 4]	; 103D
	push si				; 1040
	mov si, word ptr [bx + 6]	; 1041
	test word ptr [si], 8000h	; 1044
	jne loc_104F			; 1048
	call int29_ack_return_buffer	; 104A
	jmp short loc_108E		; 104D
loc_104F:
	mov di, word ptr [si + 4]	; 104F
	mov ax, word ptr [si + 6]	; 1052
	push di				; 1055
	mov cx, 4			; 1056
loc_1059:
	clc				; 1059
	rcr ax, 1			; 105A
	rcr di, 1			; 105C
	loop loc_1059			; 105E
	mov es, di			; 1060
	pop di				; 1062
	and di, 000Fh			; 1063
	cmp byte ptr es:[di + 2], 3	; 1067
	jne loc_1073			; 106C
	call rec_dispatch_event		; 106E
	jmp short loc_108E		; 1071
loc_1073:
	cmp byte ptr es:[di + 2], 0f3h	; 1073
	jne loc_107F			; 1078
	call rec_deliver_data_ind	; 107A
	jmp short loc_108E		; 107D
loc_107F:
	cmp byte ptr es:[di + 2], 0bfh	; 107F
	jne loc_108B			; 1084
	call rec_deliver_connect_ind	; 1086
	jmp short loc_108E		; 1089
loc_108B:
	call int29_ack_return_buffer	; 108B
loc_108E:
	pop bx				; 108E
	pop cx				; 108F
	loop rec_handle_ack_nak		; 1090
	ret				; 1092
rec_dispatch_event:
	mov al, byte ptr es:[di]	; 1093
	call sap_lookup_by_local_num	; 1096
	jae loc_10A1			; 1099
	call int29_ack_return_buffer	; 109B
	jmp near ptr loc_10C8		; 109E
loc_10A1:
	mov ax, word ptr [bx + 14h]	; 10A1
	db 086h, 0c4h			; xchg al, ah	; xchg ah, al              ; 10A4
	mov word ptr [bx + 2], ax	; 10A6
	mov word ptr [bx + 8], di	; 10A9
	mov word ptr [bx + 0ah], es	; 10AC
	cmp byte ptr [si + 1], 0	; 10AF
	je loc_10C9			; 10B3
	cmp byte ptr cs:[1534h], 0ffh	; 10B5
	jne loc_10C2			; 10BB
	call int29_ack_return_buffer	; 10BD
	jmp short loc_10C8		; 10C0
loc_10C2:
	mov byte ptr [bx], 2		; 10C2
	call rec_queue_write_alt	; 10C5
loc_10C8:
	ret				; 10C8
loc_10C9:
	push bx				; 10C9
	xor bh, bh			; xor bh, bh               ; 10CA
	mov bl, byte ptr es:[di + 3]	; 10CC
	cmp bl, 4			; 10D0
	jle loc_10D8			; 10D3
	jmp near ptr loc_10E9		; 10D5
loc_10D8:
	shl bx, 1			; 10D8
	jmp word ptr cs:[bx + 10dfh]	; 10DA

; rec_event_table
rec_event_table:
	dw rec_event_disconnect_ind	; 0x10ED
	dw rec_event_test_ind		; 0x118B
	dw rec_event_udata_ind		; 0x11F4
	dw rec_event_connect_ind	; 0x1270
	dw rec_event_data_ind		; 0x12CF

; ---------------------------------------------------------------------------
; REC Receive Handlers (Part 1)
; ---------------------------------------------------------------------------
loc_10E9:
	call int29_ack_return_buffer	; 10E9
	ret				; 10EC
rec_event_disconnect_ind:
	mov ax, word ptr [si + 11h]	; 10ED
	and ax, word ptr es:[di + 6]	; 10F0
	jne loc_10F9			; 10F4
	jmp near ptr loc_1186		; 10F6
loc_10F9:
	pop bx				; 10F9
	push di				; 10FA
	push es				; 10FB
	call rec_match_source_sap	; 10FC
	pop es				; 10FF
	pop di				; 1100
	jb loc_1107			; 1101
	push bx				; 1103
	jmp near ptr loc_1186		; 1104
loc_1107:
	mov byte ptr [bx], 3		; 1107
	mov byte ptr [bx + 1], al	; 110A
	push bx				; 110D
	xor bh, bh			; xor bh, bh               ; 110E
	mov bl, byte ptr [si + 2]	; 1110
	jmp word ptr cs:[bx + 1118h]	; 1113

; rec_state_table_1118
rec_state_table_1118:
	dw 1143h			; 0x1143
	dw 1124h			; 0x1124
	dw 1124h			; 0x1124
	dw 1124h			; 0x1124
	dw loc_1186			; 0x1186
	dw 1124h			; 0x1124

; ---------------------------------------------------------------------------
; REC Receive Handlers (Part 2)
; ---------------------------------------------------------------------------
	call timer_dequeue_long		; 1124
	mov al, byte ptr es:[di + 5]	; 1127
	or al, al			; or al, al                ; 112B
	jne loc_1132			; 112D
	jmp near ptr loc_1174		; 112F
loc_1132:
	cmp al, byte ptr [si + 3]	; 1132
	jae loc_113A			; 1135
	jmp near ptr loc_1174		; 1137
loc_113A:
	mov byte ptr [si + 3], al	; 113A
	call timer_enqueue_long		; 113D
	jmp near ptr loc_1186		; 1140
	cmp byte ptr cs:[1534h], 0ffh	; 1143
	je loc_1186			; 1149
	pop bx				; 114B
	push si				; 114C
	mov si, word ptr [si]		; 114D
	call rec_queue_write_alt	; 114F
	pop si				; 1152
	mov byte ptr [si + 2], 2	; 1153
	mov byte ptr [si + 10h], 5	; 1157
	mov bx, word ptr [si]		; 115B
	mov ax, word ptr [bx + 9]	; 115D
	mov word ptr [si + 13h], ax	; 1160
	add bx, 39h			; 1163
	mov word ptr [si + 15h], bx	; 1166
	mov word ptr [si + 17h], ds	; 1169
	call sap_deliver_indication_event	; 116C
	call timer_enqueue_long		; 116F
	jmp short loc_118A		; 1172
loc_1174:
	cmp byte ptr [si + 2], 2	; 1174
	je loc_1180			; 1178
	cmp byte ptr [si + 2], 0ah	; 117A
	jne loc_1183			; 117E
loc_1180:
	call timer_dequeue_short	; 1180
loc_1183:
	call rec_parse_frame_header	; 1183
loc_1186:
	pop bx				; 1186
	call int29_ack_return_buffer	; 1187
loc_118A:
	ret				; 118A
rec_event_test_ind:
	pop bx				; 118B
	push di				; 118C
	push es				; 118D
	call rec_match_source_sap	; 118E
	pop es				; 1191
	pop di				; 1192
	jb loc_1199			; 1193
	push bx				; 1195
	jmp near ptr loc_11EF		; 1196
loc_1199:
	mov byte ptr [bx], 3		; 1199
	mov byte ptr [bx + 1], al	; 119C
	push bx				; 119F
	xor bh, bh			; xor bh, bh               ; 11A0
	mov bl, byte ptr [si + 2]	; 11A2
	jmp word ptr cs:[bx + 11aah]	; 11A5

; rec_state_table_11aa
rec_state_table_11aa:
	dw 11B6h			; 0x11B6
	dw 11E0h			; 0x11E0
	dw 11E9h			; 0x11E9
	dw 11E9h			; 0x11E9
	dw loc_11EF			; 0x11EF
	dw 11E0h			; 0x11E0

; ---------------------------------------------------------------------------
; REC Receive Handlers (Part 3)
; ---------------------------------------------------------------------------
	cmp byte ptr cs:[1534h], 0ffh	; 11B6
	je loc_11EF			; 11BC
	mov ah, byte ptr es:[di + 5]	; 11BE
	mov byte ptr [si + 3], ah	; 11C2
	mov ah, byte ptr es:[di + 4]	; 11C5
	mov byte ptr [si + 4], ah	; 11C9
	mov byte ptr [si + 2], 4	; 11CC
	pop bx				; 11D0
	call sap_build_disconnect_ind	; 11D1
	push si				; 11D4
	mov si, word ptr [si]		; 11D5
	call rec_queue_write_alt	; 11D7
	pop si				; 11DA
	call timer_enqueue_long		; 11DB
	jmp short loc_11F3		; 11DE
	mov ah, byte ptr es:[di + 4]	; 11E0
	call sap_build_disconnect_ind	; 11E4
	jmp short loc_11EF		; 11E7
	call timer_dequeue_long		; 11E9
	call rec_parse_frame_header	; 11EC
loc_11EF:
	pop bx				; 11EF
	call int29_ack_return_buffer	; 11F0
loc_11F3:
	ret				; 11F3
rec_event_udata_ind:
	mov al, byte ptr es:[di + 5]	; 11F4
	call sap_lookup_connection	; 11F8
	jb loc_1251			; 11FB
	mov al, byte ptr es:[di + 4]	; 11FD
	mov byte ptr [si + 4], al	; 1201
	xor bh, bh			; xor bh, bh               ; 1204
	mov bl, byte ptr [si + 2]	; 1206
	jmp word ptr cs:[bx + 120eh]	; 1209

; rec_state_table_120e
rec_state_table_120e:
	dw loc_1251			; 0x1251
	dw 1247h			; 0x1247
	dw loc_1251			; 0x1251
	dw loc_1251			; 0x1251
	dw loc_1251			; 0x1251
	dw 121Ah			; 0x121A

; ---------------------------------------------------------------------------
; REC Receive Handlers (Part 4)
; ---------------------------------------------------------------------------
	call rec_deliver_udata_ind	; 121A
	call timer_dequeue_short	; 121D
	push si				; 1220
	mov es, word ptr cs:[saved_ds]	; 1221
	mov di, si			; mov di, si               ; 1226
	add si, 1bh			; 1228
	add di, 13h			; 122B
	mov cx, 3			; 122E
	rep movsw			; 1231
	pop si				; 1233
	mov byte ptr [si + 10h], 5	; 1234
	mov byte ptr [si + 2], 6	; 1238
	mov di, 151fh			; 123C
	mov dx, 1503h			; 123F
	call sap_deliver_confirm_success	; 1242
	jmp short loc_1251		; 1245
	call rec_deliver_udata_ind	; 1247
	call timer_dequeue_short	; 124A
	mov byte ptr [si + 2], 4	; 124D
loc_1251:
	pop bx				; 1251
	call int29_ack_return_buffer	; 1252
	ret				; 1255
rec_deliver_udata_ind:
	pushf				; 1256
	cli				; 1257
	cmp byte ptr [si + 21h], 2	; 1258
	je loc_1264			; 125C
	mov byte ptr [si + 21h], 0	; 125E
	popf				; 1262
	ret				; 1263
loc_1264:
	popf				; 1264
	pusha				; pusha ; 1265
	mov cl, 8dh			; BDOS func 141: f_delay (Delay / Yield CPU)
	mov dx, 0			; 1268
	int 0e0h			; 126B
	popa				; popa ; 126D
	jmp short rec_deliver_udata_ind	; 126E
rec_event_connect_ind:
	cmp byte ptr cs:[1534h], 0ffh	; 1270
	je loc_12CA			; 1276
	pop bx				; 1278
	mov byte ptr [bx], 4		; 1279
	mov al, byte ptr es:[di + 5]	; 127C
	mov byte ptr [bx + 1], al	; 1280
	push bx				; 1283
	call sap_lookup_connection	; 1284
	jb loc_12CA			; 1287
	mov bl, byte ptr [si + 2]	; 1289
	xor bh, bh			; xor bh, bh               ; 128C
	jmp word ptr cs:[bx + 1293h]	; 128E

; rec_state_table_1293
rec_state_table_1293:
	dw loc_12CA			; 0x12CA
	dw loc_12CA			; 0x12CA
	dw 129Fh			; 0x129F
	dw 129Fh			; 0x129F
	dw loc_12CA			; 0x12CA
	dw loc_12CA			; 0x12CA

; ---------------------------------------------------------------------------
; REC Receive Handlers (Part 5)
; ---------------------------------------------------------------------------
	mov al, byte ptr [si + 12h]	; 129F
	mov ah, byte ptr es:[di + 4]	; 12A2
	cmp al, ah			; cmp al, ah               ; 12A6
	jne loc_12C5			; 12A8
	cmp byte ptr [si + 12h], 0	; 12AA
	je loc_12B5			; 12AE
	dec byte ptr [si + 12h]		; 12B0
	jmp short loc_12B8		; 12B3
loc_12B5:
	inc byte ptr [si + 12h]		; 12B5
loc_12B8:
	pop bx				; 12B8
	call sap_build_connect_ind	; 12B9
	push si				; 12BC
	mov si, word ptr [si]		; 12BD
	call rec_queue_write_alt	; 12BF
	pop si				; 12C2
	jmp short loc_12CE		; 12C3
loc_12C5:
	pop bx				; 12C5
	push bx				; 12C6
	call sap_build_connect_ind	; 12C7
loc_12CA:
	pop bx				; 12CA
	call int29_ack_return_buffer	; 12CB
loc_12CE:
	ret				; 12CE
rec_event_data_ind:
	mov al, byte ptr es:[di + 5]	; 12CF
	call sap_lookup_connection	; 12D3
	jb loc_1320			; 12D6
	mov al, byte ptr [si + 11h]	; 12D8
	xor al, byte ptr es:[di + 4]	; 12DB
	je loc_1320			; 12DF
	cmp byte ptr [si + 2], 6	; 12E1
	jne loc_1320			; 12E5
loc_12E7:
	pushf				; 12E7
	cli				; 12E8
	cmp byte ptr [si + 21h], 2	; 12E9
	je loc_12F6			; 12ED
	mov byte ptr [si + 21h], 0	; 12EF
	popf				; 12F3
	jmp short loc_1302		; 12F4
loc_12F6:
	popf				; 12F6
	pusha				; pusha ; 12F7
	mov cl, 8dh			; BDOS func 141: f_delay (Delay / Yield CPU)
	mov dx, 0			; 12FA
	int 0e0h			; 12FD
	popa				; popa ; 12FF
	jmp short loc_12E7		; 1300
loc_1302:
	call timer_dequeue_short	; 1302
	les di, dword ptr [si + 15h]	; 1305
	mov cl, 2			; 1308
	shr byte ptr es:[di], cl	; 130A
	mov byte ptr es:[di + 1], 5	; 130D
	mov byte ptr es:[di + 2], 0	; 1312
	mov byte ptr [si + 2], 4	; 1317
	mov si, word ptr [si]		; 131B
	call rec_queue_write_client	; 131D
loc_1320:
	pop bx				; 1320
	call int29_ack_return_buffer	; 1321
	ret				; 1324
rec_deliver_data_ind:
	test byte ptr es:[di + 1], 1	; 1325
	je loc_132F			; 132A
	jmp near ptr loc_13AC		; 132C
loc_132F:
	mov ah, byte ptr es:[di]	; 132F
	cmp ah, 0			; 1332
	je loc_134B			; 1335
	cmp ah, byte ptr cs:[sap_conn_state_base]	; 1337
	je loc_134B			; 133C
	cmp ah, byte ptr cs:[conn_flag_1f0d]	; 133E
	je loc_134B			; 1343
	call int29_ack_return_buffer	; 1345
	jmp near ptr loc_13D5		; 1348
loc_134B:
	or ah, 1			; 134B
	mov al, byte ptr es:[di + 1]	; 134E
	mov byte ptr es:[di], al	; 1352
	mov byte ptr es:[di + 1], ah	; 1355
	push es				; 1359
	push di				; 135A
	mov es, word ptr cs:[saved_ds]	; 135B
	mov di, 151fh			; 1360
	cmp byte ptr cs:[1534h], 0ffh	; 1363
	je loc_136F			; 1369
	mov al, 3			; 136B
	jmp short loc_1371		; 136D
loc_136F:
	mov al, 2			; 136F
loc_1371:
	stosb				; 1371
	mov si, bx			; mov si, bx               ; 1372
	add si, 0eh			; 1374
	mov cx, 3			; 1377
	rep movsw			; 137A
	cmp byte ptr cs:[1534h], 0ffh	; 137C
	je loc_1396			; 1382
	mov ax, word ptr [bx + 14h]	; 1384
	db 086h, 0c4h			; xchg al, ah	; xchg ah, al              ; 1387
	stosw				; 1389
	pop ax				; 138A
	stosw				; 138B
	pop ax				; 138C
	stosw				; 138D
	mov ax, bx			; mov ax, bx               ; 138E
	stosw				; 1390
	mov byte ptr [bx], 0ffh		; 1391
	jmp short loc_13A4		; 1394
loc_1396:
	mov ax, ds			; 1396
	pop si				; 1398
	pop ds				; 1399
	push ax				; 139A
	mov cx, 3			; 139B
	rep movsb			; 139E
	pop ds				; 13A0
	call int29_ack_return_buffer	; 13A1
loc_13A4:
	mov dx, 1503h			; 13A4
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 13A9
	ret				; 13AB
loc_13AC:
	cmp byte ptr cs:[1534h], 0ffh	; 13AC
	je loc_13D2			; 13B2
	mov al, byte ptr es:[di]	; 13B4
	call sap_lookup_by_local_num	; 13B7
	jb loc_13D2			; 13BA
	mov byte ptr [bx], 1		; 13BC
	mov ax, word ptr [bx + 14h]	; 13BF
	db 086h, 0c4h			; xchg al, ah	; xchg ah, al              ; 13C2
	mov word ptr [bx + 2], ax	; 13C4
	mov word ptr [bx + 8], di	; 13C7
	mov word ptr [bx + 0ah], es	; 13CA
	call rec_queue_write_alt	; 13CD
	jmp short loc_13D5		; 13D0
loc_13D2:
	call int29_ack_return_buffer	; 13D2
loc_13D5:
	ret				; 13D5
rec_deliver_connect_ind:
	test byte ptr es:[di + 1], 1	; 13D6
	je loc_13DF			; 13DB
	jmp short loc_1421		; 13DD
loc_13DF:
	mov al, 0			; 13DF
	cmp al, 0			; 13E1
	je loc_13F5			; 13E3
	cmp al, byte ptr cs:[sap_conn_state_base]	; 13E5
	je loc_13F5			; 13EA
	cmp al, byte ptr cs:[conn_flag_1f0d]	; 13EC
	je loc_13F5			; 13F1
	jmp short loc_1421		; 13F3
loc_13F5:
	mov si, 151fh			; 13F5
	or al, 1			; 13F8
	mov byte ptr [si + 2], al	; 13FA
	mov al, 1			; 13FD
	mov byte ptr [si + 1], al	; 13FF
	mov al, byte ptr es:[di + 2]	; 1402
	mov byte ptr [si + 3], al	; 1406
	mov byte ptr [si + 4], 81h	; 1409
	mov byte ptr [si + 5], 0	; 140D
	mov byte ptr [si + 6], 0	; 1411
	mov byte ptr [si], 2		; 1415
	push bx				; 1418
	mov dx, 1503h			; 1419
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 141E
	pop bx				; 1420
loc_1421:
	call int29_ack_return_buffer	; 1421
	ret				; 1424
int29_ack_return_buffer:
	push ds				; 1425
	push bx				; 1426
	mov byte ptr [bx], 0ffh		; 1427
	int 29h				; 142A
	pop bx				; 142C
	pop ds				; 142D
	ret				; 142E
rec_match_source_sap:
	mov es, word ptr cs:[saved_ds]	; 142F
	push si				; 1434
	mov di, bx			; mov di, bx               ; 1435
	add di, 0eh			; 1437
	mov si, 1545h			; 143A
	mov cx, MAX_CONNS		; 143D
	xor al, al			; xor al, al               ; 1440
loc_1442:
	cmp byte ptr [si], 0		; 1442
	je loc_1455			; 1445
	push cx				; 1447
	push di				; 1448
	push si				; 1449
	inc si				; 144A
	mov cx, 3			; 144B
	repe cmpsw			; 144E
	pop si				; 1450
	pop di				; 1451
	pop cx				; 1452
	je loc_145F			; 1453
loc_1455:
	add si, 4bh			; 1455
	inc al				; 1458
	loop loc_1442			; 145A
	jmp near ptr loc_149C		; 145C
loc_145F:
	pop di				; 145F
	cmp word ptr [si + 7], di	; 1460
	jne loc_146A			; 1463
	add si, 7			; 1465
	jmp short loc_149A		; 1468
loc_146A:
	cmp word ptr [si + 29h], di	; 146A
	jne loc_1474			; 146D
	add si, 29h			; 146F
	jmp short loc_149A		; 1472
loc_1474:
	cmp word ptr [si + 7], 0	; 1474
	jne loc_1486			; 1478
	mov dx, si			; mov dx, si               ; 147A
	add si, 7			; 147C
	mov word ptr [si + 19h], dx	; 147F
	mov word ptr [si], di		; 1482
	jmp short loc_149A		; 1484
loc_1486:
	cmp word ptr [si + 29h], 0	; 1486
	jne loc_1498			; 148A
	mov dx, si			; mov dx, si               ; 148C
	add si, 29h			; 148E
	mov word ptr [si + 19h], dx	; 1491
	mov word ptr [si], di		; 1494
	jmp short loc_149A		; 1496
loc_1498:
	clc				; 1498
	ret				; 1499
loc_149A:
	stc				; 149A
	ret				; 149B
loc_149C:
	mov cx, MAX_CONNS		; 149C
	mov si, 1545h			; 149F
	xor dl, dl			; xor dl, dl               ; 14A2
loc_14A4:
	cmp byte ptr [si], 0		; 14A4
	je loc_14B4			; 14A7
	add si, 4bh			; 14A9
	inc dl				; 14AC
	loop loc_14A4			; 14AE
	pop si				; 14B0
	clc				; 14B1
	jmp short loc_14D0		; 14B2
loc_14B4:
	push si				; 14B4
	mov di, si			; mov di, si               ; 14B5
	mov al, 0ffh			; 14B7
	stosb				; 14B9
	mov si, bx			; mov si, bx               ; 14BA
	add si, 0eh			; 14BC
	mov cx, 3			; 14BF
	rep movsw			; 14C2
	pop si				; 14C4
	mov word ptr [di + 19h], si	; 14C5
	pop si				; 14C8
	mov word ptr [di], si		; 14C9
	mov si, di			; mov si, di               ; 14CB
	mov al, dl			; mov al, dl               ; 14CD
	stc				; 14CF
loc_14D0:
	ret				; 14D0
rec_queue_write_client:
	mov ax, word ptr [si + 4]	; 14D1
	mov word ptr cs:[1515h], ax	; 14D4
	mov word ptr cs:[151bh], di	; 14D8
	mov word ptr cs:[151dh], es	; 14DD
	jmp short loc_14F5		; 14E2
rec_queue_write_alt:
	mov ax, word ptr [si + 2]	; 14E4
	mov word ptr cs:[1515h], ax	; 14E7
	mov word ptr cs:[151bh], bx	; 14EB
	mov word ptr cs:[151dh], ds	; 14F0
loc_14F5:
	push bx				; 14F5
	push di				; 14F6
	push si				; 14F7
	mov dx, 1513h			; 14F8
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 14FD
	pop si				; 14FF
	pop di				; 1500
	pop bx				; 1501
	ret				; 1502

; REC Internal Queue & Scratch State (50 bytes)
qpb_rec_internal:
	db 00h, 00h, 00h, 00h, 00h, 00h, 1Fh, 15h, 58h, 4Dh, 49h, 54h, 5Fh, 52h, 45h, 51h
	db 00h, 00h, 00h, 00h, 00h, 00h, 1Bh, 15h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 0FFh

; ---------------------------------------------------------------------------
; SAP State Tables & Connection Tables (0x1535..)
; ---------------------------------------------------------------------------
	db 06h
	dw 23E4h + SHIFT, 2452h + SHIFT
	db 06h
	dw 2468h + SHIFT, 249Ah + SHIFT
	db CONN_TABLE_PAD dup (0)

; ---------------------------------------------------------------------------
; Multicast Addresses, i82586 SCB & Command Descriptors
; ---------------------------------------------------------------------------
	db 03h, 00h, 00h, 00h, 00h, 00h, 01h, 00h, 00h, 00h, 00h, 00h, 0FFh, 0FFh, 0FFh, 0FFh
	db 0FFh, 0FFh, 00h, 00h, 00h, 00h, 00h
	dw 278Eh + SHIFT, 23E4h + SHIFT
	db 14 dup (0)
	dw 1FA8h + SHIFT
	db 9 dup (0)
	db 80h
	db 11 dup (0)
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h
	db 00h, 00h, 00h
	dw 23FAh + SHIFT, 0FFFFh
	db 18 dup (0)
	dw 2410h + SHIFT, 0FFFFh
	db 18 dup (0)
	dw 2426h + SHIFT, 0FFFFh
	db 18 dup (0)
	dw 243Ch + SHIFT, 0FFFFh
	db 18 dup (0)
	dw 2452h + SHIFT, 0FFFFh
	db 17 dup (0)
	db 80h, 00h, 00h, 0FFh, 0FFh
	db 16 dup (0)
	dw 2472h + SHIFT, 0000h, 0000h, 0438h, 0000h
	dw 247Ch + SHIFT, 0000h, 0000h, 0438h, 0000h
	dw 2486h + SHIFT, 0000h, 0000h, 0438h, 0000h
	dw 2490h + SHIFT, 0000h, 0000h, 0438h, 0000h
	dw 249Ah + SHIFT, 0000h, 0000h, 0438h, 0000h
	dw 0000h, 0000h, 0000h
	db 38h, 84h

; ---------------------------------------------------------------------------
; LAN Controller Hardware Initialization & Setup
; ---------------------------------------------------------------------------
loc_24A4:
lan_init_hardware:
	mov ax, 4			; 24A4
	int 28h				; 24A7
	cmp byte ptr es:[si + 0dh], 0ffh	; 24A9
	je loc_24B3			; 24AE
	jmp near ptr loc_26B9		; 24B0
loc_24B3:
	mov cl, 9ah			; BDOS func 154: f_sdataddr (Get SYSDAT Address)
	int 0e0h			; 24B5
	mov word ptr cs:[saved_stacks], es	; 24B7
	mov ax, word ptr es:[bx + 38h]	; 24BC
	mov word ptr cs:[saved_ir5_vector], ax	; 24C0
	mov ax, word ptr es:[bx + 3ah]	; 24C4
	mov word ptr cs:[saved_ir5_segment], ax	; 24C8
	mov ax, word ptr es:[bx]	; 24CC
	mov word ptr cs:[saved_bdos_vector], ax	; 24CF
	mov ax, word ptr es:[bx + 2]	; 24D3
	mov word ptr cs:[saved_bdos_segment], ax	; 24D7
	mov es, word ptr cs:[saved_ds]	; 24DB
	mov ax, ds			; 24E0
	mov es, ax			; 24E2
	mov di, 1545h			; 24E4
	mov cx, CONN_TABLE_SIZE		; 24E7
	xor al, al			; xor al, al               ; 24EA
	rep stosb			; 24EC
	mov bx, tbd_buffer_addr		; 24EE
	mov di, cb_command		; 24F1
	call calc_20bit_phys_addr	; 24F4
	mov bx, offset lan_init_hardware	; 24F7
	mov cx, 6			; 24FA
	mov di, lan_hw_config_bytes	; 24FD
loc_2500:
	push cx				; 2500
	call calc_20bit_phys_addr	; 2501
	pop cx				; 2504
	add di, 0ah			; 2505
	add bx, 438h			; 2508
	loop loc_2500			; 250C
	mov ax, 3000h			; 250E
	mov es, ax			; 2511
	mov di, 0fff6h			; 2513
	mov word ptr es:[di], 0		; 2516
	mov ax, 3000h			; 251B
	mov bx, 0ffe0h			; 251E
	mov cl, 4			; 2521
	rol ax, cl			; 2523
	mov ch, al			; mov ch, al               ; 2525
	and al, 0f0h			; 2527
	add ax, bx			; add ax, bx               ; 2529
	adc ch, 0			; 252B
	and ch, 0fh			; 252E
	db 086h, 0e9h			; xchg ch, cl	; xchg cl, ch              ; 2531
	xor ch, ch			; xor ch, ch               ; 2533
	mov word ptr es:[di + 6], ax	; 2535
	mov word ptr es:[di + 8], cx	; 2539
	push ds				; 253D
	mov ax, 0f000h			; 253E
	mov ds, ax			; 2541
	mov es, word ptr cs:[saved_ds]	; 2543
	mov di, lan_rbd_pool		; 2548
	mov si, 6000h			; 254B
	mov cx, 4			; 254E
	rep movsw			; 2551
	mov ax, ds			; 2553
	pop ds				; 2555
	mov es, ax			; 2556
	mov di, 6000h			; 2558
	mov word ptr es:[di], 1		; 255B
	mov word ptr es:[di + 2], i82586_scb	; 2560
	mov ax, ds			; 2566
	mov cl, 4			; 2568
	shl ax, cl			; 256A
	mov word ptr es:[di + 4], ax	; 256C
	mov ax, ds			; 2570
	mov cl, 0ch			; 2572
	shr ax, cl			; 2574
	mov word ptr es:[di + 6], ax	; 2576
	mov ax, 3000h			; 257A
	mov es, ax			; 257D
	mov di, 0ffe0h			; 257F
	mov word ptr es:[di], 1		; 2582
	mov word ptr es:[di + 2], i82586_scb	; 2587
	mov ax, ds			; 258D
	mov cl, 4			; 258F
	shl ax, cl			; 2591
	mov word ptr es:[di + 4], ax	; 2593
	mov ax, ds			; 2597
	mov cl, 0ch			; 2599
	shr ax, cl			; 259B
	mov word ptr es:[di + 6], ax	; 259D
	cli				; 25A1
	xor ax, ax			; xor ax, ax               ; 25A2
	mov es, ax			; 25A4
	mov ax, offset init_isr_ir5	; 25A6
	mov di, 94h			; 25A9
	stosw				; 25AC
	mov ax, cs			; 25AD
	stosw				; 25AF
	mov ax, offset isr_ack_int29	; 25B0
	mov di, 0a4h			; 25B3
	stosw				; 25B6
	mov ax, cs			; 25B7
	stosw				; 25B9
	mov dx, 2			; 25BA
	mov al, 80h			; 25BD
	out dx, al			; 25BF
	sti				; 25C0
	mov ax, ds			; 25C1
	mov es, ax			; 25C3
	mov dx, 100h			; 25C5
	in al, dx			; 25C8
	mov ax, ds			; 25C9
	add ax, word ptr 0004h		; 25CB
	mov es, ax			; 25CE
	mov dx, 16h			; 25D0
	call bdos_wait_flag_16		; 25D3
	mov di, 6000h			; 25D6
	mov si, lan_rbd_pool		; 25D9
	mov cx, 4			; 25DC
	mov ax, 0f000h			; 25DF
	mov es, ax			; 25E2
	rep movsw			; 25E4
	mov ax, ds			; 25E6
	mov es, ax			; 25E8
	mov di, lan_cfg_cmd		; 25EA
	call setup_xios_call_vector	; 25ED
	mov ax, 100h			; 25F0
	call channel_attention_delay	; 25F3
	mov ax, ds			; 25F6
	add ax, word ptr 0004h		; 25F8
	mov es, ax			; 25FB
	mov dx, 16h			; 25FD
	call bdos_wait_flag_16		; 2600
	mov si, lan_ia_cmd		; 2603
	cmp word ptr [si], 0a000h	; 2606
	je loc_260F			; 260A
	jmp near ptr loc_26B9		; 260C
loc_260F:
	mov si, lan_mc_cmd		; 260F
	cmp word ptr [si], 0a000h	; 2612
	je loc_261B			; 2616
	jmp near ptr loc_26B9		; 2618
loc_261B:
	cli				; 261B
	xor ax, ax			; xor ax, ax               ; 261C
	mov es, ax			; 261E
	mov ax, offset lan_isr_ir5	; 2620
	mov di, 94h			; 2623
	stosw				; 2626
	mov ax, cs			; 2627
	stosw				; 2629
	sti				; 262A
	mov ax, 20h			; 262B
	mov dx, offset timer_tick_routine	; 262E
	mov cx, cs			; 2631
	int 28h				; 2633
	mov ax, 22h			; 2635
	mov dx, offset lan_controller_reset	; 2638
	mov cx, cs			; 263B
	int 28h				; 263D
	mov ax, ds			; 263F
	mov es, ax			; 2641
	mov word ptr cs:[scb_command], scb_crc_errs	; 2643
	mov si, 500h			; 264A
	mov word ptr [si + 50h], cs	; 264D
	mov word ptr [si + 52h], ds	; 2650
	mov word ptr [si + 54h], es	; 2653
	mov word ptr [si + 56h], ss	; 2656
	mov si, 2a0h			; 2659
	mov word ptr [si + 50h], cs	; 265C
	mov word ptr [si + 52h], ds	; 265F
	mov word ptr [si + 54h], es	; 2662
	mov word ptr [si + 56h], ss	; 2665
	mov dx, 270h			; 2668
	mov cl, 90h			; BDOS func 144: f_createproc (Create Process)
	int 0e0h			; 266D
	pushf				; 266F
	cli				; 2670
	mov si, word ptr cs:[1536h]	; 2671
	mov di, word ptr cs:[153bh]	; 2676
	mov word ptr [si + 6], di	; 267B
	mov word ptr cs:[scb_cbl_offset], si	; 267E
	mov byte ptr cs:[1535h], 0	; 2683
	mov word ptr cs:[1536h], 0	; 2689
	mov word ptr cs:[1538h], 0	; 2690
	mov byte ptr cs:[153ah], 0	; 2697
	mov word ptr cs:[153bh], 0	; 269D
	mov word ptr cs:[153dh], 0	; 26A4
	mov byte ptr cs:[1534h], 0	; 26AB
	popf				; 26B1
	mov ax, 10h			; 26B2
	call channel_attention_delay	; 26B5
	ret				; 26B8
loc_26B9:
	mov dx, 0baeh			; 26B9
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	int 0e0h			; 26BE
	or ax, ax			; or ax, ax                ; 26C0
	jne loc_26CB			; 26C2
	mov dx, 0baeh			; 26C4
	mov cl, 88h			; BDOS func 136: f_qdelete (Delete Queue)
	int 0e0h			; 26C9
loc_26CB:
	mov dx, 0bbeh			; 26CB
	mov cl, 87h			; BDOS func 135: f_qopen (Open Queue)
	int 0e0h			; 26D0
	or ax, ax			; or ax, ax                ; 26D2
	jne loc_26DD			; 26D4
	mov dx, 0bbeh			; 26D6
	mov cl, 88h			; BDOS func 136: f_qdelete (Delete Queue)
	int 0e0h			; 26DB
loc_26DD:
	mov cl, 8fh			; BDOS func 143: f_terminate (Terminate Process)
	mov dl, 0ffh			; 26DF
	int 0e0h			; 26E1
loc_26E3:
calc_20bit_phys_addr:
	mov ax, ds			; 26E3
	mov cl, 4			; 26E5
	rol ax, cl			; 26E7
	mov ch, al			; mov ch, al               ; 26E9
	and al, 0f0h			; 26EB
	add ax, bx			; add ax, bx               ; 26ED
	adc ch, 0			; 26EF
	and ch, 0fh			; 26F2
	db 086h, 0e9h			; xchg ch, cl	; xchg cl, ch              ; 26F5
	xor ch, ch			; xor ch, ch               ; 26F7
	mov word ptr [di + 4], ax	; 26F9
	mov word ptr [di + 6], cx	; 26FC
	ret				; 26FF
loc_2700:
setup_xios_call_vector:
	push di				; 2700
	mov ax, 3			; 2701
	int 28h				; 2704
	pop di				; 2706
	mov ax, word ptr es:[si + 5]	; 2707
	mov dx, word ptr es:[si + 1]	; 270B
	shl dx, 1			; 270F
	clc				; 2711
	rcl ax, 1			; 2712
	jae loc_2717			; 2714
	inc dx				; 2716
loc_2717:
	mov si, lan_init_ir5_isr	; 2717
	add ax, word ptr [si]		; 271A
	mov word ptr [di], ax		; 271C
	adc dx, word ptr [si + 2]	; 271E
	mov word ptr [di + 2], dx	; 2721
	mov ax, 0			; 2724
	adc ax, word ptr [si + 4]	; 2727
	mov word ptr [di + 4], ax	; 272A
	mov ax, ds			; 272D
	mov es, ax			; 272F
	ret				; 2731
	add byte ptr [bx+si], al	; 2732
	add byte ptr [bx+si], al	; 2734
	add byte ptr [bx+si], al	; 2736

; ---------------------------------------------------------------------------
; Temporary IR5 ISR during Initialization
; ---------------------------------------------------------------------------
init_isr_ir5:
	push ax				; 2738
	mov word ptr cs:[saved_ss], ss	; 2739
	mov word ptr cs:[saved_sp], sp	; 273E
	mov sp, lan_private_stack_top	; 2743
	mov ax, cs			; 2746
	mov ss, ax			; 2748
	pusha				; pusha ; 274A
	push ds				; 274B
	mov ds, ax			; 274C
	mov ax, word ptr cs:[i82586_scb]	; 274E
	and ax, 0f000h			; 2752
	mov word ptr cs:[scb_status], ax	; 2755
	mov dx, 16h			; 2759
	call bdos_set_flag_dx		; 275C
	mov byte ptr cs:[lan_reset_flag], 0ffh	; 275F
	or word ptr cs:[scb_status], 0	; 2765
	mov dx, 100h			; 276C
	in al, dx			; 276F
	mov al, 20h			; 2770
	out 0, al			; 2772
	mov dx, 0ff22h			; 2774
	mov ax, 8000h			; 2777
	out dx, ax			; 277A
	pop ds				; 277B
	popa				; popa ; 277C
	mov sp, word ptr cs:[saved_sp]	; 277D
	mov ss, word ptr cs:[saved_ss]	; 2782
	pop ax				; 2787
	jmp dword ptr cs:[saved_ir5_vector]	; 2788

; ---------------------------------------------------------------------------
; Initialization Jump Vector & Configuration Descriptors
; ---------------------------------------------------------------------------
	db 00h, 00h, 00h, 02h, 00h
	dw 2798h + SHIFT
	db 04h, 08h, 00h, 66h, 00h, 00h, 01h, 00h
	dw 27A4h + SHIFT
	db 8 dup (0)
	db 03h, 00h
	dw 27B8h + SHIFT
	db 0Ch, 00h, 03h, 00h, 00h, 00h, 00h, 00h, 01h, 00h
	db 6 dup (0)
	db 02h, 80h
	dw 2798h + SHIFT
	db 04h, 08h, 00h, 26h

; ---------------------------------------------------------------------------
; Intel 82586 Receive Buffer Pool (RBD / Frame Buffers)
; ---------------------------------------------------------------------------
	db 5685 dup (0)

; ---------------------------------------------------------------------------
; Short Timer Helper Routines
; ---------------------------------------------------------------------------
loc_3DF7:
timer_enqueue_short:
	pushf				; 3DF7
	cli				; 3DF8
	inc byte ptr cs:[timer_short_active]	; 3DF9
	cmp byte ptr cs:[timer_short_active], 1	; 3DFE
	jne loc_3E1B			; 3E04
	mov word ptr cs:[timer_short_queue_head], si	; 3E06
	mov byte ptr [si + 0bh], 3fh	; 3E0B
	mov word ptr [si + 0eh], 0	; 3E0F
	mov word ptr [si + 0ch], 0	; 3E14
	jmp short loc_3E44		; 3E19
loc_3E1B:
	push di				; 3E1B
	xor al, al			; xor al, al               ; 3E1C
	mov di, word ptr cs:[timer_short_queue_head]	; 3E1E
loc_3E23:
	add al, byte ptr [di + 0bh]	; 3E23
	cmp word ptr [di + 0ch], 0	; 3E26
	je loc_3E31			; 3E2A
	mov di, word ptr [di + 0ch]	; 3E2C
	jmp short loc_3E23		; 3E2F
loc_3E31:
	mov ah, 3fh			; 3E31
	sub ah, al			; sub ah, al               ; 3E33
	mov byte ptr [si + 0bh], ah	; 3E35
	mov word ptr [si + 0eh], di	; 3E38
	mov word ptr [si + 0ch], 0	; 3E3B
	mov word ptr [di + 0ch], si	; 3E40
	pop di				; 3E43
loc_3E44:
	popf				; 3E44
	ret				; 3E45
loc_3E46:
timer_dequeue_short:
	pushf				; 3E46
	cli				; 3E47
	push di				; 3E48
	push bx				; 3E49
	cmp byte ptr cs:[timer_short_active], 0	; 3E4A
	je loc_3E96			; 3E50
	dec byte ptr cs:[timer_short_active]	; 3E52
	je loc_3E96			; 3E57
	cmp word ptr [si + 0ch], 0	; 3E59
	jne loc_3E69			; 3E5D
	mov di, word ptr [si + 0eh]	; 3E5F
	mov word ptr [di + 0ch], 0	; 3E62
	jmp short loc_3E96		; 3E67
loc_3E69:
	cmp word ptr [si + 0eh], 0	; 3E69
	je loc_3E83			; 3E6D
	mov al, byte ptr [si + 0bh]	; 3E6F
	mov di, word ptr [si + 0ch]	; 3E72
	add byte ptr [di + 0bh], al	; 3E75
	mov bx, word ptr [si + 0eh]	; 3E78
	mov word ptr [di + 0eh], bx	; 3E7B
	mov word ptr [bx + 0ch], di	; 3E7E
	jmp short loc_3E96		; 3E81
loc_3E83:
	mov di, word ptr [si + 0ch]	; 3E83
	mov word ptr cs:[timer_short_queue_head], di	; 3E86
	mov al, byte ptr [si + 0bh]	; 3E8B
	add byte ptr [di + 0bh], al	; 3E8E
	mov word ptr [di + 0eh], 0	; 3E91
loc_3E96:
	pop bx				; 3E96
	pop di				; 3E97
	mov word ptr [si + 0ch], 0	; 3E98
	mov word ptr [si + 0eh], 0	; 3E9D
	popf				; 3EA2
	ret				; 3EA3
loc_3EA4:
timer_check_short_expired:
	pushf				; 3EA4
	cli				; 3EA5
	xor cx, cx			; xor cx, cx               ; 3EA6
	cmp byte ptr cs:[timer_short_active], 0	; 3EA8
	je loc_3ED4			; 3EAE
	mov si, word ptr cs:[timer_short_queue_head]	; 3EB0
	push si				; 3EB5
loc_3EB6:
	cmp byte ptr [si + 0bh], 0	; 3EB6
	jne loc_3EC9			; 3EBA
	inc cx				; 3EBC
	dec byte ptr cs:[timer_short_active]	; 3EBD
	je loc_3EC9			; 3EC2
	mov si, word ptr [si + 0ch]	; 3EC4
	jmp short loc_3EB6		; 3EC7
loc_3EC9:
	mov word ptr cs:[timer_short_queue_head], si	; 3EC9
	mov word ptr [si + 0eh], 0	; 3ECE
	pop si				; 3ED3
loc_3ED4:
	popf				; 3ED4
	ret				; 3ED5

; Long Timer Queue Header State (3 bytes)
	db 00h, 00h, 00h

; ---------------------------------------------------------------------------
; Long Timer Helper Routines
; ---------------------------------------------------------------------------
loc_3ED9:
timer_enqueue_long:
	pushf				; 3ED9
	cli				; 3EDA
	inc byte ptr cs:[timer_long_hdr]	; 3EDB
	cmp byte ptr cs:[timer_long_hdr], 1	; 3EE0
	jne loc_3EFE			; 3EE6
	mov word ptr cs:[timer_long_queue_head], si	; 3EE8
	mov word ptr [si + 5], 1068h	; 3EED
	mov word ptr [si + 9], 0	; 3EF2
	mov word ptr [si + 7], 0	; 3EF7
	jmp short loc_3F28		; 3EFC
loc_3EFE:
	push di				; 3EFE
	xor ax, ax			; xor ax, ax               ; 3EFF
	mov di, word ptr cs:[timer_long_queue_head]	; 3F01
loc_3F06:
	add ax, word ptr [di + 5]	; 3F06
	cmp word ptr [di + 7], 0	; 3F09
	je loc_3F14			; 3F0D
	mov di, word ptr [di + 7]	; 3F0F
	jmp short loc_3F06		; 3F12
loc_3F14:
	mov dx, 1068h			; 3F14
	sub dx, ax			; sub dx, ax               ; 3F17
	mov word ptr [si + 5], dx	; 3F19
	mov word ptr [si + 9], di	; 3F1C
	mov word ptr [si + 7], 0	; 3F1F
	mov word ptr [di + 7], si	; 3F24
	pop di				; 3F27
loc_3F28:
	popf				; 3F28
	ret				; 3F29
loc_3F2A:
timer_dequeue_long:
	pushf				; 3F2A
	cli				; 3F2B
	push di				; 3F2C
	cmp byte ptr cs:[timer_long_hdr], 0	; 3F2D
	je loc_3F79			; 3F33
	dec byte ptr cs:[timer_long_hdr]	; 3F35
	je loc_3F79			; 3F3A
	cmp word ptr [si + 7], 0	; 3F3C
	jne loc_3F4C			; 3F40
	mov di, word ptr [si + 9]	; 3F42
	mov word ptr [di + 7], 0	; 3F45
	jmp short loc_3F79		; 3F4A
loc_3F4C:
	cmp word ptr [si + 9], 0	; 3F4C
	je loc_3F66			; 3F50
	mov ax, word ptr [si + 5]	; 3F52
	mov di, word ptr [si + 7]	; 3F55
	add word ptr [di + 5], ax	; 3F58
	mov bx, word ptr [si + 9]	; 3F5B
	mov word ptr [di + 9], bx	; 3F5E
	mov word ptr [bx + 7], di	; 3F61
	jmp short loc_3F79		; 3F64
loc_3F66:
	mov di, word ptr [si + 7]	; 3F66
	mov word ptr cs:[timer_long_queue_head], di	; 3F69
	mov ax, word ptr [si + 5]	; 3F6E
	add word ptr [di + 5], ax	; 3F71
	mov word ptr [di + 9], 0	; 3F74
loc_3F79:
	pop di				; 3F79
	mov word ptr [si + 7], 0	; 3F7A
	mov word ptr [si + 9], 0	; 3F7F
	popf				; 3F84
	ret				; 3F85
loc_3F86:
timer_check_long_expired:
	pushf				; 3F86
	cli				; 3F87
	xor cx, cx			; xor cx, cx               ; 3F88
	cmp byte ptr cs:[timer_long_hdr], 0	; 3F8A
	je loc_3FB6			; 3F90
	mov si, word ptr cs:[timer_long_queue_head]	; 3F92
	push si				; 3F97
loc_3F98:
	cmp word ptr [si + 5], 0	; 3F98
	jne loc_3FAB			; 3F9C
	inc cx				; 3F9E
	dec byte ptr cs:[timer_long_hdr]	; 3F9F
	je loc_3FAB			; 3FA4
	mov si, word ptr [si + 7]	; 3FA6
	jmp short loc_3F98		; 3FA9
loc_3FAB:
	mov word ptr cs:[timer_long_queue_head], si	; 3FAB
	mov word ptr [si + 9], 0	; 3FB0
	pop si				; 3FB5
loc_3FB6:
	popf				; 3FB6
	ret				; 3FB7

; Timer Tick Active Flag (1 bytes)
	db 0FFh

; ---------------------------------------------------------------------------
; Timer Tick Handler
; ---------------------------------------------------------------------------
timer_tick_routine:
	mov ax, cs			; 3FB9
	mov ds, ax			; 3FBB
	cmp byte ptr cs:[timer_short_active], 0	; 3FBD
	je loc_3FDB			; 3FC3
	mov bx, word ptr cs:[timer_short_queue_head]	; 3FC5
	cmp byte ptr [bx + 0bh], 0	; 3FCA
	je loc_3FDB			; 3FCE
	dec byte ptr [bx + 0bh]		; 3FD0
	jne loc_3FDB			; 3FD3
	or byte ptr cs:[pending_event_flags], 1	; 3FD5
loc_3FDB:
	cmp byte ptr cs:[timer_long_hdr], 0	; 3FDB
	je loc_3FF9			; 3FE1
	mov bx, word ptr cs:[timer_long_queue_head]	; 3FE3
	cmp word ptr [bx + 5], 0	; 3FE8
	je loc_3FF9			; 3FEC
	dec word ptr [bx + 5]		; 3FEE
	jne loc_3FF9			; 3FF1
	or byte ptr cs:[pending_event_flags], 2	; 3FF3
loc_3FF9:
	cmp word ptr cs:[timer_tick_counter_1eac], 0	; 3FF9
	je loc_400E			; 3FFF
	dec word ptr cs:[timer_tick_counter_1eac]	; 4001
	jne loc_400E			; 4006
	or byte ptr cs:[pending_event_flags], 4	; 4008
loc_400E:
	cmp word ptr cs:[timer_tick_counter_1f14], 0	; 400E
	je loc_4023			; 4014
	dec word ptr cs:[timer_tick_counter_1f14]	; 4016
	jne loc_4023			; 401B
	or byte ptr cs:[pending_event_flags], 8	; 401D
loc_4023:
	cmp byte ptr cs:[timer_tick_flag], 0	; 4023
	je loc_4039			; 4029
	cmp byte ptr cs:[pending_event_flags], 0	; 402B
	je loc_4039			; 4031
	mov dx, 17h			; 4033
	call bdos_set_flag_dx		; 4036
loc_4039:
	retf				; 4039

; ---------------------------------------------------------------------------
; LAN IR5 Hardware ISR
; ---------------------------------------------------------------------------
lan_isr_ir5:
	push ax				; 403A
	mov word ptr cs:[saved_ss], ss	; 403B
	mov word ptr cs:[saved_sp], sp	; 4040
	mov sp, lan_private_stack_top	; 4045
	mov ax, cs			; 4048
	mov ss, ax			; 404A
	pusha				; pusha ; 404C
	push ds				; 404D
	mov ds, ax			; 404E
loc_4050:
	cmp word ptr cs:[scb_status], 0	; 4050
	jne loc_4050			; 4056
	mov ax, word ptr cs:[i82586_scb]	; 4058
	and ax, 0f000h			; 405C
	mov word ptr cs:[scb_status], ax	; 405F
	test word ptr cs:[scb_status], 0a000h	; 4063
	je loc_4072			; 406A
	mov dx, 16h			; 406C
	call bdos_set_flag_dx		; 406F
loc_4072:
	test word ptr cs:[scb_status], 5000h	; 4072
	jne loc_4085			; 4079
	or word ptr cs:[scb_status], 0	; 407B
	jmp near ptr loc_417A		; 4082
loc_4085:
	mov bx, word ptr cs:[scb_cbl_offset]	; 4085
	cmp bx, 0			; 408A
	je loc_4107			; 408D
loc_408F:
	test word ptr [bx], 4000h	; 408F
	jne loc_40F6			; 4093
	cmp word ptr [bx], 0a000h	; 4095
	jne loc_40D2			; 4099
	inc word ptr cs:[152eh]		; 409B
	cmp word ptr cs:[1530h], 0	; 40A0
	jne loc_40B4			; 40A6
	mov word ptr cs:[1530h], bx	; 40A8
	mov word ptr cs:[1532h], bx	; 40AD
	jmp short loc_40C1		; 40B2
loc_40B4:
	mov si, word ptr cs:[1532h]	; 40B4
	mov word ptr [si + 4], bx	; 40B9
	mov word ptr cs:[1532h], bx	; 40BC
loc_40C1:
	test word ptr [bx + 2], 8000h	; 40C1
	je loc_40CD			; 40C6
	mov bx, 0			; 40C8
	jmp short loc_40F6		; 40CB
loc_40CD:
	mov bx, word ptr [bx + 4]	; 40CD
	jmp short loc_408F		; 40D0
loc_40D2:
	inc word ptr cs:[153fh]		; 40D2
	mov si, word ptr [bx + 4]	; 40D7
	mov ax, word ptr [bx + 2]	; 40DA
	push ds				; 40DD
	push bx				; 40DE
	mov word ptr [bx], 0ffh		; 40DF
	int 29h				; 40E3
	add sp, 4			; 40E5
	test ax, 8000h			; 40E8
	je loc_40F2			; 40EB
	mov bx, 0			; 40ED
	jmp short loc_40F6		; 40F0
loc_40F2:
	mov bx, si			; mov bx, si               ; 40F2
	jmp short loc_408F		; 40F4
loc_40F6:
	mov word ptr cs:[scb_cbl_offset], bx	; 40F6
	mov dx, 17h			; 40FB
	call bdos_set_flag_dx		; 40FE
	mov byte ptr cs:[pending_rec_flag], 0ffh	; 4101
loc_4107:
	test word ptr cs:[scb_status], 1000h	; 4107
	jne loc_411A			; 410E
	or word ptr cs:[scb_status], 0	; 4110
	jmp near ptr loc_417A		; 4117
loc_411A:
	cmp byte ptr cs:[1535h], 0	; 411A
	je loc_416D			; 4120
	cmp byte ptr cs:[153ah], 0	; 4122
	je loc_416D			; 4128
	or word ptr cs:[scb_status], 0010h	; 412A
	mov si, word ptr cs:[1536h]	; 4131
	mov di, word ptr cs:[153bh]	; 4136
	mov word ptr [si + 6], di	; 413B
	mov word ptr cs:[scb_cbl_offset], si	; 413E
	mov byte ptr cs:[1535h], 0	; 4143
	mov word ptr cs:[1536h], 0	; 4149
	mov word ptr cs:[1538h], 0	; 4150
	mov byte ptr cs:[153ah], 0	; 4157
	mov word ptr cs:[153bh], 0	; 415D
	mov word ptr cs:[153dh], 0	; 4164
	jmp short loc_417A		; 416B
loc_416D:
	or word ptr cs:[scb_status], 0	; 416D
	mov byte ptr cs:[1534h], 0ffh	; 4174
loc_417A:
	mov dx, 100h			; 417A
	in al, dx			; 417D
	mov al, 20h			; 417E
	out 0, al			; 4180
	mov dx, 0ff22h			; 4182
	mov ax, 8000h			; 4185
	out dx, ax			; 4188
	pop ds				; 4189
	popa				; popa ; 418A
	mov sp, word ptr cs:[saved_sp]	; 418B
	mov ss, word ptr cs:[saved_ss]	; 4190
	pop ax				; 4195
	jmp dword ptr cs:[saved_ir5_vector]	; 4196

; ---------------------------------------------------------------------------
; Indication Acknowledge ISR
; ---------------------------------------------------------------------------
isr_ack_int29:
	cli				; 419B
	pusha				; pusha ; 419C
	mov bp, sp			; mov bp, sp               ; 419D
	push ds				; 419F
	lds bx, dword ptr [bp + 16h]	; 41A0
	cmp byte ptr [bx], 0		; 41A3
	jne loc_41AB			; 41A6
	jmp near ptr loc_4236		; 41A8
loc_41AB:
	mov di, word ptr [bx + 6]	; 41AB
	cmp di, -1			; 41AE
	je loc_41FD			; 41B1
	cmp byte ptr cs:[153ah], 0	; 41B3
	jne loc_41C2			; 41B9
	mov word ptr cs:[153bh], di	; 41BB
	jmp short loc_41CF		; 41C0
loc_41C2:
	mov si, word ptr cs:[153dh]	; 41C2
	and word ptr [si + 8], 7fffh	; 41C7
	mov word ptr [si + 2], di	; 41CC
loc_41CF:
	inc byte ptr cs:[153ah]		; 41CF
loc_41D4:
	test word ptr [di + 8], 8000h	; 41D4
	jne loc_41EF			; 41D9
	test word ptr [di], 8000h	; 41DB
	jne loc_41EF			; 41DF
	inc byte ptr cs:[153ah]		; 41E1
	mov word ptr [di], 0		; 41E6
	mov di, word ptr [di + 2]	; 41EA
	jmp short loc_41D4		; 41ED
loc_41EF:
	mov word ptr [di], 0		; 41EF
	or word ptr [di + 8], 8000h	; 41F3
	mov word ptr cs:[153dh], di	; 41F8
loc_41FD:
	inc byte ptr cs:[1535h]		; 41FD
	mov word ptr [bx], 0		; 4202
	mov word ptr [bx + 2], 8000h	; 4206
	mov word ptr [bx + 6], 0ffffh	; 420B
	cmp byte ptr cs:[1535h], 1	; 4210
	jne loc_4224			; 4216
	mov word ptr cs:[1536h], bx	; 4218
	mov word ptr cs:[1538h], bx	; 421D
	jmp short loc_4236		; 4222
loc_4224:
	mov si, word ptr cs:[1538h]	; 4224
	mov word ptr [si + 2], 0	; 4229
	mov word ptr [si + 4], bx	; 422E
	mov word ptr cs:[1538h], bx	; 4231
loc_4236:
	pop ds				; 4236
	popa				; popa ; 4237
	iret				; 4238

; Interrupt State & Saved Stacks (16 bytes)
	db 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h, 00h

; Interrupt Private Stack (130 bytes)
	db 130 dup (0CCh)

; Pending Event Flags (2 bytes)
	db 00h, 00h

; ---------------------------------------------------------------------------
; Low-level SAP & Connection Lookup Helpers
; ---------------------------------------------------------------------------
loc_42CD:
sap_lookup_by_local_num:
	cmp al, byte ptr cs:[sap_conn_state_base]	; 42CD
	jne loc_42D9			; 42D2
	mov si, sap_conn_state_base	; 42D4
	clc				; 42D7
	ret				; 42D8
loc_42D9:
	cmp al, byte ptr cs:[conn_flag_1f0d]	; 42D9
	jne loc_42E5			; 42DE
	mov si, conn_flag_1f0d		; 42E0
	clc				; 42E3
	ret				; 42E4
loc_42E5:
	stc				; 42E5
	ret				; 42E6
loc_42E7:
sap_lookup_connection:
	push di				; 42E7
	mov di, 1545h			; 42E8
	xor ah, ah			; xor ah, ah               ; 42EB
	mov cx, 4bh			; 42ED
	mul cx				; 42F0
	add di, ax			; add di, ax               ; 42F2
	cmp word ptr [di + 7], si	; 42F4
	jne loc_4301			; 42F7
	mov si, di			; mov si, di               ; 42F9
	add si, 7			; 42FB
	clc				; 42FE
	jmp short loc_430F		; 42FF
loc_4301:
	cmp word ptr [di + 29h], si	; 4301
	jne loc_430E			; 4304
	mov si, di			; mov si, di               ; 4306
	add si, 29h			; 4308
	clc				; 430B
	jmp short loc_430F		; 430C
loc_430E:
	stc				; 430E
loc_430F:
	pop di				; 430F
	ret				; 4310
loc_4311:
sap_increment_tx_seq:
	mov al, byte ptr [si + 6]	; 4311
	cmp al, 0feh			; 4314
	je loc_431B			; 4316
	inc byte ptr [si + 6]		; 4318
loc_431B:
	mov byte ptr [si + 10h], al	; 431B
	mov es, word ptr cs:[saved_ds]	; 431E
	mov al, 5			; 4323
	stosb				; 4325
	mov al, byte ptr [si]		; 4326
	push si				; 4328
	mov si, lan_multicast_table	; 4329
	cmp al, 8			; 432C
	je loc_433C			; 432E
	cmp al, 4			; 4330
	jne loc_4339			; 4332
	mov si, lan_multicast_addr2	; 4334
	jmp short loc_433C		; 4337
loc_4339:
	mov si, lan_multicast_addr3	; 4339
loc_433C:
	mov cx, 3			; 433C
	rep movsw			; 433F
	pop si				; 4341
	mov ax, word ptr [si + 9]	; 4342
	stosw				; 4345
	mov ax, si			; mov ax, si               ; 4346
	add ax, word ptr 000Bh		; 4348
	stosw				; 434B
	mov ax, ds			; 434C
	stosw				; 434E
	push si				; 434F
	push bx				; 4350
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 4353
	pop bx				; 4355
	pop si				; 4356
	mov word ptr [si + 7], 3e8h	; 4357
	ret				; 435C
loc_435D:
sap_deliver_confirm_success:
	mov es, word ptr cs:[saved_ds]	; 435D
	mov al, 0			; 4362
	stosb				; 4364
	mov ax, si			; mov ax, si               ; 4365
	stosw				; 4367
	mov al, byte ptr [si + 11h]	; 4368
	stosb				; 436B
	mov byte ptr [si + 21h], 1	; 436C
	push si				; 4370
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 4373
	pop si				; 4375
	ret				; 4376
loc_4377:
sap_deliver_indication_event:
	les di, dword ptr [si + 15h]	; 4377
	mov bx, word ptr [si]		; 437A
	mov al, byte ptr [bx + 6]	; 437C
	mov byte ptr es:[di + 5], al	; 437F
	mov di, 151fh			; 4383
	mov es, word ptr cs:[saved_ds]	; 4386
	mov al, 4			; 438B
	stosb				; 438D
	mov ax, si			; mov ax, si               ; 438E
	stosw				; 4390
	call get_remote_conn_index	; 4391
	stosb				; 4394
	mov byte ptr [si + 21h], 1	; 4395
	push si				; 4399
	mov dx, 1503h			; 439A
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	int 0e0h			; 439F
	pop si				; 43A1
	ret				; 43A2
loc_43A3:
sap_build_disconnect_ind:
	call sap_init_indication_header	; 43A3
	push bx				; 43A6
	mov bx, 151fh			; 43A7
	mov byte ptr [bx + 0ah], 2	; 43AA
	mov byte ptr [bx + 0bh], al	; 43AE
	mov byte ptr [bx + 0ch], ah	; 43B1
	jmp near ptr loc_43CB		; 43B4
loc_43B7:
sap_build_connect_ind:
	call sap_init_indication_header	; 43B7
	push bx				; 43BA
	mov bx, 151fh			; 43BB
	mov byte ptr [bx + 0ah], 4	; 43BE
	mov byte ptr [bx + 0bh], ah	; 43C2
	mov al, byte ptr [si + 4]	; 43C5
	mov byte ptr [bx + 0ch], al	; 43C8
loc_43CB:
	push si				; 43CB
	push di				; 43CC
	mov cl, 8bh			; BDOS func 139: f_qwrite (Write Queue)
	mov dx, 1503h			; 43CF
	int 0e0h			; 43D2
	pop di				; 43D4
	pop si				; 43D5
	pop bx				; 43D6
	ret				; 43D7
loc_43D8:
sap_init_indication_header:
	push ax				; 43D8
	push bx				; 43D9
	push si				; 43DA
	push es				; 43DB
	push di				; 43DC
	mov di, 151fh			; 43DD
	mov es, word ptr cs:[saved_ds]	; 43E0
	mov al, 2			; 43E5
	stosb				; 43E7
	mov si, bx			; mov si, bx               ; 43E8
	add si, 0eh			; 43EA
	mov cx, 3			; 43ED
	rep movsw			; 43F0
	pop di				; 43F2
	pop es				; 43F3
	pop si				; 43F4
	mov al, byte ptr es:[di + 1]	; 43F5
	mov bx, 151fh			; 43F9
	mov byte ptr [bx + 7], al	; 43FC
	mov al, byte ptr es:[di]	; 43FF
	mov byte ptr [bx + 8], al	; 4402
	mov byte ptr [bx + 9], 3	; 4405
	pop bx				; 4409
	pop ax				; 440A
	ret				; 440B

; LAN Controller Reset Flag Byte (1 bytes)
	db 00h

; ---------------------------------------------------------------------------
; LAN Controller Reset Helper
; ---------------------------------------------------------------------------
lan_controller_reset:
	cmp byte ptr cs:[lan_reset_flag], 0ffh	; 440D
	jne loc_441B			; 4413
	mov ax, 80h			; 4415
	call channel_attention_delay	; 4418
loc_441B:
	retf				; 441B

; ---------------------------------------------------------------------------
; Channel Attention Trigger & Flag Sync
; ---------------------------------------------------------------------------
loc_441C:
channel_attention_delay:
	pushf				; 441C
	cli				; 441D
loc_441E:
	cmp word ptr cs:[scb_status], 0	; 441E
	jne loc_441E			; 4424
	mov word ptr cs:[scb_status], ax	; 4426
	mov dx, 100h			; 442A
	in al, dx			; 442D
	popf				; 442E
	ret				; 442F
loc_4430:
get_remote_conn_index:
	mov ax, word ptr [si + 19h]	; 4430
	sub ax, 1545h			; 4433
	xor dx, dx			; xor dx, dx               ; 4436
	mov cx, 4bh			; 4438
	div cx				; 443B
	ret				; 443D
loc_443E:
bdos_wait_flag_16:
	push ds				; 443E
	mov ds, word ptr cs:[saved_stacks]	; 443F
	mov cx, 84h			; BDOS func 132: f_flagwait (Wait on Flag 16)
	call dword ptr cs:[saved_bdos_vector]	; 4447
	pop cx				; 444C
	mov ds, cx			; 444D
	mov es, cx			; 444F
	ret				; 4451
loc_4452:
bdos_set_flag_dx:
	push ds				; 4452
	mov ds, word ptr cs:[saved_stacks]	; 4453
	mov cx, 85h			; BDOS func 133: f_flagset (Set Flag DX)
	call dword ptr cs:[saved_bdos_vector]	; 445B
	pop ds				; 4460
	ret				; 4461

CODE ENDS
END
