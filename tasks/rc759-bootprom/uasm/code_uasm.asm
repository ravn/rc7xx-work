;=============================================================================
; CODE.ASM -- RC759 Piccoline primær kode
; Assembler: DR ASM86 v1.1 (CP/M-86)
;
; Daekning: FB84:0000h-3F47h (3840h-7F87h, 18240 bytes)
;
; CRC32 kilde-PROM: 3a777d56 (rc759-1-2.1.rom)
;=============================================================================

        ORG     03840h

; Segment FB84h (CS:0000h = Physical 0xFB840 = ROM offset 3840h)
; Indeholder koldstarts-initialisering, POST, RAM-test, skærmopsætning og bootloader
; ============================================================================

; ============================================================================
; RAM SCRATCHPAD & HARDWARE VARIABLES (Segment 0000h)
; Kun faktisk refererede adresser i segment 0000h (POST, tastatur, timer,
; hardware-detektion, beregnede disk-parametre, LAN-selftest og menustatus).
; ============================================================================

var_hw_net_present EQU 0005Dh
var_hw_isbx_present EQU 0005Eh
var_hw_dpa_present EQU 0005Fh
var_floppy_motor_timer EQU 00062h
var_floppy_target_drive EQU 00063h
var_kbd_selftest_result EQU 00065h
var_kbd_ext_scancode EQU 00066h
var_boot_drive_preselect EQU 00067h
var_floppy_drive_type EQU 0006Ah
var_floppy_sector_num EQU 0006Bh
var_floppy_buffer_ptr EQU 0006Dh
var_floppy_head_num EQU 0006Fh
var_floppy_media_density EQU 00071h
var_floppy_track_num EQU 00073h
var_floppy_last_seek EQU 00075h
var_floppy_bytes_per_sec EQU 00079h
var_floppy_sectors_per_trk EQU 0007Ah
var_floppy_gap_length EQU 0007Ch
var_floppy_data_length EQU 0007Eh
; Dual-use 0080h-00AAh: Boot PROM bruger 0080h som arbejdsord under FDC-boot.
; CCPM installerer ved boot-tid INT 20H-27H (8259A IR0-IR7: Floppy, Kbd, DPC,
; RTC, CRT 82730, LAN, Parallel, ubrugt) samt INT 28H (XIOS), INT 29H (Net) og
; INT 30H (IMC) i 0000:0080h-00AAh (kilde: Piccoline/Partner Prog. Guide App. C).
var_nvram_boot_default EQU 00080h
var_selftest_error_flags EQU 00120h
var_selftest_error_subcode EQU 00121h
var_selftest_error_count EQU 00123h
var_selftest_failing_dev EQU 00125h
var_selftest_loop_count EQU 00127h
var_boot_status_flags EQU 0012Dh
var_kbd_ctrl_alt_state EQU 0012Fh
var_kbd_shift_state EQU 00130h
var_kbd_key_ready EQU 00132h
var_kbd_ascii_char EQU 00133h
var_kbd_raw_scancode EQU 00134h
var_timer0_tick_count EQU 00135h
var_boot_countdown_sec EQU 00139h
var_dram_refresh_test_buffer EQU 00400h
var_lan_test_scb_status EQU 06476h
var_lan_test_irq_flag EQU 06478h
var_menu_cursor_pos EQU 06488h
var_cfg_menu_state EQU 0648Ah
var_menu_field_idx EQU 0648Bh
var_cfg_menu_mode EQU 0648Ch

; ============================================================================
; BOOTLOADER, FDC & 82586 LAN WORK SEGMENT (Segment 3600h = LAN_BUFFER_SEGMENT)
; Sat i DS af bootloader_main_entry (FB84:2700h) og af FDC-selftest (FB84:1F99h).
; ============================================================================

var_fdc_req_track EQU 00000h
var_fdc_req_head EQU 00001h
var_fdc_req_sector EQU 00002h
var_dma0_channel_id EQU 00003h
var_dma0_byte_count EQU 00004h
var_dma0_mode_flags EQU 00006h
var_dma0_reg_dest_hi EQU 00007h
var_dma0_reg_dest_lo EQU 00009h
var_dma0_reg_src_hi EQU 0000Bh
var_dma0_reg_src_lo EQU 0000Dh
var_dma0_reg_count EQU 0000Fh
var_dma0_reg_control EQU 00011h
var_boot_status EQU 00014h
var_boot_drive_table EQU 00015h
var_boot_device_char EQU 00019h
var_boot_entry_addr EQU 0001Ah
; Diskette bootsektor DPB + OS-bootheader (indlaest til 3600:0000h ved sektor 1)
var_boot_dpb_spt EQU 000C7h
var_boot_dpb_bsh EQU 000C9h
var_boot_dpb_off EQU 000CBh
var_boot_dpb_drm EQU 000CEh
var_boot_hdr_param_d4 EQU 000D4h
var_boot_dpb_psh EQU 000D6h
var_boot_os_load_seg EQU 000D9h
var_boot_os_load_size EQU 000DBh
var_boot_os_entry_ip EQU 000DDh
; Intel 82586 Ethernet LAN SCB, ISCP og Command Block i 3600:00E0h..0103h
var_lan_scb_status_w EQU 000E0h
var_lan_scb_cmd_w EQU 000E2h
var_lan_scb_cbl_off EQU 000E4h
var_lan_scb_rfa_off EQU 000E6h
var_lan_scb_crc_errs EQU 000E8h
var_lan_scb_aln_errs EQU 000EAh
var_lan_scb_rsc_errs EQU 000ECh
var_lan_scb_ovrn_errs EQU 000EEh
var_lan_iscp_busy EQU 000F0h
var_lan_iscp_scb_off EQU 000F2h
var_lan_iscp_base_lo EQU 000F4h
var_lan_iscp_base_hi EQU 000F6h
var_lan_cb_status_w EQU 000FEh
var_lan_cb_cmd_w EQU 00100h
var_lan_cb_link_off EQU 00102h
; LAN / NDOS netboot protokoltilstand og datablokke (3600:4B1Eh..4BB6h)
var_lan_station_id EQU 04B1Eh
var_lan_server_id EQU 04B20h
var_lan_client_ip_lo EQU 04B21h
var_lan_client_ip_hi EQU 04B23h
var_lan_subnet_mask EQU 04B25h
var_lan_gateway_id EQU 04B27h
var_lan_retry_limit EQU 04B29h
var_lan_packet_len EQU 04B2Bh
var_lan_rx_status EQU 04B2Dh
var_lan_tx_timeout EQU 04B34h
var_lan_protocol_type EQU 04B35h
var_lan_buffer_offset EQU 04B36h
var_lan_command_code EQU 04B37h
var_lan_sub_command EQU 04B38h
var_lan_window_size EQU 04B41h
var_lan_ack_expected EQU 04B42h
var_lan_last_ack EQU 04B43h
var_lan_sequence_num EQU 04B44h
var_lan_tx_packets EQU 04B45h
var_lan_rx_packets EQU 04B46h
var_lan_collision_count EQU 04B49h
var_lan_multicast_flag EQU 04B50h
var_lan_scb_status EQU 04B75h
var_lan_scb_command EQU 04B77h
var_lan_timeout_counter EQU 04B78h
var_lan_boot_entry EQU 04B79h
var_lan_dma_channel EQU 04B7Bh
var_lan_irq_vector EQU 04B7Dh
var_lan_tx_buffer_ptr EQU 04B7Fh
var_lan_rx_buffer_ptr EQU 04B81h
var_lan_frame_error_count EQU 04B91h
var_lan_activity_flag EQU 04B92h
var_lan_link_status EQU 04B93h
var_lan_last_error EQU 04B94h
var_lan_connection_state EQU 04B95h
var_lan_remote_port EQU 04B96h
var_lan_local_port EQU 04B9Dh
var_lan_rx_ready_flag EQU 04B9Fh
var_lan_rx_retries EQU 04BA0h
var_lan_transfer_len EQU 04BA2h
var_lan_block_index EQU 04BB0h
var_lan_file_eof_flag EQU 04BB1h
var_lan_data_byte_count EQU 04BB3h
var_lan_buf_pointer EQU 04BB5h

; ============================================================================
; I/O PORT EQUATES & HARDWARE REGISTERS
; ============================================================================

; Skaermplade-cursorpositioner (set_cursor_pos AX: AH=raekke, AL=kolonne)
; VRAM-offsets inden for segment LAN_BUFFER_ALT_SEGMENT (3000h)
; Hardwarekonst.
; Skaermplade-cursorpositioner (set_cursor_pos AX: AH=raekke, AL=kolonne)
; VRAM-offsets inden for segment LAN_BUFFER_ALT_SEGMENT (3000h)
; Hardwarekonst.

rom_segment_base DW  0F800h  ; [CS:0000] = Base segment for ROM data (F800h)
ram_segment_base DW  0000h  ; [CS:0002] = Base segment for RAM (0000h)

; ----------------------------------------------------------------------------
; cold_boot_entry (ROM: 3844h, FB84:0004h)
; Koldstart (Power-On Reset):
; Initialiserer 8255 PPI og dæmper de 4 lydkanaler på SN76494 lydgeneratoren.
; SN76494 har ingen hardware-reset og starter i tilfældig tilstand ved power-on.
; Uden øjeblikkelig dæmpning vil chippen støje eller hyle med udefinerede toner.
; Da CPU-stacken (SS:SP) endnu ikke er oprettet, bruges DI som link-register for retur.
; ----------------------------------------------------------------------------
cold_boot_entry:
    MOV      DX, 00076h  ; [F3844: BA 76 00]
    MOV      AL, 00092h  ; [F3847: B0 92]
    OUT      DX, AL  ; [F3849: EE]
    MOV      DX, 00074h  ; [F384A: BA 74 00]
    MOV      AL, 00008h  ; [F384D: B0 08]
    OUT      DX, AL  ; [F384F: EE]
    MOV      DX, 00076h  ; [F3850: BA 76 00]
    MOV      AL, 00003h  ; [F3853: B0 03]
    OUT      DX, AL  ; [F3855: EE]
    MOV      AL, 00000h  ; [F3856: B0 00]
    OUT      DX, AL  ; [F3858: EE]
    MOV      AL, 0000Dh  ; [F3859: B0 0D]
    OUT      DX, AL  ; [F385B: EE]
    MOV      AL, 0000Fh  ; [F385C: B0 0F]
    OUT      DX, AL  ; [F385E: EE]
    MOV      AL, 0009Fh  ; [F385F: B0 9F]
    MOV      DI, 00026h  ; [F3861: BF 26 00]
    JMP SHORT     mute_sn76494_channel  ; [F3864: EB 15]

mute_sound_channel_1:
    MOV      AL, 000BFh  ; [F3866: B0 BF]
    MOV      DI, 0002Dh  ; [F3868: BF 2D 00]
    JMP SHORT     mute_sn76494_channel  ; [F386B: EB 0E]

mute_sound_channel_2:
    MOV      AL, 000DFh  ; [F386D: B0 DF]
    MOV      DI, 00034h  ; [F386F: BF 34 00]
    JMP SHORT     mute_sn76494_channel  ; [F3872: EB 07]

mute_sound_channel_3:
    MOV      AL, 000FFh  ; [F3874: B0 FF]
    MOV      DI, 0005Fh  ; [F3876: BF 5F 00]
    JMP SHORT     mute_sn76494_channel  ; [F3879: EB 00]

; ----------------------------------------------------------------------------
; mute_sn76494_channel (ROM: 387Bh, FB84:003Bh)
; SN76494 Lydgenerator Mute / Write Helper:
; Skriver dæmpningsværdi i AL til port 0056h (SN76494) med indskudte delay-loops.
; SN76494 afspiller toner autonomt i hardwaren; programmeret musik og dynamiske lyde
; styres i baggrunden via timer-interrupts (f.eks. 80186 Timer 0/2 eller XIOS tick).
; Afslutter med JMP DI (coroutine-retur til kalderens registrerede returadresse).
; ----------------------------------------------------------------------------
mute_sn76494_channel:
    XCHG     AH, AL  ; [F387B: 86 E0]
    IN       AL, 00056h  ; [F387D: E4 56]
    MOV      CX, 0001Eh  ; [F387F: B9 1E 00]
    LOOP     $  ; [F3882: E2 FE]
    MOV      AL, 00000h  ; [F3884: B0 00]
    OUT      0005Ch, AL  ; [F3886: E6 5C]
    MOV      CX, 0001Eh  ; [F3888: B9 1E 00]
    LOOP     $  ; [F388B: E2 FE]
    XCHG     AH, AL  ; [F388D: 86 E0]
    OUT      0005Ah, AL  ; [F388F: E6 5A]
    MOV      CX, 0001Eh  ; [F3891: B9 1E 00]
    LOOP     $  ; [F3894: E2 FE]
    OUT      00056h, AL  ; [F3896: E6 56]
    MOV      CX, 0001Eh  ; [F3898: B9 1E 00]
    LOOP     $  ; [F389B: E2 FE]
    JMP      DI  ; [F389D: FF E7]

; ----------------------------------------------------------------------------
; init_interrupt_controllers (ROM: 389Fh, FB84:005Fh)
; Initialisering af afbrydelsescontrollere:
; Konfigurerer 80186 integrerede INTC (INT 1/2 kontrol, poll og maske)
; samt ekstern 8259A Master PIC (ICW1 = 19h, ICW2 = 20h base vektor).
; ----------------------------------------------------------------------------
init_interrupt_controllers:
    MOV      DX, 0FF38h  ; [F389F: BA 38 FF]
    MOV      AX, 0003Fh  ; [F38A2: B8 3F 00]
    OUT      DX, AX  ; [F38A5: EF]
    MOV      DX, 0FF3Ah  ; [F38A6: BA 3A FF]
    MOV      AX, 0000Fh  ; [F38A9: B8 0F 00]
    OUT      DX, AX  ; [F38AC: EF]
    MOV      DX, 0FF3Eh  ; [F38AD: BA 3E FF]
    OUT      DX, AX  ; [F38B0: EF]
    MOV      DX, 0FF28h  ; [F38B1: BA 28 FF]
    MOV      AX, 000CDh  ; [F38B4: B8 CD 00]
    OUT      DX, AX  ; [F38B7: EF]
    MOV      AL, 00019h  ; [F38B8: B0 19]
    MOV      DX, 00000h  ; [F38BA: BA 00 00]
    OUT      DX, AL  ; [F38BD: EE]
    MOV      AL, 00020h  ; [F38BE: B0 20]
    MOV      DX, 00002h  ; [F38C0: BA 02 00]
    OUT      DX, AL  ; [F38C3: EE]

; ----------------------------------------------------------------------------
; init_pic_8259 (ROM: 38C4h, FB84:0084h)
; ----------------------------------------------------------------------------
init_pic_8259:
    MOV      AL, 00000h  ; [F38C4: B0 00]
    OUT      DX, AL  ; [F38C6: EE]
    MOV      AL, 0001Dh  ; [F38C7: B0 1D]
    OUT      DX, AL  ; [F38C9: EE]
    MOV      AL, 000EDh  ; [F38CA: B0 ED]
    OUT      DX, AL  ; [F38CC: EE]

; ----------------------------------------------------------------------------
; check_isbx_baud_rate_timer (ROM: 38CDh, FB84:008Dh)
; iSBX Slot 1 Baud-rate Generator Check:
; Læser 8255 PPI Port B bit 7. Hvis et iSBX multimodul er monteret (bit 7 = 0),
; konfigureres 8253 timeren på Slot 1 med divisor 32 for at levere baud-rate
; clock til den serielle kommunikationskanal.
; ----------------------------------------------------------------------------
check_isbx_baud_rate_timer:
    IN       AL, 00072h  ; [F38CD: E4 72]
    TEST     AL, 00080h  ; [F38CF: A8 80]
    JNZ      init_i186_timer0  ; [F38D1: 75 10]
    MOV      AL, 000B6h  ; [F38D3: B0 B6]
    MOV      DX, 00316h  ; [F38D5: BA 16 03]
    OUT      DX, AL  ; [F38D8: EE]
    MOV      DX, 00314h  ; [F38D9: BA 14 03]
    MOV      AX, 00020h  ; [F38DC: B8 20 00]
    OUT      DX, AL  ; [F38DF: EE]
    XCHG     AL, AH  ; [F38E0: 86 C4]
    OUT      DX, AL  ; [F38E2: EE]

; ----------------------------------------------------------------------------
; init_i186_timer0 (ROM: 38E3h, FB84:00A3h)
; ----------------------------------------------------------------------------
init_i186_timer0:
    MOV      DX, 0FF58h  ; [F38E3: BA 58 FF]
    MOV      AX, 00000h  ; [F38E6: B8 00 00]
    OUT      DX, AX  ; [F38E9: EF]
    ADD      DX, 00002h  ; [F38EA: 83 C2 02]
    MOV      AX, 003E8h  ; [F38ED: B8 E8 03]
    OUT      DX, AX  ; [F38F0: EF]
    ADD      DX, 00002h  ; [F38F1: 83 C2 02]
    OUT      DX, AX  ; [F38F4: EF]
    ADD      DX, 00002h  ; [F38F5: 83 C2 02]
    MOV      AX, 0C002h  ; [F38F8: B8 02 C0]
    OUT      DX, AX  ; [F38FB: EF]

; ----------------------------------------------------------------------------
; check_isbx_module_present (ROM: 38FCh, FB84:00BCh)
; iSBX Multimodule Detektering og Initialisering:
; Læser 8255 PPI Port B bit 7. Hvis bit 7 = 0 (aktiv lav), er et iSBX serielt modul
; (f.eks. Intel iSBX 351) tilsluttet. Koden sender initialiseringssekvensen i ROM
; (isbx_uart_init_stream: FAh, 37h) til UART kontrolporten på iSBX Slot 0 (port 0302h)
; for at opsætte 8251A USART (8 databits, 2 stopbits, Tx/Rx enable).
; Hvis modulet ikke er monteret (bit 7 = 1), springes direkte til init_palette.
; ----------------------------------------------------------------------------
check_isbx_module_present:
    IN       AL, 00072h  ; [F38FC: E4 72]
    TEST     AL, 00080h  ; [F38FE: A8 80]
    JNZ      init_palette  ; [F3900: 75 17]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3902: 2E A1 00 00]
    MOV      ES, AX  ; [F3906: 8E C0]
    MOV      DI, 00002h  ; [F3908: BF 02 00]
    MOV      DX, 00302h  ; [F390B: BA 02 03]
isbx_init_stream_loop:
    MOV      AL, ES:BYTE PTR [DI]  ; [F390E: 26 8A 05]
    CMP      AL, 000FFh  ; [F3911: 3C FF]
    JZ       init_palette  ; [F3913: 74 04]
    OUT      DX, AL  ; [F3915: EE]
    INC      DI  ; [F3916: 47]
    JMP SHORT     isbx_init_stream_loop  ; [F3917: EB F5]

; ----------------------------------------------------------------------------
; init_palette (ROM: 3919h, FB84:00D9h)
; ----------------------------------------------------------------------------
init_palette:
    MOV      BX, 00000h  ; [F3919: BB 00 00]
    MOV      CX, 00010h  ; [F391C: B9 10 00]
    MOV      AL, 000F0h  ; [F391F: B0 F0]
init_palette_loop:
    MOV      DX, 00180h  ; [F3921: BA 80 01]
    ADD      DX, BX  ; [F3924: 03 D3]
    OUT      DX, AL  ; [F3926: EE]
    NOT      AL  ; [F3927: F6 D0]
    INC      BX  ; [F3929: 43]
    INC      BX  ; [F392A: 43]
    LOOP     init_palette_loop  ; [F392B: E2 F4]
    TEST     BP, 00200h  ; [F392D: F7 C5 00 02]
    JNZ      post_send_selftest_banner  ; [F3931: 75 17]
    MOV      AX, 00000h  ; [F3933: B8 00 00]
    MOV      BX, AX  ; [F3936: 8B D8]
clear_bank_headers_loop:
    MOV      CX, 00008h  ; [F3938: B9 08 00]
    MOV      ES, AX  ; [F393B: 8E C0]
clear_bank_header_word:
    MOV      ES:WORD PTR [BX], AX  ; [F393D: 26 89 07]
    LOOP     clear_bank_header_word  ; [F3940: E2 FB]
    ADD      AX, 01000h  ; [F3942: 05 00 10]
    CMP      AX, WORD PTR 00000h  ; [F3945: 3D 00 00]
    JC       clear_bank_headers_loop  ; [F3948: 72 EE]
post_send_selftest_banner:
    MOV      AX, CS:WORD PTR [00000h]  ; [F394A: 2E A1 00 00]
    MOV      DS, AX  ; [F394E: 8E D8]
    MOV      BX, 02396h  ; [F3950: BB 96 23]
    MOV      CX, 0FFFFh  ; [F3953: B9 FF FF]
    MOV      DI, 004D1h  ; [F3956: BF D1 04]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3959: E9 00 00]

; ----------------------------------------------------------------------------
; serial_tx_banner_loop (ROM: 395Ch, FB84:011Ch)
; ----------------------------------------------------------------------------
serial_tx_banner_loop:
    IN       AL, 00072h  ; [F395C: E4 72]
    TEST     AL, 00080h  ; [F395E: A8 80]
    JNZ      serial_tx_banner_done  ; [F3960: 75 1B]
    MOV      DX, 00302h  ; [F3962: BA 02 03]
isbx_tx_poll_loop:
    IN       AL, DX  ; [F3965: EC]
    TEST     AL, 00080h  ; [F3966: A8 80]
    JZ       serial_tx_banner_done  ; [F3968: 74 13]
    AND      AL, 00001h  ; [F396A: 24 01]
    CMP      AL, 00001h  ; [F396C: 3C 01]
    JNZ      isbx_tx_poll_loop  ; [F396E: 75 F5]
    MOV      DX, 00300h  ; [F3970: BA 00 03]
    MOV      AL, BYTE PTR [BX]  ; [F3973: 8A 07]
    OUT      DX, AL  ; [F3975: EE]
    CMP      AL, 0000Ah  ; [F3976: 3C 0A]
    JZ       serial_tx_banner_done  ; [F3978: 74 03]
    INC      BX  ; [F397A: 43]
    LOOP     serial_tx_banner_loop  ; [F397B: E2 DF]
serial_tx_banner_done:
    JMP      DI  ; [F397D: FF E7]

; ----------------------------------------------------------------------------
; serial_tx_hex_word (ROM: 397Fh, FB84:013Fh)
; Seriel Hex Word Transmit (iSBX Slot 0 Debug):
; Tester PPI Port B bit 7 (remote debug enable). Hvis aktiv, konverteres 16-bit
; ordet i CX til 4 ASCII hexcifre ('0'-'9', 'A'-'F') og sendes via iSBX serielporten.
; Afslutter med JMP DI for coroutine-retur.
; ----------------------------------------------------------------------------
serial_tx_hex_word:
    IN       AL, 00072h  ; [F397F: E4 72]
    TEST     AL, 00080h  ; [F3981: A8 80]
    JNZ      serial_tx_hex_done  ; [F3983: 75 40]
    MOV      AH, 00002h  ; [F3985: B4 02]
loc_0147:
    MOV      BH, 00003h  ; [F3987: B7 03]
    MOV      BL, CH  ; [F3989: 8A DD]
    ROL      CH, 00001h  ; [F398B: D0 C5]
    ROL      CH, 00001h  ; [F398D: D0 C5]
    ROL      CH, 00001h  ; [F398F: D0 C5]
    ROL      CH, 00001h  ; [F3991: D0 C5]
loc_0153:
    DEC      BH  ; [F3993: FE CF]
    JZ       loc_017f  ; [F3995: 74 28]
    AND      CH, 0000Fh  ; [F3997: 80 E5 0F]
    CMP      CH, 0000Ah  ; [F399A: 80 FD 0A]
    JNC      loc_0164  ; [F399D: 73 05]
    ADD      CH, 00030h  ; [F399F: 80 C5 30]
    JMP SHORT     loc_0167  ; [F39A2: EB 03]

loc_0164:
    ADD      CH, 00037h  ; [F39A4: 80 C5 37]
loc_0167:
    MOV      DX, 00302h  ; [F39A7: BA 02 03]
    IN       AL, DX  ; [F39AA: EC]
    TEST     AL, 00080h  ; [F39AB: A8 80]
    JZ       serial_tx_hex_done  ; [F39AD: 74 16]
    AND      AL, 00001h  ; [F39AF: 24 01]
    CMP      AL, 00001h  ; [F39B1: 3C 01]
    JNZ      loc_0167  ; [F39B3: 75 F2]
    MOV      AL, CH  ; [F39B5: 8A C5]
    MOV      DX, 00300h  ; [F39B7: BA 00 03]
    OUT      DX, AL  ; [F39BA: EE]
    MOV      CH, BL  ; [F39BB: 8A EB]
    JMP SHORT     loc_0153  ; [F39BD: EB D4]

loc_017f:
    MOV      CH, CL  ; [F39BF: 8A E9]
    DEC      AH  ; [F39C1: FE CC]
    JNZ      loc_0147  ; [F39C3: 75 C2]
serial_tx_hex_done:
    JMP      DI  ; [F39C5: FF E7]

; ----------------------------------------------------------------------------
; char_out_helper (ROM: 39C7h, FB84:0187h)
; ----------------------------------------------------------------------------
char_out_helper:
    PUSH     AX  ; [F39C7: 50]
    PUSH     DX  ; [F39C8: 52]
    XCHG     AL, AH  ; [F39C9: 86 C4]
    IN       AL, 00072h  ; [F39CB: E4 72]
    TEST     AL, 00080h  ; [F39CD: A8 80]
    JNZ      loc_01a5  ; [F39CF: 75 14]
loc_0191:
    MOV      DX, 00302h  ; [F39D1: BA 02 03]
    IN       AL, DX  ; [F39D4: EC]
    TEST     AL, 00080h  ; [F39D5: A8 80]
    JZ       loc_01a5  ; [F39D7: 74 0C]
    AND      AL, 00001h  ; [F39D9: 24 01]
    CMP      AL, 00001h  ; [F39DB: 3C 01]
    JNZ      loc_0191  ; [F39DD: 75 F2]
    XCHG     AL, AH  ; [F39DF: 86 C4]
    MOV      DX, 00300h  ; [F39E1: BA 00 03]
    OUT      DX, AL  ; [F39E4: EE]
loc_01a5:
    POP      DX  ; [F39E5: 5A]
    POP      AX  ; [F39E6: 58]
    RETN  ; [F39E7: C3]

; ----------------------------------------------------------------------------
; isbx_uart_read_char_upper (ROM: 39E8h, FB84:01A8h)
; Laeser 7-bit tegn fra iSBX Slot 0 UART og konverterer a-z til A-Z
; ----------------------------------------------------------------------------
isbx_uart_read_char_upper:
    PUSH     DX  ; [F39E8: 52]
    MOV      DX, 00302h  ; [F39E9: BA 02 03]
loc_01ac:
    IN       AL, DX  ; [F39EC: EC]
    TEST     AL, 00002h  ; [F39ED: A8 02]
    JZ       loc_01ac  ; [F39EF: 74 FB]
    MOV      DX, 00300h  ; [F39F1: BA 00 03]
    IN       AL, DX  ; [F39F4: EC]
    AND      AL, 0007Fh  ; [F39F5: 24 7F]
    CMP      AL, 00061h  ; [F39F7: 3C 61]
    JC       loc_01bd  ; [F39F9: 72 02]
    SUB      AL, 00020h  ; [F39FB: 2C 20]
loc_01bd:
    POP      DX  ; [F39FD: 5A]
    RETN  ; [F39FE: C3]

; ----------------------------------------------------------------------------
; clear_screen_or_cursor (ROM: 39FFh, FB84:01BFh)
; ----------------------------------------------------------------------------
clear_screen_or_cursor:
    PUSH     AX  ; [F39FF: 50]
    PUSH     BX  ; [F3A00: 53]
    PUSH     DX  ; [F3A01: 52]
    PUSH     ES  ; [F3A02: 06]
    MOV      AX, 03000h  ; [F3A03: B8 00 30]
    MOV      ES, AX  ; [F3A06: 8E C0]
    MOV      BX, 02000h  ; [F3A08: BB 00 20]
loc_01cb:
    MOV      AL, 00001h  ; [F3A0B: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F3A0D: F0 26 86 07]
    CMP      AL, 00001h  ; [F3A11: 3C 01]
    JZ       loc_01cb  ; [F3A13: 74 F6]
    INC      BX  ; [F3A15: 43]
    MOV      ES:BYTE PTR [BX], 00001h  ; [F3A16: 26 C6 07 01]
    INC      BX  ; [F3A1A: 43]
    MOV      AL, 00040h  ; [F3A1B: B0 40]
    TEST     WORD PTR [0012Dh], 02000h  ; [F3A1D: F7 06 2D 01 00 20]
    JZ       loc_01e7  ; [F3A23: 74 02]
    MOV      AL, 000C0h  ; [F3A25: B0 C0]
loc_01e7:
    MOV      ES:BYTE PTR [BX], AL  ; [F3A27: 26 88 07]
    MOV      DX, 00240h  ; [F3A2A: BA 40 02]
    OUT      DX, AX  ; [F3A2D: EF]
    POP      ES  ; [F3A2E: 07]
    POP      DX  ; [F3A2F: 5A]
    POP      BX  ; [F3A30: 5B]
    POP      AX  ; [F3A31: 58]
    RETN  ; [F3A32: C3]

; ----------------------------------------------------------------------------
; console_scroll_up_one_row (ROM: 3A33h, FB84:01F3h)
; Scroller skaermbufferen 1 linje op naar markoeren naar bundlinjen
; ----------------------------------------------------------------------------
console_scroll_up_one_row:
    PUSH     AX  ; [F3A33: 50]
    PUSH     CX  ; [F3A34: 51]
    PUSH     SI  ; [F3A35: 56]
    PUSH     DI  ; [F3A36: 57]
    PUSH     ES  ; [F3A37: 06]
    PUSH     DS  ; [F3A38: 1E]
    PUSH     BP  ; [F3A39: 55]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3A3A: 2E A1 02 00]
    MOV      DS, AX  ; [F3A3E: 8E D8]
    MOV      BP, 00137h  ; [F3A40: BD 37 01]
    MOV      AX, DS:WORD PTR [BP]  ; [F3A43: 3E 8B 46 00]
    CMP      AH, 00018h  ; [F3A47: 80 FC 18]
    JNC      loc_0234  ; [F3A4A: 73 28]
    CMP      AH, 00017h  ; [F3A4C: 80 FC 17]
    JC       loc_025f  ; [F3A4F: 72 4E]
    DEC      AH  ; [F3A51: FE CC]
    MOV      DS:WORD PTR [BP], AX  ; [F3A53: 3E 89 46 00]
    MOV      SI, 03144h  ; [F3A57: BE 44 31]
    MOV      DI, 030A4h  ; [F3A5A: BF A4 30]
    MOV      CX, 006DFh  ; [F3A5D: B9 DF 06]
    CLD  ; [F3A60: FC]
    MOV      AX, 03000h  ; [F3A61: B8 00 30]
    MOV      ES, AX  ; [F3A64: 8E C0]
    MOV      DS, AX  ; [F3A66: 8E D8]
    JMP SHORT     loc_022a  ; [F3A68: EB 00]

loc_022a:
    REP MOVSW  ; [F3A6A: F3 A5]
    MOV      AL, 00020h  ; [F3A6C: B0 20]
    MOV      ES:BYTE PTR 00004h[BX], AL  ; [F3A6E: 26 88 47 04]
    JMP SHORT     loc_025f  ; [F3A72: EB 2B]

loc_0234:
    CMP      AH, 0002Fh  ; [F3A74: 80 FC 2F]
    JC       loc_025f  ; [F3A77: 72 26]
    CMP      AH, 00030h  ; [F3A79: 80 FC 30]
    JNC      loc_025f  ; [F3A7C: 73 21]
    DEC      AH  ; [F3A7E: FE CC]
    MOV      DS:WORD PTR [BP], AX  ; [F3A80: 3E 89 46 00]
    MOV      SI, 04144h  ; [F3A84: BE 44 41]
    MOV      DI, 040A4h  ; [F3A87: BF A4 40]
    MOV      CX, 006DFh  ; [F3A8A: B9 DF 06]
    CLD  ; [F3A8D: FC]
    MOV      AX, 03000h  ; [F3A8E: B8 00 30]
    MOV      ES, AX  ; [F3A91: 8E C0]
    MOV      DS, AX  ; [F3A93: 8E D8]
    JMP SHORT     loc_0257  ; [F3A95: EB 00]

loc_0257:
    REP MOVSW  ; [F3A97: F3 A5]
    MOV      AL, 00020h  ; [F3A99: B0 20]
    MOV      ES:BYTE PTR 00004h[BX], AL  ; [F3A9B: 26 88 47 04]
loc_025f:
    POP      BP  ; [F3A9F: 5D]
    POP      DS  ; [F3AA0: 1F]
    POP      ES  ; [F3AA1: 07]
    POP      DI  ; [F3AA2: 5F]
    POP      SI  ; [F3AA3: 5E]
    POP      CX  ; [F3AA4: 59]
    POP      AX  ; [F3AA5: 58]
    RETN  ; [F3AA6: C3]

; ----------------------------------------------------------------------------
; get_cursor_pos (ROM: 3AA7h, FB84:0267h)
; Returnerer aktuel markoerposition fra 0000:0137h i AX (AH=raekke, AL=kolonne)
; ----------------------------------------------------------------------------
get_cursor_pos:
    PUSH     DS  ; [F3AA7: 1E]
    PUSH     BP  ; [F3AA8: 55]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3AA9: 2E A1 02 00]
    MOV      DS, AX  ; [F3AAD: 8E D8]
    MOV      BP, 00137h  ; [F3AAF: BD 37 01]
    MOV      AX, DS:WORD PTR [BP]  ; [F3AB2: 3E 8B 46 00]
    POP      BP  ; [F3AB6: 5D]
    POP      DS  ; [F3AB7: 1F]
    RETN  ; [F3AB8: C3]

; ----------------------------------------------------------------------------
; set_cursor_pos (ROM: 3AB9h, FB84:0279h)
; ----------------------------------------------------------------------------
set_cursor_pos:
    PUSH     BX  ; [F3AB9: 53]
    PUSH     DS  ; [F3ABA: 1E]
    PUSH     BP  ; [F3ABB: 55]
loc_027c:
    CMP      AL, 00050h  ; [F3ABC: 3C 50]
    JC       loc_0286  ; [F3ABE: 72 06]
    SUB      AL, 00050h  ; [F3AC0: 2C 50]
    INC      AH  ; [F3AC2: FE C4]
    JMP SHORT     loc_027c  ; [F3AC4: EB F6]

loc_0286:
    MOV      BX, CS:WORD PTR [00002h]  ; [F3AC6: 2E 8B 1E 02 00]
    MOV      DS, BX  ; [F3ACB: 8E DB]
    MOV      BP, 00137h  ; [F3ACD: BD 37 01]
    MOV      DS:WORD PTR [BP], AX  ; [F3AD0: 3E 89 46 00]
    POP      BP  ; [F3AD4: 5D]
    POP      DS  ; [F3AD5: 1F]
    POP      BX  ; [F3AD6: 5B]
    RETN  ; [F3AD7: C3]

; ----------------------------------------------------------------------------
; conout_char (ROM: 3AD8h, FB84:0298h)
; ----------------------------------------------------------------------------
conout_char:
    PUSH     AX  ; [F3AD8: 50]
    PUSH     BX  ; [F3AD9: 53]
    PUSH     DX  ; [F3ADA: 52]
    PUSH     DS  ; [F3ADB: 1E]
    PUSH     ES  ; [F3ADC: 06]
    PUSH     BP  ; [F3ADD: 55]
    MOV      BX, CS:WORD PTR [00002h]  ; [F3ADE: 2E 8B 1E 02 00]
    MOV      DS, BX  ; [F3AE3: 8E DB]
    MOV      BX, 03000h  ; [F3AE5: BB 00 30]
    MOV      ES, BX  ; [F3AE8: 8E C3]
    MOV      BP, 00137h  ; [F3AEA: BD 37 01]
    MOV      BX, 03000h  ; [F3AED: BB 00 30]
    MOV      DX, DS:WORD PTR [BP]  ; [F3AF0: 3E 8B 56 00]
    CMP      DH, 00030h  ; [F3AF4: 80 FE 30]
    JNZ      loc_02c0  ; [F3AF7: 75 07]
    MOV      BX, 05000h  ; [F3AF9: BB 00 50]
    MOV      DH, 00000h  ; [F3AFC: B6 00]
    JMP SHORT     loc_02cb  ; [F3AFE: EB 0B]

loc_02c0:
    CMP      DH, 00018h  ; [F3B00: 80 FE 18]
    JC       loc_02cb  ; [F3B03: 72 06]
    MOV      BX, 04000h  ; [F3B05: BB 00 40]
    SUB      DH, 00018h  ; [F3B08: 80 EE 18]
loc_02cb:
    TEST     WORD PTR [0012Dh], 00100h  ; [F3B0B: F7 06 2D 01 00 01]
    JNZ      loc_02e5  ; [F3B11: 75 12]
    TEST     WORD PTR [0012Dh], 08000h  ; [F3B13: F7 06 2D 01 00 80]
    JNZ      loc_02e2  ; [F3B19: 75 07]
    CMP      BYTE PTR [00120h], 00000h  ; [F3B1B: 80 3E 20 01 00]
    JZ       loc_02e5  ; [F3B20: 74 03]
loc_02e2:
    CALL     char_out_helper  ; [F3B22: E8 A2 FE]
loc_02e5:
    CMP      AL, 0000Ah  ; [F3B25: 3C 0A]
    JNZ      loc_02f5  ; [F3B27: 75 0C]
    CALL     get_cursor_pos  ; [F3B29: E8 7B FF]
    XOR      AL, AL  ; [F3B2C: 32 C0]
    INC      AH  ; [F3B2E: FE C4]
    CALL     set_cursor_pos  ; [F3B30: E8 86 FF]
    JMP SHORT     loc_033e  ; [F3B33: EB 49]

loc_02f5:
    ADD      BL, DL  ; [F3B35: 02 DA]
    ADD      BL, DL  ; [F3B37: 02 DA]
loc_02f9:
    ADD      BX, 000A0h  ; [F3B39: 81 C3 A0 00]
    DEC      DH  ; [F3B3D: FE CE]
    CMP      DH, 00000h  ; [F3B3F: 80 FE 00]
    JGE      loc_02f9  ; [F3B42: 7D F5]
    SUB      BX, 000A0h  ; [F3B44: 81 EB A0 00]
    MOV      AH, AL  ; [F3B48: 8A E0]
    CMP      AH, 000FFh  ; [F3B4A: 80 FC FF]
    JZ       loc_0330  ; [F3B4D: 74 21]
    CMP      AH, 00090h  ; [F3B4F: 80 FC 90]
    JZ       loc_0330  ; [F3B52: 74 1C]
    CMP      AH, 00091h  ; [F3B54: 80 FC 91]
    JZ       loc_0330  ; [F3B57: 74 17]
    CMP      AH, 00092h  ; [F3B59: 80 FC 92]
    JZ       loc_0330  ; [F3B5C: 74 12]
    CMP      AH, 00093h  ; [F3B5E: 80 FC 93]
    JZ       loc_0330  ; [F3B61: 74 0D]
    AND      AH, 0007Fh  ; [F3B63: 80 E4 7F]
    CMP      AH, 00061h  ; [F3B66: 80 FC 61]
    JC       loc_0330  ; [F3B69: 72 05]
    SUB      AH, 00020h  ; [F3B6B: 80 EC 20]
    MOV      AL, AH  ; [F3B6E: 8A C4]
loc_0330:
    MOV      ES:BYTE PTR 00004h[BX], AL  ; [F3B70: 26 88 47 04]
    CALL     get_cursor_pos  ; [F3B74: E8 30 FF]
    INC      AX  ; [F3B77: 40]
    CALL     set_cursor_pos  ; [F3B78: E8 3E FF]
    CALL     console_scroll_up_one_row  ; [F3B7B: E8 B5 FE]
loc_033e:
    POP      BP  ; [F3B7E: 5D]
    POP      ES  ; [F3B7F: 07]
    POP      DS  ; [F3B80: 1F]
    POP      DX  ; [F3B81: 5A]
    POP      BX  ; [F3B82: 5B]
    POP      AX  ; [F3B83: 58]
    RETN  ; [F3B84: C3]

; ----------------------------------------------------------------------------
; conout_hex_word (ROM: 3B85h, FB84:0345h)
; ----------------------------------------------------------------------------
conout_hex_word:
    PUSH     AX  ; [F3B85: 50]
    PUSH     BX  ; [F3B86: 53]
    PUSH     CX  ; [F3B87: 51]
    MOV      CX, AX  ; [F3B88: 8B C8]
    MOV      AH, 00002h  ; [F3B8A: B4 02]
loc_034c:
    MOV      BH, 00003h  ; [F3B8C: B7 03]
    MOV      BL, CH  ; [F3B8E: 8A DD]
    ROL      CH, 00001h  ; [F3B90: D0 C5]
    ROL      CH, 00001h  ; [F3B92: D0 C5]
    ROL      CH, 00001h  ; [F3B94: D0 C5]
    ROL      CH, 00001h  ; [F3B96: D0 C5]
loc_0358:
    DEC      BH  ; [F3B98: FE CF]
    JZ       loc_0375  ; [F3B9A: 74 19]
    AND      CH, 0000Fh  ; [F3B9C: 80 E5 0F]
    CMP      CH, 0000Ah  ; [F3B9F: 80 FD 0A]
    JNC      loc_0369  ; [F3BA2: 73 05]
    ADD      CH, 00030h  ; [F3BA4: 80 C5 30]
    JMP SHORT     loc_036c  ; [F3BA7: EB 03]

loc_0369:
    ADD      CH, 00037h  ; [F3BA9: 80 C5 37]
loc_036c:
    MOV      AL, CH  ; [F3BAC: 8A C5]
    CALL     conout_char  ; [F3BAE: E8 27 FF]
    MOV      CH, BL  ; [F3BB1: 8A EB]
    JMP SHORT     loc_0358  ; [F3BB3: EB E3]

loc_0375:
    MOV      CH, CL  ; [F3BB5: 8A E9]
    DEC      AH  ; [F3BB7: FE CC]
    JNZ      loc_034c  ; [F3BB9: 75 D1]
    POP      CX  ; [F3BBB: 59]
    POP      BX  ; [F3BBC: 5B]
    POP      AX  ; [F3BBD: 58]
    RETN  ; [F3BBE: C3]

; ----------------------------------------------------------------------------
; decimal_divisor_table (ROM: 3BBFh, FB84:037Fh)
; 16-bit divisortabel for binær-til-decimal ASCII rutine (FB84:0393)
; ----------------------------------------------------------------------------
decimal_divisor_table DW  02710h  ; [037Fh] 10000 decimal
    DW  003E8h  ; [0381h] 1000 decimal
    DW  00064h  ; [0383h] 100 decimal
    DW  0000Ah  ; [0385h] 10 decimal
    DW  00001h  ; [0387h] 1 decimal
    ADD      BYTE PTR [BX+SI], AL  ; [F3BC9: 00 00]
; ----------------------------------------------------------------------------
; conout_dec_word (ROM: 3BCBh, FB84:038Bh)
; Udskriver 16-bit heltal i AX som 5-cifret decimaltal via decimal_divisor_table
; ----------------------------------------------------------------------------
conout_dec_word:
    PUSH     BX  ; [F3BCB: 53]
    PUSH     DX  ; [F3BCC: 52]
    PUSH     SI  ; [F3BCD: 56]
    MOV      SI, 00000h  ; [F3BCE: BE 00 00]
loc_0391:
    SUB      DX, DX  ; [F3BD1: 2B D2]
    IDIV     CS:WORD PTR 0037Fh[SI]  ; [F3BD3: 2E F7 BC 7F 03]
    MOV      BL, 00030h  ; [F3BD8: B3 30]
    ADD      AL, BL  ; [F3BDA: 02 C3]
    CALL     conout_char  ; [F3BDC: E8 F9 FE]
    INC      SI  ; [F3BDF: 46]
    INC      SI  ; [F3BE0: 46]
    MOV      AX, DX  ; [F3BE1: 8B C2]
    CMP      SI, 0000Ah  ; [F3BE3: 83 FE 0A]
    JNZ      loc_0391  ; [F3BE6: 75 E9]
    POP      SI  ; [F3BE8: 5E]
    POP      DX  ; [F3BE9: 5A]
    POP      BX  ; [F3BEA: 5B]
    RETN  ; [F3BEB: C3]

; ----------------------------------------------------------------------------
; print_string_es_ax (ROM: 3BECh, FB84:03ACh)
; ----------------------------------------------------------------------------
print_string_es_ax:
    PUSH     AX  ; [F3BEC: 50]
    PUSH     BX  ; [F3BED: 53]
    PUSH     CX  ; [F3BEE: 51]
    PUSH     DS  ; [F3BEF: 1E]
    MOV      BX, AX  ; [F3BF0: 8B D8]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3BF2: 2E A1 00 00]
    MOV      DS, AX  ; [F3BF6: 8E D8]
loc_03b8:
    MOV      AL, BYTE PTR [BX]  ; [F3BF8: 8A 07]
    CALL     conout_char  ; [F3BFA: E8 DB FE]
    CMP      AL, 0000Ah  ; [F3BFD: 3C 0A]
    JZ       loc_03c4  ; [F3BFF: 74 03]
    INC      BX  ; [F3C01: 43]
    LOOP     loc_03b8  ; [F3C02: E2 F4]
loc_03c4:
    POP      DS  ; [F3C04: 1F]
    POP      CX  ; [F3C05: 59]
    POP      BX  ; [F3C06: 5B]
    POP      AX  ; [F3C07: 58]
    RETN  ; [F3C08: C3]

; ----------------------------------------------------------------------------
; wait_key_press (ROM: 3C09h, FB84:03C9h)
; ----------------------------------------------------------------------------
wait_key_press:
    MOV      AX, 023BDh  ; [F3C09: B8 BD 23]
    MOV      CX, 0FFFFh  ; [F3C0C: B9 FF FF]
    CALL     print_string_es_ax  ; [F3C0F: E8 DA FF]
    RETN  ; [F3C12: C3]

; ----------------------------------------------------------------------------
; read_key_poll (ROM: 3C13h, FB84:03D3h)
; ----------------------------------------------------------------------------
read_key_poll:
    PUSH     DS  ; [F3C13: 1E]
    PUSH     ES  ; [F3C14: 06]
    MOV      DS, CS:WORD PTR [00002h]  ; [F3C15: 2E 8E 1E 02 00]
    MOV      ES, CS:WORD PTR [00000h]  ; [F3C1A: 2E 8E 06 00 00]
loc_03df:
    CMP      BYTE PTR [00132h], 000FFh  ; [F3C1F: 80 3E 32 01 FF]
    JZ       loc_03eb  ; [F3C24: 74 05]
    STI  ; [F3C26: FB]
    HLT  ; [F3C27: F4]
    CLI  ; [F3C28: FA]
    JMP SHORT     loc_03df  ; [F3C29: EB F4]

loc_03eb:
    MOV      BYTE PTR [00132h], 00000h  ; [F3C2B: C6 06 32 01 00]
    MOV      AL, BYTE PTR [00133h]  ; [F3C30: A0 33 01]
    POP      ES  ; [F3C33: 07]
    POP      DS  ; [F3C34: 1F]
    RETN  ; [F3C35: C3]

; ----------------------------------------------------------------------------
; check_hotkey_ctrl_alt_del (ROM: 3C36h, FB84:03F6h)
; ----------------------------------------------------------------------------
check_hotkey_ctrl_alt_del:
    CMP      AL, 0000Eh  ; [F3C36: 3C 0E]
    JNZ      loc_0407  ; [F3C38: 75 0D]
    CMP      BYTE PTR [0012Fh], 00002h  ; [F3C3A: 80 3E 2F 01 02]
    JC       loc_0407  ; [F3C3F: 72 06]
    CALL     issue_82730_channel_attention  ; [F3C41: E8 E1 06]
    JMP      NEAR PTR start_bootloader_sequence  ; [F3C44: E9 21 09]

loc_0407:
    CMP      AL, 0001Dh  ; [F3C47: 3C 1D]
    JNZ      loc_040f  ; [F3C49: 75 04]
    INC      BYTE PTR [0012Fh]  ; [F3C4B: FE 06 2F 01]
loc_040f:
    CMP      AL, 0009Dh  ; [F3C4F: 3C 9D]
    JNZ      loc_0417  ; [F3C51: 75 04]
    DEC      BYTE PTR [0012Fh]  ; [F3C53: FE 0E 2F 01]
loc_0417:
    CMP      AL, 00037h  ; [F3C57: 3C 37]
    JNZ      loc_041f  ; [F3C59: 75 04]
    INC      BYTE PTR [0012Fh]  ; [F3C5B: FE 06 2F 01]
loc_041f:
    CMP      AL, 000B7h  ; [F3C5F: 3C B7]
    JNZ      loc_0427  ; [F3C61: 75 04]
    DEC      BYTE PTR [0012Fh]  ; [F3C63: FE 0E 2F 01]
loc_0427:
    RETN  ; [F3C67: C3]

; ----------------------------------------------------------------------------
; isr_keyboard_scancode (ROM: 3C68h, FB84:0428h)
; ----------------------------------------------------------------------------
isr_keyboard_scancode:
    PUSH     AX  ; [F3C68: 50]
    PUSH     BX  ; [F3C69: 53]
    PUSH     DX  ; [F3C6A: 52]
    MOV      DX, 00020h  ; [F3C6B: BA 20 00]
    IN       AL, DX  ; [F3C6E: EC]
    MOV      BYTE PTR [00134h], AL  ; [F3C6F: A2 34 01]
    CALL     check_hotkey_ctrl_alt_del  ; [F3C72: E8 C1 FF]
    CMP      AL, 000F5h  ; [F3C75: 3C F5]
    JC       loc_0440  ; [F3C77: 72 07]
    NOT      AL  ; [F3C79: F6 D0]
    MOV      BYTE PTR [00065h], AL  ; [F3C7B: A2 65 00]
    JMP SHORT     loc_0447  ; [F3C7E: EB 07]

loc_0440:
    CMP      AL, 000E4h  ; [F3C80: 3C E4]
    JC       loc_044e  ; [F3C82: 72 0A]
    MOV      BYTE PTR [00066h], AL  ; [F3C84: A2 66 00]
loc_0447:
    MOV      BYTE PTR [00132h], 00000h  ; [F3C87: C6 06 32 01 00]
    JMP SHORT     loc_047c  ; [F3C8C: EB 2E]

loc_044e:
    MOV      BX, 02162h  ; [F3C8E: BB 62 21]
loc_0451:
    MOV      AH, ES:BYTE PTR [BX]  ; [F3C91: 26 8A 27]
    CMP      AH, 00000h  ; [F3C94: 80 FC 00]
    JZ       loc_047c  ; [F3C97: 74 23]
    CMP      AL, AH  ; [F3C99: 3A C4]
    JZ       loc_0461  ; [F3C9B: 74 04]
    INC      BX  ; [F3C9D: 43]
    INC      BX  ; [F3C9E: 43]
    JMP SHORT     loc_0451  ; [F3C9F: EB F0]

loc_0461:
    INC      BX  ; [F3CA1: 43]
    MOV      AL, ES:BYTE PTR [BX]  ; [F3CA2: 26 8A 07]
    MOV      BYTE PTR [00133h], AL  ; [F3CA5: A2 33 01]
    TEST     WORD PTR [0012Dh], 02000h  ; [F3CA8: F7 06 2D 01 00 20]
    JNZ      loc_0477  ; [F3CAE: 75 07]
    CMP      AL, 00020h  ; [F3CB0: 3C 20]
    JZ       loc_0477  ; [F3CB2: 74 03]
    MOV      BYTE PTR [00067h], AL  ; [F3CB4: A2 67 00]
loc_0477:
    MOV      BYTE PTR [00132h], 000FFh  ; [F3CB7: C6 06 32 01 FF]
loc_047c:
    CALL     issue_82730_channel_attention  ; [F3CBC: E8 66 06]
    POP      DX  ; [F3CBF: 5A]
    POP      BX  ; [F3CC0: 5B]
    POP      AX  ; [F3CC1: 58]
    IRET  ; [F3CC2: CF]

isr_fdc_wd2797:
    PUSH     AX  ; [F3CC3: 50]
    IN       AL, 00072h  ; [F3CC4: E4 72]
    TEST     AL, 00080h  ; [F3CC6: A8 80]
    JNZ      loc_0495  ; [F3CC8: 75 0B]
    CALL     isbx_uart_read_char_upper  ; [F3CCA: E8 1B FD]
    MOV      BYTE PTR [00132h], 000FFh  ; [F3CCD: C6 06 32 01 FF]
    MOV      BYTE PTR [00133h], AL  ; [F3CD2: A2 33 01]
loc_0495:
    CALL     issue_82730_channel_attention  ; [F3CD5: E8 4D 06]
    POP      AX  ; [F3CD8: 58]
    IRET  ; [F3CD9: CF]

; ----------------------------------------------------------------------------
; beep_speaker_tone_ax (ROM: 3CDAh, FB84:049Ah)
; Genererer lydtone via 80186 Timer 1 med periode i AX
; ----------------------------------------------------------------------------
beep_speaker_tone_ax:
    PUSH     AX  ; [F3CDA: 50]
    PUSH     DX  ; [F3CDB: 52]
    PUSH     AX  ; [F3CDC: 50]
    MOV      DX, 0FF58h  ; [F3CDD: BA 58 FF]
    MOV      AX, 00000h  ; [F3CE0: B8 00 00]
    OUT      DX, AX  ; [F3CE3: EF]
    ADD      DX, 00002h  ; [F3CE4: 83 C2 02]
    POP      AX  ; [F3CE7: 58]
    OUT      DX, AX  ; [F3CE8: EF]
    ADD      DX, 00002h  ; [F3CE9: 83 C2 02]
    OUT      DX, AX  ; [F3CEC: EF]
    ADD      DX, 00002h  ; [F3CED: 83 C2 02]
    MOV      AX, 0C003h  ; [F3CF0: B8 03 C0]
    OUT      DX, AX  ; [F3CF3: EF]
    MOV      AX, 02710h  ; [F3CF4: B8 10 27]
    CALL     busy_loop_delay_ax  ; [F3CF7: E8 04 07]
    MOV      AX, 0C002h  ; [F3CFA: B8 02 C0]
    OUT      DX, AX  ; [F3CFD: EF]
    POP      DX  ; [F3CFE: 5A]
    POP      AX  ; [F3CFF: 58]
    RETN  ; [F3D00: C3]

; ----------------------------------------------------------------------------
; ram_top_segment_table (ROM: 3D01h, FB84:04C1h)
; RAM top-segmenter ud fra Port 70h DIP-switches (FB84:0884)
; ----------------------------------------------------------------------------
ram_top_segment_table DW  09000h  ; [04C1h] 0000h (Reserved/Invalid)
    DW  05000h  ; [04C3h] 1000h (64 KB)
    DW  0B000h  ; [04C5h] 2000h (128 KB)
    DW  03000h  ; [04C7h] 3000h (192 KB)
    DW  0000Ah  ; [04C9h] 4000h (256 KB)
    DW  00006h  ; [04CBh] 5000h (320 KB)
    DW  0000Ch  ; [04CDh] 6000h (384 KB)
    DW  00004h  ; [04CFh] 7000h (448 KB)

; ----------------------------------------------------------------------------
; test_prom_checksum (ROM: 3D11h, FB84:04D1h)
; ----------------------------------------------------------------------------
test_prom_checksum:
    CLI  ; [F3D11: FA]
    MOV      AX, 0F000h  ; [F3D12: B8 00 F0]
    MOV      ES, AX  ; [F3D15: 8E C0]
    MOV      BX, 0FFFFh  ; [F3D17: BB FF FF]
    MOV      AX, 04000h  ; [F3D1A: B8 00 40]
    SHL      AX, 00001h  ; [F3D1D: D1 E0]
    DEC      AX  ; [F3D1F: 48]
    MOV      DX, BX  ; [F3D20: 8B D3]
    SUB      DX, AX  ; [F3D22: 2B D0]
    DEC      BX  ; [F3D24: 4B]
    XOR      AX, AX  ; [F3D25: 33 C0]
    MOV      CX, AX  ; [F3D27: 8B C8]
loc_04e9:
    MOV      CX, ES:WORD PTR [BX]  ; [F3D29: 26 8B 0F]
    ADD      AH, CH  ; [F3D2C: 02 E5]
    ADD      AL, CL  ; [F3D2E: 02 C1]
    DEC      BX  ; [F3D30: 4B]
    DEC      BX  ; [F3D31: 4B]
    CMP      BX, DX  ; [F3D32: 3B DA]
    JNC      loc_04e9  ; [F3D34: 73 F3]
    CMP      AX, WORD PTR 00000h  ; [F3D36: 3D 00 00]
    JZ       test_crt_vram_start  ; [F3D39: 74 4D]
    MOV      CX, AX  ; [F3D3B: 8B C8]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3D3D: 2E A1 02 00]
    MOV      DS, AX  ; [F3D41: 8E D8]
    MOV      WORD PTR [00125h], CX  ; [F3D43: 89 0E 25 01]
    MOV      BYTE PTR [00120h], 00001h  ; [F3D47: C6 06 20 01 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3D4C: 2E A1 00 00]
    MOV      DS, AX  ; [F3D50: 8E D8]
    MOV      DI, 00518h  ; [F3D52: BF 18 05]
    JMP      NEAR PTR serial_tx_hex_word  ; [F3D55: E9 27 FC]

post_report_crt_vram_error:
    MOV      BX, 021D2h  ; [F3D58: BB D2 21]
    MOV      CX, 0FFFFh  ; [F3D5B: B9 FF FF]
    MOV      DI, 00677h  ; [F3D5E: BF 77 06]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3D61: E9 F8 FB]

; ----------------------------------------------------------------------------
; diag_test_init_dummy (ROM: 3D64h, FB84:0524h)
; ----------------------------------------------------------------------------
diag_test_init_dummy:
    CLI  ; [F3D64: FA]
    MOV      AX, 03000h  ; [F3D65: B8 00 30]
    MOV      ES, AX  ; [F3D68: 8E C0]
    MOV      BX, 02000h  ; [F3D6A: BB 00 20]
loc_052d:
    MOV      AL, 00001h  ; [F3D6D: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F3D6F: F0 26 86 07]
    CMP      AL, 00001h  ; [F3D73: 3C 01]
    JZ       loc_052d  ; [F3D75: 74 F6]
    MOV      ES:BYTE PTR 00001h[BX], 00003h  ; [F3D77: 26 C6 47 01 03]
    MOV      DX, 00240h  ; [F3D7C: BA 40 02]
    OUT      DX, AX  ; [F3D7F: EF]
    MOV      BP, WORD PTR [0012Dh]  ; [F3D80: 8B 2E 2D 01]
    MOV      SP, WORD PTR [00130h]  ; [F3D84: 8B 26 30 01]

; ----------------------------------------------------------------------------
; test_crt_vram_start (ROM: 3D88h, FB84:0548h)
; ----------------------------------------------------------------------------
test_crt_vram_start:
    STD  ; [F3D88: FD]
    MOV      AX, 055AAh  ; [F3D89: B8 AA 55]
    MOV      CL, 00002h  ; [F3D8C: B1 02]
loc_054e:
    MOV      DX, 0D000h  ; [F3D8E: BA 00 D0]
    MOV      ES, DX  ; [F3D91: 8E C2]
    MOV      DI, 07FFEh  ; [F3D93: BF FE 7F]
    NOT      AX  ; [F3D96: F7 D0]
loc_0558:
    NOT      AX  ; [F3D98: F7 D0]
    STOSW  ; [F3D9A: AB]
    CMP      DI, 0FFFEh  ; [F3D9B: 83 FF FE]
    JNC      test_crt_vram_verify  ; [F3D9E: 73 0E]
    STOSW  ; [F3DA0: AB]
    CMP      DI, 0FFFEh  ; [F3DA1: 83 FF FE]
    JNC      test_crt_vram_verify  ; [F3DA4: 73 08]
    STOSW  ; [F3DA6: AB]
    CMP      DI, 0FFFEh  ; [F3DA7: 83 FF FE]
    JNC      test_crt_vram_verify  ; [F3DAA: 73 02]
    JMP SHORT     loc_0558  ; [F3DAC: EB EA]

; ----------------------------------------------------------------------------
; test_crt_vram_verify (ROM: 3DAEh, FB84:056Eh)
; ----------------------------------------------------------------------------
test_crt_vram_verify:
    MOV      DS, DX  ; [F3DAE: 8E DA]
    MOV      SI, 07FFEh  ; [F3DB0: BE FE 7F]
    MOV      AX, 055AAh  ; [F3DB3: B8 AA 55]
    CMP      CL, 00002h  ; [F3DB6: 80 F9 02]
    JZ       loc_057d  ; [F3DB9: 74 02]
    NOT      AX  ; [F3DBB: F7 D0]
loc_057d:
    MOV      DX, AX  ; [F3DBD: 8B D0]
loc_057f:
    LODSW  ; [F3DBF: AD]
    CMP      AX, DX  ; [F3DC0: 3B C2]
    JNZ      error_crt_vram  ; [F3DC2: 75 2E]
    CMP      SI, 0FFFEh  ; [F3DC4: 83 FE FE]
    JNC      loc_05a1  ; [F3DC7: 73 18]
    LODSW  ; [F3DC9: AD]
    CMP      AX, DX  ; [F3DCA: 3B C2]
    JNZ      error_crt_vram  ; [F3DCC: 75 24]
    CMP      SI, 0FFFEh  ; [F3DCE: 83 FE FE]
    JNC      loc_05a1  ; [F3DD1: 73 0E]
    LODSW  ; [F3DD3: AD]
    CMP      AX, DX  ; [F3DD4: 3B C2]
    JNZ      error_crt_vram  ; [F3DD6: 75 1A]
    CMP      SI, 0FFFEh  ; [F3DD8: 83 FE FE]
    JNC      loc_05a1  ; [F3DDB: 73 04]
    NOT      DX  ; [F3DDD: F7 D2]
    JMP SHORT     loc_057f  ; [F3DDF: EB DE]

loc_05a1:
    DEC      CL  ; [F3DE1: FE C9]
    CMP      CL, 00000h  ; [F3DE3: 80 F9 00]
    JZ       loc_05af  ; [F3DE6: 74 07]
    MOV      AX, 055AAh  ; [F3DE8: B8 AA 55]
    NOT      AX  ; [F3DEB: F7 D0]
    JMP SHORT     loc_054e  ; [F3DED: EB 9F]

loc_05af:
    JMP      NEAR PTR init_video_and_fonts  ; [F3DEF: E9 BA 00]

; ----------------------------------------------------------------------------
; error_crt_vram (ROM: 3DF2h, FB84:05B2h)
; ----------------------------------------------------------------------------
error_crt_vram:
    INC      SI  ; [F3DF2: 46]
    INC      SI  ; [F3DF3: 46]
    MOV      SS, DX  ; [F3DF4: 8E D2]
    MOV      ES, AX  ; [F3DF6: 8E C0]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3DF8: 2E A1 00 00]
    MOV      DS, AX  ; [F3DFC: 8E D8]
    MOV      BX, 021E9h  ; [F3DFE: BB E9 21]
    MOV      CX, 00011h  ; [F3E01: B9 11 00]
    MOV      DI, 005CAh  ; [F3E04: BF CA 05]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3E07: E9 52 FB]

post_report_vram_err_segment:
    MOV      BX, 023CDh  ; [F3E0A: BB CD 23]
    MOV      CX, 00008h  ; [F3E0D: B9 08 00]
    MOV      DI, 005D6h  ; [F3E10: BF D6 05]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3E13: E9 46 FB]

post_report_vram_err_print_seg:
    MOV      CX, 0D000h  ; [F3E16: B9 00 D0]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3E19: 2E A1 02 00]
    MOV      DS, AX  ; [F3E1D: 8E D8]
    MOV      WORD PTR [00127h], CX  ; [F3E1F: 89 0E 27 01]
    MOV      BYTE PTR [00120h], 00002h  ; [F3E23: C6 06 20 01 02]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3E28: 2E A1 00 00]
    MOV      DS, AX  ; [F3E2C: 8E D8]
    MOV      DI, 005F4h  ; [F3E2E: BF F4 05]
    JMP      NEAR PTR serial_tx_hex_word  ; [F3E31: E9 4B FB]

post_report_vram_err_subcode:
    MOV      BX, 021FBh  ; [F3E34: BB FB 21]
    MOV      CX, 00001h  ; [F3E37: B9 01 00]
    MOV      DI, 00600h  ; [F3E3A: BF 00 06]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3E3D: E9 1C FB]

post_report_vram_err_print_subcode:
    MOV      CX, SI  ; [F3E40: 8B CE]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3E42: 2E A1 02 00]
    MOV      DS, AX  ; [F3E46: 8E D8]
    MOV      WORD PTR [00121h], CX  ; [F3E48: 89 0E 21 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3E4C: 2E A1 00 00]
    MOV      DS, AX  ; [F3E50: 8E D8]
    MOV      DI, 00618h  ; [F3E52: BF 18 06]
    JMP      NEAR PTR serial_tx_hex_word  ; [F3E55: E9 27 FB]

post_report_vram_err_count:
    MOV      BX, 023D5h  ; [F3E58: BB D5 23]
    MOV      CX, 00008h  ; [F3E5B: B9 08 00]
    MOV      DI, 00624h  ; [F3E5E: BF 24 06]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3E61: E9 F8 FA]

post_report_vram_err_print_count:
    MOV      CX, SS  ; [F3E64: 8C D1]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3E66: 2E A1 02 00]
    MOV      DS, AX  ; [F3E6A: 8E D8]
    MOV      WORD PTR [00123h], CX  ; [F3E6C: 89 0E 23 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3E70: 2E A1 00 00]
    MOV      DS, AX  ; [F3E74: 8E D8]
    MOV      DI, 0063Ch  ; [F3E76: BF 3C 06]
    JMP      NEAR PTR serial_tx_hex_word  ; [F3E79: E9 03 FB]

post_report_vram_err_device:
    MOV      BX, 023DDh  ; [F3E7C: BB DD 23]
    MOV      CX, 00008h  ; [F3E7F: B9 08 00]
    MOV      DI, 00648h  ; [F3E82: BF 48 06]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3E85: E9 D4 FA]

post_report_vram_err_print_dev:
    MOV      CX, ES  ; [F3E88: 8C C1]
    MOV      AX, CS:WORD PTR [00002h]  ; [F3E8A: 2E A1 02 00]
    MOV      DS, AX  ; [F3E8E: 8E D8]
    MOV      WORD PTR [00125h], CX  ; [F3E90: 89 0E 25 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3E94: 2E A1 00 00]
    MOV      DS, AX  ; [F3E98: 8E D8]
    MOV      DI, 00660h  ; [F3E9A: BF 60 06]
    JMP      NEAR PTR serial_tx_hex_word  ; [F3E9D: E9 DF FA]

post_report_vram_err_crlf:
    MOV      BX, 023BDh  ; [F3EA0: BB BD 23]
    MOV      CX, 0FFFFh  ; [F3EA3: B9 FF FF]
    MOV      DI, 00677h  ; [F3EA6: BF 77 06]
    JMP      NEAR PTR serial_tx_banner_loop  ; [F3EA9: E9 B0 FA]

; ----------------------------------------------------------------------------
; init_video_and_fonts (ROM: 3EACh, FB84:066Ch)
; ----------------------------------------------------------------------------
init_video_and_fonts:
    MOV      AX, CS:WORD PTR [00002h]  ; [F3EAC: 2E A1 02 00]
    MOV      DS, AX  ; [F3EB0: 8E D8]
    MOV      BYTE PTR [00120h], 00000h  ; [F3EB2: C6 06 20 01 00]

; ----------------------------------------------------------------------------
; init_vram_clear_and_fonts (ROM: 3EB7h, FB84:0677h)
; ----------------------------------------------------------------------------
init_vram_clear_and_fonts:
    MOV      AX, 0D000h  ; [F3EB7: B8 00 D0]
    MOV      ES, AX  ; [F3EBA: 8E C0]
    MOV      DI, 00000h  ; [F3EBC: BF 00 00]
    MOV      CX, 04000h  ; [F3EBF: B9 00 40]
    MOV      AX, 00000h  ; [F3EC2: B8 00 00]
    CLD  ; [F3EC5: FC]
    REP STOSW  ; [F3EC6: F3 AB]
    MOV      BX, SP  ; [F3EC8: 8B DC]
    MOV      DX, BP  ; [F3ECA: 8B D5]
    MOV      AX, 0D000h  ; [F3ECC: B8 00 D0]
    MOV      SS, AX  ; [F3ECF: 8E D0]
    MOV      SP, 08000h  ; [F3ED1: BC 00 80]
    MOV      BP, SP  ; [F3ED4: 8B EC]
    PUSH     DX  ; [F3ED6: 52]
    PUSH     BX  ; [F3ED7: 53]
    CALL     setup_interrupt_vectors  ; [F3ED8: E8 90 04]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3EDB: 2E A1 00 00]
    MOV      DS, AX  ; [F3EDF: 8E D8]
    MOV      DX, 00072h  ; [F3EE1: BA 72 00]
    IN       AL, DX  ; [F3EE4: EC]
    AND      AL, 00040h  ; [F3EE5: 24 40]
    JNZ      load_fonts_60hz  ; [F3EE7: 75 32]

; ----------------------------------------------------------------------------
; load_fonts_50hz (ROM: 3EE9h, FB84:06A9h)
; ----------------------------------------------------------------------------
load_fonts_50hz:
    MOV      BX, 001DDh  ; [F3EE9: BB DD 01]
loc_06ac:
    MOV      CL, 00005h  ; [F3EEC: B1 05]
    XOR      AH, AH  ; [F3EEE: 32 E4]
    MOV      AL, BYTE PTR [BX]  ; [F3EF0: 8A 07]
    SHL      AX, CL  ; [F3EF2: D3 E0]
    MOV      DI, AX  ; [F3EF4: 8B F8]
    MOV      CX, 0000Ah  ; [F3EF6: B9 0A 00]
loc_06b9:
    INC      BX  ; [F3EF9: 43]
    MOV      AH, BYTE PTR [BX]  ; [F3EFA: 8A 27]
    MOV      AL, 00000h  ; [F3EFC: B0 00]
    MOV      ES:WORD PTR [DI], AX  ; [F3EFE: 26 89 05]
    INC      DI  ; [F3F01: 47]
    INC      DI  ; [F3F02: 47]
    LOOP     loc_06b9  ; [F3F03: E2 F4]
    INC      BX  ; [F3F05: 43]
    MOV      AX, 00000h  ; [F3F06: B8 00 00]
    MOV      CX, 00006h  ; [F3F09: B9 06 00]
loc_06cc:
    MOV      ES:WORD PTR [DI], AX  ; [F3F0C: 26 89 05]
    INC      DI  ; [F3F0F: 47]
    INC      DI  ; [F3F10: 47]
    LOOP     loc_06cc  ; [F3F11: E2 F9]
    CMP      BYTE PTR [BX], 00000h  ; [F3F13: 80 3F 00]
    JNZ      loc_06ac  ; [F3F16: 75 D4]
    JMP      NEAR PTR init_82730_buffers  ; [F3F18: E9 5B 00]

; ----------------------------------------------------------------------------
; load_fonts_60hz (ROM: 3F1Bh, FB84:06DBh)
; ----------------------------------------------------------------------------
load_fonts_60hz:
    MOV      BX, 00D40h  ; [F3F1B: BB 40 0D]
loc_06de:
    MOV      CL, 00005h  ; [F3F1E: B1 05]
    XOR      AH, AH  ; [F3F20: 32 E4]
    MOV      AL, BYTE PTR [BX]  ; [F3F22: 8A 07]
    SHL      AX, CL  ; [F3F24: D3 E0]
    MOV      DI, AX  ; [F3F26: 8B F8]
    MOV      CX, 0000Eh  ; [F3F28: B9 0E 00]
loc_06eb:
    INC      BX  ; [F3F2B: 43]
    MOV      AH, BYTE PTR [BX]  ; [F3F2C: 8A 27]
    MOV      AL, 00000h  ; [F3F2E: B0 00]
    MOV      ES:WORD PTR [DI], AX  ; [F3F30: 26 89 05]
    INC      DI  ; [F3F33: 47]
    INC      DI  ; [F3F34: 47]
    LOOP     loc_06eb  ; [F3F35: E2 F4]
    INC      BX  ; [F3F37: 43]
    MOV      AX, 00000h  ; [F3F38: B8 00 00]
    MOV      CX, 00002h  ; [F3F3B: B9 02 00]
loc_06fe:
    MOV      ES:WORD PTR [DI], AX  ; [F3F3E: 26 89 05]
    INC      DI  ; [F3F41: 47]
    INC      DI  ; [F3F42: 47]
    LOOP     loc_06fe  ; [F3F43: E2 F9]
    CMP      BYTE PTR [BX], 00000h  ; [F3F45: 80 3F 00]
    JNZ      loc_06de  ; [F3F48: 75 D4]
    INC      BX  ; [F3F4A: 43]
loc_070b:
    MOV      CL, 00005h  ; [F3F4B: B1 05]
    XOR      AH, AH  ; [F3F4D: 32 E4]
    MOV      AL, BYTE PTR [BX]  ; [F3F4F: 8A 07]
    SHL      AX, CL  ; [F3F51: D3 E0]
    MOV      DI, AX  ; [F3F53: 8B F8]
    MOV      CX, 0000Eh  ; [F3F55: B9 0E 00]
    INC      BX  ; [F3F58: 43]
loc_0719:
    MOV      AX, WORD PTR [BX]  ; [F3F59: 8B 07]
    MOV      ES:WORD PTR [DI], AX  ; [F3F5B: 26 89 05]
    INC      DI  ; [F3F5E: 47]
    INC      DI  ; [F3F5F: 47]
    INC      BX  ; [F3F60: 43]
    INC      BX  ; [F3F61: 43]
    LOOP     loc_0719  ; [F3F62: E2 F5]
    MOV      AX, 00000h  ; [F3F64: B8 00 00]
    MOV      CX, 00002h  ; [F3F67: B9 02 00]
loc_072a:
    MOV      ES:WORD PTR [DI], AX  ; [F3F6A: 26 89 05]
    INC      DI  ; [F3F6D: 47]
    INC      DI  ; [F3F6E: 47]
    LOOP     loc_072a  ; [F3F6F: E2 F9]
    CMP      WORD PTR [BX], 00000h  ; [F3F71: 83 3F 00]
    JNZ      loc_070b  ; [F3F74: 75 D5]

; ----------------------------------------------------------------------------
; init_82730_buffers (ROM: 3F76h, FB84:0736h)
; ----------------------------------------------------------------------------
init_82730_buffers:
    MOV      DI, 03000h  ; [F3F76: BF 00 30]
    MOV      AX, 08E00h  ; [F3F79: B8 00 8E]
    STOSW  ; [F3F7C: AB]
    XOR      AX, AX  ; [F3F7D: 33 C0]
    MOV      CX, 007D0h  ; [F3F7F: B9 D0 07]
    REP STOSW  ; [F3F82: F3 AB]
    MOV      DI, 04000h  ; [F3F84: BF 00 40]
    MOV      AX, 08E00h  ; [F3F87: B8 00 8E]
    STOSW  ; [F3F8A: AB]
    XOR      AX, AX  ; [F3F8B: 33 C0]
    MOV      CX, 007D0h  ; [F3F8D: B9 D0 07]
    REP STOSW  ; [F3F90: F3 AB]
    XOR      AX, AX  ; [F3F92: 33 C0]
    MOV      DI, 05000h  ; [F3F94: BF 00 50]
    MOV      CX, 00050h  ; [F3F97: B9 50 00]
    REP STOSW  ; [F3F9A: F3 AB]
    MOV      BX, 00FFFh  ; [F3F9C: BB FF 0F]
    MOV      ES, BX  ; [F3F9F: 8E C3]
    MOV      BX, 0000Eh  ; [F3FA1: BB 0E 00]
    MOV      ES:WORD PTR [BX], 06000h  ; [F3FA4: 26 C7 07 00 60]
    MOV      ES:WORD PTR 00002h[BX], 0000Dh  ; [F3FA9: 26 C7 47 02 0D 00]

; ----------------------------------------------------------------------------
; setup_82730_cb_scb (ROM: 3FAFh, FB84:076Fh)
; ----------------------------------------------------------------------------
setup_82730_cb_scb:
    MOV      AX, 0D000h  ; [F3FAF: B8 00 D0]
    MOV      ES, AX  ; [F3FB2: 8E C0]
    MOV      AX, CS:WORD PTR [00000h]  ; [F3FB4: 2E A1 00 00]
    MOV      DS, AX  ; [F3FB8: 8E D8]
    MOV      DI, 06000h  ; [F3FBA: BF 00 60]
    MOV      SI, 00005h  ; [F3FBD: BE 05 00]
    MOV      CX, 00007h  ; [F3FC0: B9 07 00]
    CLD  ; [F3FC3: FC]
    JMP SHORT     loc_0786  ; [F3FC4: EB 00]

loc_0786:
    REP MOVSB  ; [F3FC6: F3 A4]
    MOV      AX, 0D000h  ; [F3FC8: B8 00 D0]
    MOV      ES, AX  ; [F3FCB: 8E C0]
    MOV      DI, 02000h  ; [F3FCD: BF 00 20]
    MOV      SI, 0000Ch  ; [F3FD0: BE 0C 00]
    MOV      CX, 00026h  ; [F3FD3: B9 26 00]
    CLD  ; [F3FD6: FC]
    JMP SHORT     loc_0799  ; [F3FD7: EB 00]

loc_0799:
    REP MOVSB  ; [F3FD9: F3 A4]
    MOV      DX, 00072h  ; [F3FDB: BA 72 00]
    IN       AL, DX  ; [F3FDE: EC]
    AND      AL, 00040h  ; [F3FDF: 24 40]
    JNZ      loc_07ac  ; [F3FE1: 75 09]
    MOV      SI, 00032h  ; [F3FE3: BE 32 00]
    MOV      CX, 00036h  ; [F3FE6: B9 36 00]
    JMP      NEAR PTR loc_07b2  ; [F3FE9: E9 06 00]

loc_07ac:
    MOV      SI, 00068h  ; [F3FEC: BE 68 00]
    MOV      CX, 00036h  ; [F3FEF: B9 36 00]
loc_07b2:
    CLD  ; [F3FF2: FC]
    JMP SHORT     loc_07b5  ; [F3FF3: EB 00]

loc_07b5:
    REP MOVSB  ; [F3FF5: F3 A4]
    MOV      CX, 00002h  ; [F3FF7: B9 02 00]
    MOV      BP, SP  ; [F3FFA: 8B EC]
    MOV      AX, WORD PTR 00002h[BP]  ; [F3FFC: 8B 46 02]
    TEST     AX, 00200h  ; [F3FFF: A9 00 02]
    JZ       loc_07e7  ; [F4002: 74 23]
    MOV      AX, CS:WORD PTR [00002h]  ; [F4004: 2E A1 02 00]
    MOV      ES, AX  ; [F4008: 8E C0]
    MOV      DI, 00058h  ; [F400A: BF 58 00]
    MOV      BX, ES:WORD PTR [DI]  ; [F400D: 26 8B 1D]
    MOV      DX, ES:WORD PTR 00002h[DI]  ; [F4010: 26 8B 55 02]
    MOV      ES, DX  ; [F4014: 8E C2]
loc_07d6:
    MOV      ES:BYTE PTR 00001h[BX], 00005h  ; [F4016: 26 C6 47 01 05]
    MOV      ES:WORD PTR 0000Eh[BX], 02000h  ; [F401B: 26 C7 47 0E 00 20]
    MOV      ES:WORD PTR 00010h[BX], 0000Dh  ; [F4021: 26 C7 47 10 0D 00]
loc_07e7:
    MOV      AX, 03000h  ; [F4027: B8 00 30]
    MOV      ES, AX  ; [F402A: 8E C0]
    MOV      BX, 02000h  ; [F402C: BB 00 20]
    LOOP     loc_07d6  ; [F402F: E2 E5]
    MOV      AX, 0D000h  ; [F4031: B8 00 D0]
    MOV      ES, AX  ; [F4034: 8E C0]
    MOV      DX, 00240h  ; [F4036: BA 40 02]
    OUT      DX, AX  ; [F4039: EF]
    MOV      BX, 02000h  ; [F403A: BB 00 20]
loc_07fd:
    MOV      AL, 00001h  ; [F403D: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F403F: F0 26 86 07]
    CMP      AL, 00001h  ; [F4043: 3C 01]
    JZ       loc_07fd  ; [F4045: 74 F6]
    INC      BX  ; [F4047: 43]
    MOV      ES:BYTE PTR [BX], 00006h  ; [F4048: 26 C6 07 06]
    MOV      DX, 00240h  ; [F404C: BA 40 02]
    OUT      DX, AX  ; [F404F: EF]
    DEC      BX  ; [F4050: 4B]
loc_0811:
    MOV      AL, 00001h  ; [F4051: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F4053: F0 26 86 07]
    CMP      AL, 00001h  ; [F4057: 3C 01]
    JZ       loc_0811  ; [F4059: 74 F6]
    INC      BX  ; [F405B: 43]
    MOV      ES:BYTE PTR [BX], 00001h  ; [F405C: 26 C6 07 01]
    MOV      DX, 00240h  ; [F4060: BA 40 02]
    OUT      DX, AX  ; [F4063: EF]
    POP      AX  ; [F4064: 58]
    POP      BX  ; [F4065: 5B]
    PUSH     BX  ; [F4066: 53]
    PUSH     AX  ; [F4067: 50]

; ----------------------------------------------------------------------------
; check_warm_boot_skip_memtest (ROM: 4068h, FB84:0828h)
; ----------------------------------------------------------------------------
check_warm_boot_skip_memtest:
    TEST     BX, 00200h  ; [F4068: F7 C3 00 02]
    JZ       delay_40k_and_show_banner  ; [F406C: 74 03]
    JMP      NEAR PTR skip_memtest_dest  ; [F406E: E9 1E 02]

; ----------------------------------------------------------------------------
; delay_40k_and_show_banner (ROM: 4071h, FB84:0831h)
; ----------------------------------------------------------------------------
delay_40k_and_show_banner:
    MOV      DX, 00020h  ; [F4071: BA 20 00]
    IN       AL, DX  ; [F4074: EC]
    MOV      AX, 09C40h  ; [F4075: B8 40 9C]
    CALL     busy_loop_delay_ax  ; [F4078: E8 83 03]
    MOV      AX, 0D000h  ; [F407B: B8 00 D0]
    MOV      DS, AX  ; [F407E: 8E D8]
    MOV      DI, 03004h  ; [F4080: BF 04 30]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4083: 2E A1 00 00]
    MOV      ES, AX  ; [F4087: 8E C0]
    MOV      SI, 02379h  ; [F4089: BE 79 23]
    MOV      CX, 0001Dh  ; [F408C: B9 1D 00]
    XOR      AH, AH  ; [F408F: 32 E4]
loc_0851:
    MOV      AL, ES:BYTE PTR [SI]  ; [F4091: 26 8A 04]
    MOV      WORD PTR [DI], AX  ; [F4094: 89 05]
    INC      SI  ; [F4096: 46]
    INC      DI  ; [F4097: 47]
    INC      DI  ; [F4098: 47]
    LOOP     loc_0851  ; [F4099: E2 F6]
    MOV      AX, CS:WORD PTR [00002h]  ; [F409B: 2E A1 02 00]
    MOV      DS, AX  ; [F409F: 8E D8]
    CMP      BYTE PTR [00120h], 00000h  ; [F40A1: 80 3E 20 01 00]
    JZ       test_system_ram_start  ; [F40A6: 74 03]
    JMP      NEAR PTR skip_memtest_dest  ; [F40A8: E9 E4 01]

; ----------------------------------------------------------------------------
; test_system_ram_start (ROM: 40ABh, FB84:086Bh)
; ----------------------------------------------------------------------------
test_system_ram_start:
    STD  ; [F40AB: FD]
    MOV      AX, 055AAh  ; [F40AC: B8 AA 55]
    MOV      CL, 00002h  ; [F40AF: B1 02]
loc_0871:
    XCHG     AL, CH  ; [F40B1: 86 C5]
    MOV      DX, 00070h  ; [F40B3: BA 70 00]
    IN       AL, DX  ; [F40B6: EC]
    SHR      AL, 00001h  ; [F40B7: D0 E8]
    SHR      AL, 00001h  ; [F40B9: D0 E8]
    SHR      AL, 00001h  ; [F40BB: D0 E8]
    AND      AL, 00006h  ; [F40BD: 24 06]
    MOV      BX, 004C1h  ; [F40BF: BB C1 04]
    ADD      BL, AL  ; [F40C2: 02 D8]
    DB  02Eh, 08Bh, 097h, 000h, 000h  ; [F40C4: 2E 8B 97 00 00] -- was: MOV DX, CS:WORD PTR [BX]
    XCHG     AL, CH  ; [F40C9: 86 C5]
    MOV      ES, DX  ; [F40CB: 8E C2]
    MOV      DI, 0FFFFh  ; [F40CD: BF FF FF]
    DEC      DI  ; [F40D0: 4F]
    MOV      BX, 0FFFEh  ; [F40D1: BB FE FF]
    NOT      AX  ; [F40D4: F7 D0]

; ----------------------------------------------------------------------------
; ram_write_loop (ROM: 40D6h, FB84:0896h)
; ----------------------------------------------------------------------------
ram_write_loop:
    NOT      AX  ; [F40D6: F7 D0]
    STOSW  ; [F40D8: AB]
    CMP      DI, BX  ; [F40D9: 3B FB]
    JZ       loc_08a9  ; [F40DB: 74 0C]
loc_089d:
    STOSW  ; [F40DD: AB]
    CMP      DI, BX  ; [F40DE: 3B FB]
    JZ       loc_08c7  ; [F40E0: 74 25]
loc_08a2:
    STOSW  ; [F40E2: AB]
    CMP      DI, BX  ; [F40E3: 3B FB]
    JZ       loc_08e5  ; [F40E5: 74 3E]
loc_08a7:
    JMP SHORT     ram_write_loop  ; [F40E7: EB ED]

loc_08a9:
    MOV      CH, AL  ; [F40E9: 8A E8]
    MOV      AX, ES  ; [F40EB: 8C C0]
    CMP      AX, 01000h  ; [F40ED: 3D 00 10]
    JNZ      loc_08b5  ; [F40F0: 75 03]
    MOV      BX, 0000Ah  ; [F40F2: BB 0A 00]
loc_08b5:
    CMP      AX, WORD PTR 00000h  ; [F40F5: 3D 00 00]
    JZ       loc_0903  ; [F40F8: 74 49]
    SUB      AX, 01000h  ; [F40FA: 2D 00 10]
    MOV      ES, AX  ; [F40FD: 8E C0]
    MOV      AL, CH  ; [F40FF: 8A C5]
    MOV      AH, AL  ; [F4101: 8A E0]
    NOT      AH  ; [F4103: F6 D4]
    JMP SHORT     loc_089d  ; [F4105: EB D6]

loc_08c7:
    MOV      CH, AL  ; [F4107: 8A E8]
    MOV      AX, ES  ; [F4109: 8C C0]
    CMP      AX, 01000h  ; [F410B: 3D 00 10]
    JNZ      loc_08d3  ; [F410E: 75 03]
    MOV      BX, 0000Ah  ; [F4110: BB 0A 00]
loc_08d3:
    CMP      AX, WORD PTR 00000h  ; [F4113: 3D 00 00]
    JZ       loc_0903  ; [F4116: 74 2B]
    SUB      AX, 01000h  ; [F4118: 2D 00 10]
    MOV      ES, AX  ; [F411B: 8E C0]
    MOV      AL, CH  ; [F411D: 8A C5]
    MOV      AH, AL  ; [F411F: 8A E0]
    NOT      AH  ; [F4121: F6 D4]
    JMP SHORT     loc_08a2  ; [F4123: EB BD]

loc_08e5:
    MOV      CH, AL  ; [F4125: 8A E8]
    MOV      AX, ES  ; [F4127: 8C C0]
    CMP      AX, 01000h  ; [F4129: 3D 00 10]
    JNZ      loc_08f1  ; [F412C: 75 03]
    MOV      BX, 0000Ah  ; [F412E: BB 0A 00]
loc_08f1:
    CMP      AX, WORD PTR 00000h  ; [F4131: 3D 00 00]
    JZ       loc_0903  ; [F4134: 74 0D]
    SUB      AX, 01000h  ; [F4136: 2D 00 10]
    MOV      ES, AX  ; [F4139: 8E C0]
    MOV      AL, CH  ; [F413B: 8A C5]
    MOV      AH, AL  ; [F413D: 8A E0]
    NOT      AH  ; [F413F: F6 D4]
    JMP SHORT     loc_08a7  ; [F4141: EB A4]

loc_0903:
    MOV      BX, 0FFFEh  ; [F4143: BB FE FF]
    MOV      DS, DX  ; [F4146: 8E DA]
    MOV      SI, 0FFFFh  ; [F4148: BE FF FF]
    MOV      AX, 055AAh  ; [F414B: B8 AA 55]
    DEC      SI  ; [F414E: 4E]
    CMP      CL, 00002h  ; [F414F: 80 F9 02]
    JZ       loc_0916  ; [F4152: 74 02]
    NOT      AX  ; [F4154: F7 D0]
loc_0916:
    MOV      DX, AX  ; [F4156: 8B D0]

; ----------------------------------------------------------------------------
; ram_verify_loop (ROM: 4158h, FB84:0918h)
; ----------------------------------------------------------------------------
ram_verify_loop:
    LODSW  ; [F4158: AD]
    CMP      AX, DX  ; [F4159: 3B C2]
    JNZ      error_ram_memory  ; [F415B: 75 6B]
    CMP      SI, BX  ; [F415D: 3B F3]
    JZ       loc_0937  ; [F415F: 74 16]
loc_0921:
    LODSW  ; [F4161: AD]
    CMP      AX, DX  ; [F4162: 3B C2]
    JNZ      error_ram_memory  ; [F4164: 75 62]
    CMP      SI, BX  ; [F4166: 3B F3]
    JZ       loc_094d  ; [F4168: 74 23]
loc_092a:
    LODSW  ; [F416A: AD]
    CMP      AX, DX  ; [F416B: 3B C2]
    JNZ      error_ram_memory  ; [F416D: 75 59]
    CMP      SI, BX  ; [F416F: 3B F3]
    JZ       loc_0963  ; [F4171: 74 30]
loc_0933:
    NOT      DX  ; [F4173: F7 D2]
    JMP SHORT     ram_verify_loop  ; [F4175: EB E1]

loc_0937:
    MOV      AX, DS  ; [F4177: 8C D8]
    CMP      AX, 01000h  ; [F4179: 3D 00 10]
    JNZ      loc_0941  ; [F417C: 75 03]
    MOV      BX, 0000Ah  ; [F417E: BB 0A 00]
loc_0941:
    CMP      AX, WORD PTR 00000h  ; [F4181: 3D 00 00]
    JZ       loc_0979  ; [F4184: 74 33]
    SUB      AX, 01000h  ; [F4186: 2D 00 10]
    MOV      DS, AX  ; [F4189: 8E D8]
    JMP SHORT     loc_0921  ; [F418B: EB D4]

loc_094d:
    MOV      AX, DS  ; [F418D: 8C D8]
    CMP      AX, 01000h  ; [F418F: 3D 00 10]
    JNZ      loc_0957  ; [F4192: 75 03]
    MOV      BX, 0000Ah  ; [F4194: BB 0A 00]
loc_0957:
    CMP      AX, WORD PTR 00000h  ; [F4197: 3D 00 00]
    JZ       loc_0979  ; [F419A: 74 1D]
    SUB      AX, 01000h  ; [F419C: 2D 00 10]
    MOV      DS, AX  ; [F419F: 8E D8]
    JMP SHORT     loc_092a  ; [F41A1: EB C7]

loc_0963:
    MOV      AX, DS  ; [F41A3: 8C D8]
    CMP      AX, 01000h  ; [F41A5: 3D 00 10]
    JNZ      loc_096d  ; [F41A8: 75 03]
    MOV      BX, 0000Ah  ; [F41AA: BB 0A 00]
loc_096d:
    CMP      AX, WORD PTR 00000h  ; [F41AD: 3D 00 00]
    JZ       loc_0979  ; [F41B0: 74 07]
    SUB      AX, 01000h  ; [F41B2: 2D 00 10]
    MOV      DS, AX  ; [F41B5: 8E D8]
    JMP SHORT     loc_0933  ; [F41B7: EB BA]

loc_0979:
    DEC      CL  ; [F41B9: FE C9]
    CMP      CL, 00000h  ; [F41BB: 80 F9 00]
    JZ       ram_test_passed  ; [F41BE: 74 0C]
    MOV      AX, 055AAh  ; [F41C0: B8 AA 55]
    NOT      AX  ; [F41C3: F7 D0]
    JMP      NEAR PTR loc_0871  ; [F41C5: E9 E9 FE]

; ----------------------------------------------------------------------------
; error_ram_memory (ROM: 41C8h, FB84:0988h)
; ----------------------------------------------------------------------------
error_ram_memory:
    INC      SI  ; [F41C8: 46]
    INC      SI  ; [F41C9: 46]
    JMP SHORT     loc_0991  ; [F41CA: EB 05]

; ----------------------------------------------------------------------------
; ram_test_passed (ROM: 41CCh, FB84:098Ch)
; ----------------------------------------------------------------------------
ram_test_passed:
    MOV      AL, 00000h  ; [F41CC: B0 00]
    JMP      NEAR PTR post_ram_test_return  ; [F41CE: E9 B3 00]

loc_0991:
    PUSH     AX  ; [F41D1: 50]
    PUSH     DX  ; [F41D2: 52]
    PUSH     SI  ; [F41D3: 56]
    PUSH     DS  ; [F41D4: 1E]
    MOV      AX, CS:WORD PTR [00000h]  ; [F41D5: 2E A1 00 00]
    MOV      DS, AX  ; [F41D9: 8E D8]
    MOV      BX, 021E9h  ; [F41DB: BB E9 21]
    MOV      CX, 00011h  ; [F41DE: B9 11 00]
loc_09a1:
    MOV      AL, BYTE PTR [BX]  ; [F41E1: 8A 07]
    CALL     char_out_helper  ; [F41E3: E8 E1 F7]
    INC      BX  ; [F41E6: 43]
    LOOP     loc_09a1  ; [F41E7: E2 F8]
    MOV      BX, 023CDh  ; [F41E9: BB CD 23]
    MOV      CX, 00008h  ; [F41EC: B9 08 00]
loc_09af:
    MOV      AL, BYTE PTR [BX]  ; [F41EF: 8A 07]
    CALL     char_out_helper  ; [F41F1: E8 D3 F7]
    INC      BX  ; [F41F4: 43]
    LOOP     loc_09af  ; [F41F5: E2 F8]
    POP      CX  ; [F41F7: 59]
    MOV      AX, CS:WORD PTR [00002h]  ; [F41F8: 2E A1 02 00]
    MOV      DS, AX  ; [F41FC: 8E D8]
    MOV      WORD PTR [00127h], CX  ; [F41FE: 89 0E 27 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4202: 2E A1 00 00]
    MOV      DS, AX  ; [F4206: 8E D8]
    MOV      DI, 009CEh  ; [F4208: BF CE 09]
    JMP      NEAR PTR serial_tx_hex_word  ; [F420B: E9 71 F7]

post_screen_dump_subcode:
    MOV      AL, 0003Ah  ; [F420E: B0 3A]
    CALL     char_out_helper  ; [F4210: E8 B4 F7]
    POP      CX  ; [F4213: 59]
    MOV      AX, CS:WORD PTR [00002h]  ; [F4214: 2E A1 02 00]
    MOV      DS, AX  ; [F4218: 8E D8]
    MOV      WORD PTR [00121h], CX  ; [F421A: 89 0E 21 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F421E: 2E A1 00 00]
    MOV      DS, AX  ; [F4222: 8E D8]
    MOV      DI, 009EAh  ; [F4224: BF EA 09]
    JMP      NEAR PTR serial_tx_hex_word  ; [F4227: E9 55 F7]

post_screen_dump_count:
    MOV      BX, 023D5h  ; [F422A: BB D5 23]
    MOV      CX, 00008h  ; [F422D: B9 08 00]
loc_09f0:
    MOV      AL, BYTE PTR [BX]  ; [F4230: 8A 07]
    CALL     char_out_helper  ; [F4232: E8 92 F7]
    INC      BX  ; [F4235: 43]
    LOOP     loc_09f0  ; [F4236: E2 F8]
    POP      CX  ; [F4238: 59]
    MOV      AX, CS:WORD PTR [00002h]  ; [F4239: 2E A1 02 00]
    MOV      DS, AX  ; [F423D: 8E D8]
    MOV      WORD PTR [00123h], CX  ; [F423F: 89 0E 23 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4243: 2E A1 00 00]
    MOV      DS, AX  ; [F4247: 8E D8]
    MOV      DI, 00A0Fh  ; [F4249: BF 0F 0A]
    JMP      NEAR PTR serial_tx_hex_word  ; [F424C: E9 30 F7]

post_screen_dump_device:
    MOV      BX, 023DDh  ; [F424F: BB DD 23]
    MOV      CX, 00008h  ; [F4252: B9 08 00]
loc_0a15:
    MOV      AL, BYTE PTR [BX]  ; [F4255: 8A 07]
    CALL     char_out_helper  ; [F4257: E8 6D F7]
    INC      BX  ; [F425A: 43]
    LOOP     loc_0a15  ; [F425B: E2 F8]
    POP      CX  ; [F425D: 59]
    MOV      AX, CS:WORD PTR [00002h]  ; [F425E: 2E A1 02 00]
    MOV      DS, AX  ; [F4262: 8E D8]
    MOV      WORD PTR [00125h], CX  ; [F4264: 89 0E 25 01]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4268: 2E A1 00 00]
    MOV      DS, AX  ; [F426C: 8E D8]
    MOV      DI, 00A34h  ; [F426E: BF 34 0A]
    JMP      NEAR PTR serial_tx_hex_word  ; [F4271: E9 0B F7]

post_screen_dump_crlf:
    MOV      BX, 023BDh  ; [F4274: BB BD 23]
    MOV      CX, 00002h  ; [F4277: B9 02 00]
loc_0a3a:
    MOV      AL, BYTE PTR [BX]  ; [F427A: 8A 07]
    CALL     char_out_helper  ; [F427C: E8 48 F7]
    INC      BX  ; [F427F: 43]
    LOOP     loc_0a3a  ; [F4280: E2 F8]
    MOV      AL, 00002h  ; [F4282: B0 02]

; ----------------------------------------------------------------------------
; post_ram_test_return (ROM: 4284h, FB84:0A44h)
; ----------------------------------------------------------------------------
post_ram_test_return:
    PUSH     AX  ; [F4284: 50]
    MOV      AX, CS:WORD PTR [00002h]  ; [F4285: 2E A1 02 00]
    MOV      DS, AX  ; [F4289: 8E D8]
    POP      AX  ; [F428B: 58]
    MOV      BYTE PTR [00120h], AL  ; [F428C: A2 20 01]

; ----------------------------------------------------------------------------
; skip_memtest_dest (ROM: 428Fh, FB84:0A4Fh)
; ----------------------------------------------------------------------------
skip_memtest_dest:
    MOV      AX, CS:WORD PTR [00002h]  ; [F428F: 2E A1 02 00]
    MOV      DS, AX  ; [F4293: 8E D8]
    POP      AX  ; [F4295: 58]
    MOV      WORD PTR [00130h], AX  ; [F4296: A3 30 01]
    POP      AX  ; [F4299: 58]
    MOV      WORD PTR [0012Dh], AX  ; [F429A: A3 2D 01]
    JMP      NEAR PTR init_video_buffers_and_selftest  ; [F429D: E9 77 01]

; ----------------------------------------------------------------------------
; isr_82730_command_done (ROM: 42A0h, FB84:0A60h)
; ----------------------------------------------------------------------------
isr_82730_command_done:
    PUSH     AX  ; [F42A0: 50]
    PUSH     BX  ; [F42A1: 53]
    PUSH     DX  ; [F42A2: 52]
    PUSH     SI  ; [F42A3: 56]
    PUSH     ES  ; [F42A4: 06]
    PUSH     DS  ; [F42A5: 1E]
    MOV      AX, CS:WORD PTR [00002h]  ; [F42A6: 2E A1 02 00]
    MOV      DS, AX  ; [F42AA: 8E D8]
    MOV      AX, 03000h  ; [F42AC: B8 00 30]
    MOV      ES, AX  ; [F42AF: 8E C0]
    MOV      BX, 02000h  ; [F42B1: BB 00 20]
loc_0a74:
    MOV      AL, 00001h  ; [F42B4: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F42B6: F0 26 86 07]
    CMP      AL, 00001h  ; [F42BA: 3C 01]
    JZ       loc_0a74  ; [F42BC: 74 F6]
    INC      BX  ; [F42BE: 43]
    MOV      ES:BYTE PTR [BX], 00008h  ; [F42BF: 26 C6 07 08]
    MOV      DX, 00240h  ; [F42C3: BA 40 02]
    OUT      DX, AX  ; [F42C6: EF]
    DEC      BX  ; [F42C7: 4B]
    MOV      SI, 00014h  ; [F42C8: BE 14 00]
    MOV      AX, ES:WORD PTR [BX+SI]  ; [F42CB: 26 8B 00]
    TEST     AX, 00065h  ; [F42CE: A9 65 00]
    JNZ      loc_0a9c  ; [F42D1: 75 09]
    MOV      AX, WORD PTR [00135h]  ; [F42D3: A1 35 01]
    INC      AX  ; [F42D6: 40]
    MOV      WORD PTR [00135h], AX  ; [F42D7: A3 35 01]
    JMP SHORT     loc_0aa4  ; [F42DA: EB 08]

loc_0a9c:
    MOV      WORD PTR [00125h], AX  ; [F42DC: A3 25 01]
    MOV      BYTE PTR [00120h], 00010h  ; [F42DF: C6 06 20 01 10]
loc_0aa4:
    MOV      DX, 00230h  ; [F42E4: BA 30 02]
    OUT      DX, AX  ; [F42E7: EF]
    CALL     issue_82730_channel_attention  ; [F42E8: E8 3A 00]
    MOV      WORD PTR [00139h], AX  ; [F42EB: A3 39 01]
    POP      DS  ; [F42EE: 1F]
    POP      ES  ; [F42EF: 07]
    POP      SI  ; [F42F0: 5E]
    POP      DX  ; [F42F1: 5A]
    POP      BX  ; [F42F2: 5B]
    POP      AX  ; [F42F3: 58]
    IRET  ; [F42F4: CF]

isr_default_trap:
    MOV      BYTE PTR [00120h], 00008h  ; [F42F5: C6 06 20 01 08]
    IRET  ; [F42FA: CF]

isr_82730_attention_done:
    PUSH     AX  ; [F42FB: 50]
    CALL     issue_82730_channel_attention  ; [F42FC: E8 26 00]
    POP      AX  ; [F42FF: 58]
    IRET  ; [F4300: CF]

isr_nmi:
    PUSH     AX  ; [F4301: 50]
    PUSH     CX  ; [F4302: 51]
    MOV      CX, 00002h  ; [F4303: B9 02 00]
loc_0ac6:
    MOV      AX, 003E8h  ; [F4306: B8 E8 03]
    CALL     beep_speaker_tone_ax  ; [F4309: E8 CE F9]
    MOV      AX, 0C350h  ; [F430C: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F430F: E8 EC 00]
    LOOP     loc_0ac6  ; [F4312: E2 F2]
    POP      CX  ; [F4314: 59]
    POP      AX  ; [F4315: 58]
    IRET  ; [F4316: CF]

isr_hardware_irq_default:
    PUSH     AX  ; [F4317: 50]
    CALL     issue_82730_channel_attention  ; [F4318: E8 0A 00]
    MOV      WORD PTR [00121h], AX  ; [F431B: A3 21 01]
    MOV      BYTE PTR [00120h], 00005h  ; [F431E: C6 06 20 01 05]
    POP      AX  ; [F4323: 58]
    IRET  ; [F4324: CF]

; ----------------------------------------------------------------------------
; issue_82730_channel_attention (ROM: 4325h, FB84:0AE5h)
; ----------------------------------------------------------------------------
issue_82730_channel_attention:
    PUSH     CX  ; [F4325: 51]
    PUSH     DX  ; [F4326: 52]
    MOV      DX, 00000h  ; [F4327: BA 00 00]
    MOV      AL, 0000Bh  ; [F432A: B0 0B]
    OUT      DX, AL  ; [F432C: EE]
    IN       AL, DX  ; [F432D: EC]
    MOV      AH, 000FFh  ; [F432E: B4 FF]
loc_0af0:
    INC      AH  ; [F4330: FE C4]
    CMP      AH, 00008h  ; [F4332: 80 FC 08]
    JZ       loc_0b07  ; [F4335: 74 10]
    SHR      AL, 00001h  ; [F4337: D0 E8]
    JNC      loc_0af0  ; [F4339: 73 F5]
    MOV      CH, 00000h  ; [F433B: B5 00]
    MOV      CL, AH  ; [F433D: 8A CC]
    ADD      CL, 00020h  ; [F433F: 80 C1 20]
    MOV      AL, 00020h  ; [F4342: B0 20]
    OUT      DX, AL  ; [F4344: EE]
    JMP SHORT     loc_0b1f  ; [F4345: EB 18]

loc_0b07:
    MOV      DX, 0FF2Ch  ; [F4347: BA 2C FF]
    IN       AX, DX  ; [F434A: ED]
    MOV      AH, 000FFh  ; [F434B: B4 FF]
loc_0b0d:
    INC      AH  ; [F434D: FE C4]
    CMP      AH, 00008h  ; [F434F: 80 FC 08]
    JZ       loc_0b18  ; [F4352: 74 04]
    SHR      AL, 00001h  ; [F4354: D0 E8]
    JNC      loc_0b0d  ; [F4356: 73 F5]
loc_0b18:
    MOV      CH, 00000h  ; [F4358: B5 00]
    MOV      CL, AH  ; [F435A: 8A CC]
    ADD      CL, 00008h  ; [F435C: 80 C1 08]
loc_0b1f:
    MOV      DX, 0FF22h  ; [F435F: BA 22 FF]
    MOV      AX, 08000h  ; [F4362: B8 00 80]
    OUT      DX, AX  ; [F4365: EF]
    POP      DX  ; [F4366: 5A]
    MOV      AX, CX  ; [F4367: 8B C1]
    POP      CX  ; [F4369: 59]
    RETN  ; [F436A: C3]

; ----------------------------------------------------------------------------
; setup_interrupt_vectors (ROM: 436Bh, FB84:0B2Bh)
; ----------------------------------------------------------------------------
setup_interrupt_vectors:
    PUSH     AX  ; [F436B: 50]
    PUSH     CX  ; [F436C: 51]
    PUSH     SI  ; [F436D: 56]
    PUSH     DI  ; [F436E: 57]
    PUSH     DS  ; [F436F: 1E]
    PUSH     ES  ; [F4370: 06]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4371: 2E A1 00 00]
    MOV      DS, AX  ; [F4375: 8E D8]
    CLD  ; [F4377: FC]
    MOV      SI, 02248h  ; [F4378: BE 48 22]
    MOV      DI, 00000h  ; [F437B: BF 00 00]
    MOV      ES, DI  ; [F437E: 8E C7]
    MOV      CX, 00050h  ; [F4380: B9 50 00]
    JMP SHORT     loc_0b45  ; [F4383: EB 00]

loc_0b45:
    REP MOVSB  ; [F4385: F3 A4]
    MOV      SI, 02298h  ; [F4387: BE 98 22]
    MOV      DI, 00080h  ; [F438A: BF 80 00]
    MOV      CX, 00020h  ; [F438D: B9 20 00]
    JMP SHORT     loc_0b52  ; [F4390: EB 00]

loc_0b52:
    REP MOVSB  ; [F4392: F3 A4]
    POP      ES  ; [F4394: 07]
    POP      DS  ; [F4395: 1F]
    POP      DI  ; [F4396: 5F]
    POP      SI  ; [F4397: 5E]
    POP      CX  ; [F4398: 59]
    POP      AX  ; [F4399: 58]
    RETN  ; [F439A: C3]

; ----------------------------------------------------------------------------
; clear_memory_words (ROM: 439Bh, FB84:0B5Bh)
; ----------------------------------------------------------------------------
clear_memory_words:
    PUSH     ES  ; [F439B: 06]
    PUSH     DI  ; [F439C: 57]
    CLD  ; [F439D: FC]
    MOV      DI, AX  ; [F439E: 8B F8]
    MOV      AX, CS:WORD PTR [00002h]  ; [F43A0: 2E A1 02 00]
    MOV      ES, AX  ; [F43A4: 8E C0]
    XOR      AX, AX  ; [F43A6: 33 C0]
loc_0b68:
    STOSW  ; [F43A8: AB]
    INC      AX  ; [F43A9: 40]
    LOOP     loc_0b68  ; [F43AA: E2 FC]
    POP      DI  ; [F43AC: 5F]
    POP      ES  ; [F43AD: 07]
    RETN  ; [F43AE: C3]

; ----------------------------------------------------------------------------
; zero_memory_words (ROM: 43AFh, FB84:0B6Fh)
; Nulstiller CX ord i segment 0000h fra offset AX (REP STOSW)
; ----------------------------------------------------------------------------
zero_memory_words:
    PUSH     ES  ; [F43AF: 06]
    PUSH     DI  ; [F43B0: 57]
    CLD  ; [F43B1: FC]
    MOV      DI, AX  ; [F43B2: 8B F8]
    MOV      AX, CS:WORD PTR [00002h]  ; [F43B4: 2E A1 02 00]
    MOV      ES, AX  ; [F43B8: 8E C0]
    XOR      AX, AX  ; [F43BA: 33 C0]
    REP STOSW  ; [F43BC: F3 AB]
    POP      DI  ; [F43BE: 5F]
    POP      ES  ; [F43BF: 07]
    RETN  ; [F43C0: C3]

; ----------------------------------------------------------------------------
; compare_memory_words (ROM: 43C1h, FB84:0B81h)
; Sammenligner CX ord mellem 0000:AX og 0000:BX; logger fejl ved uoverensstemmelse
; ----------------------------------------------------------------------------
compare_memory_words:
    PUSH     DI  ; [F43C1: 57]
    PUSH     SI  ; [F43C2: 56]
    MOV      SI, AX  ; [F43C3: 8B F0]
    MOV      DI, BX  ; [F43C5: 8B FB]
    PUSH     ES  ; [F43C7: 06]
    MOV      AL, 00000h  ; [F43C8: B0 00]
    TEST     WORD PTR [0012Dh], 00400h  ; [F43CA: F7 06 2D 01 00 04]
    JNZ      loc_0bba  ; [F43D0: 75 28]
    MOV      AX, CS:WORD PTR [00002h]  ; [F43D2: 2E A1 02 00]
    MOV      ES, AX  ; [F43D6: 8E C0]
    CLD  ; [F43D8: FC]
    REP CMPSW  ; [F43D9: F3 A7]
    MOV      AL, 00000h  ; [F43DB: B0 00]
    CMP      CX, 00000h  ; [F43DD: 83 F9 00]
    JZ       loc_0bba  ; [F43E0: 74 18]
    SUB      DI, 00002h  ; [F43E2: 83 EF 02]
    SUB      SI, 00002h  ; [F43E5: 83 EE 02]
    MOV      AX, WORD PTR [DI]  ; [F43E8: 8B 05]
    MOV      WORD PTR [00125h], AX  ; [F43EA: A3 25 01]
    MOV      AX, WORD PTR [SI]  ; [F43ED: 8B 04]
    MOV      WORD PTR [00123h], AX  ; [F43EF: A3 23 01]
    SUB      DI, BX  ; [F43F2: 2B FB]
    MOV      WORD PTR [00121h], DI  ; [F43F4: 89 3E 21 01]
    MOV      AL, 000FFh  ; [F43F8: B0 FF]
loc_0bba:
    POP      ES  ; [F43FA: 07]
    POP      SI  ; [F43FB: 5E]
    POP      DI  ; [F43FC: 5F]
    RETN  ; [F43FD: C3]

; ----------------------------------------------------------------------------
; busy_loop_delay_ax (ROM: 43FEh, FB84:0BBEh)
; ----------------------------------------------------------------------------
busy_loop_delay_ax:
    PUSH     CX  ; [F43FE: 51]
loc_0bbf:
    MOV      CL, 000F0h  ; [F43FF: B1 F0]
    SHR      CL, CL  ; [F4401: D2 E9]
    DEC      AX  ; [F4403: 48]
    JNZ      loc_0bbf  ; [F4404: 75 F9]
    POP      CX  ; [F4406: 59]
    RETN  ; [F4407: C3]

; ----------------------------------------------------------------------------
; timer_tick_wait_ax (ROM: 4408h, FB84:0BC8h)
; ----------------------------------------------------------------------------
timer_tick_wait_ax:
    MOV      WORD PTR [00135h], 00000h  ; [F4408: C7 06 35 01 00 00]
    STI  ; [F440E: FB]
loc_0bcf:
    CMP      AX, WORD PTR [00135h]  ; [F440F: 3B 06 35 01]
    JA       loc_0bcf  ; [F4413: 77 FA]
    CLI  ; [F4415: FA]
    RETN  ; [F4416: C3]

; ----------------------------------------------------------------------------
; init_video_buffers_and_selftest (ROM: 4417h, FB84:0BD7h)
; ----------------------------------------------------------------------------
init_video_buffers_and_selftest:
    CLI  ; [F4417: FA]
    MOV      AX, 01000h  ; [F4418: B8 00 10]
    MOV      SS, AX  ; [F441B: 8E D0]
    MOV      SP, 00320h  ; [F441D: BC 20 03]
    MOV      BP, SP  ; [F4420: 8B EC]
    MOV      AX, 0D000h  ; [F4422: B8 00 D0]
    MOV      DS, AX  ; [F4425: 8E D8]
    MOV      AX, 03000h  ; [F4427: B8 00 30]
    MOV      ES, AX  ; [F442A: 8E C0]
    MOV      SI, 02000h  ; [F442C: BE 00 20]
    MOV      DI, 02000h  ; [F442F: BF 00 20]
    MOV      CX, 02000h  ; [F4432: B9 00 20]
    CLD  ; [F4435: FC]
    JMP SHORT     loc_0bf8  ; [F4436: EB 00]

loc_0bf8:
    REP MOVSW  ; [F4438: F3 A5]
    MOV      AX, 0D000h  ; [F443A: B8 00 D0]
    MOV      ES, AX  ; [F443D: 8E C0]
    MOV      BX, 02000h  ; [F443F: BB 00 20]
loc_0c02:
    MOV      AL, 00001h  ; [F4442: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F4444: F0 26 86 07]
    CMP      AL, 00001h  ; [F4448: 3C 01]
    JZ       loc_0c02  ; [F444A: 74 F6]
    MOV      ES:BYTE PTR 00001h[BX], 00003h  ; [F444C: 26 C6 47 01 03]
    MOV      DX, 00240h  ; [F4451: BA 40 02]
    OUT      DX, AX  ; [F4454: EF]
    MOV      AX, 0D000h  ; [F4455: B8 00 D0]
    MOV      ES, AX  ; [F4458: 8E C0]
    MOV      DI, 00000h  ; [F445A: BF 00 00]
    MOV      CX, 01000h  ; [F445D: B9 00 10]
    MOV      DX, 00072h  ; [F4460: BA 72 00]
    IN       AL, DX  ; [F4463: EC]
    AND      AL, 00040h  ; [F4464: 24 40]
    JNZ      loc_0c2c  ; [F4466: 75 04]
    MOV      BL, 000FFh  ; [F4468: B3 FF]
    JMP SHORT     loc_0c31  ; [F446A: EB 05]

loc_0c2c:
    MOV      BL, 0003Fh  ; [F446C: B3 3F]
    MOV      CX, 00800h  ; [F446E: B9 00 08]
loc_0c31:
    MOV      AX, ES:WORD PTR [DI]  ; [F4471: 26 8B 05]
    MOV      AL, BL  ; [F4474: 8A C3]
    MOV      ES:WORD PTR [DI], AX  ; [F4476: 26 89 05]
    INC      DI  ; [F4479: 47]
    INC      DI  ; [F447A: 47]
    LOOP     loc_0c31  ; [F447B: E2 F4]
    IN       AL, DX  ; [F447D: EC]
    AND      AL, 00040h  ; [F447E: 24 40]
    JZ       loc_0c4b  ; [F4480: 74 09]
    MOV      DI, 00BF8h  ; [F4482: BF F8 0B]
    MOV      AX, 0FFBFh  ; [F4485: B8 BF FF]
    MOV      ES:WORD PTR [DI], AX  ; [F4488: 26 89 05]
loc_0c4b:
    MOV      AX, 03000h  ; [F448B: B8 00 30]
    MOV      DS, AX  ; [F448E: 8E D8]
    MOV      BX, 02000h  ; [F4490: BB 00 20]
    MOV      AX, 00003h  ; [F4493: B8 03 00]
    MOV      WORD PTR 00008h[BX], AX  ; [F4496: 89 47 08]
    MOV      WORD PTR 0000Ch[BX], AX  ; [F4499: 89 47 0C]
    MOV      WORD PTR 00010h[BX], AX  ; [F449C: 89 47 10]
    MOV      WORD PTR 00020h[BX], AX  ; [F449F: 89 47 20]
    MOV      WORD PTR 00024h[BX], AX  ; [F44A2: 89 47 24]
    ADD      BX, 00054h  ; [F44A5: 83 C3 54]
    MOV      WORD PTR 00002h[BX], AX  ; [F44A8: 89 47 02]
    MOV      WORD PTR 00006h[BX], AX  ; [F44AB: 89 47 06]
    MOV      BX, 02000h  ; [F44AE: BB 00 20]
    MOV      ES:WORD PTR 00010h[BX], AX  ; [F44B1: 26 89 47 10]
loc_0c75:
    MOV      AL, 00001h  ; [F44B5: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F44B7: F0 26 86 07]
    CMP      AL, 00001h  ; [F44BB: 3C 01]
    JZ       loc_0c75  ; [F44BD: 74 F6]
    MOV      ES:BYTE PTR 00001h[BX], 00005h  ; [F44BF: 26 C6 47 01 05]
    MOV      DX, 00240h  ; [F44C4: BA 40 02]
    OUT      DX, AX  ; [F44C7: EF]
    MOV      AX, 03000h  ; [F44C8: B8 00 30]
    MOV      ES, AX  ; [F44CB: 8E C0]
loc_0c8d:
    MOV      AL, 00001h  ; [F44CD: B0 01]
    LOCK XCHG     ES:BYTE PTR [BX], AL  ; [F44CF: F0 26 86 07]
    CMP      AL, 00001h  ; [F44D3: 3C 01]
    JZ       loc_0c8d  ; [F44D5: 74 F6]
    MOV      ES:BYTE PTR 00001h[BX], 00001h  ; [F44D7: 26 C6 47 01 01]
    MOV      DX, 00240h  ; [F44DC: BA 40 02]
    OUT      DX, AX  ; [F44DF: EF]
    MOV      AX, CS:WORD PTR [00002h]  ; [F44E0: 2E A1 02 00]
    MOV      DS, AX  ; [F44E4: 8E D8]
    MOV      AX, CS:WORD PTR [00000h]  ; [F44E6: 2E A1 00 00]
    MOV      ES, AX  ; [F44EA: 8E C0]
    CALL     setup_interrupt_vectors  ; [F44EC: E8 7C FE]
    CALL     detect_hardware_config  ; [F44EF: E8 2B 05]
    TEST     WORD PTR [0012Dh], 00200h  ; [F44F2: F7 06 2D 01 00 02]
    JNZ      start_bootloader_sequence  ; [F44F8: 75 6E]
    MOV      BYTE PTR [0012Fh], 00000h  ; [F44FA: C6 06 2F 01 00]
    MOV      BYTE PTR [00132h], 00000h  ; [F44FF: C6 06 32 01 00]
    MOV      BYTE PTR [00065h], 000AAh  ; [F4504: C6 06 65 00 AA]
    MOV      AL, 00000h  ; [F4509: B0 00]
    MOV      AH, 00018h  ; [F450B: B4 18]
    CALL     set_cursor_pos  ; [F450D: E8 A9 F5]
    MOV      AX, 02396h  ; [F4510: B8 96 23]
    MOV      CX, 0FFFFh  ; [F4513: B9 FF FF]
    CALL     print_string_es_ax  ; [F4516: E8 D3 F6]
    MOV      AX, 021FCh  ; [F4519: B8 FC 21]
    MOV      CX, 0000Dh  ; [F451C: B9 0D 00]
    CALL     print_string_es_ax  ; [F451F: E8 CA F6]
    CALL     clear_screen_or_cursor  ; [F4522: E8 DA F4]
    CALL     cursor_blink_handler  ; [F4525: E8 6C 06]
    MOV      AX, 00400h  ; [F4528: B8 00 04]
    MOV      CX, 01000h  ; [F452B: B9 00 10]
    CALL     clear_memory_words  ; [F452E: E8 6A FE]
    CALL     selftest_status_display  ; [F4531: E8 5B 07]
    MOV      AX, 00006h  ; [F4534: B8 06 00]
    CALL     timer_tick_wait_ax  ; [F4537: E8 CE FE]
    MOV      BYTE PTR [00120h], 00000h  ; [F453A: C6 06 20 01 00]

; ----------------------------------------------------------------------------
; selftest_countdown_loop (ROM: 453Fh, FB84:0CFFh)
; ----------------------------------------------------------------------------
selftest_countdown_loop:
    STI  ; [F453F: FB]
    NOP  ; [F4540: 90]
    CLI  ; [F4541: FA]
    MOV      AX, WORD PTR [0012Dh]  ; [F4542: A1 2D 01]
    TEST     AX, 04000h  ; [F4545: A9 00 40]
    JNZ      loc_0d43  ; [F4548: 75 39]
    INC      AL  ; [F454A: FE C0]
    CMP      AL, 0000Bh  ; [F454C: 3C 0B]
    JC       loc_0d43  ; [F454E: 72 33]
    TEST     AX, 01000h  ; [F4550: A9 00 10]
    JNZ      start_bootloader_sequence  ; [F4553: 75 13]
    MOV      DX, 0000Fh  ; [F4555: BA 0F 00]
    CMP      AL, DL  ; [F4558: 3A C2]
    JC       loc_0d43  ; [F455A: 72 27]
    XOR      AL, AL  ; [F455C: 32 C0]
    PUSH     AX  ; [F455E: 50]
    MOV      AX, 00078h  ; [F455F: B8 78 00]
    CALL     timer_tick_wait_ax  ; [F4562: E8 A3 FE]
    POP      AX  ; [F4565: 58]
    JMP SHORT     loc_0d43  ; [F4566: EB 1B]

; ----------------------------------------------------------------------------
; start_bootloader_sequence (ROM: 4568h, FB84:0D28h)
; ----------------------------------------------------------------------------
start_bootloader_sequence:
    MOV      AH, 00001h  ; [F4568: B4 01]
    MOV      AL, 00015h  ; [F456A: B0 15]
    MOV      CL, 000FFh  ; [F456C: B1 FF]
    CALL     boot_setup_memory_params  ; [F456E: E8 0A 31]
    MOV      AX, 09000h  ; [F4571: B8 00 90]
    OR       AX, 00100h  ; [F4574: 0D 00 01]
    MOV      WORD PTR [0012Dh], AX  ; [F4577: A3 2D 01]
    CALL     clear_screen_or_cursor  ; [F457A: E8 82 F4]
    CALL     mute_sound_chip  ; [F457D: E8 F6 06]
    JMP      NEAR PTR bootloader_main_entry  ; [F4580: E9 BD 19]

loc_0d43:
    MOV      WORD PTR [0012Dh], AX  ; [F4583: A3 2D 01]
    CALL     selftest_check_keyboard  ; [F4586: E8 C7 03]
    CALL     selftest_poll_devices  ; [F4589: E8 24 07]
    CALL     cursor_blink_handler  ; [F458C: E8 05 06]
    JMP SHORT     selftest_countdown_loop  ; [F458F: EB AE]

; ----------------------------------------------------------------------------
; ascii_hex_digits_table (ROM: 4591h, FB84:0D51h)
; ASCII heksadecimale cifre opslagstabel (FB84:0D8D, FB84:22EC)
; ----------------------------------------------------------------------------
ascii_hex_digits_table DB  '0123456789ABCDEF'  ; [0D51h]

; ----------------------------------------------------------------------------
; snooper_read_hex_input (ROM: 45A1h, FB84:0D61h)
; ----------------------------------------------------------------------------
snooper_read_hex_input:
    PUSH     BX  ; [F45A1: 53]
    PUSH     CX  ; [F45A2: 51]
    PUSH     DX  ; [F45A3: 52]
    PUSH     SI  ; [F45A4: 56]
    MOV      DI, 0FFFFh  ; [F45A5: BF FF FF]
    MOV      CH, 00004h  ; [F45A8: B5 04]
    MOV      CL, 00004h  ; [F45AA: B1 04]
    MOV      DX, 00000h  ; [F45AC: BA 00 00]
    MOV      BX, 00D51h  ; [F45AF: BB 51 0D]
loc_0d72:
    PUSH     DX  ; [F45B2: 52]
    CALL     read_key_poll  ; [F45B3: E8 5D F6]
    MOV      SI, 00000h  ; [F45B6: BE 00 00]
    MOV      DL, 00000h  ; [F45B9: B2 00]
    CMP      AL, 00058h  ; [F45BB: 3C 58]
    JNZ      loc_0d8d  ; [F45BD: 75 0E]
    POP      DX  ; [F45BF: 5A]
    SHR      DX, CL  ; [F45C0: D3 EA]
    AND      DX, WORD PTR 0FFF0h  ; [F45C2: 81 E2 F0 FF]
    INC      CH  ; [F45C6: FE C5]
    CALL     conout_char  ; [F45C8: E8 0D F5]
    JMP SHORT     loc_0d72  ; [F45CB: EB E5]

loc_0d8d:
    DB  02Eh, 08Ah, 0B0h, 000h, 000h  ; [F45CD: 2E 8A B0 00 00] -- was: MOV DH, CS:BYTE PTR [BX+SI]
    CMP      AL, DH  ; [F45D2: 3A C6]
    JZ       loc_0db0  ; [F45D4: 74 1A]
    INC      SI  ; [F45D6: 46]
    INC      DL  ; [F45D7: FE C2]
    CMP      DL, 00010h  ; [F45D9: 80 FA 10]
    JNZ      loc_0d8d  ; [F45DC: 75 EF]
    MOV      AH, CH  ; [F45DE: 8A E5]
    MOV      DI, AX  ; [F45E0: 8B F8]
    MOV      AL, 00020h  ; [F45E2: B0 20]
loc_0da4:
    CALL     conout_char  ; [F45E4: E8 F1 F4]
    DEC      CH  ; [F45E7: FE CD]
    JNZ      loc_0da4  ; [F45E9: 75 F9]
    POP      DX  ; [F45EB: 5A]
    SHR      DX, CL  ; [F45EC: D3 EA]
    JMP SHORT     loc_0dc0  ; [F45EE: EB 10]

loc_0db0:
    CALL     conout_char  ; [F45F0: E8 E5 F4]
    MOV      AL, DL  ; [F45F3: 8A C2]
    POP      DX  ; [F45F5: 5A]
    ADD      DL, AL  ; [F45F6: 02 D0]
    DEC      CH  ; [F45F8: FE CD]
    JZ       loc_0dc0  ; [F45FA: 74 04]
    SHL      DX, CL  ; [F45FC: D3 E2]
    JMP SHORT     loc_0d72  ; [F45FE: EB B2]

loc_0dc0:
    MOV      AX, DX  ; [F4600: 8B C2]
    POP      SI  ; [F4602: 5E]
    POP      DX  ; [F4603: 5A]
    POP      CX  ; [F4604: 59]
    POP      BX  ; [F4605: 5B]
    RETN  ; [F4606: C3]

; ----------------------------------------------------------------------------
; snooper_main_loop (ROM: 4607h, FB84:0DC7h)
; ----------------------------------------------------------------------------
snooper_main_loop:
    PUSH     DS  ; [F4607: 1E]
    PUSH     AX  ; [F4608: 50]
    PUSH     BX  ; [F4609: 53]
    PUSH     CX  ; [F460A: 51]
    PUSH     DX  ; [F460B: 52]
    PUSH     SI  ; [F460C: 56]
    PUSH     DI  ; [F460D: 57]
    PUSH     BP  ; [F460E: 55]
    MOV      AX, 022B8h  ; [F460F: B8 B8 22]
    MOV      CX, 0000Ch  ; [F4612: B9 0C 00]
    CALL     print_string_es_ax  ; [F4615: E8 D4 F5]
loc_0dd8:
    MOV      BX, 022D7h  ; [F4618: BB D7 22]
loc_0ddb:
    MOV      AL, ES:BYTE PTR [BX]  ; [F461B: 26 8A 07]
    CMP      AL, 000FFh  ; [F461E: 3C FF]
    JZ       loc_0de8  ; [F4620: 74 06]
    CALL     conout_char  ; [F4622: E8 B3 F4]
    INC      BX  ; [F4625: 43]
    JMP SHORT     loc_0ddb  ; [F4626: EB F3]

loc_0de8:
    CALL     read_key_poll  ; [F4628: E8 E8 F5]
    CALL     conout_char  ; [F462B: E8 AA F4]
loc_0dee:
    MOV      SI, AX  ; [F462E: 8B F0]
    CMP      AL, 0004Eh  ; [F4630: 3C 4E]
    JZ       loc_0e4f  ; [F4632: 74 5B]
    CMP      AL, 0004Dh  ; [F4634: 3C 4D]
    JZ       loc_0e4f  ; [F4636: 74 57]
    CMP      AL, 00049h  ; [F4638: 3C 49]
    JZ       loc_0e07  ; [F463A: 74 0B]
    CMP      AL, 0004Fh  ; [F463C: 3C 4F]
    JZ       loc_0e07  ; [F463E: 74 07]
    CMP      AL, 00058h  ; [F4640: 3C 58]
    JNZ      loc_0dd8  ; [F4642: 75 D4]
    JMP      NEAR PTR loc_0f71  ; [F4644: E9 6A 01]

loc_0e07:
    CALL     wait_key_press  ; [F4647: E8 BF F5]
    MOV      AX, 02366h  ; [F464A: B8 66 23]
    MOV      CX, 00006h  ; [F464D: B9 06 00]
    CALL     print_string_es_ax  ; [F4650: E8 99 F5]
    CALL     snooper_read_hex_input  ; [F4653: E8 4B FF]
    MOV      CX, DI  ; [F4656: 8B CF]
    CMP      CH, 00004h  ; [F4658: 80 FD 04]
    JZ       loc_0e4c  ; [F465B: 74 2F]
    MOV      DX, AX  ; [F465D: 8B D0]
    MOV      AX, 0236Ch  ; [F465F: B8 6C 23]
    MOV      CX, 00007h  ; [F4662: B9 07 00]
    CALL     print_string_es_ax  ; [F4665: E8 84 F5]
    MOV      AX, SI  ; [F4668: 8B C6]
    CMP      AL, 00049h  ; [F466A: 3C 49]
    JZ       loc_0e3b  ; [F466C: 74 0D]
    CALL     snooper_read_hex_input  ; [F466E: E8 30 FF]
    MOV      CX, DI  ; [F4671: 8B CF]
    CMP      CH, 00004h  ; [F4673: 80 FD 04]
    JZ       loc_0e4c  ; [F4676: 74 14]
    OUT      DX, AX  ; [F4678: EF]
    JMP SHORT     loc_0e3f  ; [F4679: EB 04]

loc_0e3b:
    IN       AX, DX  ; [F467B: ED]
    CALL     conout_hex_word  ; [F467C: E8 06 F5]
loc_0e3f:
    CALL     read_key_poll  ; [F467F: E8 91 F5]
    CALL     conout_char  ; [F4682: E8 53 F4]
    CMP      AL, 0002Ch  ; [F4685: 3C 2C]
    JZ       loc_0e07  ; [F4687: 74 BE]
    JMP      NEAR PTR loc_0dee  ; [F4689: E9 A2 FF]

loc_0e4c:
    JMP      NEAR PTR loc_0dd8  ; [F468C: E9 89 FF]

loc_0e4f:
    CALL     wait_key_press  ; [F468F: E8 77 F5]
    MOV      AX, 02373h  ; [F4692: B8 73 23]
    MOV      CX, 00006h  ; [F4695: B9 06 00]
    CALL     print_string_es_ax  ; [F4698: E8 51 F5]
    CALL     snooper_read_hex_input  ; [F469B: E8 03 FF]
    MOV      CX, DI  ; [F469E: 8B CF]
    CMP      CH, 00004h  ; [F46A0: 80 FD 04]
    JZ       loc_0e4c  ; [F46A3: 74 E7]
    MOV      DS, AX  ; [F46A5: 8E D8]
    MOV      AX, 023CDh  ; [F46A7: B8 CD 23]
    MOV      CX, 00008h  ; [F46AA: B9 08 00]
    CALL     print_string_es_ax  ; [F46AD: E8 3C F5]
    CALL     snooper_read_hex_input  ; [F46B0: E8 EE FE]
    MOV      CX, DI  ; [F46B3: 8B CF]
    CMP      CH, 00004h  ; [F46B5: 80 FD 04]
    JZ       loc_0e4c  ; [F46B8: 74 D2]
    MOV      BX, AX  ; [F46BA: 8B D8]
loc_0e7c:
    MOV      DH, 00014h  ; [F46BC: B6 14]
    CALL     wait_key_press  ; [F46BE: E8 48 F5]
loc_0e81:
    CALL     wait_key_press  ; [F46C1: E8 45 F5]
    MOV      BP, 06400h  ; [F46C4: BD 00 64]
    MOV      AX, DS  ; [F46C7: 8C D8]
    CALL     conout_hex_word  ; [F46C9: E8 B9 F4]
    MOV      AL, 0003Ah  ; [F46CC: B0 3A]
    CALL     conout_char  ; [F46CE: E8 07 F4]
    MOV      AX, BX  ; [F46D1: 8B C3]
    CALL     conout_hex_word  ; [F46D3: E8 AF F4]
    MOV      AL, 0003Dh  ; [F46D6: B0 3D]
    CALL     conout_char  ; [F46D8: E8 FD F3]
    MOV      DL, 00005h  ; [F46DB: B2 05]
loc_0e9d:
    DB  0F0h, 08Ah, 007h    ; [F46DD: F0 8A 07] -- was: LOCK MOV AL, BYTE PTR [BX]
    DB  0F0h, 08Ah, 007h    ; [F46E0: F0 8A 07] -- was: LOCK MOV AL, BYTE PTR [BX]
    DB  0F0h, 08Ah, 007h    ; [F46E3: F0 8A 07] -- was: LOCK MOV AL, BYTE PTR [BX]
    DB  0F0h, 08Ah, 067h, 001h    ; [F46E6: F0 8A 67 01] -- was: LOCK MOV AH, BYTE PTR 00001h[BX]
    DB  0F0h, 08Ah, 067h, 001h    ; [F46EA: F0 8A 67 01] -- was: LOCK MOV AH, BYTE PTR 00001h[BX]
    DB  0F0h, 08Ah, 067h, 001h    ; [F46EE: F0 8A 67 01] -- was: LOCK MOV AH, BYTE PTR 00001h[BX]
    PUSH     AX  ; [F46F2: 50]
    CALL     conout_hex_word  ; [F46F3: E8 8F F4]
    MOV      AL, 0002Fh  ; [F46F6: B0 2F]
    CALL     conout_char  ; [F46F8: E8 DD F3]
    POP      AX  ; [F46FB: 58]
    CMP      AL, 0007Fh  ; [F46FC: 3C 7F]
    JNC      loc_0ec4  ; [F46FE: 73 04]
    CMP      AL, 00020h  ; [F4700: 3C 20]
    JNC      loc_0ec6  ; [F4702: 73 02]
loc_0ec4:
    MOV      AL, 0002Eh  ; [F4704: B0 2E]
loc_0ec6:
    PUSH     DS  ; [F4706: 1E]
    MOV      CX, CS:WORD PTR [00002h]  ; [F4707: 2E 8B 0E 02 00]
    MOV      DS, CX  ; [F470C: 8E D9]
    MOV      DS:BYTE PTR [BP], AL  ; [F470E: 3E 88 46 00]
    INC      BP  ; [F4712: 45]
    POP      DS  ; [F4713: 1F]
    XCHG     AH, AL  ; [F4714: 86 E0]
    CMP      AL, 0007Fh  ; [F4716: 3C 7F]
    JNC      loc_0ede  ; [F4718: 73 04]
    CMP      AL, 00020h  ; [F471A: 3C 20]
    JNC      loc_0ee0  ; [F471C: 73 02]
loc_0ede:
    MOV      AL, 0002Eh  ; [F471E: B0 2E]
loc_0ee0:
    PUSH     DS  ; [F4720: 1E]
    MOV      CX, CS:WORD PTR [00002h]  ; [F4721: 2E 8B 0E 02 00]
    MOV      DS, CX  ; [F4726: 8E D9]
    MOV      DS:BYTE PTR [BP], AL  ; [F4728: 3E 88 46 00]
    INC      BP  ; [F472C: 45]
    POP      DS  ; [F472D: 1F]
    MOV      AL, 00020h  ; [F472E: B0 20]
    MOV      CX, 00006h  ; [F4730: B9 06 00]
loc_0ef3:
    CALL     conout_char  ; [F4733: E8 A2 F3]
    MOV      AX, SI  ; [F4736: 8B C6]
    CMP      AL, 0004Eh  ; [F4738: 3C 4E]
    JNZ      loc_0f29  ; [F473A: 75 2D]
    CALL     snooper_read_hex_input  ; [F473C: E8 62 FE]
    MOV      CX, DI  ; [F473F: 8B CF]
    CMP      CH, 00004h  ; [F4741: 80 FD 04]
    JZ       loc_0f12  ; [F4744: 74 0C]
    DB  0F0h, 088h, 007h    ; [F4746: F0 88 07] -- was: LOCK MOV BYTE PTR [BX], AL
    DB  0F0h, 088h, 067h, 001h    ; [F4749: F0 88 67 01] -- was: LOCK MOV BYTE PTR 00001h[BX], AH
    CMP      CL, 000FFh  ; [F474D: 80 F9 FF]
    JZ       loc_0f18  ; [F4750: 74 06]
loc_0f12:
    MOV      AX, CX  ; [F4752: 8B C1]
    CMP      AL, 0002Ch  ; [F4754: 3C 2C]
    JNZ      loc_0f6e  ; [F4756: 75 56]
loc_0f18:
    MOV      AL, 00020h  ; [F4758: B0 20]
    CALL     conout_char  ; [F475A: E8 7B F3]
    INC      BX  ; [F475D: 43]
    INC      BX  ; [F475E: 43]
    DEC      DL  ; [F475F: FE CA]
    JZ       loc_0f26  ; [F4761: 74 03]
    JMP      NEAR PTR loc_0e9d  ; [F4763: E9 77 FF]

loc_0f26:
    JMP      NEAR PTR loc_0e81  ; [F4766: E9 58 FF]

loc_0f29:
    MOV      AL, 00020h  ; [F4769: B0 20]
    LOOP     loc_0ef3  ; [F476B: E2 C6]
    INC      BX  ; [F476D: 43]
    INC      BX  ; [F476E: 43]
    DEC      DL  ; [F476F: FE CA]
    JZ       loc_0f36  ; [F4771: 74 03]
    JMP      NEAR PTR loc_0e9d  ; [F4773: E9 67 FF]

loc_0f36:
    MOV      AL, 00020h  ; [F4776: B0 20]
    CALL     conout_char  ; [F4778: E8 5D F3]
    MOV      AL, 0003Ch  ; [F477B: B0 3C]
    CALL     conout_char  ; [F477D: E8 58 F3]
    PUSH     DS  ; [F4780: 1E]
    MOV      AX, CS:WORD PTR [00002h]  ; [F4781: 2E A1 02 00]
    MOV      DS, AX  ; [F4785: 8E D8]
    MOV      CX, 0000Ah  ; [F4787: B9 0A 00]
    MOV      BP, 06400h  ; [F478A: BD 00 64]
loc_0f4d:
    MOV      AL, DS:BYTE PTR [BP]  ; [F478D: 3E 8A 46 00]
    CALL     conout_char  ; [F4791: E8 44 F3]
    INC      BP  ; [F4794: 45]
    LOOP     loc_0f4d  ; [F4795: E2 F6]
    POP      DS  ; [F4797: 1F]
    MOV      AL, 0003Eh  ; [F4798: B0 3E]
    CALL     conout_char  ; [F479A: E8 3B F3]
    DEC      DH  ; [F479D: FE CE]
    JNZ      loc_0f26  ; [F479F: 75 C5]
    CALL     read_key_poll  ; [F47A1: E8 6F F4]
    CALL     conout_char  ; [F47A4: E8 31 F3]
    CMP      AL, 0002Ch  ; [F47A7: 3C 2C]
    JNZ      loc_0f6e  ; [F47A9: 75 03]
    JMP      NEAR PTR loc_0e7c  ; [F47AB: E9 0E FF]

loc_0f6e:
    JMP      NEAR PTR loc_0dee  ; [F47AE: E9 7D FE]

loc_0f71:
    CALL     wait_key_press  ; [F47B1: E8 55 F4]
    MOV      AX, 022C4h  ; [F47B4: B8 C4 22]
    MOV      CX, 0FFFFh  ; [F47B7: B9 FF FF]
    CALL     print_string_es_ax  ; [F47BA: E8 2F F4]
    POP      BP  ; [F47BD: 5D]
    POP      DI  ; [F47BE: 5F]
    POP      SI  ; [F47BF: 5E]
    POP      DX  ; [F47C0: 5A]
    POP      CX  ; [F47C1: 59]
    POP      BX  ; [F47C2: 5B]
    POP      AX  ; [F47C3: 58]
    POP      DS  ; [F47C4: 1F]
    RETN  ; [F47C5: C3]

; ----------------------------------------------------------------------------
; decimal_base_ten_const (ROM: 47C6h, FB84:0F86h)
; Inline konstant 10 decimal efter RETN instruktion (FB84:0FAC, FB84:0FC2)
; ----------------------------------------------------------------------------
decimal_base_ten_const DW  0000Ah  ; [0F86h] 10 decimal (div/mul base)
; ----------------------------------------------------------------------------
; prompt_decimal_input (ROM: 47C8h, FB84:0F88h)
; Udskriver prompt (ES:AX) + standardvaerdi BX og indlaeser decimaltal til CR
; ----------------------------------------------------------------------------
prompt_decimal_input:
    PUSH     DX  ; [F47C8: 52]
    PUSH     BX  ; [F47C9: 53]
    CALL     print_string_es_ax  ; [F47CA: E8 1F F4]
    MOV      AX, BX  ; [F47CD: 8B C3]
    CALL     conout_dec_word  ; [F47CF: E8 F9 F3]
    MOV      AL, 0002Fh  ; [F47D2: B0 2F]
    CALL     conout_char  ; [F47D4: E8 01 F3]
    MOV      DX, 00000h  ; [F47D7: BA 00 00]
    MOV      CX, DX  ; [F47DA: 8B CA]
loc_0f9c:
    CALL     read_key_poll  ; [F47DC: E8 34 F4]
    CMP      AL, 0000Dh  ; [F47DF: 3C 0D]
    JZ       loc_0fdd  ; [F47E1: 74 3A]
    CALL     conout_char  ; [F47E3: E8 F2 F2]
    CMP      AL, 00058h  ; [F47E6: 3C 58]
    JNZ      loc_0fb7  ; [F47E8: 75 0D]
    MOV      AX, CX  ; [F47EA: 8B C1]
    DIV      CS:WORD PTR [00F86h]  ; [F47EC: 2E F7 36 86 0F]
    MOV      CX, AX  ; [F47F1: 8B C8]
    MOV      BX, AX  ; [F47F3: 8B D8]
    JMP SHORT     loc_0f9c  ; [F47F5: EB E5]

loc_0fb7:
    CMP      AL, 00030h  ; [F47F7: 3C 30]
    JC       loc_0f9c  ; [F47F9: 72 E1]
    CMP      AL, 0003Ah  ; [F47FB: 3C 3A]
    JNC      loc_0f9c  ; [F47FD: 73 DD]
    PUSH     AX  ; [F47FF: 50]
    MOV      AX, CX  ; [F4800: 8B C1]
    MUL      CS:WORD PTR [00F86h]  ; [F4802: 2E F7 26 86 0F]
    MOV      CX, AX  ; [F4807: 8B C8]
    POP      AX  ; [F4809: 58]
    JC       loc_0fd5  ; [F480A: 72 09]
    SUB      AL, 00030h  ; [F480C: 2C 30]
    CBW  ; [F480E: 98]
    ADD      CX, AX  ; [F480F: 03 C8]
    MOV      BX, CX  ; [F4811: 8B D9]
    JNC      loc_0f9c  ; [F4813: 73 C7]
loc_0fd5:
    MOV      BX, 0FFFFh  ; [F4815: BB FF FF]
    MOV      AL, 0003Fh  ; [F4818: B0 3F]
    CALL     conout_char  ; [F481A: E8 BB F2]
loc_0fdd:
    CALL     wait_key_press  ; [F481D: E8 E9 F3]
    MOV      AX, BX  ; [F4820: 8B C3]
    POP      BX  ; [F4822: 5B]
    POP      DX  ; [F4823: 5A]
    RETN  ; [F4824: C3]

; ----------------------------------------------------------------------------
; prompt_yes_no_flag (ROM: 4825h, FB84:0FE5h)
; Udskriver parametertekst + <Y/N> og opdaterer bit BX i var_boot_status_flags
; ----------------------------------------------------------------------------
prompt_yes_no_flag:
    CALL     print_string_es_ax  ; [F4825: E8 C4 F3]
    MOV      AX, 0240Dh  ; [F4828: B8 0D 24]
    MOV      CX, 0000Ah  ; [F482B: B9 0A 00]
    CALL     print_string_es_ax  ; [F482E: E8 BB F3]
    MOV      AX, WORD PTR [0012Dh]  ; [F4831: A1 2D 01]
    MOV      AL, 00059h  ; [F4834: B0 59]
    AND      AH, BH  ; [F4836: 22 E7]
    JNZ      loc_0ffc  ; [F4838: 75 02]
    MOV      AL, 0004Eh  ; [F483A: B0 4E]
loc_0ffc:
    CALL     conout_char  ; [F483C: E8 99 F2]
    MOV      AL, 0002Fh  ; [F483F: B0 2F]
    CALL     conout_char  ; [F4841: E8 94 F2]
    CALL     read_key_poll  ; [F4844: E8 CC F3]
    CALL     conout_char  ; [F4847: E8 8E F2]
    MOV      CX, WORD PTR [0012Dh]  ; [F484A: 8B 0E 2D 01]
    CMP      AL, 00059h  ; [F484E: 3C 59]
    JNZ      loc_1016  ; [F4850: 75 04]
    OR       CH, BH  ; [F4852: 0A EF]
    JMP SHORT     loc_101e  ; [F4854: EB 08]

loc_1016:
    CMP      AL, 0004Eh  ; [F4856: 3C 4E]
    JNZ      loc_1022  ; [F4858: 75 08]
    NOT      BH  ; [F485A: F6 D7]
    AND      CH, BH  ; [F485C: 22 EF]
loc_101e:
    MOV      WORD PTR [0012Dh], CX  ; [F485E: 89 0E 2D 01]
loc_1022:
    CALL     wait_key_press  ; [F4862: E8 A4 F3]
    RETN  ; [F4865: C3]

; ----------------------------------------------------------------------------
; menu_change_parameters (ROM: 4866h, FB84:1026h)
; Selftest menupunkt <3>: aendr fejlstyrings- og testparametre
; ----------------------------------------------------------------------------
menu_change_parameters:
    PUSH     AX  ; [F4866: 50]
    PUSH     BX  ; [F4867: 53]
    PUSH     CX  ; [F4868: 51]
    MOV      AX, 02417h  ; [F4869: B8 17 24]
    MOV      CX, 0FFFFh  ; [F486C: B9 FF FF]
    CALL     print_string_es_ax  ; [F486F: E8 7A F3]
    MOV      AX, 02427h  ; [F4872: B8 27 24]
    MOV      CX, 00015h  ; [F4875: B9 15 00]
    MOV      BX, 08000h  ; [F4878: BB 00 80]
    CALL     prompt_yes_no_flag  ; [F487B: E8 A7 FF]
    MOV      AX, 0243Ch  ; [F487E: B8 3C 24]
    MOV      CX, 00015h  ; [F4881: B9 15 00]
    MOV      BX, 04000h  ; [F4884: BB 00 40]
    CALL     prompt_yes_no_flag  ; [F4887: E8 9B FF]
    MOV      AX, 02451h  ; [F488A: B8 51 24]
    MOV      CX, 00015h  ; [F488D: B9 15 00]
    MOV      BX, 01000h  ; [F4890: BB 00 10]
    CALL     prompt_yes_no_flag  ; [F4893: E8 8F FF]
    MOV      AX, 02466h  ; [F4896: B8 66 24]
    MOV      CX, 00015h  ; [F4899: B9 15 00]
    MOV      BX, 00800h  ; [F489C: BB 00 08]
    CALL     prompt_yes_no_flag  ; [F489F: E8 83 FF]
    MOV      AX, 0247Bh  ; [F48A2: B8 7B 24]
    MOV      CX, 00015h  ; [F48A5: B9 15 00]
    MOV      BX, 00400h  ; [F48A8: BB 00 04]
    CALL     prompt_yes_no_flag  ; [F48AB: E8 77 FF]
loc_106e:
    MOV      BX, WORD PTR [0012Dh]  ; [F48AE: 8B 1E 2D 01]
    PUSH     BX  ; [F48B2: 53]
    AND      BX, 000FFh  ; [F48B3: 81 E3 FF 00]
    MOV      AX, 02491h  ; [F48B7: B8 91 24]
    MOV      CX, 0000Ah  ; [F48BA: B9 0A 00]
    CALL     prompt_decimal_input  ; [F48BD: E8 08 FF]
    POP      BX  ; [F48C0: 5B]
    CMP      AX, WORD PTR 0000Fh  ; [F48C1: 3D 0F 00]
    JC       loc_108d  ; [F48C4: 72 07]
    MOV      AL, 00007h  ; [F48C6: B0 07]
    CALL     print_selftest_error_msg  ; [F48C8: E8 12 00]
    JMP SHORT     loc_106e  ; [F48CB: EB E1]

loc_108d:
    MOV      BL, AL  ; [F48CD: 8A D8]
    MOV      WORD PTR [0012Dh], BX  ; [F48CF: 89 1E 2D 01]
    MOV      WORD PTR [00130h], 00000h  ; [F48D3: C7 06 30 01 00 00]
    POP      CX  ; [F48D9: 59]
    POP      BX  ; [F48DA: 5B]
    POP      AX  ; [F48DB: 58]
    RETN  ; [F48DC: C3]

; ----------------------------------------------------------------------------
; print_selftest_error_msg (ROM: 48DDh, FB84:109Dh)
; Slaar fejlkode AL op i diag_error_code_table og udskriver fejltekst + detaljer
; ----------------------------------------------------------------------------
print_selftest_error_msg:
    PUSH     BX  ; [F48DD: 53]
    PUSH     CX  ; [F48DE: 51]
    PUSH     BP  ; [F48DF: 55]
    PUSH     SI  ; [F48E0: 56]
    MOV      BX, 02683h  ; [F48E1: BB 83 26]
    MOV      SI, 00003h  ; [F48E4: BE 03 00]
loc_10a7:
    CMP      AL, ES:BYTE PTR [BX]  ; [F48E7: 26 3A 07]
    JZ       loc_10b0  ; [F48EA: 74 04]
    ADD      BX, SI  ; [F48EC: 03 DE]
    JMP SHORT     loc_10a7  ; [F48EE: EB F7]

loc_10b0:
    INC      BX  ; [F48F0: 43]
    MOV      BP, ES:WORD PTR [BX]  ; [F48F1: 26 8B 2F]
    MOV      CH, 00000h  ; [F48F4: B5 00]
    MOV      CL, ES:BYTE PTR [BP]  ; [F48F6: 26 8A 4E 00]
    MOV      SI, CX  ; [F48FA: 8B F1]
    INC      BP  ; [F48FC: 45]
    MOV      AX, BP  ; [F48FD: 8B C5]
    CALL     print_string_es_ax  ; [F48FF: E8 EA F2]
    MOV      AL, ES:BYTE PTR [BP+SI]  ; [F4902: 26 8A 02]
    CMP      AL, 000FFh  ; [F4905: 3C FF]
    JZ       loc_10cc  ; [F4907: 74 03]
    CALL     print_error_detail_field  ; [F4909: E8 08 00]
loc_10cc:
    POP      SI  ; [F490C: 5E]
    CALL     wait_key_press  ; [F490D: E8 F9 F2]
    POP      BP  ; [F4910: 5D]
    POP      CX  ; [F4911: 59]
    POP      BX  ; [F4912: 5B]
    RETN  ; [F4913: C3]

; ----------------------------------------------------------------------------
; print_error_detail_field (ROM: 4914h, FB84:10D4h)
; Slaar feltindeks AL op i diag_test_menu_config (260Ah) og udskriver feltnavn + hex
; ----------------------------------------------------------------------------
print_error_detail_field:
    PUSH     BP  ; [F4914: 55]
    PUSH     BX  ; [F4915: 53]
    PUSH     CX  ; [F4916: 51]
    PUSH     SI  ; [F4917: 56]
loc_10d8:
    XOR      AH, AH  ; [F4918: 32 E4]
    MOV      CX, AX  ; [F491A: 8B C8]
    MOV      BX, 0260Ah  ; [F491C: BB 0A 26]
    MOV      SI, 00005h  ; [F491F: BE 05 00]
loc_10e2:
    ADD      BX, SI  ; [F4922: 03 DE]
    LOOP     loc_10e2  ; [F4924: E2 FC]
    SUB      BX, SI  ; [F4926: 2B DE]
    MOV      AX, ES:WORD PTR [BX]  ; [F4928: 26 8B 07]
    MOV      CX, 00008h  ; [F492B: B9 08 00]
    CALL     print_string_es_ax  ; [F492E: E8 BB F2]
    ADD      BX, 00002h  ; [F4931: 83 C3 02]
    MOV      SI, ES:WORD PTR [BX]  ; [F4934: 26 8B 37]
    LEA      BP, WORD PTR [00121h]  ; [F4937: 8D 2E 21 01]
    MOV      AX, DS:WORD PTR [BP+SI]  ; [F493B: 3E 8B 02]
    CALL     conout_hex_word  ; [F493E: E8 44 F2]
    ADD      BX, 00002h  ; [F4941: 83 C3 02]
    MOV      AL, ES:BYTE PTR [BX]  ; [F4944: 26 8A 07]
    CMP      AL, 000FFh  ; [F4947: 3C FF]
    JNZ      loc_10d8  ; [F4949: 75 CD]
    POP      SI  ; [F494B: 5E]
    POP      CX  ; [F494C: 59]
    POP      BX  ; [F494D: 5B]
    POP      BP  ; [F494E: 5D]
    RETN  ; [F494F: C3]

; ----------------------------------------------------------------------------
; selftest_check_keyboard (ROM: 4950h, FB84:1110h)
; ----------------------------------------------------------------------------
selftest_check_keyboard:
    PUSH     AX  ; [F4950: 50]
    PUSH     BX  ; [F4951: 53]
    PUSH     CX  ; [F4952: 51]
    CMP      BYTE PTR [00132h], 000FFh  ; [F4953: 80 3E 32 01 FF]
    JNZ      loc_1173  ; [F4958: 75 59]
    MOV      AL, BYTE PTR [00133h]  ; [F495A: A0 33 01]
    CMP      AL, 00020h  ; [F495D: 3C 20]
    JNZ      loc_1173  ; [F495F: 75 52]
    OR       WORD PTR [0012Dh], 02000h  ; [F4961: 81 0E 2D 01 00 20]
    CALL     clear_screen_or_cursor  ; [F4967: E8 95 F0]
loc_112a:
    CMP      AL, 00035h  ; [F496A: 3C 35]
    JNZ      loc_1131  ; [F496C: 75 03]
    CALL     menu_enter_snooper  ; [F496E: E8 47 10]
loc_1131:
    CMP      AL, 00034h  ; [F4971: 3C 34]
    JNZ      loc_1138  ; [F4973: 75 03]
    CALL     menu_show_hw_config  ; [F4975: E8 A6 01]
loc_1138:
    CMP      AL, 00033h  ; [F4978: 3C 33]
    JNZ      loc_113f  ; [F497A: 75 03]
    CALL     menu_change_parameters  ; [F497C: E8 E7 FE]
loc_113f:
    CMP      AL, 00032h  ; [F497F: 3C 32]
    JNZ      loc_1146  ; [F4981: 75 03]
    CALL     snooper_main_loop  ; [F4983: E8 81 FC]
loc_1146:
    CMP      AL, 00031h  ; [F4986: 3C 31]
    JNZ      loc_114d  ; [F4988: 75 03]
    CALL     menu_list_of_tests  ; [F498A: E8 2F 00]
loc_114d:
    CMP      AL, 00030h  ; [F498D: 3C 30]
    JZ       loc_1173  ; [F498F: 74 22]
    MOV      BX, 024BBh  ; [F4991: BB BB 24]
loc_1154:
    MOV      AL, ES:BYTE PTR [BX]  ; [F4994: 26 8A 07]
    CMP      AL, 000FFh  ; [F4997: 3C FF]
    JZ       loc_1161  ; [F4999: 74 06]
    CALL     conout_char  ; [F499B: E8 3A F1]
    INC      BX  ; [F499E: 43]
    JMP SHORT     loc_1154  ; [F499F: EB F3]

loc_1161:
    MOV      BYTE PTR [00132h], 00000h  ; [F49A1: C6 06 32 01 00]
    CALL     read_key_poll  ; [F49A6: E8 6A F2]
    CALL     conout_char  ; [F49A9: E8 2C F1]
    PUSH     AX  ; [F49AC: 50]
    CALL     wait_key_press  ; [F49AD: E8 59 F2]
    POP      AX  ; [F49B0: 58]
    JMP SHORT     loc_112a  ; [F49B1: EB B7]

loc_1173:
    MOV      BYTE PTR [00132h], 00000h  ; [F49B3: C6 06 32 01 00]
    POP      CX  ; [F49B8: 59]
    POP      BX  ; [F49B9: 5B]
    POP      AX  ; [F49BA: 58]
    RETN  ; [F49BB: C3]

; ----------------------------------------------------------------------------
; menu_list_of_tests (ROM: 49BCh, FB84:117Ch)
; ----------------------------------------------------------------------------
menu_list_of_tests:
    PUSH     AX  ; [F49BC: 50]
    PUSH     CX  ; [F49BD: 51]
    PUSH     BX  ; [F49BE: 53]
    PUSH     DX  ; [F49BF: 52]
    PUSH     BP  ; [F49C0: 55]
    PUSH     SI  ; [F49C1: 56]
    MOV      AX, 024E5h  ; [F49C2: B8 E5 24]
    MOV      CX, 0FFFFh  ; [F49C5: B9 FF FF]
    CALL     print_string_es_ax  ; [F49C8: E8 21 F2]
    MOV      CX, 0000Eh  ; [F49CB: B9 0E 00]
loc_118e:
    MOV      AX, CX  ; [F49CE: 8B C1]
    CALL     conout_dec_word  ; [F49D0: E8 F8 F1]
    MOV      AL, 0003Dh  ; [F49D3: B0 3D]
    CALL     conout_char  ; [F49D5: E8 00 F1]
    CMP      CX, 00000h  ; [F49D8: 83 F9 00]
    JZ       loc_11cd  ; [F49DB: 74 30]
    PUSH     CX  ; [F49DD: 51]
    MOV      BX, 0264Bh  ; [F49DE: BB 4B 26]
    MOV      SI, 00004h  ; [F49E1: BE 04 00]
loc_11a4:
    ADD      BX, SI  ; [F49E4: 03 DE]
    LOOP     loc_11a4  ; [F49E6: E2 FC]
    SUB      BX, SI  ; [F49E8: 2B DE]
    MOV      AX, ES:WORD PTR [BX]  ; [F49EA: 26 8B 07]
    MOV      CX, ES:WORD PTR 00002h[BX]  ; [F49ED: 26 8B 4F 02]
    DEC      CX  ; [F49F1: 49]
    CALL     print_string_es_ax  ; [F49F2: E8 F7 F1]
    POP      CX  ; [F49F5: 59]
    PUSH     CX  ; [F49F6: 51]
    RCR      CX, 00001h  ; [F49F7: D1 D9]
    JNC      loc_11c0  ; [F49F9: 73 05]
    CALL     wait_key_press  ; [F49FB: E8 0B F2]
    JMP SHORT     loc_11c8  ; [F49FE: EB 08]

loc_11c0:
    CALL     get_cursor_pos  ; [F4A00: E8 A4 F0]
    MOV      AL, 00028h  ; [F4A03: B0 28]
    CALL     set_cursor_pos  ; [F4A05: E8 B1 F0]
loc_11c8:
    POP      CX  ; [F4A08: 59]
    DEC      CX  ; [F4A09: 49]
    JMP      NEAR PTR loc_118e  ; [F4A0A: E9 C1 FF]

loc_11cd:
    MOV      AX, 021FCh  ; [F4A0D: B8 FC 21]
    MOV      CX, 0000Ch  ; [F4A10: B9 0C 00]
    CALL     print_string_es_ax  ; [F4A13: E8 D6 F1]
    POP      SI  ; [F4A16: 5E]
    POP      BP  ; [F4A17: 5D]
    POP      DX  ; [F4A18: 5A]
    POP      BX  ; [F4A19: 5B]
    POP      CX  ; [F4A1A: 59]
    POP      AX  ; [F4A1B: 58]
    RETN  ; [F4A1C: C3]

; ----------------------------------------------------------------------------
; detect_hardware_config (ROM: 4A1Dh, FB84:11DDh)
; Detekterer RAM-stoerrelse, NET, DPA-adapter og iSBX-controller til 0050h..0064h
; ----------------------------------------------------------------------------
detect_hardware_config:
    PUSH     AX  ; [F4A1D: 50]
    PUSH     BX  ; [F4A1E: 53]
    PUSH     CX  ; [F4A1F: 51]
    PUSH     DX  ; [F4A20: 52]
    MOV      BX, 00050h  ; [F4A21: BB 50 00]
    MOV      CX, 00015h  ; [F4A24: B9 15 00]
loc_11e7:
    MOV      BYTE PTR [BX], 00000h  ; [F4A27: C6 07 00]
    INC      BX  ; [F4A2A: 43]
    LOOP     loc_11e7  ; [F4A2B: E2 FA]
    MOV      DX, 00070h  ; [F4A2D: BA 70 00]
    IN       AL, DX  ; [F4A30: EC]
    MOV      AH, AL  ; [F4A31: 8A E0]
    SHR      AL, 00001h  ; [F4A33: D0 E8]
    SHR      AL, 00001h  ; [F4A35: D0 E8]
    SHR      AL, 00001h  ; [F4A37: D0 E8]
    AND      AL, 00006h  ; [F4A39: 24 06]
    MOV      BX, 004C9h  ; [F4A3B: BB C9 04]
    ADD      BL, AL  ; [F4A3E: 02 D8]
    DB  02Eh, 08Bh, 097h, 000h, 000h  ; [F4A40: 2E 8B 97 00 00] -- was: MOV DX, CS:WORD PTR [BX]
    MOV      BX, 00050h  ; [F4A45: BB 50 00]
    MOV      WORD PTR [BX], 00000h  ; [F4A48: C7 07 00 00]
    INC      BX  ; [F4A4C: 43]
    INC      BX  ; [F4A4D: 43]
    MOV      WORD PTR [BX], DX  ; [F4A4E: 89 17]
    INC      BX  ; [F4A50: 43]
    INC      BX  ; [F4A51: 43]
    MOV      WORD PTR [BX], 08000h  ; [F4A52: C7 07 00 80]
    INC      BX  ; [F4A56: 43]
    INC      BX  ; [F4A57: 43]
    MOV      WORD PTR [BX], DX  ; [F4A58: 89 17]
    INC      BX  ; [F4A5A: 43]
    INC      BX  ; [F4A5B: 43]
    MOV      WORD PTR [BX], 02000h  ; [F4A5C: C7 07 00 20]
    INC      BX  ; [F4A60: 43]
    INC      BX  ; [F4A61: 43]
    MOV      WORD PTR [BX], 00003h  ; [F4A62: C7 07 03 00]
    INC      BX  ; [F4A66: 43]
    INC      BX  ; [F4A67: 43]
    MOV      DX, 00072h  ; [F4A68: BA 72 00]
    IN       AL, DX  ; [F4A6B: EC]
    MOV      AH, AL  ; [F4A6C: 8A E0]
    MOV      DL, 00002h  ; [F4A6E: B2 02]
    TEST     AL, DL  ; [F4A70: 84 C2]
    JNZ      loc_1237  ; [F4A72: 75 03]
    MOV      BYTE PTR [BX], 000FFh  ; [F4A74: C6 07 FF]
loc_1237:
    INC      BX  ; [F4A77: 43]
    RCR      DL, 00001h  ; [F4A78: D0 DA]
    TEST     AL, DL  ; [F4A7A: 84 C2]
    JNZ      loc_1241  ; [F4A7C: 75 03]
    MOV      BYTE PTR [BX], 000FFh  ; [F4A7E: C6 07 FF]
loc_1241:
    INC      BX  ; [F4A81: 43]
    MOV      DX, 00070h  ; [F4A82: BA 70 00]
    IN       AL, DX  ; [F4A85: EC]
    TEST     AL, 00002h  ; [F4A86: A8 02]
    JNZ      loc_124d  ; [F4A88: 75 03]
    MOV      BYTE PTR [BX], 000FFh  ; [F4A8A: C6 07 FF]
loc_124d:
    INC      BX  ; [F4A8D: 43]
    TEST     AL, 00040h  ; [F4A8E: A8 40]
    JNZ      loc_1255  ; [F4A90: 75 03]
    MOV      BYTE PTR [BX], 000FFh  ; [F4A92: C6 07 FF]
loc_1255:
    INC      BX  ; [F4A95: 43]
    INC      BX  ; [F4A96: 43]
    INC      BX  ; [F4A97: 43]
    MOV      AL, AH  ; [F4A98: 8A C4]
    MOV      CL, 00005h  ; [F4A9A: B1 05]
    SHR      AL, CL  ; [F4A9C: D2 E8]
    AND      AL, 00003h  ; [F4A9E: 24 03]
    MOV      BYTE PTR [00062h], AL  ; [F4AA0: A2 62 00]
    MOV      AL, 00000h  ; [F4AA3: B0 00]
    MOV      BYTE PTR [00063h], AL  ; [F4AA5: A2 63 00]
    CMP      BYTE PTR [0005Fh], 000FFh  ; [F4AA8: 80 3E 5F 00 FF]
    JNZ      loc_12cc  ; [F4AAD: 75 5D]
    MOV      AX, 00007h  ; [F4AAF: B8 07 00]
    CALL     nvram_read_byte_al  ; [F4AB2: E8 45 29]
    TEST     AL, 00080h  ; [F4AB5: A8 80]
    JZ       loc_1285  ; [F4AB7: 74 0C]
    AND      AL, 00003h  ; [F4AB9: 24 03]
    CMP      AL, 00003h  ; [F4ABB: 3C 03]
    JZ       loc_1285  ; [F4ABD: 74 06]
    MOV      BYTE PTR [00063h], AL  ; [F4ABF: A2 63 00]
    JMP      NEAR PTR loc_12cc  ; [F4AC2: E9 47 00]

loc_1285:
    INC      BYTE PTR [00063h]  ; [F4AC5: FE 06 63 00]
    MOV      CX, 0C350h  ; [F4AC9: B9 50 C3]
loc_128c:
    MOV      DX, 0028Eh  ; [F4ACC: BA 8E 02]
    MOV      AL, 000FFh  ; [F4ACF: B0 FF]
    OUT      DX, AL  ; [F4AD1: EE]
    IN       AL, DX  ; [F4AD2: EC]
    TEST     AL, 00080h  ; [F4AD3: A8 80]
    JZ       loc_12a6  ; [F4AD5: 74 0F]
    MOV      AX, 0001Eh  ; [F4AD7: B8 1E 00]
    CALL     busy_loop_delay_ax  ; [F4ADA: E8 21 F9]
    LOOP     loc_128c  ; [F4ADD: E2 ED]
    MOV      DX, 00290h  ; [F4ADF: BA 90 02]
    OUT      DX, AL  ; [F4AE2: EE]
    JMP      NEAR PTR loc_12cc  ; [F4AE3: E9 26 00]

loc_12a6:
    MOV      DX, 00288h  ; [F4AE6: BA 88 02]
    MOV      AL, 00047h  ; [F4AE9: B0 47]
    OUT      DX, AL  ; [F4AEB: EE]
    MOV      CX, 00001h  ; [F4AEC: B9 01 00]
loc_12af:
    MOV      DX, 00280h  ; [F4AEF: BA 80 02]
    IN       AL, DX  ; [F4AF2: EC]
    TEST     AL, 00080h  ; [F4AF3: A8 80]
    JNZ      loc_12bd  ; [F4AF5: 75 06]
loc_12b7:
    INC      BYTE PTR [00063h]  ; [F4AF7: FE 06 63 00]
    JMP SHORT     loc_12c4  ; [F4AFB: EB 07]

loc_12bd:
    PUSH     CX  ; [F4AFD: 51]
    CALL     fdc_wait_ready_timeout  ; [F4AFE: E8 3B 27]
    POP      CX  ; [F4B01: 59]
    JNC      loc_12b7  ; [F4B02: 73 F3]
loc_12c4:
    MOV      DX, 00288h  ; [F4B04: BA 88 02]
    MOV      AL, 00046h  ; [F4B07: B0 46]
    OUT      DX, AL  ; [F4B09: EE]
    LOOP     loc_12af  ; [F4B0A: E2 E3]
loc_12cc:
    CALL     fdc_deselect_and_release  ; [F4B0C: E8 F7 26]
    MOV      BX, 00068h  ; [F4B0F: BB 68 00]
    MOV      BYTE PTR [BX], 00000h  ; [F4B12: C6 07 00]
    INC      BX  ; [F4B15: 43]
    MOV      BYTE PTR [BX], 00000h  ; [F4B16: C6 07 00]
    POP      DX  ; [F4B19: 5A]
    POP      CX  ; [F4B1A: 59]
    POP      BX  ; [F4B1B: 5B]
    POP      AX  ; [F4B1C: 58]
    RETN  ; [F4B1D: C3]

; ----------------------------------------------------------------------------
; menu_show_hw_config (ROM: 4B1Eh, FB84:12DEh)
; ----------------------------------------------------------------------------
menu_show_hw_config:
    PUSH     AX  ; [F4B1E: 50]
    PUSH     BX  ; [F4B1F: 53]
    PUSH     CX  ; [F4B20: 51]
    MOV      AX, 0256Ch  ; [F4B21: B8 6C 25]
    MOV      CX, 0FFFFh  ; [F4B24: B9 FF FF]
    CALL     print_string_es_ax  ; [F4B27: E8 C2 F0]
    MOV      CX, 00029h  ; [F4B2A: B9 29 00]
loc_12ed:
    MOV      AL, 0002Dh  ; [F4B2D: B0 2D]
    CALL     conout_char  ; [F4B2F: E8 A6 EF]
    LOOP     loc_12ed  ; [F4B32: E2 F9]
    MOV      AX, 023BDh  ; [F4B34: B8 BD 23]
    MOV      CX, 0FFFFh  ; [F4B37: B9 FF FF]
    CALL     print_string_es_ax  ; [F4B3A: E8 AF F0]
    MOV      BX, 00054h  ; [F4B3D: BB 54 00]
    MOV      AX, WORD PTR 00002h[BX]  ; [F4B40: 8B 47 02]
    MOV      CL, 00006h  ; [F4B43: B1 06]
    SHL      AX, CL  ; [F4B45: D3 E0]
    MOV      DX, WORD PTR [BX]  ; [F4B47: 8B 17]
    MOV      CL, 0000Ah  ; [F4B49: B1 0A]
    SHR      DX, CL  ; [F4B4B: D3 EA]
    ADD      AX, DX  ; [F4B4D: 03 C2]
    CALL     conout_dec_word  ; [F4B4F: E8 79 F0]
    MOV      AX, 02599h  ; [F4B52: B8 99 25]
    MOV      CX, 0000Ch  ; [F4B55: B9 0C 00]
    CMP      BYTE PTR [0005Dh], 000FFh  ; [F4B58: 80 3E 5D 00 FF]
    JZ       loc_1321  ; [F4B5D: 74 02]
    ADD      AX, CX  ; [F4B5F: 03 C1]
loc_1321:
    CALL     print_string_es_ax  ; [F4B61: E8 88 F0]
    MOV      AH, 00000h  ; [F4B64: B4 00]
    MOV      AX, 025B1h  ; [F4B66: B8 B1 25]
    MOV      CX, 0000Ch  ; [F4B69: B9 0C 00]
    CMP      BYTE PTR [0005Fh], 000FFh  ; [F4B6C: 80 3E 5F 00 FF]
    JZ       loc_1335  ; [F4B71: 74 02]
    ADD      AX, CX  ; [F4B73: 03 C1]
loc_1335:
    CALL     print_string_es_ax  ; [F4B75: E8 74 F0]
    MOV      AX, 025B1h  ; [F4B78: B8 B1 25]
    MOV      CX, 0000Ch  ; [F4B7B: B9 0C 00]
    CMP      BYTE PTR [0005Eh], 000FFh  ; [F4B7E: 80 3E 5E 00 FF]
    JZ       loc_1347  ; [F4B83: 74 02]
    ADD      AX, CX  ; [F4B85: 03 C1]
loc_1347:
    CALL     print_string_es_ax  ; [F4B87: E8 62 F0]
    MOV      CX, 00006h  ; [F4B8A: B9 06 00]
    CALL     wait_key_press  ; [F4B8D: E8 79 F0]
    POP      CX  ; [F4B90: 59]
    POP      BX  ; [F4B91: 5B]
    POP      AX  ; [F4B92: 58]
    RETN  ; [F4B93: C3]

; ----------------------------------------------------------------------------
; cursor_blink_handler (ROM: 4B94h, FB84:1354h)
; ----------------------------------------------------------------------------
cursor_blink_handler:
    PUSH     AX  ; [F4B94: 50]
    PUSH     CX  ; [F4B95: 51]
    PUSH     DX  ; [F4B96: 52]
    CALL     mute_sound_chip  ; [F4B97: E8 DC 00]
    MOV      AL, BYTE PTR [00120h]  ; [F4B9A: A0 20 01]
    CMP      AL, 00000h  ; [F4B9D: 3C 00]
    JNZ      loc_136d  ; [F4B9F: 75 0C]
    MOV      AX, 023C8h  ; [F4BA1: B8 C8 23]
    MOV      CX, 0FFFFh  ; [F4BA4: B9 FF FF]
    CALL     print_string_es_ax  ; [F4BA7: E8 42 F0]
    JMP      NEAR PTR loc_13fc  ; [F4BAA: E9 8F 00]

loc_136d:
    CALL     print_selftest_error_msg  ; [F4BAD: E8 2D FD]
    CALL     get_cursor_pos  ; [F4BB0: E8 F4 EE]
    PUSH     AX  ; [F4BB3: 50]
    PUSH     ES  ; [F4BB4: 06]
    PUSH     BX  ; [F4BB5: 53]
    MOV      AX, 03000h  ; [F4BB6: B8 00 30]
    MOV      ES, AX  ; [F4BB9: 8E C0]
    MOV      BX, 05000h  ; [F4BBB: BB 00 50]
    MOV      ES:WORD PTR [BX], 08E00h  ; [F4BBE: 26 C7 07 00 8E]
    MOV      ES:WORD PTR 00002h[BX], 00400h  ; [F4BC3: 26 C7 47 02 00 04]
    POP      BX  ; [F4BC9: 5B]
    POP      ES  ; [F4BCA: 07]
    MOV      AL, 00000h  ; [F4BCB: B0 00]
    MOV      AH, 00030h  ; [F4BCD: B4 30]
    CALL     set_cursor_pos  ; [F4BCF: E8 E7 EE]
    MOV      AX, 023BFh  ; [F4BD2: B8 BF 23]
    MOV      CX, 00007h  ; [F4BD5: B9 07 00]
    CALL     print_string_es_ax  ; [F4BD8: E8 11 F0]
    MOV      AH, 00000h  ; [F4BDB: B4 00]
    MOV      AL, BYTE PTR [00120h]  ; [F4BDD: A0 20 01]
    CALL     conout_dec_word  ; [F4BE0: E8 E8 EF]
    MOV      AL, 0000Dh  ; [F4BE3: B0 0D]
    CALL     conout_char  ; [F4BE5: E8 F0 EE]
    MOV      AL, 0000Ah  ; [F4BE8: B0 0A]
    CALL     conout_char  ; [F4BEA: E8 EB EE]
    POP      AX  ; [F4BED: 58]
    CALL     set_cursor_pos  ; [F4BEE: E8 C8 EE]
    MOV      AX, WORD PTR [0012Dh]  ; [F4BF1: A1 2D 01]
    AND      AX, 08000h  ; [F4BF4: 25 00 80]
    JZ       loc_13fc  ; [F4BF7: 74 43]
    MOV      AX, 024A4h  ; [F4BF9: B8 A4 24]
    MOV      CX, 0FFFFh  ; [F4BFC: B9 FF FF]
    CALL     print_string_es_ax  ; [F4BFF: E8 EA EF]
loc_13c2:
    STI  ; [F4C02: FB]
    CALL     beep_error_code_pattern  ; [F4C03: E8 3F 00]
    CLI  ; [F4C06: FA]
    MOV      WORD PTR [00135h], 00000h  ; [F4C07: C7 06 35 01 00 00]
loc_13cd:
    STI  ; [F4C0D: FB]
    CMP      WORD PTR [00135h], 00258h  ; [F4C0E: 81 3E 35 01 58 02]
    CLI  ; [F4C14: FA]
    JNC      loc_13c2  ; [F4C15: 73 EB]
    MOV      AL, BYTE PTR [00132h]  ; [F4C17: A0 32 01]
    CMP      AL, 000FFh  ; [F4C1A: 3C FF]
    JNZ      loc_13cd  ; [F4C1C: 75 EF]
    CMP      BYTE PTR [00133h], 00020h  ; [F4C1E: 80 3E 33 01 20]
    JNZ      loc_13cd  ; [F4C23: 75 E8]
    CALL     selftest_check_keyboard  ; [F4C25: E8 28 FD]
    MOV      AX, WORD PTR [0012Dh]  ; [F4C28: A1 2D 01]
    TEST     AX, 04000h  ; [F4C2B: A9 00 40]
    JNZ      loc_13fc  ; [F4C2E: 75 0C]
    CMP      WORD PTR [00130h], 00000h  ; [F4C30: 83 3E 30 01 00]
    JNZ      loc_13fc  ; [F4C35: 75 05]
    DEC      AL  ; [F4C37: FE C8]
    MOV      WORD PTR [0012Dh], AX  ; [F4C39: A3 2D 01]
loc_13fc:
    MOV      BYTE PTR [00120h], 00000h  ; [F4C3C: C6 06 20 01 00]
    POP      DX  ; [F4C41: 5A]
    POP      CX  ; [F4C42: 59]
    POP      AX  ; [F4C43: 58]
    RETN  ; [F4C44: C3]

; ----------------------------------------------------------------------------
; beep_error_code_pattern (ROM: 4C45h, FB84:1405h)
; Afspiller bip-sekvens svarende til selftest-fejlkoden i var_selftest_error_flags
; ----------------------------------------------------------------------------
beep_error_code_pattern:
    PUSH     AX  ; [F4C45: 50]
    PUSH     BX  ; [F4C46: 53]
    PUSH     CX  ; [F4C47: 51]
    MOV      CH, 00000h  ; [F4C48: B5 00]
    MOV      CL, BYTE PTR [00120h]  ; [F4C4A: 8A 0E 20 01]
    MOV      BL, 00001h  ; [F4C4E: B3 01]
loc_1410:
    CMP      BYTE PTR [00132h], 000FFh  ; [F4C50: 80 3E 32 01 FF]
    JZ       loc_1432  ; [F4C55: 74 1B]
    MOV      AX, 003E8h  ; [F4C57: B8 E8 03]
    AND      BL, 00003h  ; [F4C5A: 80 E3 03]
    JNZ      loc_1422  ; [F4C5D: 75 03]
    ADD      AX, 003E8h  ; [F4C5F: 05 E8 03]
loc_1422:
    PUSHF  ; [F4C62: 9C]
    CLI  ; [F4C63: FA]
    CALL     beep_speaker_tone_ax  ; [F4C64: E8 73 F0]
    POPF  ; [F4C67: 9D]
    INC      BL  ; [F4C68: FE C3]
    MOV      AX, 0C350h  ; [F4C6A: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F4C6D: E8 8E F7]
    LOOP     loc_1410  ; [F4C70: E2 DE]
loc_1432:
    POP      CX  ; [F4C72: 59]
    POP      BX  ; [F4C73: 5B]
    POP      AX  ; [F4C74: 58]
    RETN  ; [F4C75: C3]

; ----------------------------------------------------------------------------
; mute_sound_chip (ROM: 4C76h, FB84:1436h)
; ----------------------------------------------------------------------------
mute_sound_chip:
    PUSH     ES  ; [F4C76: 06]
    PUSH     AX  ; [F4C77: 50]
    PUSH     CX  ; [F4C78: 51]
    PUSH     DI  ; [F4C79: 57]
    CLD  ; [F4C7A: FC]
    MOV      AX, 03000h  ; [F4C7B: B8 00 30]
    MOV      ES, AX  ; [F4C7E: 8E C0]
    MOV      DI, 05000h  ; [F4C80: BF 00 50]
    MOV      CX, 00050h  ; [F4C83: B9 50 00]
    XOR      AX, AX  ; [F4C86: 33 C0]
    REP STOSW  ; [F4C88: F3 AB]
    POP      DI  ; [F4C8A: 5F]
    POP      CX  ; [F4C8B: 59]
    POP      AX  ; [F4C8C: 58]
    POP      ES  ; [F4C8D: 07]
    RETN  ; [F4C8E: C3]

; ----------------------------------------------------------------------------
; selftest_status_display (ROM: 4C8Fh, FB84:144Fh)
; ----------------------------------------------------------------------------
selftest_status_display:
    MOV      AX, WORD PTR [0012Dh]  ; [F4C8F: A1 2D 01]
    PUSH     AX  ; [F4C92: 50]
    OR       AX, 08000h  ; [F4C93: 0D 00 80]
    MOV      WORD PTR [0012Dh], AX  ; [F4C96: A3 2D 01]
    MOV      AX, 024B0h  ; [F4C99: B8 B0 24]
    MOV      CX, 0000Bh  ; [F4C9C: B9 0B 00]
    CALL     print_string_es_ax  ; [F4C9F: E8 4A EF]
    MOV      AX, WORD PTR [00130h]  ; [F4CA2: A1 30 01]
    CALL     conout_dec_word  ; [F4CA5: E8 23 EF]
    CALL     wait_key_press  ; [F4CA8: E8 5E EF]
    POP      AX  ; [F4CAB: 58]
    MOV      WORD PTR [0012Dh], AX  ; [F4CAC: A3 2D 01]
    RETN  ; [F4CAF: C3]

; ----------------------------------------------------------------------------
; selftest_poll_devices (ROM: 4CB0h, FB84:1470h)
; ----------------------------------------------------------------------------
selftest_poll_devices:
    PUSH     AX  ; [F4CB0: 50]
    PUSH     BX  ; [F4CB1: 53]
    PUSH     CX  ; [F4CB2: 51]
    PUSH     DI  ; [F4CB3: 57]
    PUSH     SI  ; [F4CB4: 56]
    MOV      CX, WORD PTR [0012Dh]  ; [F4CB5: 8B 0E 2D 01]
    CALL     get_cursor_pos  ; [F4CB9: E8 EB ED]
    PUSH     AX  ; [F4CBC: 50]
    MOV      AL, CL  ; [F4CBD: 8A C1]
    DEC      AL  ; [F4CBF: FE C8]
    MOV      AH, 00002h  ; [F4CC1: B4 02]
    CALL     set_cursor_pos  ; [F4CC3: E8 F3 ED]
    MOV      AL, 0002Ah  ; [F4CC6: B0 2A]
    CALL     conout_char  ; [F4CC8: E8 0D EE]
    POP      AX  ; [F4CCB: 58]
    CALL     set_cursor_pos  ; [F4CCC: E8 EA ED]
    TEST     CX, 000FFh  ; [F4CCF: F7 C1 FF 00]
    JNZ      loc_149e  ; [F4CD3: 75 09]
loc_1495:
    INC      WORD PTR [00130h]  ; [F4CD5: FF 06 30 01]
    CALL     selftest_status_display  ; [F4CD9: E8 B3 FF]
    JMP SHORT     loc_14a4  ; [F4CDC: EB 06]

loc_149e:
    TEST     CX, 04000h  ; [F4CDE: F7 C1 00 40]
    JNZ      loc_1495  ; [F4CE2: 75 F1]
loc_14a4:
    MOV      CX, WORD PTR [0012Dh]  ; [F4CE4: 8B 0E 2D 01]
    AND      CX, 000FFh  ; [F4CE8: 81 E1 FF 00]
    MOV      DI, CX  ; [F4CEC: 8B F9]
    CMP      CL, 00000h  ; [F4CEE: 80 F9 00]
    JZ       loc_14cb  ; [F4CF1: 74 18]
    MOV      BX, 0264Bh  ; [F4CF3: BB 4B 26]
    MOV      SI, 00004h  ; [F4CF6: BE 04 00]
loc_14b9:
    ADD      BX, SI  ; [F4CF9: 03 DE]
    LOOP     loc_14b9  ; [F4CFB: E2 FC]
    SUB      BX, SI  ; [F4CFD: 2B DE]
    MOV      AX, ES:WORD PTR [BX]  ; [F4CFF: 26 8B 07]
    MOV      CX, ES:WORD PTR 00002h[BX]  ; [F4D02: 26 8B 4F 02]
    CALL     print_string_es_ax  ; [F4D06: E8 E3 EE]
    SHL      DI, 00001h  ; [F4D09: D1 E7]
loc_14cb:
    CALL     ES:WORD PTR 0262Dh[DI]  ; [F4D0B: 26 FF 95 2D 26]
    POP      SI  ; [F4D10: 5E]
    POP      DI  ; [F4D11: 5F]
    POP      CX  ; [F4D12: 59]
    POP      BX  ; [F4D13: 5B]
    POP      AX  ; [F4D14: 58]
    RETN  ; [F4D15: C3]

; ----------------------------------------------------------------------------
; diag_test_ram_refresh (ROM: 4D16h, FB84:14D6h)
; ----------------------------------------------------------------------------
diag_test_ram_refresh:
    LEA      AX, WORD PTR [00400h]  ; [F4D16: 8D 06 00 04]
    MOV      CX, 01000h  ; [F4D1A: B9 00 10]
    CALL     clear_memory_words  ; [F4D1D: E8 7B F6]
    MOV      CX, 00002h  ; [F4D20: B9 02 00]
    TEST     WORD PTR [0012Dh], 04000h  ; [F4D23: F7 06 2D 01 00 40]
    JZ       loc_14ee  ; [F4D29: 74 03]
    MOV      CX, 0003Ch  ; [F4D2B: B9 3C 00]
loc_14ee:
    MOV      AX, 0C350h  ; [F4D2E: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F4D31: E8 CA F6]
    LOOP     loc_14ee  ; [F4D34: E2 F8]
    TEST     WORD PTR [0012Dh], 00400h  ; [F4D36: F7 06 2D 01 00 04]
    JNZ      loc_151c  ; [F4D3C: 75 1E]
    MOV      CX, 00064h  ; [F4D3E: B9 64 00]
loc_1501:
    PUSH     CX  ; [F4D41: 51]
    LEA      BX, WORD PTR [00400h]  ; [F4D42: 8D 1E 00 04]
    MOV      CX, 01000h  ; [F4D46: B9 00 10]
    MOV      SI, 00000h  ; [F4D49: BE 00 00]
    MOV      AX, 00000h  ; [F4D4C: B8 00 00]
loc_150f:
    CMP      AX, WORD PTR [BX+SI]  ; [F4D4F: 3B 00]
    JNZ      loc_151d  ; [F4D51: 75 0A]
    ADD      SI, 00002h  ; [F4D53: 83 C6 02]
    INC      AX  ; [F4D56: 40]
    LOOP     loc_150f  ; [F4D57: E2 F6]
    POP      CX  ; [F4D59: 59]
    LOOP     loc_1501  ; [F4D5A: E2 E5]
loc_151c:
    RETN  ; [F4D5C: C3]

loc_151d:
    POP      CX  ; [F4D5D: 59]
    MOV      WORD PTR [00121h], SI  ; [F4D5E: 89 36 21 01]
    MOV      WORD PTR [00123h], AX  ; [F4D62: A3 23 01]
    MOV      AX, WORD PTR [BX+SI]  ; [F4D65: 8B 00]
    MOV      WORD PTR [00125h], AX  ; [F4D67: A3 25 01]
    MOV      BYTE PTR [00120h], 00009h  ; [F4D6A: C6 06 20 01 09]
    RETN  ; [F4D6F: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_timers (ROM: 4D70h, FB84:1530h)
; ----------------------------------------------------------------------------
diag_test_i186_timers:
    MOV      DX, 0FF60h  ; [F4D70: BA 60 FF]
    MOV      AX, 00000h  ; [F4D73: B8 00 00]
    OUT      DX, AX  ; [F4D76: EF]
    MOV      DX, 0FF62h  ; [F4D77: BA 62 FF]
    MOV      AX, 02710h  ; [F4D7A: B8 10 27]
    MOV      WORD PTR [00123h], AX  ; [F4D7D: A3 23 01]
    OUT      DX, AX  ; [F4D80: EF]
    MOV      DX, 0FF66h  ; [F4D81: BA 66 FF]
    MOV      AX, 0C000h  ; [F4D84: B8 00 C0]
    OUT      DX, AX  ; [F4D87: EF]
    MOV      BX, 003E8h  ; [F4D88: BB E8 03]
    IN       AX, DX  ; [F4D8B: ED]
    TEST     AX, 00020h  ; [F4D8C: A9 20 00]
    JNZ      loc_155e  ; [F4D8F: 75 0D]
loc_1551:
    MOV      CL, 000F0h  ; [F4D91: B1 F0]
    SHR      CL, CL  ; [F4D93: D2 E9]
    IN       AX, DX  ; [F4D95: ED]
    TEST     AX, 00020h  ; [F4D96: A9 20 00]
    JNZ      loc_1578  ; [F4D99: 75 1D]
    DEC      BX  ; [F4D9B: 4B]
    JNZ      loc_1551  ; [F4D9C: 75 F3]
loc_155e:
    TEST     WORD PTR [0012Dh], 00800h  ; [F4D9E: F7 06 2D 01 00 08]
    JNZ      loc_1576  ; [F4DA4: 75 10]
    MOV      BYTE PTR [00120h], 0000Ah  ; [F4DA6: C6 06 20 01 0A]
    SUB      DX, 00006h  ; [F4DAB: 83 EA 06]
    MOV      WORD PTR [00121h], DX  ; [F4DAE: 89 16 21 01]
    IN       AX, DX  ; [F4DB2: ED]
    MOV      WORD PTR [00125h], AX  ; [F4DB3: A3 25 01]
loc_1576:
    JMP SHORT     loc_15c3  ; [F4DB6: EB 4B]

loc_1578:
    MOV      DX, 0FF58h  ; [F4DB8: BA 58 FF]
    MOV      AX, 00000h  ; [F4DBB: B8 00 00]
    OUT      DX, AX  ; [F4DBE: EF]
    MOV      DX, 0FF5Ah  ; [F4DBF: BA 5A FF]
    MOV      AX, 00005h  ; [F4DC2: B8 05 00]
    MOV      WORD PTR [00123h], AX  ; [F4DC5: A3 23 01]
    OUT      DX, AX  ; [F4DC8: EF]
    MOV      DX, 0FF5Eh  ; [F4DC9: BA 5E FF]
    MOV      AX, 0C008h  ; [F4DCC: B8 08 C0]
    OUT      DX, AX  ; [F4DCF: EF]
    MOV      DX, 0FF60h  ; [F4DD0: BA 60 FF]
    MOV      AX, 00000h  ; [F4DD3: B8 00 00]
    OUT      DX, AX  ; [F4DD6: EF]
    MOV      DX, 0FF62h  ; [F4DD7: BA 62 FF]
    MOV      AX, 02710h  ; [F4DDA: B8 10 27]
    OUT      DX, AX  ; [F4DDD: EF]
    MOV      DX, 0FF66h  ; [F4DDE: BA 66 FF]
    MOV      AX, 0C000h  ; [F4DE1: B8 00 C0]
    ADD      AX, WORD PTR 00001h  ; [F4DE4: 05 01 00]
    OUT      DX, AX  ; [F4DE7: EF]
    MOV      DX, 0FF5Eh  ; [F4DE8: BA 5E FF]
    MOV      BX, 0C350h  ; [F4DEB: BB 50 C3]
    IN       AX, DX  ; [F4DEE: ED]
    TEST     AX, 00020h  ; [F4DEF: A9 20 00]
    JNZ      loc_155e  ; [F4DF2: 75 AA]
loc_15b4:
    MOV      CL, 000F0h  ; [F4DF4: B1 F0]
    SHR      CL, CL  ; [F4DF6: D2 E9]
    IN       AX, DX  ; [F4DF8: ED]
    TEST     AX, 00020h  ; [F4DF9: A9 20 00]
    JNZ      loc_15c3  ; [F4DFC: 75 05]
    DEC      BX  ; [F4DFE: 4B]
    JNZ      loc_15b4  ; [F4DFF: 75 F3]
    JMP SHORT     loc_155e  ; [F4E01: EB 9B]

loc_15c3:
    MOV      DX, 0FF60h  ; [F4E03: BA 60 FF]
    MOV      AX, 00000h  ; [F4E06: B8 00 00]
    OUT      DX, AX  ; [F4E09: EF]
    MOV      DX, 0FF62h  ; [F4E0A: BA 62 FF]
    MOV      AX, 02710h  ; [F4E0D: B8 10 27]
    OUT      DX, AX  ; [F4E10: EF]
    MOV      DX, 0FF66h  ; [F4E11: BA 66 FF]
    MOV      AX, 0C000h  ; [F4E14: B8 00 C0]
    OUT      DX, AX  ; [F4E17: EF]
    MOV      DX, 0FF58h  ; [F4E18: BA 58 FF]
    MOV      AX, 00000h  ; [F4E1B: B8 00 00]
    OUT      DX, AX  ; [F4E1E: EF]
    ADD      DX, 00002h  ; [F4E1F: 83 C2 02]
    MOV      AX, 003E8h  ; [F4E22: B8 E8 03]
    OUT      DX, AX  ; [F4E25: EF]
    ADD      DX, 00002h  ; [F4E26: 83 C2 02]
    OUT      DX, AX  ; [F4E29: EF]
    ADD      DX, 00002h  ; [F4E2A: 83 C2 02]
    MOV      AX, 0C002h  ; [F4E2D: B8 02 C0]
    OUT      DX, AX  ; [F4E30: EF]
    MOV      AX, 0C350h  ; [F4E31: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F4E34: E8 C7 F5]
    RETN  ; [F4E37: C3]

; ----------------------------------------------------------------------------
; dma0_test_transfer_setup (ROM: 4E38h, FB84:15F8h)
; Konfigurerer 80186 DMA kanal 0 til RAM-til-RAM testoverfoersel
; ----------------------------------------------------------------------------
dma0_test_transfer_setup:
    PUSH     AX  ; [F4E38: 50]
    PUSH     BX  ; [F4E39: 53]
    PUSH     CX  ; [F4E3A: 51]
    PUSH     DX  ; [F4E3B: 52]
    MOV      DX, 0FFC0h  ; [F4E3C: BA C0 FF]
    MOV      CL, 00004h  ; [F4E3F: B1 04]
    MOV      BX, DS  ; [F4E41: 8C DB]
    AND      BX, 00FFFh  ; [F4E43: 81 E3 FF 0F]
    SHL      BX, CL  ; [F4E47: D3 E3]
    MOV      AX, 00400h  ; [F4E49: B8 00 04]
    ADD      AX, BX  ; [F4E4C: 03 C3]
    OUT      DX, AX  ; [F4E4E: EF]
    MOV      AX, DS  ; [F4E4F: 8C D8]
    AND      AX, 0F000h  ; [F4E51: 25 00 F0]
    XCHG     AL, AH  ; [F4E54: 86 C4]
    SHR      AL, CL  ; [F4E56: D2 E8]
    ADD      DX, 00002h  ; [F4E58: 83 C2 02]
    OUT      DX, AX  ; [F4E5B: EF]
    MOV      AX, 02400h  ; [F4E5C: B8 00 24]
    ADD      AX, BX  ; [F4E5F: 03 C3]
    ADD      DX, 00002h  ; [F4E61: 83 C2 02]
    OUT      DX, AX  ; [F4E64: EF]
    MOV      AX, DS  ; [F4E65: 8C D8]
    AND      AX, 0F000h  ; [F4E67: 25 00 F0]
    XCHG     AL, AH  ; [F4E6A: 86 C4]
    SHR      AL, CL  ; [F4E6C: D2 E8]
    ADD      DX, 00002h  ; [F4E6E: 83 C2 02]
    OUT      DX, AX  ; [F4E71: EF]
    MOV      AX, 01000h  ; [F4E72: B8 00 10]
    SHL      AX, 00001h  ; [F4E75: D1 E0]
    ADD      DX, 00002h  ; [F4E77: 83 C2 02]
    OUT      DX, AX  ; [F4E7A: EF]
    MOV      AX, 0B606h  ; [F4E7B: B8 06 B6]
    ADD      DX, 00002h  ; [F4E7E: 83 C2 02]
    OUT      DX, AX  ; [F4E81: EF]
    MOV      DX, 0FFD0h  ; [F4E82: BA D0 FF]
    MOV      CL, 00004h  ; [F4E85: B1 04]
    MOV      BX, DS  ; [F4E87: 8C DB]
    AND      BX, 00FFFh  ; [F4E89: 81 E3 FF 0F]
    SHL      BX, CL  ; [F4E8D: D3 E3]
    MOV      AX, 00400h  ; [F4E8F: B8 00 04]
    ADD      AX, 01FFFh  ; [F4E92: 05 FF 1F]
    ADD      AX, BX  ; [F4E95: 03 C3]
    OUT      DX, AX  ; [F4E97: EF]
    MOV      AX, DS  ; [F4E98: 8C D8]
    AND      AX, 0F000h  ; [F4E9A: 25 00 F0]
    XCHG     AL, AH  ; [F4E9D: 86 C4]
    SHR      AL, CL  ; [F4E9F: D2 E8]
    ADD      DX, 00002h  ; [F4EA1: 83 C2 02]
    OUT      DX, AX  ; [F4EA4: EF]
    MOV      AX, 04400h  ; [F4EA5: B8 00 44]
    ADD      AX, 01FFFh  ; [F4EA8: 05 FF 1F]
    ADD      AX, BX  ; [F4EAB: 03 C3]
    ADD      DX, 00002h  ; [F4EAD: 83 C2 02]
    OUT      DX, AX  ; [F4EB0: EF]
    MOV      AX, DS  ; [F4EB1: 8C D8]
    AND      AX, 0F000h  ; [F4EB3: 25 00 F0]
    XCHG     AL, AH  ; [F4EB6: 86 C4]
    SHR      AL, CL  ; [F4EB8: D2 E8]
    ADD      DX, 00002h  ; [F4EBA: 83 C2 02]
    OUT      DX, AX  ; [F4EBD: EF]
    MOV      AX, 01000h  ; [F4EBE: B8 00 10]
    SHL      AX, 00001h  ; [F4EC1: D1 E0]
    ADD      DX, 00002h  ; [F4EC3: 83 C2 02]
    OUT      DX, AX  ; [F4EC6: EF]
    MOV      AX, 0DA06h  ; [F4EC7: B8 06 DA]
    ADD      DX, 00002h  ; [F4ECA: 83 C2 02]
    OUT      DX, AX  ; [F4ECD: EF]
    POP      DX  ; [F4ECE: 5A]
    POP      CX  ; [F4ECF: 59]
    POP      BX  ; [F4ED0: 5B]
    POP      AX  ; [F4ED1: 58]
    RETN  ; [F4ED2: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_dma (ROM: 4ED3h, FB84:1693h)
; ----------------------------------------------------------------------------
diag_test_i186_dma:
    MOV      AX, 02400h  ; [F4ED3: B8 00 24]
    MOV      CX, 01000h  ; [F4ED6: B9 00 10]
    CALL     zero_memory_words  ; [F4ED9: E8 D3 F4]
    MOV      AX, 04400h  ; [F4EDC: B8 00 44]
    MOV      CX, 01000h  ; [F4EDF: B9 00 10]
    CALL     zero_memory_words  ; [F4EE2: E8 CA F4]
    CALL     dma0_test_transfer_setup  ; [F4EE5: E8 50 FF]
    MOV      AX, 007D0h  ; [F4EE8: B8 D0 07]
    CALL     busy_loop_delay_ax  ; [F4EEB: E8 10 F5]
    MOV      DX, 0FFC8h  ; [F4EEE: BA C8 FF]
    IN       AX, DX  ; [F4EF1: ED]
    CMP      AX, WORD PTR 00000h  ; [F4EF2: 3D 00 00]
    JNZ      loc_16c0  ; [F4EF5: 75 09]
    MOV      DX, 0FFD8h  ; [F4EF7: BA D8 FF]
    IN       AX, DX  ; [F4EFA: ED]
    CMP      AX, WORD PTR 00000h  ; [F4EFB: 3D 00 00]
    JZ       loc_16db  ; [F4EFE: 74 1B]
loc_16c0:
    TEST     WORD PTR [0012Dh], 00800h  ; [F4F00: F7 06 2D 01 00 08]
    JNZ      loc_16da  ; [F4F06: 75 12]
    MOV      BYTE PTR [00120h], 00004h  ; [F4F08: C6 06 20 01 04]
    MOV      WORD PTR [00121h], DX  ; [F4F0D: 89 16 21 01]
    MOV      WORD PTR [00123h], 00000h  ; [F4F11: C7 06 23 01 00 00]
    MOV      WORD PTR [00125h], AX  ; [F4F17: A3 25 01]
loc_16da:
    RETN  ; [F4F1A: C3]

loc_16db:
    MOV      AX, 00400h  ; [F4F1B: B8 00 04]
    MOV      BX, 02400h  ; [F4F1E: BB 00 24]
    MOV      CX, 01000h  ; [F4F21: B9 00 10]
    CALL     compare_memory_words  ; [F4F24: E8 9A F4]
    CMP      AL, 00000h  ; [F4F27: 3C 00]
    JZ       loc_16f1  ; [F4F29: 74 06]
loc_16eb:
    MOV      BYTE PTR [00120h], 00003h  ; [F4F2B: C6 06 20 01 03]
loc_16f0:
    RETN  ; [F4F30: C3]

loc_16f1:
    MOV      AX, 00400h  ; [F4F31: B8 00 04]
    MOV      BX, 04400h  ; [F4F34: BB 00 44]
    MOV      CX, 01000h  ; [F4F37: B9 00 10]
    CALL     compare_memory_words  ; [F4F3A: E8 84 F4]
    CMP      AL, 00000h  ; [F4F3D: 3C 00]
    JZ       loc_16f0  ; [F4F3F: 74 EF]
    JMP SHORT     loc_16eb  ; [F4F41: EB E8]

isr_dma0_selftest:
    PUSH     AX  ; [F4F43: 50]
    CALL     issue_82730_channel_attention  ; [F4F44: E8 DE F3]
    MOV      WORD PTR [00139h], AX  ; [F4F47: A3 39 01]
    POP      AX  ; [F4F4A: 58]
    IRET  ; [F4F4B: CF]

; ----------------------------------------------------------------------------
; diag_test_8259_pic (ROM: 4F4Ch, FB84:170Ch)
; ----------------------------------------------------------------------------
diag_test_8259_pic:
    STI  ; [F4F4C: FB]
    MOV      AX, 0C350h  ; [F4F4D: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F4F50: E8 AB F4]
    CLI  ; [F4F53: FA]
    TEST     WORD PTR [0012Dh], 00800h  ; [F4F54: F7 06 2D 01 00 08]
    JNZ      loc_1737  ; [F4F5A: 75 1B]
    MOV      AX, WORD PTR [00139h]  ; [F4F5C: A1 39 01]
    CMP      AX, WORD PTR 0FFFFh  ; [F4F5F: 3D FF FF]
    JNZ      loc_172a  ; [F4F62: 75 06]
    MOV      BYTE PTR [00120h], 00006h  ; [F4F64: C6 06 20 01 06]
    RETN  ; [F4F69: C3]

loc_172a:
    CMP      AX, WORD PTR 00024h  ; [F4F6A: 3D 24 00]
    JZ       loc_1737  ; [F4F6D: 74 08]
    MOV      BYTE PTR [00120h], 0000Bh  ; [F4F6F: C6 06 20 01 0B]
    MOV      WORD PTR [00121h], AX  ; [F4F74: A3 21 01]
loc_1737:
    RETN  ; [F4F77: C3]

; ----------------------------------------------------------------------------
; trigger_i186_timer2_irq (ROM: 4F78h, FB84:1738h)
; Starter 80186 Timer 2 med max=1 for at udloese intern timer-afbrydelse
; ----------------------------------------------------------------------------
trigger_i186_timer2_irq:
    PUSH     DX  ; [F4F78: 52]
    PUSH     AX  ; [F4F79: 50]
    MOV      DX, 0FF60h  ; [F4F7A: BA 60 FF]
    MOV      AX, 00000h  ; [F4F7D: B8 00 00]
    OUT      DX, AX  ; [F4F80: EF]
    MOV      DX, 0FF62h  ; [F4F81: BA 62 FF]
    MOV      AX, 00001h  ; [F4F84: B8 01 00]
    OUT      DX, AX  ; [F4F87: EF]
    MOV      DX, 0FF66h  ; [F4F88: BA 66 FF]
    MOV      AX, 0E000h  ; [F4F8B: B8 00 E0]
    OUT      DX, AX  ; [F4F8E: EF]
    POP      AX  ; [F4F8F: 58]
    POP      DX  ; [F4F90: 5A]
    RETN  ; [F4F91: C3]

; ----------------------------------------------------------------------------
; diag_test_i186_interrupts (ROM: 4F92h, FB84:1752h)
; ----------------------------------------------------------------------------
diag_test_i186_interrupts:
    PUSH     DS  ; [F4F92: 1E]
    PUSH     ES  ; [F4F93: 06]
    MOV      WORD PTR [00139h], 0FFFFh  ; [F4F94: C7 06 39 01 FF FF]
    MOV      AX, CS:WORD PTR [00000h]  ; [F4F9A: 2E A1 00 00]
    MOV      DS, AX  ; [F4F9E: 8E D8]
    MOV      AX, 00000h  ; [F4FA0: B8 00 00]
    MOV      ES, AX  ; [F4FA3: 8E C0]
    MOV      SI, 02760h  ; [F4FA5: BE 60 27]
    MOV      DI, 0004Ch  ; [F4FA8: BF 4C 00]
    MOV      CX, 00004h  ; [F4FAB: B9 04 00]
    CLD  ; [F4FAE: FC]
    JMP SHORT     loc_1771  ; [F4FAF: EB 00]

loc_1771:
    REP MOVSB  ; [F4FB1: F3 A4]
    POP      ES  ; [F4FB3: 07]
    POP      DS  ; [F4FB4: 1F]
    MOV      DX, 0FF28h  ; [F4FB5: BA 28 FF]
    IN       AX, DX  ; [F4FB8: ED]
    PUSH     AX  ; [F4FB9: 50]
    MOV      AX, 000FCh  ; [F4FBA: B8 FC 00]
    OUT      DX, AX  ; [F4FBD: EF]
    CALL     trigger_i186_timer2_irq  ; [F4FBE: E8 B7 FF]
    STI  ; [F4FC1: FB]
    MOV      AX, 00FA0h  ; [F4FC2: B8 A0 0F]
    CALL     busy_loop_delay_ax  ; [F4FC5: E8 36 F4]
    CLI  ; [F4FC8: FA]
    POP      AX  ; [F4FC9: 58]
    MOV      DX, 0FF28h  ; [F4FCA: BA 28 FF]
    OUT      DX, AX  ; [F4FCD: EF]
    CALL     setup_interrupt_vectors  ; [F4FCE: E8 9A F3]
    TEST     WORD PTR [0012Dh], 00800h  ; [F4FD1: F7 06 2D 01 00 08]
    JNZ      loc_17a6  ; [F4FD7: 75 0D]
    MOV      AX, WORD PTR [00139h]  ; [F4FD9: A1 39 01]
    CMP      AX, WORD PTR 0FFFFh  ; [F4FDC: 3D FF FF]
    JNZ      loc_17a7  ; [F4FDF: 75 06]
    MOV      BYTE PTR [00120h], 0000Ch  ; [F4FE1: C6 06 20 01 0C]
loc_17a6:
    RETN  ; [F4FE6: C3]

loc_17a7:
    CMP      AX, WORD PTR 00008h  ; [F4FE7: 3D 08 00]
    JZ       loc_17b5  ; [F4FEA: 74 09]
    MOV      BYTE PTR [00120h], 0000Dh  ; [F4FEC: C6 06 20 01 0D]
    MOV      WORD PTR [00121h], AX  ; [F4FF1: A3 21 01]
    RETN  ; [F4FF4: C3]

loc_17b5:
    RETN  ; [F4FF5: C3]

; ----------------------------------------------------------------------------
; diag_test_keyboard (ROM: 4FF6h, FB84:17B6h)
; ----------------------------------------------------------------------------
diag_test_keyboard:
    TEST     WORD PTR [0012Dh], 00800h  ; [F4FF6: F7 06 2D 01 00 08]
    JNZ      loc_17dd  ; [F4FFC: 75 1F]
    MOV      AL, BYTE PTR [00065h]  ; [F4FFE: A0 65 00]
    CMP      AL, 000AAh  ; [F5001: 3C AA]
    JNZ      loc_17cf  ; [F5003: 75 0A]
    MOV      AX, 027F8h  ; [F5005: B8 F8 27]
    MOV      CX, 00014h  ; [F5008: B9 14 00]
    CALL     print_string_es_ax  ; [F500B: E8 DE EB]
    RETN  ; [F500E: C3]

loc_17cf:
    CMP      AL, 00000h  ; [F500F: 3C 00]
    JZ       loc_17dd  ; [F5011: 74 0A]
    MOV      BYTE PTR [00120h], 00011h  ; [F5013: C6 06 20 01 11]
    MOV      AH, 00000h  ; [F5018: B4 00]
    MOV      WORD PTR [00125h], AX  ; [F501A: A3 25 01]
loc_17dd:
    RETN  ; [F501D: C3]

isr_lan_selftest:
    PUSH     AX  ; [F501E: 50]
    PUSH     DS  ; [F501F: 1E]
    MOV      AX, CS:WORD PTR [00002h]  ; [F5020: 2E A1 02 00]
    MOV      DS, AX  ; [F5024: 8E D8]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F5026: 60]
    MOV      BYTE PTR [06478h], 000FFh  ; [F5027: C6 06 78 64 FF]
    MOV      BX, 0640Ah  ; [F502C: BB 0A 64]
    CMP      BYTE PTR [06478h], 00001h  ; [F502F: 80 3E 78 64 01]
    JZ       loc_1808  ; [F5034: 74 12]
    MOV      AX, 00770h  ; [F5036: B8 70 07]
    MOV      CX, 0FFFFh  ; [F5039: B9 FF FF]
loc_17fc:
    TEST     WORD PTR 00002h[BX], AX  ; [F503C: 85 47 02]
    JZ       loc_1808  ; [F503F: 74 07]
    LOOP     loc_17fc  ; [F5041: E2 F9]
    MOV      BYTE PTR [06478h], 00000h  ; [F5043: C6 06 78 64 00]
loc_1808:
    MOV      AX, WORD PTR [BX]  ; [F5048: 8B 07]
    MOV      WORD PTR [06476h], AX  ; [F504A: A3 76 64]
    AND      AX, 0F000h  ; [F504D: 25 00 F0]
    MOV      CX, WORD PTR 00002h[BX]  ; [F5050: 8B 4F 02]
    OR       AX, CX  ; [F5053: 0B C1]
    MOV      WORD PTR 00002h[BX], AX  ; [F5055: 89 47 02]
    MOV      DX, 00100h  ; [F5058: BA 00 01]
    IN       AL, DX  ; [F505B: EC]
loc_181c:
    MOV      AX, WORD PTR 00002h[BX]  ; [F505C: 8B 47 02]
    OR       AX, AX  ; [F505F: 0B C0]
    JNZ      loc_181c  ; [F5061: 75 F9]
    CALL     issue_82730_channel_attention  ; [F5063: E8 BF F2]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F5066: 61]
    POP      DS  ; [F5067: 1F]
    POP      AX  ; [F5068: 58]
    IRET  ; [F5069: CF]

; ----------------------------------------------------------------------------
; lan_selftest_issue_ca_and_wait (ROM: 506Ah, FB84:182Ah)
; Sender 82586 Channel Attention puls (port 0100h) og venter paa selftest-IRQ
; ----------------------------------------------------------------------------
lan_selftest_issue_ca_and_wait:
    MOV      BYTE PTR [06478h], 00000h  ; [F506A: C6 06 78 64 00]
    MOV      DX, 00100h  ; [F506F: BA 00 01]
    IN       AL, DX  ; [F5072: EC]
    MOV      CX, 0FFFFh  ; [F5073: B9 FF FF]
; ----------------------------------------------------------------------------
; lan_selftest_wait_irq (ROM: 5076h, FB84:1836h)
; Poller var_lan_test_irq_flag med timeout; saetter fejlkode 27h (Missing interrupt)
; ----------------------------------------------------------------------------
lan_selftest_wait_irq:
    STI  ; [F5076: FB]
    CMP      BYTE PTR [06478h], 000FFh  ; [F5077: 80 3E 78 64 FF]
    CLI  ; [F507C: FA]
    JZ       loc_1849  ; [F507D: 74 0A]
    LOOP     lan_selftest_wait_irq  ; [F507F: E2 F5]
    MOV      BYTE PTR [00120h], 00027h  ; [F5081: C6 06 20 01 27]
    MOV      AL, 000FFh  ; [F5086: B0 FF]
    RETN  ; [F5088: C3]

loc_1849:
    MOV      AL, 00000h  ; [F5089: B0 00]
    RETN  ; [F508B: C3]

; ----------------------------------------------------------------------------
; lan_selftest_reset_and_ca (ROM: 508Ch, FB84:184Ch)
; Sender 82586 reset-kommando (0080h) + CA og geninitialiserer SCB
; ----------------------------------------------------------------------------
lan_selftest_reset_and_ca:
    MOV      WORD PTR [BX], 00000h  ; [F508C: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00080h  ; [F5090: C7 47 02 80 00]
    MOV      DX, 00100h  ; [F5095: BA 00 01]
    IN       AL, DX  ; [F5098: EC]
    MOV      CX, 003E8h  ; [F5099: B9 E8 03]
    LOOP     $  ; [F509C: E2 FE]
    MOV      BX, 0640Ah  ; [F509E: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F50A1: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00000h  ; [F50A5: C7 47 02 00 00]
    CALL     lan_selftest_issue_ca_and_wait  ; [F50AA: E8 BD FF]
    RETN  ; [F50AD: C3]

; ----------------------------------------------------------------------------
; diag_test_82586_lan (ROM: 50AEh, FB84:186Eh)
; ----------------------------------------------------------------------------
diag_test_82586_lan:
    CMP      BYTE PTR [0005Dh], 000FFh  ; [F50AE: 80 3E 5D 00 FF]
    JZ       loc_187f  ; [F50B3: 74 0A]
    MOV      AX, 02817h  ; [F50B5: B8 17 28]
    MOV      CX, 0FFFFh  ; [F50B8: B9 FF FF]
    CALL     print_string_es_ax  ; [F50BB: E8 2E EB]
    RETN  ; [F50BE: C3]

loc_187f:
    PUSH     DS  ; [F50BF: 1E]
    PUSH     ES  ; [F50C0: 06]
    MOV      AX, 03000h  ; [F50C1: B8 00 30]
    MOV      DS, AX  ; [F50C4: 8E D8]
    MOV      BX, 0FFF6h  ; [F50C6: BB F6 FF]
    MOV      WORD PTR [BX], 00000h  ; [F50C9: C7 07 00 00]
    MOV      WORD PTR 00006h[BX], 0FFE0h  ; [F50CD: C7 47 06 E0 FF]
    MOV      WORD PTR 00008h[BX], 00003h  ; [F50D2: C7 47 08 03 00]
    MOV      BX, 0FFE0h  ; [F50D7: BB E0 FF]
loc_189a:
    MOV      AX, CS:WORD PTR [00002h]  ; [F50DA: 2E A1 02 00]
    PUSH     AX  ; [F50DE: 50]
    MOV      CL, 0000Ch  ; [F50DF: B1 0C]
    SHR      AX, CL  ; [F50E1: D3 E8]
    MOV      WORD PTR 00006h[BX], AX  ; [F50E3: 89 47 06]
    POP      AX  ; [F50E6: 58]
    MOV      CL, 00004h  ; [F50E7: B1 04]
    SHL      AX, CL  ; [F50E9: D3 E0]
    MOV      WORD PTR 00004h[BX], AX  ; [F50EB: 89 47 04]
    MOV      WORD PTR 00002h[BX], 0640Ah  ; [F50EE: C7 47 02 0A 64]
    MOV      WORD PTR [BX], 00001h  ; [F50F3: C7 07 01 00]
    CMP      BX, 0FFE0h  ; [F50F7: 83 FB E0]
    JNZ      loc_18c6  ; [F50FA: 75 0A]
    MOV      BX, 06000h  ; [F50FC: BB 00 60]
    MOV      AX, 0D000h  ; [F50FF: B8 00 D0]
    MOV      DS, AX  ; [F5102: 8E D8]
    JMP SHORT     loc_189a  ; [F5104: EB D4]

loc_18c6:
    MOV      AX, CS:WORD PTR [00002h]  ; [F5106: 2E A1 02 00]
    MOV      ES, AX  ; [F510A: 8E C0]
    MOV      AX, CS:WORD PTR [00000h]  ; [F510C: 2E A1 00 00]
    MOV      DS, AX  ; [F5110: 8E D8]
    MOV      DI, 0640Ah  ; [F5112: BF 0A 64]
    MOV      SI, 0289Bh  ; [F5115: BE 9B 28]
    MOV      CX, 00010h  ; [F5118: B9 10 00]
    CLD  ; [F511B: FC]
    REP MOVSB  ; [F511C: F3 A4]
    XOR      AX, AX  ; [F511E: 33 C0]
    MOV      ES, AX  ; [F5120: 8E C0]
    MOV      DI, 00094h  ; [F5122: BF 94 00]
    MOV      AX, 017DEh  ; [F5125: B8 DE 17]
    STOSW  ; [F5128: AB]
    MOV      AX, CS  ; [F5129: 8C C8]
    STOSW  ; [F512B: AB]
    POP      ES  ; [F512C: 07]
    POP      DS  ; [F512D: 1F]
    MOV      DX, 00002h  ; [F512E: BA 02 00]
    IN       AL, DX  ; [F5131: EC]
    PUSH     AX  ; [F5132: 50]
    MOV      AL, 000DFh  ; [F5133: B0 DF]
    OUT      DX, AL  ; [F5135: EE]
    MOV      AX, 02400h  ; [F5136: B8 00 24]
    MOV      CX, 00008h  ; [F5139: B9 08 00]
    CALL     zero_memory_words  ; [F513C: E8 70 F2]
    MOV      BYTE PTR [06478h], 00001h  ; [F513F: C6 06 78 64 01]
    MOV      DX, 00100h  ; [F5144: BA 00 01]
    IN       AL, DX  ; [F5147: EC]
    MOV      CX, 0FFFFh  ; [F5148: B9 FF FF]
    CALL     lan_selftest_wait_irq  ; [F514B: E8 28 FF]
    CMP      AL, 000FFh  ; [F514E: 3C FF]
    JNZ      loc_1915  ; [F5150: 75 03]
    JMP      NEAR PTR loc_1a17  ; [F5152: E9 02 01]

loc_1915:
    PUSH     DS  ; [F5155: 1E]
    PUSH     ES  ; [F5156: 06]
    POP      DS  ; [F5157: 1F]
    POP      ES  ; [F5158: 07]
    MOV      DI, 0641Ah  ; [F5159: BF 1A 64]
    MOV      SI, 028ABh  ; [F515C: BE AB 28]
    MOV      CX, 00012h  ; [F515F: B9 12 00]
    REP MOVSB  ; [F5162: F3 A4]
    PUSH     DS  ; [F5164: 1E]
    PUSH     ES  ; [F5165: 06]
    POP      DS  ; [F5166: 1F]
    POP      ES  ; [F5167: 07]
    MOV      BX, 0640Ah  ; [F5168: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F516B: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00100h  ; [F516F: C7 47 02 00 01]
    CALL     lan_selftest_issue_ca_and_wait  ; [F5174: E8 F3 FE]
    CMP      AL, 000FFh  ; [F5177: 3C FF]
    JNZ      loc_193e  ; [F5179: 75 03]
    JMP      NEAR PTR loc_1a17  ; [F517B: E9 D9 00]

loc_193e:
    MOV      BX, 0641Ah  ; [F517E: BB 1A 64]
    MOV      WORD PTR [BX], 00000h  ; [F5181: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 0E007h  ; [F5185: C7 47 02 07 E0]
    MOV      WORD PTR 00004h[BX], 00000h  ; [F518A: C7 47 04 00 00]
    MOV      BX, 0640Ah  ; [F518F: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F5192: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00100h  ; [F5196: C7 47 02 00 01]
    CALL     lan_selftest_issue_ca_and_wait  ; [F519B: E8 CC FE]
    CMP      AL, 000FFh  ; [F519E: 3C FF]
    JNZ      loc_1965  ; [F51A0: 75 03]
    JMP      NEAR PTR loc_1a17  ; [F51A2: E9 B2 00]

loc_1965:
    MOV      BX, 0641Ah  ; [F51A5: BB 1A 64]
    MOV      AX, WORD PTR [BX]  ; [F51A8: 8B 07]
    TEST     AX, 02000h  ; [F51AA: A9 00 20]
    JNZ      loc_1972  ; [F51AD: 75 03]
    JMP      NEAR PTR loc_1a40  ; [F51AF: E9 CE 00]

loc_1972:
    MOV      BX, 0640Ah  ; [F51B2: BB 0A 64]
    CALL     lan_selftest_reset_and_ca  ; [F51B5: E8 D4 FE]
    CMP      AL, 000FFh  ; [F51B8: 3C FF]
    JNZ      loc_197f  ; [F51BA: 75 03]
    JMP      NEAR PTR loc_1a17  ; [F51BC: E9 98 00]

loc_197f:
    PUSH     DS  ; [F51BF: 1E]
    PUSH     ES  ; [F51C0: 06]
    POP      DS  ; [F51C1: 1F]
    POP      ES  ; [F51C2: 07]
    MOV      DI, 0641Ah  ; [F51C3: BF 1A 64]
    MOV      SI, 028ABh  ; [F51C6: BE AB 28]
    MOV      CX, 00012h  ; [F51C9: B9 12 00]
    REP MOVSB  ; [F51CC: F3 A4]
    PUSH     DS  ; [F51CE: 1E]
    PUSH     ES  ; [F51CF: 06]
    POP      DS  ; [F51D0: 1F]
    POP      ES  ; [F51D1: 07]
    IN       AL, 00072h  ; [F51D2: E4 72]
    TEST     AL, 00080h  ; [F51D4: A8 80]
    JNZ      loc_199f  ; [F51D6: 75 07]
    MOV      BX, 0641Ah  ; [F51D8: BB 1A 64]
    MOV      BYTE PTR 00009h[BX], 00052h  ; [F51DB: C6 47 09 52]
loc_199f:
    MOV      BX, 0640Ah  ; [F51DF: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F51E2: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00100h  ; [F51E6: C7 47 02 00 01]
    CALL     lan_selftest_issue_ca_and_wait  ; [F51EB: E8 7C FE]
    CMP      AL, 000FFh  ; [F51EE: 3C FF]
    JZ       loc_1a17  ; [F51F0: 74 65]
    PUSH     DS  ; [F51F2: 1E]
    PUSH     ES  ; [F51F3: 06]
    POP      DS  ; [F51F4: 1F]
    POP      ES  ; [F51F5: 07]
    MOV      DI, 0644Ch  ; [F51F6: BF 4C 64]
    MOV      SI, 028D5h  ; [F51F9: BE D5 28]
    MOV      CX, 00020h  ; [F51FC: B9 20 00]
    REP MOVSB  ; [F51FF: F3 A4]
    MOV      DI, 0641Ah  ; [F5201: BF 1A 64]
    MOV      SI, 028BDh  ; [F5204: BE BD 28]
    MOV      CX, 00010h  ; [F5207: B9 10 00]
    REP MOVSB  ; [F520A: F3 A4]
    MOV      DI, 06438h  ; [F520C: BF 38 64]
    MOV      SI, 028CDh  ; [F520F: BE CD 28]
    MOV      CX, 00008h  ; [F5212: B9 08 00]
    REP MOVSB  ; [F5215: F3 A4]
    PUSH     DS  ; [F5217: 1E]
    PUSH     ES  ; [F5218: 06]
    POP      DS  ; [F5219: 1F]
    POP      ES  ; [F521A: 07]
    MOV      BX, 0640Ah  ; [F521B: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F521E: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00110h  ; [F5222: C7 47 02 10 01]
    CALL     lan_selftest_issue_ca_and_wait  ; [F5227: E8 40 FE]
    CMP      AL, 000FFh  ; [F522A: 3C FF]
    JZ       loc_1a17  ; [F522C: 74 29]
    MOV      BX, 0641Ah  ; [F522E: BB 1A 64]
    MOV      AX, WORD PTR [BX]  ; [F5231: 8B 07]
    TEST     AX, 02000h  ; [F5233: A9 00 20]
    JZ       loc_1a53  ; [F5236: 74 5B]
    MOV      BX, 0644Ch  ; [F5238: BB 4C 64]
    MOV      AX, WORD PTR [BX]  ; [F523B: 8B 07]
    TEST     AX, 02000h  ; [F523D: A9 00 20]
    JZ       loc_1a66  ; [F5240: 74 64]
    MOV      AX, 00400h  ; [F5242: B8 00 04]
    MOV      BX, 02400h  ; [F5245: BB 00 24]
    MOV      CX, 00008h  ; [F5248: B9 08 00]
    CALL     compare_memory_words  ; [F524B: E8 73 F1]
    CMP      AL, 00000h  ; [F524E: 3C 00]
    JZ       loc_1a17  ; [F5250: 74 05]
    MOV      BYTE PTR [00120h], 00026h  ; [F5252: C6 06 20 01 26]
loc_1a17:
    MOV      BX, 0640Ah  ; [F5257: BB 0A 64]
    MOV      WORD PTR [BX], 00000h  ; [F525A: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00080h  ; [F525E: C7 47 02 80 00]
    MOV      DX, 00100h  ; [F5263: BA 00 01]
    IN       AL, DX  ; [F5266: EC]
    STI  ; [F5267: FB]
    MOV      CX, 00FA0h  ; [F5268: B9 A0 0F]
    LOOP     $  ; [F526B: E2 FE]
    CLI  ; [F526D: FA]
    CMP      BYTE PTR [00120h], 00005h  ; [F526E: 80 3E 20 01 05]
    JNZ      loc_1a3a  ; [F5273: 75 05]
    MOV      BYTE PTR [00120h], 00000h  ; [F5275: C6 06 20 01 00]
loc_1a3a:
    MOV      DX, 00002h  ; [F527A: BA 02 00]
    POP      AX  ; [F527D: 58]
    OUT      DX, AL  ; [F527E: EE]
    RETN  ; [F527F: C3]

loc_1a40:
    TEST     WORD PTR [0012Dh], 00800h  ; [F5280: F7 06 2D 01 00 08]
    JNZ      loc_1a17  ; [F5286: 75 CF]
    MOV      BYTE PTR [00120h], 00024h  ; [F5288: C6 06 20 01 24]
    MOV      WORD PTR [00125h], AX  ; [F528D: A3 25 01]
    JMP      NEAR PTR loc_1a17  ; [F5290: E9 C4 FF]

loc_1a53:
    TEST     WORD PTR [0012Dh], 00800h  ; [F5293: F7 06 2D 01 00 08]
    JNZ      loc_1a17  ; [F5299: 75 BC]
    MOV      BYTE PTR [00120h], 00025h  ; [F529B: C6 06 20 01 25]
    MOV      WORD PTR [00125h], AX  ; [F52A0: A3 25 01]
    JMP      NEAR PTR loc_1a17  ; [F52A3: E9 B1 FF]

loc_1a66:
    TEST     WORD PTR [0012Dh], 00800h  ; [F52A6: F7 06 2D 01 00 08]
    JNZ      loc_1a17  ; [F52AC: 75 A9]
    MOV      BYTE PTR [00120h], 00028h  ; [F52AE: C6 06 20 01 28]
    MOV      WORD PTR [00125h], AX  ; [F52B3: A3 25 01]
    JMP      NEAR PTR loc_1a17  ; [F52B6: E9 9E FF]

; ----------------------------------------------------------------------------
; diag_test_8255_ppi (ROM: 52B9h, FB84:1A79h)
; ----------------------------------------------------------------------------
diag_test_8255_ppi:
    MOV      DX, 00074h  ; [F52B9: BA 74 00]
    IN       AL, DX  ; [F52BC: EC]
    PUSH     AX  ; [F52BD: 50]
    MOV      BL, 000C0h  ; [F52BE: B3 C0]
loc_1a80:
    MOV      AL, BL  ; [F52C0: 8A C3]
    OUT      DX, AL  ; [F52C2: EE]
    NOT      AL  ; [F52C3: F6 D0]
    IN       AL, DX  ; [F52C5: EC]
    CMP      AL, BL  ; [F52C6: 3A C3]
    JNZ      loc_1ac0  ; [F52C8: 75 36]
    AND      BL, 0003Fh  ; [F52CA: 80 E3 3F]
    SHL      BL, 00001h  ; [F52CD: D0 E3]
    AND      BL, 0003Fh  ; [F52CF: 80 E3 3F]
    ADD      BL, 000C0h  ; [F52D2: 80 C3 C0]
    CMP      BL, 000C0h  ; [F52D5: 80 FB C0]
    JNZ      loc_1a80  ; [F52D8: 75 E6]
    MOV      BL, 000FEh  ; [F52DA: B3 FE]
loc_1a9c:
    MOV      AL, BL  ; [F52DC: 8A C3]
    OUT      DX, AL  ; [F52DE: EE]
    NOT      AL  ; [F52DF: F6 D0]
    IN       AL, DX  ; [F52E1: EC]
    CMP      AL, BL  ; [F52E2: 3A C3]
    JNZ      loc_1ac0  ; [F52E4: 75 1A]
    AND      BL, 0003Fh  ; [F52E6: 80 E3 3F]
    ADD      BL, 000C0h  ; [F52E9: 80 C3 C0]
    SHL      BL, 00001h  ; [F52EC: D0 E3]
    AND      BL, 0003Eh  ; [F52EE: 80 E3 3E]
    ADD      BL, 000C1h  ; [F52F1: 80 C3 C1]
    CMP      BL, 000FFh  ; [F52F4: 80 FB FF]
    JNZ      loc_1a9c  ; [F52F7: 75 E3]
loc_1ab9:
    POP      AX  ; [F52F9: 58]
    OUT      DX, AL  ; [F52FA: EE]
    MOV      DX, 00230h  ; [F52FB: BA 30 02]
    OUT      DX, AX  ; [F52FE: EF]
    RETN  ; [F52FF: C3]

loc_1ac0:
    TEST     WORD PTR [0012Dh], 00400h  ; [F5300: F7 06 2D 01 00 04]
    JNZ      loc_1ab9  ; [F5306: 75 F1]
    MOV      BYTE PTR [00120h], 00012h  ; [F5308: C6 06 20 01 12]
    MOV      AH, 00000h  ; [F530D: B4 00]
    MOV      BH, 00000h  ; [F530F: B7 00]
    MOV      WORD PTR [00123h], BX  ; [F5311: 89 1E 23 01]
    MOV      WORD PTR [00125h], AX  ; [F5315: A3 25 01]
    JMP SHORT     loc_1ab9  ; [F5318: EB DF]

; ----------------------------------------------------------------------------
; diag_test_nvram (ROM: 531Ah, FB84:1ADAh)
; ----------------------------------------------------------------------------
diag_test_nvram:
    CALL     nvram_compute_checksum  ; [F531A: E8 DD 22]
    CMP      BL, 000AAh  ; [F531D: 80 FB AA]
    JZ       loc_1af5  ; [F5320: 74 13]
    TEST     WORD PTR [0012Dh], 00400h  ; [F5322: F7 06 2D 01 00 04]
    JNZ      loc_1af5  ; [F5328: 75 0B]
    MOV      BYTE PTR [00120h], 00013h  ; [F532A: C6 06 20 01 13]
    MOV      BH, 00000h  ; [F532F: B7 00]
    MOV      WORD PTR [00125h], BX  ; [F5331: 89 1E 25 01]
loc_1af5:
    RETN  ; [F5335: C3]

; ----------------------------------------------------------------------------
; diag_test_centronics_local (ROM: 5336h, FB84:1AF6h)
; ----------------------------------------------------------------------------
diag_test_centronics_local:
    TEST     WORD PTR [0012Dh], 01000h  ; [F5336: F7 06 2D 01 00 10]
    JNZ      loc_1b1d  ; [F533C: 75 1F]
    MOV      DX, 00260h  ; [F533E: BA 60 02]
    MOV      BX, 02973h  ; [F5341: BB 73 29]
    MOV      CX, 00004h  ; [F5344: B9 04 00]
loc_1b07:
    MOV      AL, ES:BYTE PTR [BX]  ; [F5347: 26 8A 07]
    OUT      DX, AL  ; [F534A: EE]
    MOV      AX, 0000Fh  ; [F534B: B8 0F 00]
    CALL     timer_tick_wait_ax  ; [F534E: E8 B7 F0]
    INC      BX  ; [F5351: 43]
    IN       AL, DX  ; [F5352: EC]
    AND      AL, 00060h  ; [F5353: 24 60]
    CMP      AL, ES:BYTE PTR [BX]  ; [F5355: 26 3A 07]
    JNZ      loc_1b5b  ; [F5358: 75 41]
    INC      BX  ; [F535A: 43]
    LOOP     loc_1b07  ; [F535B: E2 EA]
loc_1b1d:
    MOV      DX, 00250h  ; [F535D: BA 50 02]
    MOV      BL, 00000h  ; [F5360: B3 00]
loc_1b22:
    MOV      AL, BL  ; [F5362: 8A C3]
    OUT      DX, AL  ; [F5364: EE]
    MOV      AX, WORD PTR [00135h]  ; [F5365: A1 35 01]
    IN       AL, DX  ; [F5368: EC]
    CMP      AL, BL  ; [F5369: 3A C3]
    JNZ      loc_1b6f  ; [F536B: 75 42]
    CMP      BL, 00000h  ; [F536D: 80 FB 00]
    JNZ      loc_1b36  ; [F5370: 75 04]
    MOV      BL, 00001h  ; [F5372: B3 01]
    JMP SHORT     loc_1b22  ; [F5374: EB EC]

loc_1b36:
    SHL      BL, 00001h  ; [F5376: D0 E3]
    JNC      loc_1b22  ; [F5378: 73 E8]
    MOV      BL, 000FFh  ; [F537A: B3 FF]
loc_1b3c:
    MOV      AL, BL  ; [F537C: 8A C3]
    OUT      DX, AL  ; [F537E: EE]
    MOV      AX, WORD PTR [00135h]  ; [F537F: A1 35 01]
    IN       AL, DX  ; [F5382: EC]
    CMP      AL, BL  ; [F5383: 3A C3]
    JNZ      loc_1b6f  ; [F5385: 75 28]
    CMP      BL, 000FFh  ; [F5387: 80 FB FF]
    JNZ      loc_1b50  ; [F538A: 75 04]
    MOV      BL, 000FEh  ; [F538C: B3 FE]
    JMP SHORT     loc_1b3c  ; [F538E: EB EC]

loc_1b50:
    SHL      BL, 00001h  ; [F5390: D0 E3]
    JC       loc_1b3c  ; [F5392: 72 E8]
loc_1b54:
    MOV      DX, 00260h  ; [F5394: BA 60 02]
    XOR      AL, AL  ; [F5397: 32 C0]
    OUT      DX, AL  ; [F5399: EE]
    RETN  ; [F539A: C3]

loc_1b5b:
    TEST     WORD PTR [0012Dh], 00800h  ; [F539B: F7 06 2D 01 00 08]
    JNZ      loc_1b1d  ; [F53A1: 75 BA]
    MOV      AH, ES:BYTE PTR [BX]  ; [F53A3: 26 8A 27]
    MOV      BL, AH  ; [F53A6: 8A DC]
    MOV      BYTE PTR [00120h], 00018h  ; [F53A8: C6 06 20 01 18]
    JMP SHORT     loc_1b7c  ; [F53AD: EB 0D]

loc_1b6f:
    TEST     WORD PTR [0012Dh], 00400h  ; [F53AF: F7 06 2D 01 00 04]
    JNZ      loc_1b54  ; [F53B5: 75 DD]
    MOV      BYTE PTR [00120h], 00019h  ; [F53B7: C6 06 20 01 19]
loc_1b7c:
    XOR      AH, AH  ; [F53BC: 32 E4]
    XOR      BH, BH  ; [F53BE: 32 FF]
    MOV      WORD PTR [00123h], BX  ; [F53C0: 89 1E 23 01]
    MOV      WORD PTR [00125h], AX  ; [F53C4: A3 25 01]
    JMP SHORT     loc_1b54  ; [F53C7: EB CB]

; ----------------------------------------------------------------------------
; diag_test_cassette (ROM: 53C9h, FB84:1B89h)
; ----------------------------------------------------------------------------
diag_test_cassette:
    MOV      DX, 00076h  ; [F53C9: BA 76 00]
    MOV      AL, 00003h  ; [F53CC: B0 03]
    OUT      DX, AL  ; [F53CE: EE]
    MOV      AL, 00000h  ; [F53CF: B0 00]
    OUT      DX, AL  ; [F53D1: EE]
    MOV      DX, 0FF52h  ; [F53D2: BA 52 FF]
    MOV      AX, 002EEh  ; [F53D5: B8 EE 02]
    OUT      DX, AX  ; [F53D8: EF]
    MOV      DX, 0FF54h  ; [F53D9: BA 54 FF]
    MOV      AX, 002EEh  ; [F53DC: B8 EE 02]
    OUT      DX, AX  ; [F53DF: EF]
    MOV      DX, 0FF56h  ; [F53E0: BA 56 FF]
    MOV      AX, 0C013h  ; [F53E3: B8 13 C0]
    OUT      DX, AX  ; [F53E6: EF]
    MOV      DX, 00076h  ; [F53E7: BA 76 00]
    MOV      AL, 00001h  ; [F53EA: B0 01]
    OUT      DX, AL  ; [F53EC: EE]
    MOV      CX, 00028h  ; [F53ED: B9 28 00]
    MOV      DX, 0FF56h  ; [F53F0: BA 56 FF]
loc_1bb3:
    IN       AX, DX  ; [F53F3: ED]
    TEST     AL, 00020h  ; [F53F4: A8 20]
    JZ       loc_1bb3  ; [F53F6: 74 FB]
    MOV      AX, 0C013h  ; [F53F8: B8 13 C0]
    OUT      DX, AX  ; [F53FB: EF]
    LOOP     loc_1bb3  ; [F53FC: E2 F5]
    MOV      CX, 000C8h  ; [F53FE: B9 C8 00]
loc_1bc1:
    MOV      DX, 0FF50h  ; [F5401: BA 50 FF]
loc_1bc4:
    IN       AX, DX  ; [F5404: ED]
    CMP      AX, 00177h  ; [F5405: 3D 77 01]
    JC       loc_1bc4  ; [F5408: 72 FA]
    MOV      DX, 0FF56h  ; [F540A: BA 56 FF]
    IN       AX, DX  ; [F540D: ED]
    MOV      BL, 00001h  ; [F540E: B3 01]
    AND      AH, 00010h  ; [F5410: 80 E4 10]
    CMP      AH, 00010h  ; [F5413: 80 FC 10]
    JZ       loc_1bda  ; [F5416: 74 02]
    MOV      BL, 00000h  ; [F5418: B3 00]
loc_1bda:
    MOV      DX, 00070h  ; [F541A: BA 70 00]
    MOV      AH, 00000h  ; [F541D: B4 00]
    IN       AL, DX  ; [F541F: EC]
    AND      AL, 00001h  ; [F5420: 24 01]
    CMP      AL, BL  ; [F5422: 3A C3]
    JNZ      loc_1bfe  ; [F5424: 75 18]
    MOV      DX, 0FF56h  ; [F5426: BA 56 FF]
    MOV      AX, 0C013h  ; [F5429: B8 13 C0]
    OUT      DX, AX  ; [F542C: EF]
loc_1bed:
    IN       AX, DX  ; [F542D: ED]
    TEST     AL, 00020h  ; [F542E: A8 20]
    JZ       loc_1bed  ; [F5430: 74 FB]
    LOOP     loc_1bc1  ; [F5432: E2 CD]
    JMP      NEAR PTR loc_1c16  ; [F5434: E9 1F 00]

loc_1bf7:
    MOV      DX, 00076h  ; [F5437: BA 76 00]
    MOV      AL, 00000h  ; [F543A: B0 00]
    OUT      DX, AL  ; [F543C: EE]
    RETN  ; [F543D: C3]

loc_1bfe:
    TEST     WORD PTR [0012Dh], 00400h  ; [F543E: F7 06 2D 01 00 04]
    JNZ      loc_1bf7  ; [F5444: 75 F1]
    MOV      BYTE PTR [00120h], 00020h  ; [F5446: C6 06 20 01 20]
loc_1c0b:
    MOV      BH, 00000h  ; [F544B: B7 00]
    MOV      WORD PTR [00123h], BX  ; [F544D: 89 1E 23 01]
    MOV      WORD PTR [00125h], AX  ; [F5451: A3 25 01]
    JMP SHORT     loc_1bf7  ; [F5454: EB E1]

loc_1c16:
    MOV      DX, 00070h  ; [F5456: BA 70 00]
    IN       AL, DX  ; [F5459: EC]
    AND      AL, 00001h  ; [F545A: 24 01]
    MOV      BL, AL  ; [F545C: 8A D8]
loc_1c1e:
    IN       AL, DX  ; [F545E: EC]
    AND      AL, 00001h  ; [F545F: 24 01]
    CMP      BL, AL  ; [F5461: 3A D8]
    JZ       loc_1c1e  ; [F5463: 74 F9]
    MOV      DX, 0FF50h  ; [F5465: BA 50 FF]
    IN       AX, DX  ; [F5468: ED]
    MOV      BX, 00000h  ; [F5469: BB 00 00]
    CMP      AX, 00118h  ; [F546C: 3D 18 01]
    JNC      loc_1c34  ; [F546F: 73 03]
    JMP      NEAR PTR loc_1bf7  ; [F5471: E9 C3 FF]

loc_1c34:
    TEST     WORD PTR [0012Dh], 00400h  ; [F5474: F7 06 2D 01 00 04]
    JNZ      loc_1bf7  ; [F547A: 75 BB]
    MOV      BYTE PTR [00120h], 00021h  ; [F547C: C6 06 20 01 21]
    JMP      NEAR PTR loc_1c0b  ; [F5481: E9 C7 FF]

; ----------------------------------------------------------------------------
; crt_test_wait_or_freeze (ROM: 5484h, FB84:1C44h)
; Venter i display-testbillede og fryser saa laenge tast 1 holdes nede
; ----------------------------------------------------------------------------
crt_test_wait_or_freeze:
    MOV      CX, 0000Ah  ; [F5484: B9 0A 00]
loc_1c47:
    STI  ; [F5487: FB]
    MOV      AX, 0C350h  ; [F5488: B8 50 C3]
    CALL     busy_loop_delay_ax  ; [F548B: E8 70 EF]
    CLI  ; [F548E: FA]
    LOOP     loc_1c47  ; [F548F: E2 F6]
    CMP      BYTE PTR [00133h], 00031h  ; [F5491: 80 3E 33 01 31]
    JZ       crt_test_wait_or_freeze  ; [F5496: 74 EC]
    RETN  ; [F5498: C3]

; ----------------------------------------------------------------------------
; diag_test_82730_crt (ROM: 5499h, FB84:1C59h)
; ----------------------------------------------------------------------------
diag_test_82730_crt:
    MOV      AX, WORD PTR [0012Dh]  ; [F5499: A1 2D 01]
    PUSH     AX  ; [F549C: 50]
    AND      AX, 07FFFh  ; [F549D: 25 FF 7F]
    MOV      WORD PTR [0012Dh], AX  ; [F54A0: A3 2D 01]
    CALL     mute_sound_chip  ; [F54A3: E8 D0 F7]
    CALL     get_cursor_pos  ; [F54A6: E8 FE E5]
    PUSH     AX  ; [F54A9: 50]
    MOV      AL, 00000h  ; [F54AA: B0 00]
    MOV      AH, 00030h  ; [F54AC: B4 30]
    CALL     set_cursor_pos  ; [F54AE: E8 08 E6]
    MOV      AX, 029B0h  ; [F54B1: B8 B0 29]
    MOV      CX, 0001Ch  ; [F54B4: B9 1C 00]
    CALL     print_string_es_ax  ; [F54B7: E8 32 E7]
    POP      AX  ; [F54BA: 58]
    CALL     set_cursor_pos  ; [F54BB: E8 FB E5]
    MOV      CX, 000F0h  ; [F54BE: B9 F0 00]
loc_1c81:
    MOV      BX, 001DDh  ; [F54C1: BB DD 01]
    MOV      SI, 0000Bh  ; [F54C4: BE 0B 00]
    MOV      DX, 00072h  ; [F54C7: BA 72 00]
    IN       AL, DX  ; [F54CA: EC]
    AND      AL, 00040h  ; [F54CB: 24 40]
    JZ       loc_1c95  ; [F54CD: 74 06]
    MOV      BX, 00D40h  ; [F54CF: BB 40 0D]
    MOV      SI, 0000Fh  ; [F54D2: BE 0F 00]
loc_1c95:
    MOV      AL, ES:BYTE PTR [BX]  ; [F54D5: 26 8A 07]
    CMP      AL, 00000h  ; [F54D8: 3C 00]
    JZ       loc_1ca3  ; [F54DA: 74 07]
    CALL     conout_char  ; [F54DC: E8 F9 E5]
    ADD      BX, SI  ; [F54DF: 03 DE]
    JMP SHORT     loc_1c95  ; [F54E1: EB F2]

loc_1ca3:
    MOV      SI, 0001Dh  ; [F54E3: BE 1D 00]
    INC      BX  ; [F54E6: 43]
loc_1ca7:
    MOV      AX, ES:WORD PTR [BX]  ; [F54E7: 26 8B 07]
    CMP      AX, WORD PTR 00000h  ; [F54EA: 3D 00 00]
    JZ       loc_1cb9  ; [F54ED: 74 0A]
    MOV      AL, ES:BYTE PTR [BX]  ; [F54EF: 26 8A 07]
    CALL     conout_char  ; [F54F2: E8 E3 E5]
    ADD      BX, SI  ; [F54F5: 03 DE]
    JMP SHORT     loc_1ca7  ; [F54F7: EB EE]

loc_1cb9:
    LOOP     loc_1c81  ; [F54F9: E2 C6]
    CALL     crt_test_wait_or_freeze  ; [F54FB: E8 86 FF]
    MOV      CX, 00812h  ; [F54FE: B9 12 08]
    MOV      AL, 00048h  ; [F5501: B0 48]
loc_1cc3:
    CALL     conout_char  ; [F5503: E8 D2 E5]
    LOOP     loc_1cc3  ; [F5506: E2 FB]
    CALL     crt_test_wait_or_freeze  ; [F5508: E8 79 FF]
    MOV      BX, 00000h  ; [F550B: BB 00 00]
    MOV      CX, 00020h  ; [F550E: B9 20 00]
    MOV      AL, 000F0h  ; [F5511: B0 F0]
loc_1cd3:
    MOV      DX, 00180h  ; [F5513: BA 80 01]
    ADD      DX, BX  ; [F5516: 03 D3]
    OUT      DX, AL  ; [F5518: EE]
    INC      AL  ; [F5519: FE C0]
    INC      BX  ; [F551B: 43]
    INC      BX  ; [F551C: 43]
    SUB      AL, 00010h  ; [F551D: 2C 10]
    LOOP     loc_1cd3  ; [F551F: E2 F2]
    MOV      CX, 0001Ah  ; [F5521: B9 1A 00]
loc_1ce4:
    PUSH     CX  ; [F5524: 51]
    CALL     wait_key_press  ; [F5525: E8 E1 E6]
    POP      CX  ; [F5528: 59]
    LOOP     loc_1ce4  ; [F5529: E2 F9]
    PUSH     ES  ; [F552B: 06]
    MOV      AX, 03000h  ; [F552C: B8 00 30]
    MOV      ES, AX  ; [F552F: 8E C0]
    MOV      BX, 04000h  ; [F5531: BB 00 40]
    ADD      BX, 00280h  ; [F5534: 81 C3 80 02]
    XOR      AH, AH  ; [F5538: 32 E4]
    MOV      CX, 00020h  ; [F553A: B9 20 00]
loc_1cfd:
    PUSH     CX  ; [F553D: 51]
    MOV      CX, 00004h  ; [F553E: B9 04 00]
loc_1d01:
    PUSH     CX  ; [F5541: 51]
    MOV      AL, 00030h  ; [F5542: B0 30]
    MOV      CX, 0000Ah  ; [F5544: B9 0A 00]
loc_1d07:
    MOV      ES:WORD PTR 00004h[BX], AX  ; [F5547: 26 89 47 04]
    INC      AL  ; [F554B: FE C0]
    INC      BX  ; [F554D: 43]
    INC      BX  ; [F554E: 43]
    LOOP     loc_1d07  ; [F554F: E2 F6]
    POP      CX  ; [F5551: 59]
    LOOP     loc_1d01  ; [F5552: E2 ED]
    ADD      AH, 00004h  ; [F5554: 80 C4 04]
    POP      CX  ; [F5557: 59]
    LOOP     loc_1cfd  ; [F5558: E2 E3]
    POP      ES  ; [F555A: 07]
    CALL     crt_test_wait_or_freeze  ; [F555B: E8 26 FF]
    PUSH     ES  ; [F555E: 06]
    MOV      AX, 03000h  ; [F555F: B8 00 30]
    MOV      ES, AX  ; [F5562: 8E C0]
    MOV      DI, 04000h  ; [F5564: BF 00 40]
    ADD      DI, 000A0h  ; [F5567: 81 C7 A0 00]
    MOV      CX, 00730h  ; [F556B: B9 30 07]
    XOR      AX, AX  ; [F556E: 33 C0]
    CLD  ; [F5570: FC]
    REP STOSW  ; [F5571: F3 AB]
    POP      ES  ; [F5573: 07]
    MOV      CX, 007D0h  ; [F5574: B9 D0 07]
loc_1d37:
    MOV      AL, 000FFh  ; [F5577: B0 FF]
    CALL     conout_char  ; [F5579: E8 5C E5]
    MOV      AL, 00037h  ; [F557C: B0 37]
    CALL     conout_char  ; [F557E: E8 57 E5]
    MOV      AL, 00035h  ; [F5581: B0 35]
    CALL     conout_char  ; [F5583: E8 52 E5]
    MOV      AL, 00039h  ; [F5586: B0 39]
    CALL     conout_char  ; [F5588: E8 4D E5]
    LOOP     loc_1d37  ; [F558B: E2 EA]
    CALL     crt_test_wait_or_freeze  ; [F558D: E8 F4 FE]
    MOV      DX, 00076h  ; [F5590: BA 76 00]
    MOV      AL, 0000Ch  ; [F5593: B0 0C]
    OUT      DX, AL  ; [F5595: EE]
    CALL     crt_test_wait_or_freeze  ; [F5596: E8 EB FE]
    MOV      CX, 0001Ah  ; [F5599: B9 1A 00]
loc_1d5c:
    PUSH     CX  ; [F559C: 51]
    CALL     wait_key_press  ; [F559D: E8 69 E6]
    POP      CX  ; [F55A0: 59]
    LOOP     loc_1d5c  ; [F55A1: E2 F9]
    CALL     crt_test_wait_or_freeze  ; [F55A3: E8 DE FE]
    MOV      DX, 00076h  ; [F55A6: BA 76 00]
    MOV      AL, 0000Dh  ; [F55A9: B0 0D]
    OUT      DX, AL  ; [F55AB: EE]
    CALL     mute_sound_chip  ; [F55AC: E8 C7 F6]
    MOV      BX, 00000h  ; [F55AF: BB 00 00]
    MOV      CX, 00010h  ; [F55B2: B9 10 00]
    MOV      AL, 000F0h  ; [F55B5: B0 F0]
loc_1d77:
    MOV      DX, 00180h  ; [F55B7: BA 80 01]
    ADD      DX, BX  ; [F55BA: 03 D3]
    OUT      DX, AL  ; [F55BC: EE]
    NOT      AL  ; [F55BD: F6 D0]
    INC      BX  ; [F55BF: 43]
    INC      BX  ; [F55C0: 43]
    LOOP     loc_1d77  ; [F55C1: E2 F4]
    POP      AX  ; [F55C3: 58]
    MOV      WORD PTR [0012Dh], AX  ; [F55C4: A3 2D 01]
    RETN  ; [F55C7: C3]

; ----------------------------------------------------------------------------
; diag_test_centronics_remote (ROM: 55C8h, FB84:1D88h)
; ----------------------------------------------------------------------------
diag_test_centronics_remote:
    CMP      BYTE PTR [0005Fh], 000FFh  ; [F55C8: 80 3E 5F 00 FF]
    JZ       loc_1d99  ; [F55CD: 74 0A]
    MOV      AX, 025E3h  ; [F55CF: B8 E3 25]
    MOV      CX, 00011h  ; [F55D2: B9 11 00]
    CALL     print_string_es_ax  ; [F55D5: E8 14 E6]
    RETN  ; [F55D8: C3]

loc_1d99:
    MOV      DX, 00292h  ; [F55D9: BA 92 02]
    OUT      DX, AL  ; [F55DC: EE]
    MOV      CX, 00032h  ; [F55DD: B9 32 00]
loc_1da0:
    MOV      DX, 00292h  ; [F55E0: BA 92 02]
    MOV      AL, 000FFh  ; [F55E3: B0 FF]
    OUT      DX, AL  ; [F55E5: EE]
    IN       AL, DX  ; [F55E6: EC]
    TEST     AL, 00080h  ; [F55E7: A8 80]
    JZ       loc_1dc2  ; [F55E9: 74 17]
    MOV      AX, 00001h  ; [F55EB: B8 01 00]
    CALL     timer_tick_wait_ax  ; [F55EE: E8 17 EE]
    DEC      CX  ; [F55F1: 49]
    JNZ      loc_1da0  ; [F55F2: 75 EC]
    MOV      AX, 025C9h  ; [F55F4: B8 C9 25]
    MOV      CX, 0001Ah  ; [F55F7: B9 1A 00]
    CALL     print_string_es_ax  ; [F55FA: E8 EF E5]
    MOV      DX, 00294h  ; [F55FD: BA 94 02]
    OUT      DX, AL  ; [F5600: EE]
    RETN  ; [F5601: C3]

loc_1dc2:
    TEST     WORD PTR [0012Dh], 01000h  ; [F5602: F7 06 2D 01 00 10]
    JNZ      loc_1de9  ; [F5608: 75 1F]
    MOV      DX, 0028Ch  ; [F560A: BA 8C 02]
    MOV      BX, 02A07h  ; [F560D: BB 07 2A]
    MOV      CX, 00004h  ; [F5610: B9 04 00]
loc_1dd3:
    MOV      AL, ES:BYTE PTR [BX]  ; [F5613: 26 8A 07]
    OUT      DX, AL  ; [F5616: EE]
    MOV      AX, 0000Fh  ; [F5617: B8 0F 00]
    CALL     timer_tick_wait_ax  ; [F561A: E8 EB ED]
    INC      BX  ; [F561D: 43]
    IN       AL, DX  ; [F561E: EC]
    AND      AL, 00060h  ; [F561F: 24 60]
    CMP      AL, ES:BYTE PTR [BX]  ; [F5621: 26 3A 07]
    JNZ      loc_1e2b  ; [F5624: 75 45]
    INC      BX  ; [F5626: 43]
    LOOP     loc_1dd3  ; [F5627: E2 EA]
loc_1de9:
    MOV      DX, 0028Ah  ; [F5629: BA 8A 02]
    MOV      BL, 00000h  ; [F562C: B3 00]
loc_1dee:
    MOV      AL, BL  ; [F562E: 8A C3]
    OUT      DX, AL  ; [F5630: EE]
    MOV      AX, WORD PTR [00135h]  ; [F5631: A1 35 01]
    IN       AL, DX  ; [F5634: EC]
    CMP      AL, BL  ; [F5635: 3A C3]
    JNZ      loc_1e3f  ; [F5637: 75 46]
    CMP      BL, 00000h  ; [F5639: 80 FB 00]
    JNZ      loc_1e02  ; [F563C: 75 04]
    MOV      BL, 00001h  ; [F563E: B3 01]
    JMP SHORT     loc_1dee  ; [F5640: EB EC]

loc_1e02:
    SHL      BL, 00001h  ; [F5642: D0 E3]
    JNC      loc_1dee  ; [F5644: 73 E8]
    MOV      BL, 000FFh  ; [F5646: B3 FF]
loc_1e08:
    MOV      AL, BL  ; [F5648: 8A C3]
    OUT      DX, AL  ; [F564A: EE]
    MOV      AX, WORD PTR [00135h]  ; [F564B: A1 35 01]
    IN       AL, DX  ; [F564E: EC]
    CMP      AL, BL  ; [F564F: 3A C3]
    JNZ      loc_1e3f  ; [F5651: 75 2C]
    CMP      BL, 000FFh  ; [F5653: 80 FB FF]
    JNZ      loc_1e1c  ; [F5656: 75 04]
    MOV      BL, 000FEh  ; [F5658: B3 FE]
    JMP SHORT     loc_1e08  ; [F565A: EB EC]

loc_1e1c:
    SHL      BL, 00001h  ; [F565C: D0 E3]
    JC       loc_1e08  ; [F565E: 72 E8]
loc_1e20:
    MOV      DX, 0028Ch  ; [F5660: BA 8C 02]
    XOR      AL, AL  ; [F5663: 32 C0]
    OUT      DX, AL  ; [F5665: EE]
    MOV      DX, 00294h  ; [F5666: BA 94 02]
    OUT      DX, AL  ; [F5669: EE]
    RETN  ; [F566A: C3]

loc_1e2b:
    TEST     WORD PTR [0012Dh], 00800h  ; [F566B: F7 06 2D 01 00 08]
    JNZ      loc_1de9  ; [F5671: 75 B6]
    MOV      AH, ES:BYTE PTR [BX]  ; [F5673: 26 8A 27]
    MOV      BL, AH  ; [F5676: 8A DC]
    MOV      BYTE PTR [00120h], 00022h  ; [F5678: C6 06 20 01 22]
    JMP SHORT     loc_1e4c  ; [F567D: EB 0D]

loc_1e3f:
    TEST     WORD PTR [0012Dh], 00400h  ; [F567F: F7 06 2D 01 00 04]
    JNZ      loc_1e20  ; [F5685: 75 D9]
    MOV      BYTE PTR [00120h], 00023h  ; [F5687: C6 06 20 01 23]
loc_1e4c:
    XOR      AH, AH  ; [F568C: 32 E4]
    XOR      BH, BH  ; [F568E: 32 FF]
    MOV      WORD PTR [00123h], BX  ; [F5690: 89 1E 23 01]
    MOV      WORD PTR [00125h], AX  ; [F5694: A3 25 01]
    JMP SHORT     loc_1e20  ; [F5697: EB C7]

; ----------------------------------------------------------------------------
; fdc_selftest_probe_drives (ROM: 5699h, FB84:1E59h)
; Prober diskettedrev 0 og 1 via WD2797 ready-status til 0000:647Ah..647Bh
; ----------------------------------------------------------------------------
fdc_selftest_probe_drives:
    PUSH     AX  ; [F5699: 50]
    PUSH     BX  ; [F569A: 53]
    PUSH     CX  ; [F569B: 51]
    PUSH     DX  ; [F569C: 52]
    PUSH     SI  ; [F569D: 56]
    MOV      BX, 0647Ah  ; [F569E: BB 7A 64]
    MOV      SI, 00000h  ; [F56A1: BE 00 00]
    MOV      DX, 00288h  ; [F56A4: BA 88 02]
    MOV      AL, 00046h  ; [F56A7: B0 46]
    OUT      DX, AL  ; [F56A9: EE]
    MOV      CX, 00002h  ; [F56AA: B9 02 00]
loc_1e6d:
    MOV      BYTE PTR [BX+SI], 00000h  ; [F56AD: C6 00 00]
    MOV      DX, 00280h  ; [F56B0: BA 80 02]
    IN       AL, DX  ; [F56B3: EC]
    TEST     AL, 00080h  ; [F56B4: A8 80]
    JNZ      loc_1e7b  ; [F56B6: 75 03]
    MOV      BYTE PTR [BX+SI], 000FFh  ; [F56B8: C6 00 FF]
loc_1e7b:
    MOV      DX, 00288h  ; [F56BB: BA 88 02]
    MOV      AL, 00047h  ; [F56BE: B0 47]
    OUT      DX, AL  ; [F56C0: EE]
    INC      SI  ; [F56C1: 46]
    LOOP     loc_1e6d  ; [F56C2: E2 E9]
    POP      SI  ; [F56C4: 5E]
    POP      DX  ; [F56C5: 5A]
    POP      CX  ; [F56C6: 59]
    POP      BX  ; [F56C7: 5B]
    POP      AX  ; [F56C8: 58]
    RETN  ; [F56C9: C3]

; ----------------------------------------------------------------------------
; fdc_selftest_seek_and_read (ROM: 56CAh, FB84:1E8Ah)
; Vaelger drev, udfoerer WD2797 seek (1Ch) og laeser testsektor via DMA
; ----------------------------------------------------------------------------
fdc_selftest_seek_and_read:
    PUSH     BX  ; [F56CA: 53]
    PUSH     CX  ; [F56CB: 51]
    PUSH     DX  ; [F56CC: 52]
    PUSH     DS  ; [F56CD: 1E]
    MOV      DX, 03600h  ; [F56CE: BA 00 36]
    MOV      DS, DX  ; [F56D1: 8E DA]
    MOV      BL, BYTE PTR [00019h]  ; [F56D3: 8A 1E 19 00]
    MOV      AL, 00046h  ; [F56D7: B0 46]
    CMP      BL, 00000h  ; [F56D9: 80 FB 00]
    JZ       loc_1ea0  ; [F56DC: 74 02]
    MOV      AL, 00047h  ; [F56DE: B0 47]
loc_1ea0:
    MOV      DX, 00288h  ; [F56E0: BA 88 02]
    OUT      DX, AL  ; [F56E3: EE]
    MOV      AL, 0001Ch  ; [F56E4: B0 1C]
    MOV      BYTE PTR [00003h], AL  ; [F56E6: A2 03 00]
    CALL     fdc_seek_to_track  ; [F56E9: E8 71 1B]
    JC       loc_1ed4  ; [F56EC: 72 26]
    MOV      AX, CS:WORD PTR [00002h]  ; [F56EE: 2E A1 02 00]
    MOV      BX, 02400h  ; [F56F2: BB 00 24]
    CALL     fdc_compute_geometry  ; [F56F5: E8 EA 1C]
    PUSH     ES  ; [F56F8: 06]
    MOV      AX, 00000h  ; [F56F9: B8 00 00]
    MOV      ES, AX  ; [F56FC: 8E C0]
    MOV      BX, ES:WORD PTR [0006Bh]  ; [F56FE: 26 8B 1E 6B 00]
    POP      ES  ; [F5703: 07]
    MOV      DL, BYTE PTR [00001h]  ; [F5704: 8A 16 01 00]
    SHL      DL, 00001h  ; [F5708: D0 E2]
    MOV      AL, 0008Ch  ; [F570A: B0 8C]
    MOV      BYTE PTR [00003h], AL  ; [F570C: A2 03 00]
    OR       AL, DL  ; [F570F: 0A C2]
    CALL     fdc_read_sector_dma  ; [F5711: E8 81 1B]
loc_1ed4:
    POP      DS  ; [F5714: 1F]
    POP      DX  ; [F5715: 5A]
    POP      CX  ; [F5716: 59]
    POP      BX  ; [F5717: 5B]
    RETN  ; [F5718: C3]

loc_1ed9:
    MOV      AX, 02A57h  ; [F5719: B8 57 2A]
    MOV      CX, 0000Ah  ; [F571C: B9 0A 00]
    JMP      NEAR PTR loc_1f15  ; [F571F: E9 33 00]

loc_1ee2:
    RETN  ; [F5722: C3]

; ----------------------------------------------------------------------------
; diag_test_wd2797_fdc (ROM: 5723h, FB84:1EE3h)
; ----------------------------------------------------------------------------
diag_test_wd2797_fdc:
    CMP      BYTE PTR [0005Fh], 000FFh  ; [F5723: 80 3E 5F 00 FF]
    JZ       loc_1ef4  ; [F5728: 74 0A]
    MOV      AX, 025E3h  ; [F572A: B8 E3 25]
    MOV      CX, 00011h  ; [F572D: B9 11 00]
    CALL     print_string_es_ax  ; [F5730: E8 B9 E4]
    RETN  ; [F5733: C3]

loc_1ef4:
    MOV      DX, 0028Eh  ; [F5734: BA 8E 02]
    OUT      DX, AL  ; [F5737: EE]
    MOV      CX, 00032h  ; [F5738: B9 32 00]
loc_1efb:
    MOV      DX, 0028Eh  ; [F573B: BA 8E 02]
    MOV      AL, 000FFh  ; [F573E: B0 FF]
    OUT      DX, AL  ; [F5740: EE]
    IN       AL, DX  ; [F5741: EC]
    TEST     AL, 00080h  ; [F5742: A8 80]
    JZ       loc_1f1d  ; [F5744: 74 17]
    MOV      AX, 00001h  ; [F5746: B8 01 00]
    CALL     timer_tick_wait_ax  ; [F5749: E8 BC EC]
    DEC      CX  ; [F574C: 49]
    JNZ      loc_1efb  ; [F574D: 75 EC]
    MOV      AX, 025F4h  ; [F574F: B8 F4 25]
    MOV      CX, 00016h  ; [F5752: B9 16 00]
loc_1f15:
    CALL     print_string_es_ax  ; [F5755: E8 94 E4]
    MOV      DX, 00290h  ; [F5758: BA 90 02]
    OUT      DX, AL  ; [F575B: EE]
    RETN  ; [F575C: C3]

loc_1f1d:
    MOV      DX, 00288h  ; [F575D: BA 88 02]
    MOV      AL, 00047h  ; [F5760: B0 47]
    OUT      DX, AL  ; [F5762: EE]
    MOV      CX, 0FFFFh  ; [F5763: B9 FF FF]
loc_1f26:
    PUSH     CX  ; [F5766: 51]
    MOV      CX, 0000Ah  ; [F5767: B9 0A 00]
    LOOP     $  ; [F576A: E2 FE]
    POP      CX  ; [F576C: 59]
    LOOP     loc_1f26  ; [F576D: E2 F7]
    CALL     fdc_selftest_probe_drives  ; [F576F: E8 27 FF]
    MOV      BP, 0647Ah  ; [F5772: BD 7A 64]
    MOV      AX, 02400h  ; [F5775: B8 00 24]
    MOV      CX, 01000h  ; [F5778: B9 00 10]
    CALL     zero_memory_words  ; [F577B: E8 31 EC]
    CMP      DS:WORD PTR [BP], 00000h  ; [F577E: 3E 83 7E 00 00]
    JZ       loc_1ed9  ; [F5783: 74 94]
    MOV      CX, 00002h  ; [F5785: B9 02 00]
loc_1f48:
    MOV      AX, CX  ; [F5788: 8B C1]
    DEC      AX  ; [F578A: 48]
    MOV      SI, AX  ; [F578B: 8B F0]
    CMP      DS:BYTE PTR [BP+SI], 00000h  ; [F578D: 3E 80 3A 00]
    JZ       loc_1f95  ; [F5791: 74 42]
    PUSH     CX  ; [F5793: 51]
    PUSH     AX  ; [F5794: 50]
    MOV      AX, 02405h  ; [F5795: B8 05 24]
    MOV      CX, 00008h  ; [F5798: B9 08 00]
    CALL     print_string_es_ax  ; [F579B: E8 4E E4]
    POP      AX  ; [F579E: 58]
    PUSH     AX  ; [F579F: 50]
    ADD      AL, 00041h  ; [F57A0: 04 41]
    CALL     conout_char  ; [F57A2: E8 33 E3]
    MOV      AL, 00020h  ; [F57A5: B0 20]
    CALL     conout_char  ; [F57A7: E8 2E E3]
    POP      AX  ; [F57AA: 58]
    POP      CX  ; [F57AB: 59]
    PUSH     DS  ; [F57AC: 1E]
    MOV      DX, 03600h  ; [F57AD: BA 00 36]
    MOV      DS, DX  ; [F57B0: 8E DA]
    MOV      BYTE PTR [00019h], AL  ; [F57B2: A2 19 00]
    MOV      BYTE PTR [00003h], 0001Ch  ; [F57B5: C6 06 03 00 1C]
    PUSH     CX  ; [F57BA: 51]
    PUSH     ES  ; [F57BB: 06]
    MOV      DX, 00000h  ; [F57BC: BA 00 00]
    MOV      ES, DX  ; [F57BF: 8E C2]
    CALL     get_cursor_pos  ; [F57C1: E8 E3 E2]
    PUSH     AX  ; [F57C4: 50]
    CALL     fdc_recalibrate_track0  ; [F57C5: E8 7E 19]
    XCHG     AX, CX  ; [F57C8: 91]
    POP      AX  ; [F57C9: 58]
    PUSHF  ; [F57CA: 9C]
    CALL     set_cursor_pos  ; [F57CB: E8 EB E2]
    POPF  ; [F57CE: 9D]
    XCHG     AX, CX  ; [F57CF: 91]
    POP      ES  ; [F57D0: 07]
    POP      CX  ; [F57D1: 59]
    POP      DS  ; [F57D2: 1F]
    JC       fdc_decode_status_error  ; [F57D3: 72 48]
loc_1f95:
    MOV      BX, 02A62h  ; [F57D5: BB 62 2A]
loc_1f98:
    PUSH     DS  ; [F57D8: 1E]
    MOV      DX, 03600h  ; [F57D9: BA 00 36]
    MOV      DS, DX  ; [F57DC: 8E DA]
    MOV      AL, ES:BYTE PTR [BX]  ; [F57DE: 26 8A 07]
    MOV      BYTE PTR [00000h], AL  ; [F57E1: A2 00 00]
    INC      BX  ; [F57E4: 43]
    MOV      AL, ES:BYTE PTR [BX]  ; [F57E5: 26 8A 07]
    MOV      BYTE PTR [00002h], AL  ; [F57E8: A2 02 00]
    INC      BX  ; [F57EB: 43]
    MOV      AL, ES:BYTE PTR [BX]  ; [F57EC: 26 8A 07]
    MOV      BYTE PTR [00001h], AL  ; [F57EF: A2 01 00]
    INC      BX  ; [F57F2: 43]
    POP      DS  ; [F57F3: 1F]
    MOV      AX, CX  ; [F57F4: 8B C1]
    DEC      AX  ; [F57F6: 48]
    MOV      SI, AX  ; [F57F7: 8B F0]
    CMP      DS:BYTE PTR [BP+SI], 00000h  ; [F57F9: 3E 80 3A 00]
    JZ       loc_1fce  ; [F57FD: 74 0F]
    PUSH     DS  ; [F57FF: 1E]
    MOV      DX, 03600h  ; [F5800: BA 00 36]
    MOV      DS, DX  ; [F5803: 8E DA]
    MOV      BYTE PTR [00019h], AL  ; [F5805: A2 19 00]
    POP      DS  ; [F5808: 1F]
    CALL     fdc_selftest_seek_and_read  ; [F5809: E8 BE FE]
    JC       fdc_decode_status_error  ; [F580C: 72 0F]
loc_1fce:
    CMP      BX, 02A7Dh  ; [F580E: 81 FB 7D 2A]
    JC       loc_1f98  ; [F5812: 72 C4]
    LOOP     loc_1fda  ; [F5814: E2 04]
loc_1fd6:
    CALL     fdc_deselect_and_release  ; [F5816: E8 ED 19]
    RETN  ; [F5819: C3]

loc_1fda:
    JMP      NEAR PTR loc_1f48  ; [F581A: E9 6B FF]

; ----------------------------------------------------------------------------
; fdc_decode_status_error (ROM: 581Dh, FB84:1FDDh)
; Oversatter WD2797-statusbits i AL til selftest-fejlkoder 1Ah..1Eh
; ----------------------------------------------------------------------------
fdc_decode_status_error:
    XOR      AH, AH  ; [F581D: 32 E4]
    MOV      WORD PTR [00125h], AX  ; [F581F: A3 25 01]
    TEST     WORD PTR [0012Dh], 00800h  ; [F5822: F7 06 2D 01 00 08]
    JNZ      loc_1fd6  ; [F5828: 75 EC]
    PUSH     DS  ; [F582A: 1E]
    MOV      DX, 03600h  ; [F582B: BA 00 36]
    MOV      DS, DX  ; [F582E: 8E DA]
    CMP      BYTE PTR [00003h], 0001Ch  ; [F5830: 80 3E 03 00 1C]
    POP      DS  ; [F5835: 1F]
    JNZ      loc_1fff  ; [F5836: 75 07]
    MOV      BYTE PTR [00120h], 0001Dh  ; [F5838: C6 06 20 01 1D]
    JMP SHORT     loc_1fd6  ; [F583D: EB D7]

loc_1fff:
    TEST     AL, 0001Ch  ; [F583F: A8 1C]
    JZ       loc_2020  ; [F5841: 74 1D]
    TEST     AL, 00004h  ; [F5843: A8 04]
    JZ       loc_200c  ; [F5845: 74 05]
    MOV      BYTE PTR [00120h], 0001Ah  ; [F5847: C6 06 20 01 1A]
loc_200c:
    TEST     AL, 00008h  ; [F584C: A8 08]
    JZ       loc_2015  ; [F584E: 74 05]
    MOV      BYTE PTR [00120h], 0001Bh  ; [F5850: C6 06 20 01 1B]
loc_2015:
    TEST     AL, 00010h  ; [F5855: A8 10]
    JZ       loc_1fd6  ; [F5857: 74 BD]
    MOV      BYTE PTR [00120h], 0001Ch  ; [F5859: C6 06 20 01 1C]
    JMP SHORT     loc_1fd6  ; [F585E: EB B6]

loc_2020:
    MOV      BYTE PTR [00120h], 0001Eh  ; [F5860: C6 06 20 01 1E]
    JMP SHORT     loc_1fd6  ; [F5865: EB AF]

; ----------------------------------------------------------------------------
; cfg_get_param_desc_ptr (ROM: 5867h, FB84:2027h)
; Henter aktuel NVRAM-parameter deskriptorpointer fra 0000:647Ch til BX
; ----------------------------------------------------------------------------
cfg_get_param_desc_ptr:
    PUSH     DX  ; [F5867: 52]
    MOV      BX, 0647Ch  ; [F5868: BB 7C 64]
    MOV      DX, WORD PTR [BX]  ; [F586B: 8B 17]
    MOV      BX, DX  ; [F586D: 8B DA]
    POP      DX  ; [F586F: 5A]
    RETN  ; [F5870: C3]

; ----------------------------------------------------------------------------
; cfg_set_param_desc_ptr (ROM: 5871h, FB84:2031h)
; Gemmer aktuel NVRAM-parameter deskriptorpointer BX til 0000:647Ch
; ----------------------------------------------------------------------------
cfg_set_param_desc_ptr:
    PUSH     DX  ; [F5871: 52]
    MOV      DX, BX  ; [F5872: 8B D3]
    MOV      BX, 0647Ch  ; [F5874: BB 7C 64]
    MOV      WORD PTR [BX], DX  ; [F5877: 89 17]
    MOV      BX, DX  ; [F5879: 8B DA]
    POP      DX  ; [F587B: 5A]
    RETN  ; [F587C: C3]

; ----------------------------------------------------------------------------
; cfg_get_val_entry_ptr (ROM: 587Dh, FB84:203Dh)
; Henter aktuel NVRAM-vaerditabel-pointer fra 0000:647Eh til BX
; ----------------------------------------------------------------------------
cfg_get_val_entry_ptr:
    PUSH     DX  ; [F587D: 52]
    MOV      BX, 0647Eh  ; [F587E: BB 7E 64]
    MOV      DX, WORD PTR [BX]  ; [F5881: 8B 17]
    MOV      BX, DX  ; [F5883: 8B DA]
    POP      DX  ; [F5885: 5A]
    RETN  ; [F5886: C3]

; ----------------------------------------------------------------------------
; cfg_set_val_entry_ptr (ROM: 5887h, FB84:2047h)
; Gemmer aktuel NVRAM-vaerditabel-pointer BX til 0000:647Eh
; ----------------------------------------------------------------------------
cfg_set_val_entry_ptr:
    PUSH     DX  ; [F5887: 52]
    MOV      DX, BX  ; [F5888: 8B D3]
    MOV      BX, 0647Eh  ; [F588A: BB 7E 64]
    MOV      WORD PTR [BX], DX  ; [F588D: 89 17]
    MOV      BX, DX  ; [F588F: 8B DA]
    POP      DX  ; [F5891: 5A]
    RETN  ; [F5892: C3]

; ----------------------------------------------------------------------------
; cfg_print_param_name (ROM: 5893h, FB84:2053h)
; Udskriver 12-tegns NVRAM-parameternavn paa markoerposition 3002h
; ----------------------------------------------------------------------------
cfg_print_param_name:
    MOV      AX, 03002h  ; [F5893: B8 02 30]
    CALL     set_cursor_pos  ; [F5896: E8 20 E2]
    CALL     cfg_get_param_desc_ptr  ; [F5899: E8 CB FF]
    ADD      BX, 00004h  ; [F589C: 83 C3 04]
    MOV      AX, BX  ; [F589F: 8B C3]
    MOV      CX, 0000Ch  ; [F58A1: B9 0C 00]
    CALL     print_string_es_ax  ; [F58A4: E8 45 E3]
; ----------------------------------------------------------------------------
; cfg_print_param_value (ROM: 58A7h, FB84:2067h)
; Udskriver 9-tegns NVRAM-parametervaerdi paa markoerposition 3039h
; ----------------------------------------------------------------------------
cfg_print_param_value:
    MOV      AX, 03039h  ; [F58A7: B8 39 30]
    CALL     set_cursor_pos  ; [F58AA: E8 0C E2]
    CALL     cfg_get_val_entry_ptr  ; [F58AD: E8 CD FF]
    MOV      AX, BX  ; [F58B0: 8B C3]
    ADD      AX, WORD PTR 00001h  ; [F58B2: 05 01 00]
    MOV      CX, 00009h  ; [F58B5: B9 09 00]
    CALL     print_string_es_ax  ; [F58B8: E8 31 E3]
    RETN  ; [F58BB: C3]

; ----------------------------------------------------------------------------
; cfg_next_param_value (ROM: 58BCh, FB84:207Ch)
; Skifter til naeste vaerdi (+10 B) i aktiv NVRAM-vaerditabel med wrap-around
; ----------------------------------------------------------------------------
cfg_next_param_value:
    PUSH     AX  ; [F58BC: 50]
    CALL     cfg_get_val_entry_ptr  ; [F58BD: E8 BD FF]
    ADD      BX, 0000Ah  ; [F58C0: 83 C3 0A]
    MOV      AL, ES:BYTE PTR [BX]  ; [F58C3: 26 8A 07]
    CMP      AL, 000FFh  ; [F58C6: 3C FF]
    JNZ      loc_2097  ; [F58C8: 75 0D]
loc_208a:
    SUB      BX, 0000Ah  ; [F58CA: 83 EB 0A]
    MOV      AL, ES:BYTE PTR [BX]  ; [F58CD: 26 8A 07]
    CMP      AL, 000FFh  ; [F58D0: 3C FF]
    JNZ      loc_208a  ; [F58D2: 75 F6]
    ADD      BX, 0000Ah  ; [F58D4: 83 C3 0A]
loc_2097:
    CALL     cfg_set_val_entry_ptr  ; [F58D7: E8 AD FF]
    CALL     cfg_print_param_value  ; [F58DA: E8 CA FF]
    POP      AX  ; [F58DD: 58]
    RETN  ; [F58DE: C3]

; ----------------------------------------------------------------------------
; cfg_prev_param_value (ROM: 58DFh, FB84:209Fh)
; Skifter til forrige vaerdi (-10 B) i aktiv NVRAM-vaerditabel med wrap-around
; ----------------------------------------------------------------------------
cfg_prev_param_value:
    PUSH     AX  ; [F58DF: 50]
    CALL     cfg_get_val_entry_ptr  ; [F58E0: E8 9A FF]
    SUB      BX, 0000Ah  ; [F58E3: 83 EB 0A]
    MOV      AL, ES:BYTE PTR [BX]  ; [F58E6: 26 8A 07]
    CMP      AL, 000FFh  ; [F58E9: 3C FF]
    JNZ      loc_20ba  ; [F58EB: 75 0D]
loc_20ad:
    ADD      BX, 0000Ah  ; [F58ED: 83 C3 0A]
    MOV      AL, ES:BYTE PTR [BX]  ; [F58F0: 26 8A 07]
    CMP      AL, 000FFh  ; [F58F3: 3C FF]
    JNZ      loc_20ad  ; [F58F5: 75 F6]
    SUB      BX, 0000Ah  ; [F58F7: 83 EB 0A]
loc_20ba:
    CALL     cfg_set_val_entry_ptr  ; [F58FA: E8 8A FF]
    CALL     cfg_print_param_value  ; [F58FD: E8 A7 FF]
    POP      AX  ; [F5900: 58]
    RETN  ; [F5901: C3]

; ----------------------------------------------------------------------------
; cfg_store_selected_value (ROM: 5902h, FB84:20C2h)
; Maskerer og gemmer valgt parametervaerdi i NVRAM-skyggelager (648Dh + nv_addr)
; ----------------------------------------------------------------------------
cfg_store_selected_value:
    CALL     cfg_get_param_desc_ptr  ; [F5902: E8 62 FF]
    MOV      AL, ES:BYTE PTR [BX]  ; [F5905: 26 8A 07]
    XOR      AH, AH  ; [F5908: 32 E4]
    MOV      BX, 0648Dh  ; [F590A: BB 8D 64]
    ADD      BX, AX  ; [F590D: 03 D8]
    PUSH     BX  ; [F590F: 53]
    MOV      AL, BYTE PTR [BX]  ; [F5910: 8A 07]
    CALL     cfg_get_param_desc_ptr  ; [F5912: E8 52 FF]
    INC      BX  ; [F5915: 43]
    AND      AL, ES:BYTE PTR [BX]  ; [F5916: 26 22 07]
    CALL     cfg_get_val_entry_ptr  ; [F5919: E8 61 FF]
    ADD      AL, ES:BYTE PTR [BX]  ; [F591C: 26 02 07]
    POP      BX  ; [F591F: 5B]
    MOV      BYTE PTR [BX], AL  ; [F5920: 88 07]
    RETN  ; [F5922: C3]

; ----------------------------------------------------------------------------
; cfg_load_and_show_param (ROM: 5923h, FB84:20E3h)
; Indlaeser aktuel vaerdi for valgt NVRAM-parameter og viser navn + vaerdi
; ----------------------------------------------------------------------------
cfg_load_and_show_param:
    CALL     cfg_get_param_desc_ptr  ; [F5923: E8 41 FF]
    MOV      AL, ES:BYTE PTR [BX]  ; [F5926: 26 8A 07]
    XOR      AH, AH  ; [F5929: 32 E4]
    MOV      BX, 0648Dh  ; [F592B: BB 8D 64]
    ADD      BX, AX  ; [F592E: 03 D8]
    MOV      AL, BYTE PTR [BX]  ; [F5930: 8A 07]
    CALL     cfg_get_param_desc_ptr  ; [F5932: E8 32 FF]
    INC      BX  ; [F5935: 43]
    MOV      AH, ES:BYTE PTR [BX]  ; [F5936: 26 8A 27]
    NOT      AH  ; [F5939: F6 D4]
    AND      AL, AH  ; [F593B: 22 C4]
    INC      BX  ; [F593D: 43]
    MOV      CX, ES:WORD PTR [BX]  ; [F593E: 26 8B 0F]
    MOV      BX, CX  ; [F5941: 8B D9]
loc_2103:
    CMP      AL, ES:BYTE PTR [BX]  ; [F5943: 26 3A 07]
    JZ       loc_2129  ; [F5946: 74 21]
    ADD      BX, 0000Ah  ; [F5948: 83 C3 0A]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F594B: 26 80 3F FF]
    JNZ      loc_2103  ; [F594F: 75 F2]
    MOV      BX, CX  ; [F5951: 8B D9]
    CALL     cfg_set_val_entry_ptr  ; [F5953: E8 31 FF]
    CALL     cfg_print_param_name  ; [F5956: E8 3A FF]
    MOV      AX, 03039h  ; [F5959: B8 39 30]
    CALL     set_cursor_pos  ; [F595C: E8 5A E1]
    MOV      AX, 02F35h  ; [F595F: B8 35 2F]
    MOV      CX, 00009h  ; [F5962: B9 09 00]
    CALL     print_string_es_ax  ; [F5965: E8 84 E2]
    RETN  ; [F5968: C3]

loc_2129:
    CALL     cfg_set_val_entry_ptr  ; [F5969: E8 1B FF]
    CALL     cfg_print_param_name  ; [F596C: E8 24 FF]
    RETN  ; [F596F: C3]

; ----------------------------------------------------------------------------
; cfg_next_param_type (ROM: 5970h, FB84:2130h)
; Gemmer aktuel vaerdi og skifter til naeste parameter (+16 B) i nvram_param_descriptor_table
; ----------------------------------------------------------------------------
cfg_next_param_type:
    PUSH     AX  ; [F5970: 50]
    CALL     cfg_store_selected_value  ; [F5971: E8 8E FF]
    CALL     cfg_get_param_desc_ptr  ; [F5974: E8 F0 FE]
    ADD      BX, 00010h  ; [F5977: 83 C3 10]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F597A: 26 80 3F FF]
    JNZ      loc_214c  ; [F597E: 75 0C]
loc_2140:
    SUB      BX, 00010h  ; [F5980: 83 EB 10]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F5983: 26 80 3F FF]
    JNZ      loc_2140  ; [F5987: 75 F7]
    ADD      BX, 00010h  ; [F5989: 83 C3 10]
loc_214c:
    CALL     cfg_set_param_desc_ptr  ; [F598C: E8 E2 FE]
    CALL     cfg_load_and_show_param  ; [F598F: E8 91 FF]
    POP      AX  ; [F5992: 58]
    RETN  ; [F5993: C3]

; ----------------------------------------------------------------------------
; cfg_prev_param_type (ROM: 5994h, FB84:2154h)
; Gemmer aktuel vaerdi og skifter til forrige parameter (-16 B) i nvram_param_descriptor_table
; ----------------------------------------------------------------------------
cfg_prev_param_type:
    PUSH     AX  ; [F5994: 50]
    CALL     cfg_store_selected_value  ; [F5995: E8 6A FF]
    CALL     cfg_get_param_desc_ptr  ; [F5998: E8 CC FE]
    SUB      BX, 00010h  ; [F599B: 83 EB 10]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F599E: 26 80 3F FF]
    JNZ      loc_2170  ; [F59A2: 75 0C]
loc_2164:
    ADD      BX, 00010h  ; [F59A4: 83 C3 10]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F59A7: 26 80 3F FF]
    JNZ      loc_2164  ; [F59AB: 75 F7]
    SUB      BX, 00010h  ; [F59AD: 83 EB 10]
loc_2170:
    CALL     cfg_set_param_desc_ptr  ; [F59B0: E8 BE FE]
    CALL     cfg_load_and_show_param  ; [F59B3: E8 6D FF]
    POP      AX  ; [F59B6: 58]
    RETN  ; [F59B7: C3]

; ----------------------------------------------------------------------------
; menu_enter_snooper (ROM: 59B8h, FB84:2178h)
; ----------------------------------------------------------------------------
menu_enter_snooper:
    PUSH     AX  ; [F59B8: 50]
    PUSH     BX  ; [F59B9: 53]
    PUSH     CX  ; [F59BA: 51]
    CALL     mute_sound_chip  ; [F59BB: E8 B8 F2]
    MOV      BX, 02E92h  ; [F59BE: BB 92 2E]
loc_2181:
    MOV      AL, ES:BYTE PTR [BX]  ; [F59C1: 26 8A 07]
    CMP      AL, 000FFh  ; [F59C4: 3C FF]
    JZ       loc_218e  ; [F59C6: 74 06]
    CALL     conout_char  ; [F59C8: E8 0D E1]
    INC      BX  ; [F59CB: 43]
    JMP SHORT     loc_2181  ; [F59CC: EB F3]

loc_218e:
    CALL     nvram_compute_checksum  ; [F59CE: E8 29 1C]
    JNC      loc_219c  ; [F59D1: 73 09]
    CALL     nvram_clear_all_4_banks  ; [F59D3: E8 67 1C]
    CALL     nvram_load_factory_defaults  ; [F59D6: E8 4D 1C]
    CALL     nvram_save_63_bytes_from_buf  ; [F59D9: E8 FE 1B]
loc_219c:
    CALL     nvram_load_64_bytes_to_buf  ; [F59DC: E8 DE 1B]
    CALL     get_cursor_pos  ; [F59DF: E8 C5 E0]
    PUSH     AX  ; [F59E2: 50]
    PUSH     ES  ; [F59E3: 06]
    PUSH     BX  ; [F59E4: 53]
    MOV      AX, 03000h  ; [F59E5: B8 00 30]
    MOV      ES, AX  ; [F59E8: 8E C0]
    MOV      BX, 05000h  ; [F59EA: BB 00 50]
    MOV      ES:WORD PTR [BX], 08E00h  ; [F59ED: 26 C7 07 00 8E]
    MOV      ES:WORD PTR 00002h[BX], 00400h  ; [F59F2: 26 C7 47 02 00 04]
    POP      BX  ; [F59F8: 5B]
    POP      ES  ; [F59F9: 07]
    MOV      BX, 02A8Dh  ; [F59FA: BB 8D 2A]
    CALL     cfg_set_param_desc_ptr  ; [F59FD: E8 71 FE]
    CALL     cfg_load_and_show_param  ; [F5A00: E8 20 FF]
    MOV      AX, 003E8h  ; [F5A03: B8 E8 03]
    CALL     beep_speaker_tone_ax  ; [F5A06: E8 D1 E2]
loc_21c9:
    MOV      BYTE PTR [00132h], 00000h  ; [F5A09: C6 06 32 01 00]
    CALL     read_key_poll  ; [F5A0E: E8 02 E2]
    CMP      AL, 00092h  ; [F5A11: 3C 92]
    JNZ      loc_21d8  ; [F5A13: 75 03]
    CALL     cfg_prev_param_type  ; [F5A15: E8 7C FF]
loc_21d8:
    CMP      AL, 00093h  ; [F5A18: 3C 93]
    JNZ      loc_21df  ; [F5A1A: 75 03]
    CALL     cfg_next_param_type  ; [F5A1C: E8 51 FF]
loc_21df:
    CMP      AL, 00091h  ; [F5A1F: 3C 91]
    JNZ      loc_21e6  ; [F5A21: 75 03]
    CALL     cfg_next_param_value  ; [F5A23: E8 96 FE]
loc_21e6:
    CMP      AL, 00090h  ; [F5A26: 3C 90]
    JNZ      loc_21ed  ; [F5A28: 75 03]
    CALL     cfg_prev_param_value  ; [F5A2A: E8 B2 FE]
loc_21ed:
    CMP      AL, 0004Eh  ; [F5A2D: 3C 4E]
    JZ       loc_21fb  ; [F5A2F: 74 0A]
    CMP      AL, 00059h  ; [F5A31: 3C 59]
    JNZ      loc_21c9  ; [F5A33: 75 D4]
    CALL     cfg_store_selected_value  ; [F5A35: E8 CA FE]
    CALL     nvram_save_63_bytes_from_buf  ; [F5A38: E8 9F 1B]
loc_21fb:
    CALL     mute_sound_chip  ; [F5A3B: E8 38 F2]
    POP      AX  ; [F5A3E: 58]
    CALL     set_cursor_pos  ; [F5A3F: E8 77 E0]
    POP      CX  ; [F5A42: 59]
    POP      BX  ; [F5A43: 5B]
    POP      AX  ; [F5A44: 58]
    RETN  ; [F5A45: C3]

; ----------------------------------------------------------------------------
; kdef_load_and_apply_from_fdc (ROM: 5A46h, FB84:2206h)
; Indlaeser KDEF.SYS fra diskette; hvis fundet, udskrives og parses den
; ----------------------------------------------------------------------------
kdef_load_and_apply_from_fdc:
    CALL     kdef_read_file_from_fdc  ; [F5A46: E8 4C 01]
    JC       kdef_parse_and_apply_buffer  ; [F5A49: 72 01]
    RETN  ; [F5A4B: C3]

; ----------------------------------------------------------------------------
; kdef_parse_and_apply_buffer (ROM: 5A4Ch, FB84:220Ch)
; Udskriver READING CONFIGURATION FILE = KDEF.SYS og parser bufferen
; ----------------------------------------------------------------------------
kdef_parse_and_apply_buffer:
    CALL     wait_key_press  ; [F5A4C: E8 BA E1]
    CALL     wait_key_press  ; [F5A4F: E8 B7 E1]
    MOV      AX, 02F4Ah  ; [F5A52: B8 4A 2F]
    MOV      CX, 0FFFFh  ; [F5A55: B9 FF FF]
    CALL     print_string_es_ax  ; [F5A58: E8 91 E1]
    CALL     kdef_parse_loop  ; [F5A5B: E8 01 00]
    RETN  ; [F5A5E: C3]

; ----------------------------------------------------------------------------
; kdef_parse_loop (ROM: 5A5Fh, FB84:221Fh)
; Gennemloeber KDEF.SYS-buffer (5517h..var_lan_transfer_len) direktiv for direktiv
; ----------------------------------------------------------------------------
kdef_parse_loop:
    MOV      SI, 05517h  ; [F5A5F: BE 17 55]
loc_2222:
    CMP      SI, WORD PTR [04BA2h]  ; [F5A62: 3B 36 A2 4B]
    JGE      loc_223f  ; [F5A66: 7D 17]
    CALL     kdef_find_next_directive  ; [F5A68: E8 DE 00]
    JNC      loc_223f  ; [F5A6B: 73 12]
    MOV      WORD PTR [04BA0h], SI  ; [F5A6D: 89 36 A0 4B]
    DEC      WORD PTR [04BA0h]  ; [F5A71: FF 0E A0 4B]
    CALL     kdef_apply_key_entry  ; [F5A75: E8 34 00]
    JNC      loc_2222  ; [F5A78: 73 E8]
    CALL     kdef_print_parsed_entry  ; [F5A7A: E8 03 00]
    JMP SHORT     loc_2222  ; [F5A7D: EB E3]

loc_223f:
    RETN  ; [F5A7F: C3]

; ----------------------------------------------------------------------------
; kdef_print_parsed_entry (ROM: 5A80h, FB84:2240h)
; Udskriver tolket KEY=VALUE direktiv fra KDEF.SYS paa konsollen
; ----------------------------------------------------------------------------
kdef_print_parsed_entry:
    PUSH     SI  ; [F5A80: 56]
    MOV      SI, WORD PTR [04BA0h]  ; [F5A81: 8B 36 A0 4B]
    CALL     wait_key_press  ; [F5A85: E8 81 E1]
loc_2248:
    MOV      AL, BYTE PTR [SI]  ; [F5A88: 8A 04]
    CALL     conout_char  ; [F5A8A: E8 4B E0]
    INC      SI  ; [F5A8D: 46]
    CMP      AL, 0003Dh  ; [F5A8E: 3C 3D]
    JNZ      loc_2248  ; [F5A90: 75 F6]
loc_2252:
    MOV      AL, BYTE PTR [SI]  ; [F5A92: 8A 04]
    CMP      AL, 0003Bh  ; [F5A94: 3C 3B]
    JZ       loc_225f  ; [F5A96: 74 07]
    CMP      AL, 0000Dh  ; [F5A98: 3C 0D]
    JZ       loc_226a  ; [F5A9A: 74 0E]
    INC      SI  ; [F5A9C: 46]
    JMP SHORT     loc_2252  ; [F5A9D: EB F3]

loc_225f:
    INC      SI  ; [F5A9F: 46]
loc_2260:
    MOV      AL, BYTE PTR [SI]  ; [F5AA0: 8A 04]
    CALL     conout_char  ; [F5AA2: E8 33 E0]
    INC      SI  ; [F5AA5: 46]
    CMP      AL, 0000Dh  ; [F5AA6: 3C 0D]
    JNZ      loc_2260  ; [F5AA8: 75 F6]
loc_226a:
    POP      SI  ; [F5AAA: 5E]
    RETN  ; [F5AAB: C3]

; ----------------------------------------------------------------------------
; kdef_apply_key_entry (ROM: 5AACh, FB84:226Ch)
; Slaar noeglebogstav op i kdef_sys_key_map (2F71h) og opdaterer NVRAM
; ----------------------------------------------------------------------------
kdef_apply_key_entry:
    PUSH     ES  ; [F5AAC: 06]
    MOV      AX, CS:WORD PTR [00000h]  ; [F5AAD: 2E A1 00 00]
    MOV      ES, AX  ; [F5AB1: 8E C0]
    MOV      AL, BYTE PTR [SI]  ; [F5AB3: 8A 04]
    MOV      BX, 02F71h  ; [F5AB5: BB 71 2F]
loc_2278:
    CMP      AL, ES:BYTE PTR [BX]  ; [F5AB8: 26 3A 07]
    JZ       loc_228a  ; [F5ABB: 74 0D]
    MOV      DL, ES:BYTE PTR [BX]  ; [F5ABD: 26 8A 17]
    CMP      DL, 000FFh  ; [F5AC0: 80 FA FF]
    JZ       loc_22c0  ; [F5AC3: 74 3B]
    ADD      BX, 00003h  ; [F5AC5: 83 C3 03]
    JMP SHORT     loc_2278  ; [F5AC8: EB EE]

loc_228a:
    CALL     kdef_scan_to_equals  ; [F5ACA: E8 93 00]
    JNC      loc_22c0  ; [F5ACD: 73 31]
    CALL     kdef_parse_hex_byte  ; [F5ACF: E8 31 00]
    JNC      loc_22c0  ; [F5AD2: 73 2C]
    MOV      CH, AL  ; [F5AD4: 8A E8]
    INC      BX  ; [F5AD6: 43]
    MOV      AL, ES:BYTE PTR [BX]  ; [F5AD7: 26 8A 07]
    MOV      CL, 00005h  ; [F5ADA: B1 05]
    SHR      AL, CL  ; [F5ADC: D2 E8]
    AND      AL, 00003h  ; [F5ADE: 24 03]
    MOV      AH, AL  ; [F5AE0: 8A E0]
    MOV      AL, ES:BYTE PTR [BX]  ; [F5AE2: 26 8A 07]
    AND      AL, 0001Fh  ; [F5AE5: 24 1F]
    PUSH     AX  ; [F5AE7: 50]
    CALL     nvram_read_byte_al  ; [F5AE8: E8 0F 19]
    INC      BX  ; [F5AEB: 43]
    MOV      CL, AL  ; [F5AEC: 8A C8]
    MOV      AL, ES:BYTE PTR [BX]  ; [F5AEE: 26 8A 07]
    AND      CL, AL  ; [F5AF1: 22 C8]
    NOT      AL  ; [F5AF3: F6 D0]
    AND      CH, AL  ; [F5AF5: 22 E8]
    ADD      CL, CH  ; [F5AF7: 02 CD]
    POP      AX  ; [F5AF9: 58]
    CALL     boot_setup_memory_params  ; [F5AFA: E8 7E 1B]
    STC  ; [F5AFD: F9]
    POP      ES  ; [F5AFE: 07]
    RETN  ; [F5AFF: C3]

loc_22c0:
    CLC  ; [F5B00: F8]
    POP      ES  ; [F5B01: 07]
    RETN  ; [F5B02: C3]

; ----------------------------------------------------------------------------
; kdef_parse_hex_byte (ROM: 5B03h, FB84:22C3h)
; Laeser 2 ASCII hex-cifre fra [SI] -> byte i AL (CF=1 hvis gyldig)
; ----------------------------------------------------------------------------
kdef_parse_hex_byte:
    PUSH     CX  ; [F5B03: 51]
    MOV      AL, BYTE PTR [SI]  ; [F5B04: 8A 04]
    CALL     ascii_hex_to_nibble  ; [F5B06: E8 18 00]
    JNC      loc_22df  ; [F5B09: 73 14]
    MOV      CL, 00004h  ; [F5B0B: B1 04]
    SHL      AL, CL  ; [F5B0D: D2 E0]
    MOV      AH, AL  ; [F5B0F: 8A E0]
    AND      AH, 000F0h  ; [F5B11: 80 E4 F0]
    INC      SI  ; [F5B14: 46]
    MOV      AL, BYTE PTR [SI]  ; [F5B15: 8A 04]
    CALL     ascii_hex_to_nibble  ; [F5B17: E8 07 00]
    JNC      loc_22df  ; [F5B1A: 73 03]
    ADD      AL, AH  ; [F5B1C: 02 C4]
    STC  ; [F5B1E: F9]
loc_22df:
    POP      CX  ; [F5B1F: 59]
    RETN  ; [F5B20: C3]

; ----------------------------------------------------------------------------
; ascii_hex_to_nibble (ROM: 5B21h, FB84:22E1h)
; Slaar ASCII hex-ciffer AL op i ascii_hex_digits_table (0D51h) -> 0..15
; ----------------------------------------------------------------------------
ascii_hex_to_nibble:
    PUSH     SI  ; [F5B21: 56]
    PUSH     BX  ; [F5B22: 53]
    PUSH     DX  ; [F5B23: 52]
    MOV      BX, 00D51h  ; [F5B24: BB 51 0D]
    MOV      SI, 00000h  ; [F5B27: BE 00 00]
    MOV      DL, 00000h  ; [F5B2A: B2 00]
loc_22ec:
    DB  02Eh, 08Ah, 0B0h, 000h, 000h  ; [F5B2C: 2E 8A B0 00 00] -- was: MOV DH, CS:BYTE PTR [BX+SI]
    CMP      AL, DH  ; [F5B31: 3A C6]
    JZ       loc_2302  ; [F5B33: 74 0D]
    INC      SI  ; [F5B35: 46]
    INC      DL  ; [F5B36: FE C2]
    CMP      DL, 00010h  ; [F5B38: 80 FA 10]
    JNZ      loc_22ec  ; [F5B3B: 75 EF]
    CLC  ; [F5B3D: F8]
    POP      DX  ; [F5B3E: 5A]
    POP      BX  ; [F5B3F: 5B]
    POP      SI  ; [F5B40: 5E]
    RETN  ; [F5B41: C3]

loc_2302:
    STC  ; [F5B42: F9]
    MOV      AL, DL  ; [F5B43: 8A C2]
    POP      DX  ; [F5B45: 5A]
    POP      BX  ; [F5B46: 5B]
    POP      SI  ; [F5B47: 5E]
    RETN  ; [F5B48: C3]

; ----------------------------------------------------------------------------
; kdef_find_next_directive (ROM: 5B49h, FB84:2309h)
; Scanner frem i KDEF.SYS-buffer til naeste direktiv (* eller #)
; ----------------------------------------------------------------------------
kdef_find_next_directive:
    PUSH     AX  ; [F5B49: 50]
loc_230a:
    MOV      AL, BYTE PTR [SI]  ; [F5B4A: 8A 04]
    AND      AL, 0007Fh  ; [F5B4C: 24 7F]
    INC      SI  ; [F5B4E: 46]
    CMP      AL, 0002Ah  ; [F5B4F: 3C 2A]
    JZ       loc_2331  ; [F5B51: 74 1E]
    CMP      AL, 00023h  ; [F5B53: 3C 23]
    JZ       loc_231d  ; [F5B55: 74 06]
    CMP      SI, WORD PTR [04BA2h]  ; [F5B57: 3B 36 A2 4B]
    JL       loc_230a  ; [F5B5B: 7C ED]
loc_231d:
    CLC  ; [F5B5D: F8]
    POP      AX  ; [F5B5E: 58]
    RETN  ; [F5B5F: C3]

; ----------------------------------------------------------------------------
; kdef_scan_to_equals (ROM: 5B60h, FB84:2320h)
; Scanner frem i KDEF.SYS-buffer til lighedstegn (=) eller CR
; ----------------------------------------------------------------------------
kdef_scan_to_equals:
    PUSH     AX  ; [F5B60: 50]
loc_2321:
    MOV      AL, BYTE PTR [SI]  ; [F5B61: 8A 04]
    AND      AL, 0007Fh  ; [F5B63: 24 7F]
    INC      SI  ; [F5B65: 46]
    CMP      AL, 0003Dh  ; [F5B66: 3C 3D]
    JZ       loc_2331  ; [F5B68: 74 07]
    CMP      AL, 0000Dh  ; [F5B6A: 3C 0D]
    JNZ      loc_2321  ; [F5B6C: 75 F3]
    CLC  ; [F5B6E: F8]
    POP      AX  ; [F5B6F: 58]
    RETN  ; [F5B70: C3]

loc_2331:
    STC  ; [F5B71: F9]
    POP      AX  ; [F5B72: 58]
    RETN  ; [F5B73: C3]

; ----------------------------------------------------------------------------
; kdef_init_fcb_name (ROM: 5B74h, FB84:2334h)
; Kopierer 00h + KDEF    SYS (2F3Eh) til CP/M FCB-buffer ved 4BA4h
; ----------------------------------------------------------------------------
kdef_init_fcb_name:
    PUSH     ES  ; [F5B74: 06]
    MOV      AX, CS:WORD PTR [00000h]  ; [F5B75: 2E A1 00 00]
    MOV      ES, AX  ; [F5B79: 8E C0]
    MOV      CX, 0000Ch  ; [F5B7B: B9 0C 00]
    MOV      SI, 00000h  ; [F5B7E: BE 00 00]
    MOV      DI, 00000h  ; [F5B81: BF 00 00]
loc_2344:
    MOV      BX, 02F3Eh  ; [F5B84: BB 3E 2F]
    MOV      AL, ES:BYTE PTR [BX+SI]  ; [F5B87: 26 8A 00]
    MOV      BX, 04BA4h  ; [F5B8A: BB A4 4B]
    MOV      BYTE PTR [BX+DI], AL  ; [F5B8D: 88 01]
    INC      SI  ; [F5B8F: 46]
    INC      DI  ; [F5B90: 47]
    LOOP     loc_2344  ; [F5B91: E2 F1]
    POP      ES  ; [F5B93: 07]
    RETN  ; [F5B94: C3]

; ----------------------------------------------------------------------------
; kdef_read_file_from_fdc (ROM: 5B95h, FB84:2355h)
; Soeger CP/M-directory paa diskette efter KDEF.SYS og indlaeser filen til 5517h
; ----------------------------------------------------------------------------
kdef_read_file_from_fdc:
    CALL     kdef_init_fcb_name  ; [F5B95: E8 DC FF]
    CALL     fdc_recalibrate_track0  ; [F5B98: E8 AB 15]
    JNC      loc_2360  ; [F5B9B: 73 03]
    JMP      NEAR PTR loc_2434  ; [F5B9D: E9 D4 00]

loc_2360:
    MOV      AH, 00004h  ; [F5BA0: B4 04]
    CALL     ppi_portc_set_bits_2_3  ; [F5BA2: E8 30 18]
    MOV      AX, ES:WORD PTR [00075h]  ; [F5BA5: 26 A1 75 00]
    MOV      BYTE PTR [00000h], AL  ; [F5BA9: A2 00 00]
    CALL     fdc_seek_to_track  ; [F5BAC: E8 AE 16]
    JNC      loc_2374  ; [F5BAF: 73 03]
    JMP      NEAR PTR loc_2434  ; [F5BB1: E9 C0 00]

loc_2374:
    MOV      AX, DS  ; [F5BB4: 8C D8]
    MOV      BX, 05517h  ; [F5BB6: BB 17 55]
    CALL     fdc_compute_geometry  ; [F5BB9: E8 26 18]
loc_237c:
    MOV      BYTE PTR [00002h], 00001h  ; [F5BBC: C6 06 02 00 01]
    MOV      BX, ES:WORD PTR [0006Dh]  ; [F5BC1: 26 8B 1E 6D 00]
    MOV      AL, 0009Ch  ; [F5BC6: B0 9C]
    CALL     fdc_read_sector_dma  ; [F5BC8: E8 CA 16]
    JNC      loc_2390  ; [F5BCB: 73 03]
    JMP      NEAR PTR loc_2434  ; [F5BCD: E9 A4 00]

loc_2390:
    MOV      AX, ES:WORD PTR [00073h]  ; [F5BD0: 26 A1 73 00]
    SUB      AX, ES:WORD PTR [0006Dh]  ; [F5BD4: 26 2B 06 6D 00]
    MOV      ES:WORD PTR [00073h], AX  ; [F5BD9: 26 A3 73 00]
    JA       loc_23a2  ; [F5BDD: 77 03]
    JMP      NEAR PTR loc_23e7  ; [F5BDF: E9 45 00]

loc_23a2:
    MOV      AX, ES:WORD PTR [0006Dh]  ; [F5BE2: 26 A1 6D 00]
    ADD      WORD PTR [00004h], AX  ; [F5BE6: 01 06 04 00]
    MOV      BYTE PTR [00002h], 00001h  ; [F5BEA: C6 06 02 00 01]
    MOV      BX, ES:WORD PTR [0006Dh]  ; [F5BEF: 26 8B 1E 6D 00]
    MOV      AL, 0009Eh  ; [F5BF4: B0 9E]
    CALL     fdc_read_sector_dma  ; [F5BF6: E8 9C 16]
    JNC      loc_23be  ; [F5BF9: 73 03]
    JMP      NEAR PTR loc_2434  ; [F5BFB: E9 76 00]

loc_23be:
    MOV      AX, ES:WORD PTR [00073h]  ; [F5BFE: 26 A1 73 00]
    SUB      AX, ES:WORD PTR [0006Dh]  ; [F5C02: 26 2B 06 6D 00]
    MOV      ES:WORD PTR [00073h], AX  ; [F5C07: 26 A3 73 00]
    JA       loc_23d0  ; [F5C0B: 77 03]
    JMP      NEAR PTR loc_23e7  ; [F5C0D: E9 17 00]

loc_23d0:
    INC      BYTE PTR [00000h]  ; [F5C10: FE 06 00 00]
    CALL     fdc_seek_to_track  ; [F5C14: E8 46 16]
    JNC      loc_23dc  ; [F5C17: 73 03]
    JMP      NEAR PTR loc_2434  ; [F5C19: E9 58 00]

loc_23dc:
    MOV      AX, ES:WORD PTR [0006Dh]  ; [F5C1C: 26 A1 6D 00]
    ADD      WORD PTR [00004h], AX  ; [F5C20: 01 06 04 00]
    JMP      NEAR PTR loc_237c  ; [F5C24: E9 95 FF]

loc_23e7:
    MOV      BYTE PTR [04BB0h], 000FFh  ; [F5C27: C6 06 B0 4B FF]
    MOV      SI, 04BB7h  ; [F5C2C: BE B7 4B]
    MOV      WORD PTR [04BB5h], SI  ; [F5C2F: 89 36 B5 4B]
    MOV      WORD PTR [04BB3h], 00000h  ; [F5C33: C7 06 B3 4B 00 00]
    CALL     cpm_collect_file_extents  ; [F5C39: E8 A4 00]
    JC       loc_2401  ; [F5C3C: 72 03]
    JMP      NEAR PTR loc_2440  ; [F5C3E: E9 3F 00]

loc_2401:
    MOV      SI, 05517h  ; [F5C41: BE 17 55]
    MOV      WORD PTR [04BA2h], SI  ; [F5C44: 89 36 A2 4B]
loc_2408:
    MOV      AX, DS  ; [F5C48: 8C D8]
    MOV      BX, WORD PTR [04BA2h]  ; [F5C4A: 8B 1E A2 4B]
    CALL     fdc_compute_geometry  ; [F5C4E: E8 91 17]
    CALL     fdc_read_chs_sector_list  ; [F5C51: E8 4C 01]
    JNC      loc_2432  ; [F5C54: 73 1C]
    ADD      WORD PTR [04BA2h], BX  ; [F5C56: 01 1E A2 4B]
    CALL     fdc_seek_to_track  ; [F5C5A: E8 00 16]
    JC       loc_2434  ; [F5C5D: 72 15]
    MOV      AL, 0009Ch  ; [F5C5F: B0 9C]
    CMP      BYTE PTR [00001h], 00000h  ; [F5C61: 80 3E 01 00 00]
    JZ       loc_242a  ; [F5C66: 74 02]
    OR       AL, 00002h  ; [F5C68: 0C 02]
loc_242a:
    CALL     fdc_read_sector_dma  ; [F5C6A: E8 28 16]
    JC       loc_2434  ; [F5C6D: 72 05]
    JMP      NEAR PTR loc_2408  ; [F5C6F: E9 D6 FF]

loc_2432:
    STC  ; [F5C72: F9]
    RETN  ; [F5C73: C3]

loc_2434:
    PUSH     DS  ; [F5C74: 1E]
    XOR      DX, DX  ; [F5C75: 33 D2]
    MOV      DS, DX  ; [F5C77: 8E DA]
    CALL     fdc_decode_status_error  ; [F5C79: E8 A1 FB]
    POP      DS  ; [F5C7C: 1F]
    CALL     fdc_print_error_code  ; [F5C7D: E8 35 14]
loc_2440:
    CLC  ; [F5C80: F8]
    RETN  ; [F5C81: C3]

; ----------------------------------------------------------------------------
; cpm_dir_find_next_extent (ROM: 5C82h, FB84:2442h)
; Gennemloeber CP/M-directory ved 5517h (32-byte poster) efter naeste matchende extent
; ----------------------------------------------------------------------------
cpm_dir_find_next_extent:
    MOV      DI, 05517h  ; [F5C82: BF 17 55]
    MOV      WORD PTR [04BB1h], 00000h  ; [F5C85: C7 06 B1 4B 00 00]
    INC      BYTE PTR [04BB0h]  ; [F5C8B: FE 06 B0 4B]
loc_244f:
    CALL     cpm_dir_compare_fcb  ; [F5C8F: E8 17 00]
    INC      WORD PTR [04BB1h]  ; [F5C92: FF 06 B1 4B]
    JC       loc_2468  ; [F5C96: 72 10]
    MOV      AX, ES:WORD PTR [0006Fh]  ; [F5C98: 26 A1 6F 00]
    CMP      AX, WORD PTR [04BB1h]  ; [F5C9C: 3B 06 B1 4B]
    JZ       loc_2467  ; [F5CA0: 74 05]
    ADD      DI, 00020h  ; [F5CA2: 83 C7 20]
    JMP SHORT     loc_244f  ; [F5CA5: EB E8]

loc_2467:
    CLC  ; [F5CA7: F8]
loc_2468:
    RETN  ; [F5CA8: C3]

; ----------------------------------------------------------------------------
; cpm_dir_compare_fcb (ROM: 5CA9h, FB84:2469h)
; Sammenligner 12-byte CP/M directory-post ved [DI] mod FCB ved [SI]
; ----------------------------------------------------------------------------
cpm_dir_compare_fcb:
    MOV      CX, 0000Ch  ; [F5CA9: B9 0C 00]
    XOR      BX, BX  ; [F5CAC: 33 DB]
    MOV      DL, ES:BYTE PTR [00079h]  ; [F5CAE: 26 8A 16 79 00]
    MOV      DH, DL  ; [F5CB3: 8A F2]
loc_2475:
    MOV      AL, BYTE PTR [BX+DI]  ; [F5CB5: 8A 01]
    AND      AL, 0007Fh  ; [F5CB7: 24 7F]
    CMP      AL, BYTE PTR [BX+SI]  ; [F5CB9: 3A 00]
    JNZ      loc_249e  ; [F5CBB: 75 21]
    INC      BX  ; [F5CBD: 43]
    LOOP     loc_2475  ; [F5CBE: E2 F5]
loc_2480:
    MOV      AL, BYTE PTR [BX+SI]  ; [F5CC0: 8A 00]
    CMP      AL, BYTE PTR [BX+DI]  ; [F5CC2: 3A 01]
    JZ       loc_249c  ; [F5CC4: 74 16]
    CMP      DL, 00000h  ; [F5CC6: 80 FA 00]
    JZ       loc_2491  ; [F5CC9: 74 06]
    DEC      DL  ; [F5CCB: FE CA]
    INC      BYTE PTR [BX+SI]  ; [F5CCD: FE 00]
    JMP SHORT     loc_2480  ; [F5CCF: EB EF]

loc_2491:
    CMP      DH, 00000h  ; [F5CD1: 80 FE 00]
    JZ       loc_249e  ; [F5CD4: 74 08]
    DEC      DH  ; [F5CD6: FE CE]
    DEC      BYTE PTR [BX+SI]  ; [F5CD8: FE 08]
    JMP SHORT     loc_2491  ; [F5CDA: EB F5]

loc_249c:
    STC  ; [F5CDC: F9]
    RETN  ; [F5CDD: C3]

loc_249e:
    CLC  ; [F5CDE: F8]
    RETN  ; [F5CDF: C3]

; ----------------------------------------------------------------------------
; cpm_collect_file_extents (ROM: 5CE0h, FB84:24A0h)
; Samler allokeringsbloknumre fra alle matchende CP/M-extents til CHS-sektorliste
; ----------------------------------------------------------------------------
cpm_collect_file_extents:
    MOV      SI, 04BA4h  ; [F5CE0: BE A4 4B]
    CALL     cpm_dir_find_next_extent  ; [F5CE3: E8 9C FF]
    JC       loc_24a9  ; [F5CE6: 72 01]
    RETN  ; [F5CE8: C3]

loc_24a9:
    MOV      BX, 00010h  ; [F5CE9: BB 10 00]
    MOV      CX, 00008h  ; [F5CEC: B9 08 00]
loc_24af:
    MOV      AX, WORD PTR [BX+DI]  ; [F5CEF: 8B 01]
    CMP      AX, WORD PTR 00000h  ; [F5CF1: 3D 00 00]
    JZ       loc_24cc  ; [F5CF4: 74 16]
    PUSH     BX  ; [F5CF6: 53]
    PUSH     CX  ; [F5CF7: 51]
    PUSH     DI  ; [F5CF8: 57]
    CALL     cpm_block_to_chs_list  ; [F5CF9: E8 18 00]
    POP      DI  ; [F5CFC: 5F]
    POP      CX  ; [F5CFD: 59]
    POP      BX  ; [F5CFE: 5B]
    ADD      BX, 00002h  ; [F5CFF: 83 C3 02]
    LOOP     loc_24af  ; [F5D02: E2 EB]
    MOV      SI, 04BA4h  ; [F5D04: BE A4 4B]
    CALL     cpm_dir_find_next_extent  ; [F5D07: E8 78 FF]
    JC       loc_24a9  ; [F5D0A: 72 DD]
loc_24cc:
    MOV      WORD PTR [04BB5h], 04BB7h  ; [F5D0C: C7 06 B5 4B B7 4B]
    STC  ; [F5D12: F9]
    RETN  ; [F5D13: C3]

; ----------------------------------------------------------------------------
; cpm_block_to_chs_list (ROM: 5D14h, FB84:24D4h)
; Omregner CP/M allokeringsbloknummer AX til (track, head, sector)-poster
; ----------------------------------------------------------------------------
cpm_block_to_chs_list:
    MOV      SI, WORD PTR [04BB5h]  ; [F5D14: 8B 36 B5 4B]
    MOV      DI, SI  ; [F5D18: 8B FE]
    MOV      CX, ES:WORD PTR [0007Ch]  ; [F5D1A: 26 8B 0E 7C 00]
    XOR      DX, DX  ; [F5D1F: 33 D2]
    DIV      CX  ; [F5D21: F7 F1]
    ADD      AX, ES:WORD PTR [00075h]  ; [F5D23: 26 03 06 75 00]
    MOV      BYTE PTR [SI], AL  ; [F5D28: 88 04]
    MOV      AX, DX  ; [F5D2A: 8B C2]
    XOR      DX, DX  ; [F5D2C: 33 D2]
    MOV      CX, ES:WORD PTR [00080h]  ; [F5D2E: 26 8B 0E 80 00]
    DIV      CX  ; [F5D33: F7 F1]
    MOV      BYTE PTR 00001h[SI], AL  ; [F5D35: 88 44 01]
    MOV      AX, DX  ; [F5D38: 8B C2]
    MOV      CX, ES:WORD PTR [0007Eh]  ; [F5D3A: 26 8B 0E 7E 00]
    MUL      CX  ; [F5D3F: F7 E1]
    INC      AX  ; [F5D41: 40]
    MOV      BYTE PTR 00002h[SI], AL  ; [F5D42: 88 44 02]
    INC      WORD PTR [04BB3h]  ; [F5D45: FF 06 B3 4B]
    ADD      DI, 00003h  ; [F5D49: 83 C7 03]
    MOV      CX, ES:WORD PTR [0007Eh]  ; [F5D4C: 26 8B 0E 7E 00]
    DEC      CX  ; [F5D51: 49]
    MOV      DL, ES:BYTE PTR [0006Ah]  ; [F5D52: 26 8A 16 6A 00]
loc_2517:
    CMP      AL, DL  ; [F5D57: 3A C2]
    JZ       loc_252c  ; [F5D59: 74 11]
    INC      AL  ; [F5D5B: FE C0]
    MOV      BYTE PTR 00002h[DI], AL  ; [F5D5D: 88 45 02]
    MOV      AH, BYTE PTR [SI]  ; [F5D60: 8A 24]
    MOV      BYTE PTR [DI], AH  ; [F5D62: 88 25]
    MOV      AH, BYTE PTR 00001h[SI]  ; [F5D64: 8A 64 01]
    MOV      BYTE PTR 00001h[DI], AH  ; [F5D67: 88 65 01]
    JMP SHORT     loc_254f  ; [F5D6A: EB 23]

loc_252c:
    CMP      BYTE PTR 00001h[SI], 00000h  ; [F5D6C: 80 7C 01 00]
    JNZ      loc_253f  ; [F5D70: 75 0D]
    MOV      BYTE PTR 00002h[DI], AL  ; [F5D72: 88 45 02]
    MOV      BYTE PTR 00001h[DI], 00001h  ; [F5D75: C6 45 01 01]
    MOV      AH, BYTE PTR [SI]  ; [F5D79: 8A 24]
    MOV      BYTE PTR [DI], AH  ; [F5D7B: 88 25]
    JMP SHORT     loc_254f  ; [F5D7D: EB 10]

loc_253f:
    MOV      AH, BYTE PTR [SI]  ; [F5D7F: 8A 24]
    INC      AH  ; [F5D81: FE C4]
    MOV      BYTE PTR [DI], AH  ; [F5D83: 88 25]
    MOV      BYTE PTR 00001h[DI], 00000h  ; [F5D85: C6 45 01 00]
    MOV      BYTE PTR 00002h[DI], 00001h  ; [F5D89: C6 45 02 01]
    MOV      AL, 00001h  ; [F5D8D: B0 01]
loc_254f:
    ADD      DI, 00003h  ; [F5D8F: 83 C7 03]
    ADD      SI, 00003h  ; [F5D92: 83 C6 03]
    INC      WORD PTR [04BB3h]  ; [F5D95: FF 06 B3 4B]
    LOOP     loc_2517  ; [F5D99: E2 BC]
    MOV      WORD PTR [04BB5h], DI  ; [F5D9B: 89 3E B5 4B]
    RETN  ; [F5D9F: C3]

; ----------------------------------------------------------------------------
; fdc_read_chs_sector_list (ROM: 5DA0h, FB84:2560h)
; Laeser alle sektorer i den beregnede CHS-liste fra diskette til RAM-buffer
; ----------------------------------------------------------------------------
fdc_read_chs_sector_list:
    MOV      CX, WORD PTR [04BB3h]  ; [F5DA0: 8B 0E B3 4B]
    MOV      BX, 00000h  ; [F5DA4: BB 00 00]
    CMP      CX, 00000h  ; [F5DA7: 83 F9 00]
    JNZ      loc_256e  ; [F5DAA: 75 02]
    CLC  ; [F5DAC: F8]
    RETN  ; [F5DAD: C3]

loc_256e:
    MOV      DI, WORD PTR [04BB5h]  ; [F5DAE: 8B 3E B5 4B]
    MOV      AH, BYTE PTR [DI]  ; [F5DB2: 8A 25]
    MOV      BYTE PTR [00000h], AH  ; [F5DB4: 88 26 00 00]
    MOV      DL, BYTE PTR 00001h[DI]  ; [F5DB8: 8A 55 01]
    MOV      BYTE PTR [00001h], DL  ; [F5DBB: 88 16 01 00]
    MOV      AL, BYTE PTR 00002h[DI]  ; [F5DBF: 8A 45 02]
    MOV      BYTE PTR [00002h], AL  ; [F5DC2: A2 02 00]
loc_2585:
    CMP      BYTE PTR [DI], AH  ; [F5DC5: 38 25]
    JNZ      loc_259f  ; [F5DC7: 75 16]
    CMP      BYTE PTR 00001h[DI], DL  ; [F5DC9: 38 55 01]
    JNZ      loc_259f  ; [F5DCC: 75 11]
    CMP      BYTE PTR 00002h[DI], AL  ; [F5DCE: 38 45 02]
    JNZ      loc_259f  ; [F5DD1: 75 0C]
    ADD      BX, ES:WORD PTR [0006Bh]  ; [F5DD3: 26 03 1E 6B 00]
    INC      AL  ; [F5DD8: FE C0]
    ADD      DI, 00003h  ; [F5DDA: 83 C7 03]
    LOOP     loc_2585  ; [F5DDD: E2 E6]
loc_259f:
    MOV      WORD PTR [04BB5h], DI  ; [F5DDF: 89 3E B5 4B]
    MOV      WORD PTR [04BB3h], CX  ; [F5DE3: 89 0E B3 4B]
    STC  ; [F5DE7: F9]
    RETN  ; [F5DE8: C3]

; ----------------------------------------------------------------------------
; ppi_read_portb_status (ROM: 5DE9h, FB84:25A9h)
; Laeser 8255 PPI Port B (0072h) til AL (bit 1 = MM58167 RTC tilstede)
; ----------------------------------------------------------------------------
ppi_read_portb_status:
    MOV      DX, 00072h  ; [F5DE9: BA 72 00]
    IN       AL, DX  ; [F5DEC: EC]
    RETN  ; [F5DED: C3]

; ----------------------------------------------------------------------------
; rtc_write_reg_bcd (ROM: 5DEEh, FB84:25AEh)
; Konverterer AH til BCD og skriver til MM58167 RTC-register AL
; ----------------------------------------------------------------------------
rtc_write_reg_bcd:
    CALL     binary_to_bcd_ah  ; [F5DEE: E8 37 01]
    MOV      DX, 0005Ch  ; [F5DF1: BA 5C 00]
    AND      AL, 0001Fh  ; [F5DF4: 24 1F]
    OUT      DX, AL  ; [F5DF6: EE]
    SUB      DX, 00002h  ; [F5DF7: 83 EA 02]
    XCHG     AH, AL  ; [F5DFA: 86 E0]
    OUT      DX, AL  ; [F5DFC: EE]
    XCHG     AH, AL  ; [F5DFD: 86 E0]
    ADD      DX, 00002h  ; [F5DFF: 83 C2 02]
    OR       AL, 00040h  ; [F5E02: 0C 40]
    OUT      DX, AL  ; [F5E04: EE]
    NOP  ; [F5E05: 90]
    NOP  ; [F5E06: 90]
    NOP  ; [F5E07: 90]
    NOP  ; [F5E08: 90]
    AND      AL, 0001Fh  ; [F5E09: 24 1F]
    OUT      DX, AL  ; [F5E0B: EE]
    RETN  ; [F5E0C: C3]

; ----------------------------------------------------------------------------
; rtc_read_reg_bin (ROM: 5E0Dh, FB84:25CDh)
; Laeser MM58167 RTC-register AL og konverterer fra BCD til binaer i AH
; ----------------------------------------------------------------------------
rtc_read_reg_bin:
    MOV      DX, 0005Ch  ; [F5E0D: BA 5C 00]
    OR       AL, 00080h  ; [F5E10: 0C 80]
    OUT      DX, AL  ; [F5E12: EE]
    OR       AL, 000A0h  ; [F5E13: 0C A0]
    OUT      DX, AL  ; [F5E15: EE]
    NOP  ; [F5E16: 90]
    NOP  ; [F5E17: 90]
    NOP  ; [F5E18: 90]
    NOP  ; [F5E19: 90]
    XCHG     AH, AL  ; [F5E1A: 86 E0]
    IN       AL, DX  ; [F5E1C: EC]
    XCHG     AH, AL  ; [F5E1D: 86 E0]
    AND      AL, 0009Fh  ; [F5E1F: 24 9F]
    OUT      DX, AL  ; [F5E21: EE]
    AND      AH, 0007Fh  ; [F5E22: 80 E4 7F]
    CALL     bcd_to_binary_ah  ; [F5E25: E8 E4 00]
    RETN  ; [F5E28: C3]

; ----------------------------------------------------------------------------
; rtc_save_date_time_from_buf (ROM: 5E29h, FB84:25E9h)
; Gemmer aar/maaned/dag/time/minut/sekund fra 648Dh..6492h til NVRAM og MM58167 RTC
; ----------------------------------------------------------------------------
rtc_save_date_time_from_buf:
    MOV      BX, 0648Dh  ; [F5E29: BB 8D 64]
    MOV      AH, 00000h  ; [F5E2C: B4 00]
    MOV      AL, 00018h  ; [F5E2E: B0 18]
    PUSH     AX  ; [F5E30: 50]
    MOV      AH, BYTE PTR [BX]  ; [F5E31: 8A 27]
    CALL     binary_to_bcd_ah  ; [F5E33: E8 F2 00]
    MOV      CL, AH  ; [F5E36: 8A CC]
    POP      AX  ; [F5E38: 58]
    CALL     boot_setup_memory_params  ; [F5E39: E8 3F 18]
    MOV      AH, 00000h  ; [F5E3C: B4 00]
    MOV      AL, 00017h  ; [F5E3E: B0 17]
    INC      BX  ; [F5E40: 43]
    PUSH     AX  ; [F5E41: 50]
    MOV      AH, BYTE PTR [BX]  ; [F5E42: 8A 27]
    CALL     binary_to_bcd_ah  ; [F5E44: E8 E1 00]
    MOV      CL, AH  ; [F5E47: 8A CC]
    POP      AX  ; [F5E49: 58]
    CALL     boot_setup_memory_params  ; [F5E4A: E8 2E 18]
    CALL     ppi_read_portb_status  ; [F5E4D: E8 99 FF]
    AND      AL, 00002h  ; [F5E50: 24 02]
    JZ       loc_263c  ; [F5E52: 74 28]
    MOV      AH, BYTE PTR [BX]  ; [F5E54: 8A 27]
    MOV      AL, 00007h  ; [F5E56: B0 07]
    CALL     rtc_write_reg_bcd  ; [F5E58: E8 93 FF]
    INC      BX  ; [F5E5B: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E5C: 8A 27]
    MOV      AL, 00006h  ; [F5E5E: B0 06]
    CALL     rtc_write_reg_bcd  ; [F5E60: E8 8B FF]
    INC      BX  ; [F5E63: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E64: 8A 27]
    MOV      AL, 00004h  ; [F5E66: B0 04]
    CALL     rtc_write_reg_bcd  ; [F5E68: E8 83 FF]
    INC      BX  ; [F5E6B: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E6C: 8A 27]
    MOV      AL, 00003h  ; [F5E6E: B0 03]
    CALL     rtc_write_reg_bcd  ; [F5E70: E8 7B FF]
    INC      BX  ; [F5E73: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E74: 8A 27]
    MOV      AL, 00002h  ; [F5E76: B0 02]
    CALL     rtc_write_reg_bcd  ; [F5E78: E8 73 FF]
    RETN  ; [F5E7B: C3]

loc_263c:
    MOV      AH, BYTE PTR [BX]  ; [F5E7C: 8A 27]
    MOV      AL, 00006h  ; [F5E7E: B0 06]
    CALL     rtc_write_reg_bcd  ; [F5E80: E8 6B FF]
    INC      BX  ; [F5E83: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E84: 8A 27]
    MOV      AL, 00005h  ; [F5E86: B0 05]
    CALL     rtc_write_reg_bcd  ; [F5E88: E8 63 FF]
    INC      BX  ; [F5E8B: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E8C: 8A 27]
    MOV      AL, 00004h  ; [F5E8E: B0 04]
    CALL     rtc_write_reg_bcd  ; [F5E90: E8 5B FF]
    INC      BX  ; [F5E93: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E94: 8A 27]
    MOV      AL, 00003h  ; [F5E96: B0 03]
    CALL     rtc_write_reg_bcd  ; [F5E98: E8 53 FF]
    INC      BX  ; [F5E9B: 43]
    MOV      AH, BYTE PTR [BX]  ; [F5E9C: 8A 27]
    MOV      AL, 00002h  ; [F5E9E: B0 02]
    CALL     rtc_write_reg_bcd  ; [F5EA0: E8 4B FF]
    RETN  ; [F5EA3: C3]

; ----------------------------------------------------------------------------
; rtc_load_date_time_to_buf (ROM: 5EA4h, FB84:2664h)
; Indlaeser aar/maaned/dag/time/minut/sekund fra NVRAM og MM58167 RTC til 648Dh..6492h
; ----------------------------------------------------------------------------
rtc_load_date_time_to_buf:
    MOV      BX, 0648Dh  ; [F5EA4: BB 8D 64]
    MOV      AX, 00018h  ; [F5EA7: B8 18 00]
    CALL     nvram_read_byte_al  ; [F5EAA: E8 4D 15]
    MOV      AH, AL  ; [F5EAD: 8A E0]
    CALL     bcd_to_binary_ah  ; [F5EAF: E8 5A 00]
    MOV      BYTE PTR [BX], AH  ; [F5EB2: 88 27]
    INC      BX  ; [F5EB4: 43]
    CALL     ppi_read_portb_status  ; [F5EB5: E8 31 FF]
    AND      AL, 00002h  ; [F5EB8: 24 02]
    JZ       loc_26a4  ; [F5EBA: 74 28]
    MOV      AL, 00007h  ; [F5EBC: B0 07]
    CALL     rtc_read_reg_bin  ; [F5EBE: E8 4C FF]
    MOV      BYTE PTR [BX], AH  ; [F5EC1: 88 27]
    INC      BX  ; [F5EC3: 43]
    MOV      AL, 00006h  ; [F5EC4: B0 06]
    CALL     rtc_read_reg_bin  ; [F5EC6: E8 44 FF]
    MOV      BYTE PTR [BX], AH  ; [F5EC9: 88 27]
    INC      BX  ; [F5ECB: 43]
    MOV      AL, 00004h  ; [F5ECC: B0 04]
    CALL     rtc_read_reg_bin  ; [F5ECE: E8 3C FF]
    MOV      BYTE PTR [BX], AH  ; [F5ED1: 88 27]
    INC      BX  ; [F5ED3: 43]
    MOV      AL, 00003h  ; [F5ED4: B0 03]
    CALL     rtc_read_reg_bin  ; [F5ED6: E8 34 FF]
    MOV      BYTE PTR [BX], AH  ; [F5ED9: 88 27]
    INC      BX  ; [F5EDB: 43]
    MOV      AL, 00002h  ; [F5EDC: B0 02]
    CALL     rtc_read_reg_bin  ; [F5EDE: E8 2C FF]
    MOV      BYTE PTR [BX], AH  ; [F5EE1: 88 27]
    RETN  ; [F5EE3: C3]

loc_26a4:
    MOV      AL, 00006h  ; [F5EE4: B0 06]
    CALL     rtc_read_reg_bin  ; [F5EE6: E8 24 FF]
    MOV      BYTE PTR [BX], AH  ; [F5EE9: 88 27]
    INC      BX  ; [F5EEB: 43]
    MOV      AL, 00005h  ; [F5EEC: B0 05]
    CALL     rtc_read_reg_bin  ; [F5EEE: E8 1C FF]
    MOV      BYTE PTR [BX], AH  ; [F5EF1: 88 27]
    INC      BX  ; [F5EF3: 43]
    MOV      AL, 00004h  ; [F5EF4: B0 04]
    CALL     rtc_read_reg_bin  ; [F5EF6: E8 14 FF]
    MOV      BYTE PTR [BX], AH  ; [F5EF9: 88 27]
    INC      BX  ; [F5EFB: 43]
    MOV      AL, 00003h  ; [F5EFC: B0 03]
    CALL     rtc_read_reg_bin  ; [F5EFE: E8 0C FF]
    MOV      BYTE PTR [BX], AH  ; [F5F01: 88 27]
    INC      BX  ; [F5F03: 43]
    MOV      AL, 00002h  ; [F5F04: B0 02]
    CALL     rtc_read_reg_bin  ; [F5F06: E8 04 FF]
    MOV      BYTE PTR [BX], AH  ; [F5F09: 88 27]
    RETN  ; [F5F0B: C3]

; ----------------------------------------------------------------------------
; bcd_to_binary_ah (ROM: 5F0Ch, FB84:26CCh)
; Konverterer 2-cifret BCD i AH til binaer (0..99) i AH
; ----------------------------------------------------------------------------
bcd_to_binary_ah:
    MOV      DH, AL  ; [F5F0C: 8A F0]
    MOV      AL, AH  ; [F5F0E: 8A C4]
    PUSH     AX  ; [F5F10: 50]
    MOV      CL, 00004h  ; [F5F11: B1 04]
    SHR      AL, CL  ; [F5F13: D2 E8]
    AND      AL, 0000Fh  ; [F5F15: 24 0F]
    MOV      DL, 0000Ah  ; [F5F17: B2 0A]
    MUL      DL  ; [F5F19: F6 E2]
    MOV      DL, AL  ; [F5F1B: 8A D0]
    POP      AX  ; [F5F1D: 58]
    AND      AH, 0000Fh  ; [F5F1E: 80 E4 0F]
    ADD      AH, DL  ; [F5F21: 02 E2]
    MOV      AL, DH  ; [F5F23: 8A C6]
    MOV      AL, DH  ; [F5F25: 8A C6]
    RETN  ; [F5F27: C3]

; ----------------------------------------------------------------------------
; binary_to_bcd_ah (ROM: 5F28h, FB84:26E8h)
; Konverterer binaer (0..99) i AH til 2-cifret BCD i AH
; ----------------------------------------------------------------------------
binary_to_bcd_ah:
    MOV      DH, AL  ; [F5F28: 8A F0]
    MOV      AL, AH  ; [F5F2A: 8A C4]
    MOV      AH, 00000h  ; [F5F2C: B4 00]
    MOV      DL, 0000Ah  ; [F5F2E: B2 0A]
    DIV      DL  ; [F5F30: F6 F2]
    MOV      CL, 00004h  ; [F5F32: B1 04]
    SHL      AL, CL  ; [F5F34: D2 E0]
    AND      AL, 000F0h  ; [F5F36: 24 F0]
    AND      AH, 0000Fh  ; [F5F38: 80 E4 0F]
    ADD      AH, AL  ; [F5F3B: 02 E0]
    MOV      AL, DH  ; [F5F3D: 8A C6]
    RETN  ; [F5F3F: C3]

; ----------------------------------------------------------------------------
; bootloader_main_entry (ROM: 5F40h, FB84:2700h)
; ----------------------------------------------------------------------------
bootloader_main_entry:
    CLI  ; [F5F40: FA]
    XOR      AX, AX  ; [F5F41: 33 C0]
    MOV      ES, AX  ; [F5F43: 8E C0]
    MOV      AX, 03600h  ; [F5F45: B8 00 36]
    MOV      DS, AX  ; [F5F48: 8E D8]
    MOV      SS, AX  ; [F5F4A: 8E D0]
    MOV      SP, 04000h  ; [F5F4C: BC 00 40]
    CALL     fdc_motor_off  ; [F5F4F: E8 FB 15]
    CALL     fdc_release_bus  ; [F5F52: E8 0F 16]
    CALL     init_fdc_hardware  ; [F5F55: E8 C6 11]
    MOV      BYTE PTR [00014h], 00000h  ; [F5F58: C6 06 14 00 00]
loc_271d:
    MOV      DX, 0FFCAh  ; [F5F5D: BA CA FF]
    MOV      AX, 00004h  ; [F5F60: B8 04 00]
    OUT      DX, AX  ; [F5F63: EF]
    MOV      DX, 0FFDAh  ; [F5F64: BA DA FF]
    OUT      DX, AX  ; [F5F67: EF]
    MOV      DX, 00002h  ; [F5F68: BA 02 00]
    MOV      AL, 000FDh  ; [F5F6B: B0 FD]
    OUT      DX, AL  ; [F5F6D: EE]
    MOV      DX, 0FF22h  ; [F5F6E: BA 22 FF]
    MOV      AX, 08000h  ; [F5F71: B8 00 80]
    OUT      DX, AX  ; [F5F74: EF]
    STI  ; [F5F75: FB]
    MOV      AL, ES:BYTE PTR [00067h]  ; [F5F76: 26 A0 67 00]
    CALL     validate_boot_device_char  ; [F5F7A: E8 61 11]
    JNC      loc_2759  ; [F5F7D: 73 1A]
    MOV      AH, 00000h  ; [F5F7F: B4 00]
    MOV      AL, 00019h  ; [F5F81: B0 19]
    CALL     nvram_read_byte_al  ; [F5F83: E8 74 14]
    CALL     validate_boot_device_char  ; [F5F86: E8 55 11]
    JNC      loc_2759  ; [F5F89: 73 0E]
    CMP      BYTE PTR [00015h], 00000h  ; [F5F8B: 80 3E 15 00 00]
    JZ       loc_2757  ; [F5F90: 74 05]
    MOV      AL, 00000h  ; [F5F92: B0 00]
    JMP      NEAR PTR loc_2759  ; [F5F94: E9 02 00]

loc_2757:
    MOV      AL, 00004h  ; [F5F97: B0 04]
loc_2759:
    XOR      AH, AH  ; [F5F99: 32 E4]
    PUSH     AX  ; [F5F9B: 50]
    PUSH     ES  ; [F5F9C: 06]
    MOV      AX, 00000h  ; [F5F9D: B8 00 00]
    CALL     set_cursor_pos  ; [F5FA0: E8 16 DB]
    MOV      AX, 0317Ah  ; [F5FA3: B8 7A 31]
    MOV      CX, 0FFFFh  ; [F5FA6: B9 FF FF]
    CALL     print_string_es_ax  ; [F5FA9: E8 40 DC]
    POP      ES  ; [F5FAC: 07]
    POP      AX  ; [F5FAD: 58]
    CMP      AL, 00007h  ; [F5FAE: 3C 07]
    JZ       loc_27a0  ; [F5FB0: 74 2E]
    CALL     fdc_reserve_bus  ; [F5FB2: E8 C9 15]
    MOV      DI, 0278Ch  ; [F5FB5: BF 8C 27]
    SHL      AX, 00001h  ; [F5FB8: D1 E0]
    ADD      DI, AX  ; [F5FBA: 03 F8]
    DB  02Eh, 0FFh, 095h, 000h, 000h  ; [F5FBC: 2E FF 95 00 00] -- was: CALL CS:WORD PTR [DI]
    CMP      BYTE PTR [00014h], 000FFh  ; [F5FC1: 80 3E 14 00 FF]
    JNZ      loc_27a0  ; [F5FC6: 75 18]
    JMP     DWORD PTR [0001Ah]  ; [F5FC8: FF 2E 1A 00]

; ----------------------------------------------------------------------------
; boot_device_vector_table (ROM: 5FCCh, FB84:278Ch)
; Boot device funktionstabeller for CALL [CS:DI] (FB84:277C)
; ----------------------------------------------------------------------------
boot_device_vector_table DW  027ACh  ; [278Ch] Boot Medium 'A': Floppy A (27ACh)
    DW  027ACh  ; [278Eh] Boot Medium 'B': Floppy B (27ACh)
    DW  027ACh  ; [2790h] Boot Medium 'C': Floppy C (27ACh)
    DW  027ACh  ; [2792h] Boot Medium 'D': Floppy D (27ACh)
    DW  028BDh  ; [2794h] Boot Medium 'N': Net (28BDh)
    DW  027EEh  ; [2796h] Boot Medium 'M': ROM-disk (27EEh)
    DW  04191h  ; [2798h] Boot Menu 'K': Netværksparametre (4191h)
    DW  027CEh  ; [279Ah] Boot Menu 'Q': Systemparametre (27CEh)
    DW  027CEh  ; [279Ch] Boot Menu 'L': Systemparametre (27CEh)
    DW  041CFh  ; [279Eh] Boot Menu 'W': Ur/dato-parametre (41CFh)
loc_27a0:
    CALL     nvram_write_byte_al  ; [F5FE0: E8 49 14]
    CALL     fdc_motor_off  ; [F5FE3: E8 67 15]
    CALL     fdc_release_bus  ; [F5FE6: E8 7B 15]
    JMP      NEAR PTR loc_271d  ; [F5FE9: E9 71 FF]

; ----------------------------------------------------------------------------
; boot_from_floppy_a_or_b (ROM: 5FECh, FB84:27ACh)
; ----------------------------------------------------------------------------
boot_from_floppy_a_or_b:
    SHR      AL, 00001h  ; [F5FEC: D0 E8]
    PUSH     AX  ; [F5FEE: 50]
    MOV      BYTE PTR [00019h], AL  ; [F5FEF: A2 19 00]
    ADD      AL, 00041h  ; [F5FF2: 04 41]
    MOV      ES:BYTE PTR [00067h], AL  ; [F5FF4: 26 A2 67 00]
    POP      AX  ; [F5FF8: 58]
    MOV      BX, 00015h  ; [F5FF9: BB 15 00]
    DB  0D7h  ; XLAT: `XLAT` aleine gir ERROR NO 7 og `XLAT BYTE PTR BX+AL` ERROR NO 8 (maalt p17/p21); ASM86s eiga listing viser likevel korrekt 0D7h for den siste formen, men felet taler imot å bruke han  ; [F5FFC: D7]
    CMP      AL, 00000h  ; [F5FFD: 3C 00]
    MOV      BX, 00069h  ; [F5FFF: BB 69 00]
    JNZ      loc_27c7  ; [F6002: 75 03]
    JMP      NEAR PTR loc_388e  ; [F6004: E9 C7 10]

loc_27c7:
    MOV      ES:BYTE PTR [BX], 00001h  ; [F6007: 26 C6 07 01]
    JMP      NEAR PTR fdc_boot_read_sector  ; [F600B: E9 D5 0F]

; ----------------------------------------------------------------------------
; config_system_parameters (ROM: 600Eh, FB84:27CEh)
; Boot-menupunkt 'L'/'Q': Konfiguration af systemparametre (NVRAM)
; ----------------------------------------------------------------------------
config_system_parameters:
    PUSH     DS  ; [F600E: 1E]
    PUSH     ES  ; [F600F: 06]
    CALL     fdc_release_bus  ; [F6010: E8 51 15]
    MOV      AX, 00200h  ; [F6013: B8 00 02]
    CALL     set_cursor_pos  ; [F6016: E8 A0 DA]
    MOV      AX, CS:WORD PTR [00000h]  ; [F6019: 2E A1 00 00]
    MOV      ES, AX  ; [F601D: 8E C0]
    MOV      AX, CS:WORD PTR [00002h]  ; [F601F: 2E A1 02 00]
    MOV      DS, AX  ; [F6023: 8E D8]
    CALL     menu_enter_snooper  ; [F6025: E8 90 F9]
    POP      ES  ; [F6028: 07]
    POP      DS  ; [F6029: 1F]
    CALL     fdc_release_bus  ; [F602A: E8 37 15]
    RETN  ; [F602D: C3]

; ----------------------------------------------------------------------------
; boot_from_rom_disk (ROM: 602Eh, FB84:27EEh)
; ----------------------------------------------------------------------------
boot_from_rom_disk:
    CALL     rom_disk_validate_header  ; [F602E: E8 22 00]
    JC       loc_2812  ; [F6031: 72 1F]
    CALL     rom_disk_copy_image  ; [F6033: E8 80 00]
    MOV      AL, 00041h  ; [F6036: B0 41]
    MOV      ES:BYTE PTR [00067h], AL  ; [F6038: 26 A2 67 00]
    MOV      BYTE PTR [00014h], 000FFh  ; [F603C: C6 06 14 00 FF]
    MOV      AX, DS  ; [F6041: 8C D8]
    MOV      ES, AX  ; [F6043: 8E C0]
    MOV      BX, 00020h  ; [F6045: BB 20 00]
    MOV      AX, ES:WORD PTR [BX]  ; [F6048: 26 8B 07]
    MOV      DS, AX  ; [F604B: 8E D8]
    JMP     ES:DWORD PTR [0001Ah]  ; [F604D: 26 FF 2E 1A 00]

loc_2812:
    RETN  ; [F6052: C3]

; ----------------------------------------------------------------------------
; rom_disk_validate_header (ROM: 6053h, FB84:2813h)
; Validerer ROM-disk header ved 4000:0800h (signaturbyte 01h) og udtraekker parametre
; ----------------------------------------------------------------------------
rom_disk_validate_header:
    PUSH     DS  ; [F6053: 1E]
    PUSH     ES  ; [F6054: 06]
    MOV      AX, 03600h  ; [F6055: B8 00 36]
    MOV      ES, AX  ; [F6058: 8E C0]
    MOV      AX, 04000h  ; [F605A: B8 00 40]
    MOV      DS, AX  ; [F605D: 8E D8]
    MOV      DI, 00800h  ; [F605F: BF 00 08]
    CMP      BYTE PTR [DI], 00001h  ; [F6062: 80 3D 01]
    CMP      BYTE PTR [DI], 00001h  ; [F6065: 80 3D 01]
    CMP      BYTE PTR [DI], 00001h  ; [F6068: 80 3D 01]
    JNZ      loc_2872  ; [F606B: 75 45]
    MOV      BX, WORD PTR 00001h[DI]  ; [F606D: 8B 5D 01]
    MOV      BX, WORD PTR 00001h[DI]  ; [F6070: 8B 5D 01]
    MOV      BX, WORD PTR 00001h[DI]  ; [F6073: 8B 5D 01]
    MOV      AX, WORD PTR 00003h[DI]  ; [F6076: 8B 45 03]
    MOV      AX, WORD PTR 00003h[DI]  ; [F6079: 8B 45 03]
    MOV      AX, WORD PTR 00003h[DI]  ; [F607C: 8B 45 03]
    ADD      BX, AX  ; [F607F: 03 D8]
    PUSH     BX  ; [F6081: 53]
    MOV      BX, 0001Ah  ; [F6082: BB 1A 00]
    MOV      ES:WORD PTR [BX], 00000h  ; [F6085: 26 C7 07 00 00]
    INC      BX  ; [F608A: 43]
    INC      BX  ; [F608B: 43]
    MOV      ES:WORD PTR [BX], AX  ; [F608C: 26 89 07]
    SUB      AX, WORD PTR 00008h  ; [F608F: 2D 08 00]
    MOV      BX, 00033h  ; [F6092: BB 33 00]
    MOV      ES:WORD PTR [BX], AX  ; [F6095: 26 89 07]
    POP      BX  ; [F6098: 5B]
    MOV      AX, WORD PTR 0000Ch[DI]  ; [F6099: 8B 45 0C]
    MOV      AX, WORD PTR 0000Ch[DI]  ; [F609C: 8B 45 0C]
    MOV      AX, WORD PTR 0000Ch[DI]  ; [F609F: 8B 45 0C]
    CMP      AX, BX  ; [F60A2: 3B C3]
    JNZ      loc_2872  ; [F60A4: 75 0C]
    PUSH     BX  ; [F60A6: 53]
    MOV      BX, 00020h  ; [F60A7: BB 20 00]
    MOV      ES:WORD PTR [BX], AX  ; [F60AA: 26 89 07]
    POP      BX  ; [F60AD: 5B]
    POP      ES  ; [F60AE: 07]
    POP      DS  ; [F60AF: 1F]
    CLC  ; [F60B0: F8]
    RETN  ; [F60B1: C3]

loc_2872:
    POP      ES  ; [F60B2: 07]
    POP      DS  ; [F60B3: 1F]
    STC  ; [F60B4: F9]
    RETN  ; [F60B5: C3]

; ----------------------------------------------------------------------------
; rom_disk_copy_image (ROM: 60B6h, FB84:2876h)
; Kopierer OS-billede fra ROM-disk ved 4000:0800h til destinationssegment i RAM
; ----------------------------------------------------------------------------
rom_disk_copy_image:
    PUSH     DS  ; [F60B6: 1E]
    PUSH     ES  ; [F60B7: 06]
    MOV      BX, 00033h  ; [F60B8: BB 33 00]
    MOV      AX, WORD PTR [BX]  ; [F60BB: 8B 07]
    MOV      DS, AX  ; [F60BD: 8E D8]
    MOV      CX, 00000h  ; [F60BF: B9 00 00]
    MOV      AX, 04000h  ; [F60C2: B8 00 40]
    MOV      ES, AX  ; [F60C5: 8E C0]
    MOV      DX, 00800h  ; [F60C7: BA 00 08]
loc_288a:
    MOV      BX, DX  ; [F60CA: 8B DA]
    MOV      AX, ES:WORD PTR [BX]  ; [F60CC: 26 8B 07]
    MOV      AX, ES:WORD PTR [BX]  ; [F60CF: 26 8B 07]
    MOV      AX, ES:WORD PTR [BX]  ; [F60D2: 26 8B 07]
    MOV      BX, CX  ; [F60D5: 8B D9]
    MOV      WORD PTR [BX], AX  ; [F60D7: 89 07]
    INC      CX  ; [F60D9: 41]
    INC      CX  ; [F60DA: 41]
    INC      DX  ; [F60DB: 42]
    INC      DX  ; [F60DC: 42]
    CMP      CX, 00000h  ; [F60DD: 83 F9 00]
    JNZ      loc_28a9  ; [F60E0: 75 07]
    MOV      AX, DS  ; [F60E2: 8C D8]
    ADD      AX, 01000h  ; [F60E4: 05 00 10]
    MOV      DS, AX  ; [F60E7: 8E D8]
loc_28a9:
    CMP      DX, 00000h  ; [F60E9: 83 FA 00]
    JNZ      loc_288a  ; [F60EC: 75 DC]
    MOV      AX, ES  ; [F60EE: 8C C0]
    ADD      AX, 01000h  ; [F60F0: 05 00 10]
    MOV      ES, AX  ; [F60F3: 8E C0]
    CMP      AX, 06000h  ; [F60F5: 3D 00 60]
    JNZ      loc_288a  ; [F60F8: 75 D0]
    POP      ES  ; [F60FA: 07]
    POP      DS  ; [F60FB: 1F]
    RETN  ; [F60FC: C3]

; ----------------------------------------------------------------------------
; boot_from_network (ROM: 60FDh, FB84:28BDh)
; ----------------------------------------------------------------------------
boot_from_network:
    MOV      AX, CS:WORD PTR [00002h]  ; [F60FD: 2E A1 02 00]
    MOV      ES, AX  ; [F6101: 8E C0]
    CMP      ES:BYTE PTR [0005Dh], 000FFh  ; [F6103: 26 80 3E 5D 00 FF]
    JZ       loc_28db  ; [F6109: 74 10]
    MOV      AX, 03001h  ; [F610B: B8 01 30]
    CALL     set_cursor_pos  ; [F610E: E8 A8 D9]
    MOV      AX, 0319Ch  ; [F6111: B8 9C 31]
    MOV      CX, 00013h  ; [F6114: B9 13 00]
    CALL     print_string_es_ax  ; [F6117: E8 D2 DA]
    RETN  ; [F611A: C3]

loc_28db:
    MOV      BYTE PTR [04B9Fh], 00001h  ; [F611B: C6 06 9F 4B 01]
    JMP      NEAR PTR loc_3584  ; [F6120: E9 A1 0C]

; ----------------------------------------------------------------------------
; lan_set_tx_dest_mac (ROM: 6123h, FB84:28E3h)
; Kopierer 6-byte destinations MAC-adresse (3 ord fra [SI]) til TX-header ved 3600:00F8h
; ----------------------------------------------------------------------------
lan_set_tx_dest_mac:
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6123: 60]
    MOV      AX, 03600h  ; [F6124: B8 00 36]
    MOV      ES, AX  ; [F6127: 8E C0]
    MOV      DI, 000F8h  ; [F6129: BF F8 00]
    MOV      CX, 00003h  ; [F612C: B9 03 00]
    REP MOVSW  ; [F612F: F3 A5]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6131: 61]
    RETN  ; [F6132: C3]

; ----------------------------------------------------------------------------
; lan_scb_exec_cmd (ROM: 6133h, FB84:28F3h)
; Venter til 82586 SCB Command=0, skriver AX til SCB Command og sender CA-puls (port 0100h)
; ----------------------------------------------------------------------------
lan_scb_exec_cmd:
    CMP      WORD PTR [000E2h], 00000h  ; [F6133: 83 3E E2 00 00]
    JNZ      lan_scb_exec_cmd  ; [F6138: 75 F9]
    MOV      WORD PTR [000E2h], AX  ; [F613A: A3 E2 00]
    MOV      DX, 00100h  ; [F613D: BA 00 01]
    IN       AL, DX  ; [F6140: EC]
    RETN  ; [F6141: C3]

; ----------------------------------------------------------------------------
; lan_tx_send_frame (ROM: 6142h, FB84:2902h)
; Sender Ethernet-ramme med laengde CX (min 46 bytes) via 82586 TX Command Block og venter paa TX-IRQ
; ----------------------------------------------------------------------------
lan_tx_send_frame:
    XCHG     CL, CH  ; [F6142: 86 CD]
    MOV      WORD PTR [000FEh], CX  ; [F6144: 89 0E FE 00]
    XCHG     CL, CH  ; [F6148: 86 CD]
    CMP      CX, 0002Eh  ; [F614A: 83 F9 2E]
    JNC      loc_2912  ; [F614D: 73 03]
    MOV      CX, 0002Eh  ; [F614F: B9 2E 00]
loc_2912:
    OR       CX, 08000h  ; [F6152: 81 C9 00 80]
    MOV      WORD PTR [00100h], CX  ; [F6156: 89 0E 00 01]
    MOV      WORD PTR [000F2h], 08004h  ; [F615A: C7 06 F2 00 04 80]
    MOV      AX, 00100h  ; [F6160: B8 00 01]
    CALL     lan_scb_exec_cmd  ; [F6163: E8 CD FF]
    CALL     lan_wait_tx_complete  ; [F6166: E8 B1 05]
    OR       AL, AL  ; [F6169: 0A C0]
    JNZ      loc_2934  ; [F616B: 75 07]
    MOV      WORD PTR [000F0h], 00000h  ; [F616D: C7 06 F0 00 00 00]
    RETN  ; [F6173: C3]

loc_2934:
    RETN  ; [F6174: C3]

; ----------------------------------------------------------------------------
; diag_test_handler_vector_table (ROM: 6175h, FB84:2935h)
; Selftest sub-handler funktionstabel for CALL [CS:BX+2935] (FB84:299D)
; ----------------------------------------------------------------------------
diag_test_handler_vector_table DW  029FCh  ; [2935h] Handler 0 (29FCh)
    DW  029FDh  ; [2937h] Handler 1 (29FDh)
    DW  029FCh  ; [2939h] Handler 2 (29FCh)
    DW  02A96h  ; [293Bh] Handler 3 (2A96h)
    DW  02A73h  ; [293Dh] Handler 4 (2A73h)
; ----------------------------------------------------------------------------
; lan_rx_poll_and_dispatch (ROM: 617Fh, FB84:293Fh)
; Poller 82586 modtagering med timeout og dispatcher LLC-rammer via diag_test_handler_vector_table
; ----------------------------------------------------------------------------
lan_rx_poll_and_dispatch:
    MOV      BYTE PTR [04B2Dh], 000FFh  ; [F617F: C6 06 2D 4B FF]
loc_2944:
    CALL     lan_rx_restart_if_idle  ; [F6184: E8 E8 02]
    OR       AL, AL  ; [F6187: 0A C0]
    JNZ      loc_2952  ; [F6189: 75 07]
    CALL     lan_rx_count_ready_frames  ; [F618B: E8 38 03]
    OR       CX, CX  ; [F618E: 0B C9]
    JNZ      loc_2967  ; [F6190: 75 15]
loc_2952:
    PUSH     ES  ; [F6192: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F6193: 2E A1 02 00]
    MOV      ES, AX  ; [F6197: 8E C0]
    MOV      AX, ES:WORD PTR [00135h]  ; [F6199: 26 A1 35 01]
    POP      ES  ; [F619D: 07]
    CMP      AX, WORD PTR [04B2Bh]  ; [F619E: 3B 06 2B 4B]
    JC       loc_2944  ; [F61A2: 72 E0]
    MOV      AL, 00001h  ; [F61A4: B0 01]
    RETN  ; [F61A6: C3]

loc_2967:
    PUSH     CX  ; [F61A7: 51]
    PUSH     BX  ; [F61A8: 53]
    TEST     WORD PTR [BX], 02000h  ; [F61A9: F7 07 00 20]
    JZ       loc_29af  ; [F61AD: 74 40]
    MOV      SI, WORD PTR 00006h[BX]  ; [F61AF: 8B 77 06]
    TEST     WORD PTR [SI], 08000h  ; [F61B2: F7 04 00 80]
    JNZ      loc_297a  ; [F61B6: 75 02]
    JMP SHORT     loc_29af  ; [F61B8: EB 35]

loc_297a:
    MOV      DI, WORD PTR 00004h[SI]  ; [F61BA: 8B 7C 04]
    MOV      AX, WORD PTR 00006h[SI]  ; [F61BD: 8B 44 06]
    MOV      CL, 0000Ch  ; [F61C0: B1 0C]
    SHL      AX, CL  ; [F61C2: D3 E0]
    MOV      ES, AX  ; [F61C4: 8E C0]
    CMP      BYTE PTR [04B2Dh], 00000h  ; [F61C6: 80 3E 2D 4B 00]
    JZ       loc_29a6  ; [F61CB: 74 19]
    MOV      AL, BYTE PTR [04B35h]  ; [F61CD: A0 35 4B]
    CMP      ES:BYTE PTR 00003h[DI], AL  ; [F61D0: 26 38 45 03]
    JNZ      loc_29a6  ; [F61D4: 75 10]
loc_2996:
    PUSH     BX  ; [F61D6: 53]
    MOV      BL, AL  ; [F61D7: 8A D8]
    XOR      BH, BH  ; [F61D9: 32 FF]
    SHL      BX, 00001h  ; [F61DB: D1 E3]
    CALL     CS:WORD PTR 02935h[BX]  ; [F61DD: 2E FF 97 35 29]
    POP      BX  ; [F61E2: 5B]
    JMP      NEAR PTR loc_29af  ; [F61E3: E9 09 00]

loc_29a6:
    CMP      ES:BYTE PTR 00003h[DI], 00003h  ; [F61E6: 26 80 7D 03 03]
    MOV      AL, 00003h  ; [F61EB: B0 03]
    JZ       loc_2996  ; [F61ED: 74 E7]
loc_29af:
    POP      BX  ; [F61EF: 5B]
    POP      CX  ; [F61F0: 59]
    MOV      WORD PTR [BX], 00000h  ; [F61F1: C7 07 00 00]
    MOV      BX, WORD PTR 00004h[BX]  ; [F61F5: 8B 5F 04]
    LOOP     loc_2967  ; [F61F8: E2 AD]
    CMP      BYTE PTR [04B2Dh], 000FFh  ; [F61FA: 80 3E 2D 4B FF]
    JZ       loc_2944  ; [F61FF: 74 83]
    XOR      AL, AL  ; [F6201: 32 C0]
    RETN  ; [F6203: C3]

; ----------------------------------------------------------------------------
; lan_save_server_mac (ROM: 6204h, FB84:29C4h)
; Gemmer 6-byte boot-server MAC-adresse fra modtaget ramme ([BX+0Eh]) til 3600:4B4Ah
; ----------------------------------------------------------------------------
lan_save_server_mac:
    PUSH     ES  ; [F6204: 06]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6205: 60]
    MOV      AX, 03600h  ; [F6206: B8 00 36]
    MOV      ES, AX  ; [F6209: 8E C0]
    MOV      DI, 04B4Ah  ; [F620B: BF 4A 4B]
    MOV      SI, BX  ; [F620E: 8B F3]
    ADD      SI, 0000Eh  ; [F6210: 83 C6 0E]
    MOV      CX, 00006h  ; [F6213: B9 06 00]
    REP MOVSB  ; [F6216: F3 A4]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6218: 61]
    POP      ES  ; [F6219: 07]
    RETN  ; [F621A: C3]

; ----------------------------------------------------------------------------
; lan_compare_server_mac (ROM: 621Bh, FB84:29DBh)
; Sammenligner 6-byte afsender-MAC i modtaget ramme ([BX+0Eh]) mod gemt server-MAC ved 3600:4B4Ah
; ----------------------------------------------------------------------------
lan_compare_server_mac:
    PUSH     DI  ; [F621B: 57]
    PUSH     SI  ; [F621C: 56]
    MOV      SI, 04B4Ah  ; [F621D: BE 4A 4B]
    MOV      DI, BX  ; [F6220: 8B FB]
    ADD      DI, 0000Eh  ; [F6222: 83 C7 0E]
    MOV      CX, 00006h  ; [F6225: B9 06 00]
loc_29e8:
    MOV      AL, BYTE PTR [DI]  ; [F6228: 8A 05]
    CMP      BYTE PTR [SI], AL  ; [F622A: 38 04]
    JNZ      loc_29f7  ; [F622C: 75 09]
    INC      DI  ; [F622E: 47]
    INC      SI  ; [F622F: 46]
    LOOP     loc_29e8  ; [F6230: E2 F6]
    XOR      AL, AL  ; [F6232: 32 C0]
    POP      SI  ; [F6234: 5E]
    POP      DI  ; [F6235: 5F]
    RETN  ; [F6236: C3]

loc_29f7:
    MOV      AL, 00001h  ; [F6237: B0 01]
    POP      SI  ; [F6239: 5E]
    POP      DI  ; [F623A: 5F]
    RETN  ; [F623B: C3]

; ----------------------------------------------------------------------------
; lan_llc_handler_nop (ROM: 623Ch, FB84:29FCh)
; Tom LLC-rammehandler (RETN) for pakketype 0 og 2
; ----------------------------------------------------------------------------
lan_llc_handler_nop:
    RETN  ; [F623C: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_connect_ack (ROM: 623Dh, FB84:29FDh)
; Behandler boot-server svar/forbindelsesramme, gemmer server-MAC og sender LLC-bekraeftelse
; ----------------------------------------------------------------------------
lan_llc_handle_connect_ack:
    MOV      AL, BYTE PTR [04B36h]  ; [F623D: A0 36 4B]
    CMP      ES:BYTE PTR 00008h[DI], AL  ; [F6240: 26 38 45 08]
    JNZ      loc_2a55  ; [F6244: 75 4F]
    MOV      AL, ES:BYTE PTR 00011h[DI]  ; [F6246: 26 8A 45 11]
    MOV      BYTE PTR [04B38h], AL  ; [F624A: A2 38 4B]
    MOV      AL, ES:BYTE PTR 00012h[DI]  ; [F624D: 26 8A 45 12]
    MOV      BYTE PTR [04B78h], AL  ; [F6251: A2 78 4B]
    PUSH     DI  ; [F6254: 57]
    MOV      SI, DI  ; [F6255: 8B F7]
    ADD      SI, 00009h  ; [F6257: 83 C6 09]
    MOV      CX, 00008h  ; [F625A: B9 08 00]
    MOV      DI, 04B39h  ; [F625D: BF 39 4B]
    PUSH     ES  ; [F6260: 06]
    MOV      AX, 03600h  ; [F6261: B8 00 36]
    MOV      ES, AX  ; [F6264: 8E C0]
    POP      DS  ; [F6266: 1F]
    REP MOVSB  ; [F6267: F3 A4]
    PUSH     DS  ; [F6269: 1E]
    POP      ES  ; [F626A: 07]
    MOV      AX, 03600h  ; [F626B: B8 00 36]
    MOV      DS, AX  ; [F626E: 8E D8]
    POP      DI  ; [F6270: 5F]
    MOV      AL, ES:BYTE PTR 00004h[DI]  ; [F6271: 26 8A 45 04]
    MOV      BYTE PTR [04B42h], AL  ; [F6275: A2 42 4B]
    MOV      BP, SP  ; [F6278: 8B EC]
    MOV      BX, WORD PTR 00002h[BP]  ; [F627A: 8B 5E 02]
    CALL     lan_save_server_mac  ; [F627D: E8 84 FF]
    MOV      BYTE PTR [04B45h], 00000h  ; [F6280: C6 06 45 4B 00]
    MOV      BYTE PTR [04B44h], 00000h  ; [F6285: C6 06 44 4B 00]
    CALL     lan_send_llc_connect_ack  ; [F628A: E8 A6 05]
    XOR      AL, AL  ; [F628D: 32 C0]
    MOV      BYTE PTR [04B2Dh], 00000h  ; [F628F: C6 06 2D 4B 00]
    RETN  ; [F6294: C3]

loc_2a55:
    MOV      AL, BYTE PTR [04B37h]  ; [F6295: A0 37 4B]
    CMP      ES:BYTE PTR 00008h[DI], AL  ; [F6298: 26 38 45 08]
    JZ       loc_2a61  ; [F629C: 74 03]
    MOV      AL, 00001h  ; [F629E: B0 01]
    RETN  ; [F62A0: C3]

loc_2a61:
    MOV      AX, 03000h  ; [F62A1: B8 00 30]
    CALL     set_cursor_pos  ; [F62A4: E8 12 D8]
    MOV      AX, 03436h  ; [F62A7: B8 36 34]
    MOV      CX, 0FFFFh  ; [F62AA: B9 FF FF]
    CALL     print_string_es_ax  ; [F62AD: E8 3C D9]
    MOV      AL, 00002h  ; [F62B0: B0 02]
    RETN  ; [F62B2: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_ack (ROM: 62B3h, FB84:2A73h)
; Validerer server-MAC og sekvensnummer i modtaget LLC ACK-ramme
; ----------------------------------------------------------------------------
lan_llc_handle_ack:
    MOV      BP, SP  ; [F62B3: 8B EC]
    MOV      BX, WORD PTR 00002h[BP]  ; [F62B5: 8B 5E 02]
    CALL     lan_compare_server_mac  ; [F62B8: E8 60 FF]
    OR       AL, AL  ; [F62BB: 0A C0]
    JNZ      loc_2a8d  ; [F62BD: 75 0E]
    MOV      AL, BYTE PTR [04B44h]  ; [F62BF: A0 44 4B]
    CMP      AL, ES:BYTE PTR 00004h[DI]  ; [F62C2: 26 3A 45 04]
    JNZ      loc_2a8d  ; [F62C6: 75 05]
    XOR      AL, AL  ; [F62C8: 32 C0]
    JMP      NEAR PTR loc_2a90  ; [F62CA: E9 03 00]

loc_2a8d:
    MOV      AL, 00001h  ; [F62CD: B0 01]
    RETN  ; [F62CF: C3]

loc_2a90:
    MOV      BYTE PTR [04B2Dh], 00000h  ; [F62D0: C6 06 2D 4B 00]
    RETN  ; [F62D5: C3]

; ----------------------------------------------------------------------------
; lan_llc_handle_data_frame (ROM: 62D6h, FB84:2A96h)
; Validerer server-MAC og LLC-header (08/08/03) i dataramme, gemmer ES:DI og sender ACK
; ----------------------------------------------------------------------------
lan_llc_handle_data_frame:
    MOV      BP, SP  ; [F62D6: 8B EC]
    MOV      BX, WORD PTR 00002h[BP]  ; [F62D8: 8B 5E 02]
    CALL     lan_compare_server_mac  ; [F62DB: E8 3D FF]
    OR       AL, AL  ; [F62DE: 0A C0]
    JNZ      loc_2afc  ; [F62E0: 75 5A]
    CMP      ES:BYTE PTR 00001h[DI], 00008h  ; [F62E2: 26 80 7D 01 08]
    JNZ      loc_2af5  ; [F62E7: 75 4C]
    CMP      ES:BYTE PTR [DI], 00008h  ; [F62E9: 26 80 3D 08]
    JNZ      loc_2af5  ; [F62ED: 75 46]
    CMP      ES:BYTE PTR 00002h[DI], 00003h  ; [F62EF: 26 80 7D 02 03]
    JNZ      loc_2af5  ; [F62F4: 75 3F]
    MOV      AL, ES:BYTE PTR 00004h[DI]  ; [F62F6: 26 8A 45 04]
    CMP      BYTE PTR [04B45h], AL  ; [F62FA: 38 06 45 4B]
    JNZ      loc_2af5  ; [F62FE: 75 35]
    MOV      AL, BYTE PTR [04B94h]  ; [F6300: A0 94 4B]
    CMP      AL, ES:BYTE PTR 0000Bh[DI]  ; [F6303: 26 3A 45 0B]
    JNZ      loc_2ace  ; [F6307: 75 05]
    MOV      BYTE PTR [04B95h], 000FFh  ; [F6309: C6 06 95 4B FF]
loc_2ace:
    INC      BYTE PTR [04B45h]  ; [F630E: FE 06 45 4B]
    AND      BYTE PTR [04B45h], 00001h  ; [F6312: 80 26 45 4B 01]
    CMP      ES:BYTE PTR 0000Bh[DI], 0004Dh  ; [F6317: 26 80 7D 0B 4D]
    JZ       loc_2af5  ; [F631C: 74 17]
    MOV      BYTE PTR [04B2Dh], 00000h  ; [F631E: C6 06 2D 4B 00]
    MOV      WORD PTR [04B25h], ES  ; [F6323: 8C 06 25 4B]
    MOV      WORD PTR [04B27h], DI  ; [F6327: 89 3E 27 4B]
    PUSH     ES  ; [F632B: 06]
    PUSH     DI  ; [F632C: 57]
    CALL     lan_send_llc_data_ack  ; [F632D: E8 39 05]
    POP      DI  ; [F6330: 5F]
    POP      ES  ; [F6331: 07]
    XOR      AL, AL  ; [F6332: 32 C0]
    RETN  ; [F6334: C3]

loc_2af5:
    PUSH     ES  ; [F6335: 06]
    PUSH     DI  ; [F6336: 57]
    CALL     lan_send_llc_data_ack  ; [F6337: E8 2F 05]
    POP      DI  ; [F633A: 5F]
    POP      ES  ; [F633B: 07]
loc_2afc:
    MOV      AL, 00001h  ; [F633C: B0 01]
    RETN  ; [F633E: C3]

; ----------------------------------------------------------------------------
; lan_init_82586_tx_cb (ROM: 633Fh, FB84:2AFFh)
; Initialiserer 82586 ISCP, Command Block og CONFIGURE/IA/MC-deskriptorer i segment 3600h
; ----------------------------------------------------------------------------
lan_init_82586_tx_cb:
    MOV      WORD PTR [000F0h], 00000h  ; [F633F: C7 06 F0 00 00 00]
    MOV      WORD PTR [000F2h], 00000h  ; [F6345: C7 06 F2 00 00 00]
    MOV      WORD PTR [000F4h], 00000h  ; [F634B: C7 06 F4 00 00 00]
    MOV      AX, 00100h  ; [F6351: B8 00 01]
    MOV      WORD PTR [000F6h], AX  ; [F6354: A3 F6 00]
    MOV      WORD PTR [000FEh], 00000h  ; [F6357: C7 06 FE 00 00 00]
    MOV      WORD PTR [00100h], 08000h  ; [F635D: C7 06 00 01 00 80]
    MOV      WORD PTR [00102h], 00000h  ; [F6363: C7 06 02 01 00 00]
    MOV      DI, 04AEAh  ; [F6369: BF EA 4A]
    MOV      WORD PTR [DI], 00000h  ; [F636C: C7 05 00 00]
    MOV      WORD PTR 00002h[DI], 00002h  ; [F6370: C7 45 02 02 00]
    MOV      WORD PTR 00004h[DI], 04AF4h  ; [F6375: C7 45 04 F4 4A]
    MOV      WORD PTR 00006h[DI], 00804h  ; [F637A: C7 45 06 04 08]
    MOV      WORD PTR 00008h[DI], 06600h  ; [F637F: C7 45 08 00 66]
    MOV      WORD PTR 0000Ah[DI], 00000h  ; [F6384: C7 45 0A 00 00]
    MOV      AX, 00001h  ; [F6389: B8 01 00]
    MOV      WORD PTR 0000Ch[DI], AX  ; [F638C: 89 45 0C]
    MOV      AX, 04B00h  ; [F638F: B8 00 4B]
    MOV      WORD PTR 0000Eh[DI], AX  ; [F6392: 89 45 0E]
    MOV      WORD PTR 00016h[DI], 00000h  ; [F6395: C7 45 16 00 00]
    MOV      AX, 00003h  ; [F639A: B8 03 00]
    MOV      WORD PTR 00018h[DI], AX  ; [F639D: 89 45 18]
    MOV      WORD PTR 0001Ah[DI], 04B0Eh  ; [F63A0: C7 45 1A 0E 4B]
    MOV      WORD PTR 0001Ch[DI], 00006h  ; [F63A5: C7 45 1C 06 00]
    MOV      WORD PTR 0001Eh[DI], 00003h  ; [F63AA: C7 45 1E 03 00]
    MOV      WORD PTR 00020h[DI], 00000h  ; [F63AF: C7 45 20 00 00]
    MOV      WORD PTR 00022h[DI], 00000h  ; [F63B4: C7 45 22 00 00]
    MOV      WORD PTR 00024h[DI], 00000h  ; [F63B9: C7 45 24 00 00]
    MOV      WORD PTR 00026h[DI], 08002h  ; [F63BE: C7 45 26 02 80]
    MOV      WORD PTR 00028h[DI], 04AF4h  ; [F63C3: C7 45 28 F4 4A]
    MOV      WORD PTR 0002Ah[DI], 00804h  ; [F63C8: C7 45 2A 04 08]
    MOV      WORD PTR 0002Ch[DI], 02600h  ; [F63CD: C7 45 2C 00 26]
    MOV      WORD PTR [000E0h], 00000h  ; [F63D2: C7 06 E0 00 00 00]
    MOV      WORD PTR [000E2h], 00000h  ; [F63D8: C7 06 E2 00 00 00]
    MOV      WORD PTR [000E4h], 04AEAh  ; [F63DE: C7 06 E4 00 EA 4A]
    MOV      WORD PTR [000E6h], 0056Ah  ; [F63E4: C7 06 E6 00 6A 05]
    MOV      WORD PTR [000E8h], 00000h  ; [F63EA: C7 06 E8 00 00 00]
    MOV      WORD PTR [000EAh], 00000h  ; [F63F0: C7 06 EA 00 00 00]
    MOV      WORD PTR [000ECh], 00000h  ; [F63F6: C7 06 EC 00 00 00]
    MOV      WORD PTR [000EEh], 00000h  ; [F63FC: C7 06 EE 00 00 00]
; ----------------------------------------------------------------------------
; lan_init_rx_ring_16 (ROM: 6402h, FB84:2BC2h)
; Opbygger ringbuffer med 16 Receive Frame Descriptors (056Ah) og 16 RBDs (06CAh)
; ----------------------------------------------------------------------------
lan_init_rx_ring_16:
    MOV      CX, 00010h  ; [F6402: B9 10 00]
    MOV      BX, 00000h  ; [F6405: BB 00 00]
    MOV      DI, 0056Ah  ; [F6408: BF 6A 05]
    MOV      SI, 006CAh  ; [F640B: BE CA 06]
loc_2bce:
    MOV      WORD PTR [DI], 00000h  ; [F640E: C7 05 00 00]
    MOV      WORD PTR 00002h[DI], 00000h  ; [F6412: C7 45 02 00 00]
    MOV      AX, DI  ; [F6417: 8B C7]
    ADD      AX, WORD PTR 00016h  ; [F6419: 05 16 00]
    MOV      WORD PTR 00004h[DI], AX  ; [F641C: 89 45 04]
    MOV      WORD PTR 00006h[DI], 0FFFFh  ; [F641F: C7 45 06 FF FF]
    MOV      WORD PTR 00014h[DI], 00000h  ; [F6424: C7 45 14 00 00]
    ADD      DI, 00016h  ; [F6429: 83 C7 16]
    LOOP     loc_2bce  ; [F642C: E2 E0]
    SUB      DI, 00016h  ; [F642E: 83 EF 16]
    MOV      WORD PTR 00004h[DI], 00000h  ; [F6431: C7 45 04 00 00]
    MOV      WORD PTR 00002h[DI], 0C000h  ; [F6436: C7 45 02 00 C0]
    MOV      DI, 0056Ah  ; [F643B: BF 6A 05]
    MOV      WORD PTR 00006h[DI], 006CAh  ; [F643E: C7 45 06 CA 06]
    MOV      CX, 00010h  ; [F6443: B9 10 00]
    MOV      DI, 006CAh  ; [F6446: BF CA 06]
loc_2c09:
    MOV      WORD PTR [DI], 00000h  ; [F6449: C7 05 00 00]
    MOV      AX, DI  ; [F644D: 8B C7]
    ADD      AX, WORD PTR 0000Ah  ; [F644F: 05 0A 00]
    MOV      WORD PTR 00002h[DI], AX  ; [F6452: 89 45 02]
    MOV      AX, 00438h  ; [F6455: B8 38 04]
    MOV      WORD PTR 00008h[DI], AX  ; [F6458: 89 45 08]
    ADD      DI, 0000Ah  ; [F645B: 83 C7 0A]
    LOOP     loc_2c09  ; [F645E: E2 E9]
    SUB      DI, 0000Ah  ; [F6460: 83 EF 0A]
    MOV      WORD PTR 00002h[DI], 00000h  ; [F6463: C7 45 02 00 00]
    ADD      AX, 08000h  ; [F6468: 05 00 80]
    MOV      WORD PTR 00008h[DI], AX  ; [F646B: 89 45 08]
    RETN  ; [F646E: C3]

; ----------------------------------------------------------------------------
; lan_rx_restart_if_idle (ROM: 646Fh, FB84:2C2Fh)
; Genopbygger og starter 82586 Receive Unit hvis RU er stoppet uden ventende rammer
; ----------------------------------------------------------------------------
lan_rx_restart_if_idle:
    CMP      BYTE PTR [04B20h], 00000h  ; [F646F: 80 3E 20 4B 00]
    JZ       loc_2c82  ; [F6474: 74 4C]
    CMP      WORD PTR [04B1Eh], 00000h  ; [F6476: 83 3E 1E 4B 00]
    JNZ      loc_2c82  ; [F647B: 75 45]
    PUSHF  ; [F647D: 9C]
    CLI  ; [F647E: FA]
    MOV      WORD PTR [000E0h], 00000h  ; [F647F: C7 06 E0 00 00 00]
    MOV      WORD PTR [000E2h], 00000h  ; [F6485: C7 06 E2 00 00 00]
    CALL     lan_init_rx_ring_16  ; [F648B: E8 74 FF]
    MOV      BX, 0076Ah  ; [F648E: BB 6A 07]
    MOV      CX, 00010h  ; [F6491: B9 10 00]
    MOV      DI, 006CAh  ; [F6494: BF CA 06]
loc_2c57:
    PUSH     CX  ; [F6497: 51]
    CALL     lan_seg_off_to_24bit  ; [F6498: E8 8D 01]
    POP      CX  ; [F649B: 59]
    ADD      DI, 0000Ah  ; [F649C: 83 C7 0A]
    ADD      BX, 00438h  ; [F649F: 81 C3 38 04]
    LOOP     loc_2c57  ; [F64A3: E2 F2]
    MOV      SI, WORD PTR [04B21h]  ; [F64A5: 8B 36 21 4B]
    MOV      WORD PTR [000E6h], SI  ; [F64A9: 89 36 E6 00]
    MOV      WORD PTR [04B1Eh], SI  ; [F64AD: 89 36 1E 4B]
    MOV      BYTE PTR [04B92h], 00000h  ; [F64B1: C6 06 92 4B 00]
    MOV      BYTE PTR [04B20h], 00000h  ; [F64B6: C6 06 20 4B 00]
    POPF  ; [F64BB: 9D]
    MOV      AX, 00010h  ; [F64BC: B8 10 00]
    CALL     lan_scb_exec_cmd  ; [F64BF: E8 71 FC]
loc_2c82:
    CALL     lan_wait_rx_ready  ; [F64C2: E8 78 02]
    RETN  ; [F64C5: C3]

; ----------------------------------------------------------------------------
; lan_rx_count_ready_frames (ROM: 64C6h, FB84:2C86h)
; Taeller faerdige modtagne rammer i RFD-ringen (bit 15 C-flag sat)
; ----------------------------------------------------------------------------
lan_rx_count_ready_frames:
    PUSHF  ; [F64C6: 9C]
    CLI  ; [F64C7: FA]
    XOR      CX, CX  ; [F64C8: 33 C9]
    MOV      BX, WORD PTR [04B1Eh]  ; [F64CA: 8B 1E 1E 4B]
    MOV      SI, BX  ; [F64CE: 8B F3]
loc_2c90:
    TEST     WORD PTR [SI], 08000h  ; [F64D0: F7 04 00 80]
    JZ       loc_2cae  ; [F64D4: 74 18]
    CMP      BYTE PTR [04B92h], 00000h  ; [F64D6: 80 3E 92 4B 00]
    JLE      loc_2cae  ; [F64DB: 7E 11]
    DEC      BYTE PTR [04B92h]  ; [F64DD: FE 0E 92 4B]
    INC      CX  ; [F64E1: 41]
    TEST     WORD PTR 00002h[SI], 08000h  ; [F64E2: F7 44 02 00 80]
    MOV      SI, WORD PTR 00004h[SI]  ; [F64E7: 8B 74 04]
    JNZ      loc_2cae  ; [F64EA: 75 02]
    JMP SHORT     loc_2c90  ; [F64EC: EB E2]

loc_2cae:
    MOV      WORD PTR [04B1Eh], SI  ; [F64EE: 89 36 1E 4B]
    POPF  ; [F64F2: 9D]
    RETN  ; [F64F3: C3]

; ----------------------------------------------------------------------------
; lan_setup_82586_full (ROM: 64F4h, FB84:2CB4h)
; Opsaetter 82586 TX/RX 24-bit bufferadresser, ISCP/SCB, IA-adresse og starter 82586
; ----------------------------------------------------------------------------
lan_setup_82586_full:
    MOV      BX, 00108h  ; [F64F4: BB 08 01]
    MOV      DI, 00100h  ; [F64F7: BF 00 01]
    CALL     lan_seg_off_to_24bit  ; [F64FA: E8 2B 01]
    MOV      BX, 0076Ah  ; [F64FD: BB 6A 07]
    MOV      CX, 00010h  ; [F6500: B9 10 00]
    MOV      DI, 006CAh  ; [F6503: BF CA 06]
loc_2cc6:
    PUSH     CX  ; [F6506: 51]
    CALL     lan_seg_off_to_24bit  ; [F6507: E8 1E 01]
    POP      CX  ; [F650A: 59]
    ADD      DI, 0000Ah  ; [F650B: 83 C7 0A]
    ADD      BX, 00438h  ; [F650E: 81 C3 38 04]
    LOOP     loc_2cc6  ; [F6512: E2 F2]
    MOV      AX, 03000h  ; [F6514: B8 00 30]
    MOV      ES, AX  ; [F6517: 8E C0]
    MOV      DI, 0FFF6h  ; [F6519: BF F6 FF]
    MOV      ES:WORD PTR [DI], 00000h  ; [F651C: 26 C7 05 00 00]
    MOV      AX, 03000h  ; [F6521: B8 00 30]
    MOV      BX, 0FFE0h  ; [F6524: BB E0 FF]
    MOV      CL, 00004h  ; [F6527: B1 04]
    ROL      AX, CL  ; [F6529: D3 C0]
    MOV      CH, AL  ; [F652B: 8A E8]
    AND      AL, 000F0h  ; [F652D: 24 F0]
    ADD      AX, BX  ; [F652F: 03 C3]
    ADC      CH, 00000h  ; [F6531: 80 D5 00]
    AND      CH, 0000Fh  ; [F6534: 80 E5 0F]
    XCHG     CH, CL  ; [F6537: 86 E9]
    XOR      CH, CH  ; [F6539: 32 ED]
    MOV      ES:WORD PTR 00006h[DI], AX  ; [F653B: 26 89 45 06]
    MOV      ES:WORD PTR 00008h[DI], CX  ; [F653F: 26 89 4D 08]
    PUSH     DS  ; [F6543: 1E]
    MOV      AX, 0F000h  ; [F6544: B8 00 F0]
    MOV      DS, AX  ; [F6547: 8E D8]
    MOV      AX, 03600h  ; [F6549: B8 00 36]
    MOV      ES, AX  ; [F654C: 8E C0]
    MOV      DI, 04B18h  ; [F654E: BF 18 4B]
    MOV      SI, 06000h  ; [F6551: BE 00 60]
    MOV      CX, 00004h  ; [F6554: B9 04 00]
    MOV      AX, DS  ; [F6557: 8C D8]
    POP      DS  ; [F6559: 1F]
    MOV      ES, AX  ; [F655A: 8E C0]
    MOV      DI, 06000h  ; [F655C: BF 00 60]
    MOV      ES:WORD PTR [DI], 00001h  ; [F655F: 26 C7 05 01 00]
    MOV      AX, 000E0h  ; [F6564: B8 E0 00]
    MOV      ES:WORD PTR 00002h[DI], AX  ; [F6567: 26 89 45 02]
    MOV      AX, DS  ; [F656B: 8C D8]
    MOV      CL, 00004h  ; [F656D: B1 04]
    SHL      AX, CL  ; [F656F: D3 E0]
    MOV      ES:WORD PTR 00004h[DI], AX  ; [F6571: 26 89 45 04]
    MOV      AX, DS  ; [F6575: 8C D8]
    MOV      CL, 0000Ch  ; [F6577: B1 0C]
    SHR      AX, CL  ; [F6579: D3 E8]
    MOV      ES:WORD PTR 00006h[DI], AX  ; [F657B: 26 89 45 06]
    MOV      AX, 03000h  ; [F657F: B8 00 30]
    MOV      ES, AX  ; [F6582: 8E C0]
    MOV      DI, 0FFE0h  ; [F6584: BF E0 FF]
    MOV      ES:WORD PTR [DI], 00001h  ; [F6587: 26 C7 05 01 00]
    MOV      AX, 000E0h  ; [F658C: B8 E0 00]
    MOV      ES:WORD PTR 00002h[DI], AX  ; [F658F: 26 89 45 02]
    MOV      AX, DS  ; [F6593: 8C D8]
    MOV      CL, 00004h  ; [F6595: B1 04]
    SHL      AX, CL  ; [F6597: D3 E0]
    MOV      ES:WORD PTR 00004h[DI], AX  ; [F6599: 26 89 45 04]
    MOV      AX, DS  ; [F659D: 8C D8]
    MOV      CL, 0000Ch  ; [F659F: B1 0C]
    SHR      AX, CL  ; [F65A1: D3 E8]
    MOV      ES:WORD PTR 00006h[DI], AX  ; [F65A3: 26 89 45 06]
    CLI  ; [F65A7: FA]
    XOR      AX, AX  ; [F65A8: 33 C0]
    MOV      ES, AX  ; [F65AA: 8E C0]
    MOV      AX, 02E30h  ; [F65AC: B8 30 2E]
    MOV      DI, 00094h  ; [F65AF: BF 94 00]
    STOSW  ; [F65B2: AB]
    MOV      AX, CS  ; [F65B3: 8C C8]
    STOSW  ; [F65B5: AB]
    MOV      DX, 00002h  ; [F65B6: BA 02 00]
    MOV      AL, 000CFh  ; [F65B9: B0 CF]
    OUT      DX, AL  ; [F65BB: EE]
    STI  ; [F65BC: FB]
    MOV      AX, DS  ; [F65BD: 8C D8]
    MOV      ES, AX  ; [F65BF: 8E C0]
    MOV      DX, 00100h  ; [F65C1: BA 00 01]
    IN       AL, DX  ; [F65C4: EC]
    CALL     lan_wait_tx_complete  ; [F65C5: E8 52 01]
    MOV      WORD PTR [000E0h], 00000h  ; [F65C8: C7 06 E0 00 00 00]
    MOV      AX, DS  ; [F65CE: 8C D8]
    MOV      ES, AX  ; [F65D0: 8E C0]
    MOV      DI, 04AFAh  ; [F65D2: BF FA 4A]
    CALL     lan_compute_mac_from_nvram  ; [F65D5: E8 6D 00]
    MOV      AX, 00100h  ; [F65D8: B8 00 01]
    CALL     lan_scb_exec_cmd  ; [F65DB: E8 55 FB]
    CALL     lan_wait_tx_complete  ; [F65DE: E8 39 01]
    MOV      SI, 04AEAh  ; [F65E1: BE EA 4A]
    CMP      WORD PTR [SI], 0A000h  ; [F65E4: 81 3C 00 A0]
    JZ       loc_2dad  ; [F65E8: 74 03]
    JMP      NEAR PTR loc_2dd6  ; [F65EA: E9 29 00]

loc_2dad:
    MOV      SI, 04B00h  ; [F65ED: BE 00 4B]
    CMP      WORD PTR [SI], 0A000h  ; [F65F0: 81 3C 00 A0]
    JZ       loc_2db9  ; [F65F4: 74 03]
    JMP      NEAR PTR loc_2dd6  ; [F65F6: E9 1D 00]

loc_2db9:
    CLI  ; [F65F9: FA]
    XOR      AX, AX  ; [F65FA: 33 C0]
    MOV      ES, AX  ; [F65FC: 8E C0]
    MOV      AX, 02E68h  ; [F65FE: B8 68 2E]
    MOV      DI, 00094h  ; [F6601: BF 94 00]
    STOSW  ; [F6604: AB]
    MOV      AX, CS  ; [F6605: 8C C8]
    STOSW  ; [F6607: AB]
    MOV      AX, DS  ; [F6608: 8C D8]
    MOV      ES, AX  ; [F660A: 8E C0]
    STI  ; [F660C: FB]
    MOV      WORD PTR [000E4h], 000F0h  ; [F660D: C7 06 E4 00 F0 00]
    XOR      AL, AL  ; [F6613: 32 C0]
    RETN  ; [F6615: C3]

loc_2dd6:
    MOV      AX, 03000h  ; [F6616: B8 00 30]
    CALL     set_cursor_pos  ; [F6619: E8 9D D4]
    MOV      AX, 034D4h  ; [F661C: B8 D4 34]
    MOV      CX, 0FFFFh  ; [F661F: B9 FF FF]
    CALL     print_string_es_ax  ; [F6622: E8 C7 D5]
    MOV      AL, 00001h  ; [F6625: B0 01]
    RETN  ; [F6627: C3]

; ----------------------------------------------------------------------------
; lan_seg_off_to_24bit (ROM: 6628h, FB84:2DE8h)
; Konverterer DS:BX til 24-bit fysisk 82586-adresse og gemmer i [DI+04h..+07h]
; ----------------------------------------------------------------------------
lan_seg_off_to_24bit:
    MOV      AX, DS  ; [F6628: 8C D8]
    MOV      CL, 00004h  ; [F662A: B1 04]
    ROL      AX, CL  ; [F662C: D3 C0]
    MOV      CH, AL  ; [F662E: 8A E8]
    AND      AL, 000F0h  ; [F6630: 24 F0]
    ADD      AX, BX  ; [F6632: 03 C3]
    ADC      CH, 00000h  ; [F6634: 80 D5 00]
    AND      CH, 0000Fh  ; [F6637: 80 E5 0F]
    XCHG     CH, CL  ; [F663A: 86 E9]
    XOR      CH, CH  ; [F663C: 32 ED]
    MOV      WORD PTR 00004h[DI], AX  ; [F663E: 89 45 04]
    MOV      WORD PTR 00006h[DI], CX  ; [F6641: 89 4D 06]
    RETN  ; [F6644: C3]

; ----------------------------------------------------------------------------
; lan_compute_mac_from_nvram (ROM: 6645h, FB84:2E05h)
; Beregner 6-byte lokal Ethernet MAC-adresse ud fra NVRAM-vaerdier i 4B2Eh og 4B97h
; ----------------------------------------------------------------------------
lan_compute_mac_from_nvram:
    MOV      SI, 04B2Eh  ; [F6645: BE 2E 4B]
    MOV      AX, WORD PTR 00004h[SI]  ; [F6648: 8B 44 04]
    MOV      DX, WORD PTR [SI]  ; [F664B: 8B 14]
    SHL      DX, 00001h  ; [F664D: D1 E2]
    CLC  ; [F664F: F8]
    RCL      AX, 00001h  ; [F6650: D1 D0]
    JNC      loc_2e15  ; [F6652: 73 01]
    INC      DX  ; [F6654: 42]
loc_2e15:
    MOV      SI, 04B97h  ; [F6655: BE 97 4B]
    ADD      AX, WORD PTR [SI]  ; [F6658: 03 04]
    MOV      WORD PTR [DI], AX  ; [F665A: 89 05]
    ADC      DX, WORD PTR 00002h[SI]  ; [F665C: 13 54 02]
    MOV      WORD PTR 00002h[DI], DX  ; [F665F: 89 55 02]
    MOV      AX, 00000h  ; [F6662: B8 00 00]
    ADC      AX, WORD PTR 00004h[SI]  ; [F6665: 13 44 04]
    MOV      WORD PTR 00004h[DI], AX  ; [F6668: 89 45 04]
    MOV      AX, DS  ; [F666B: 8C D8]
    MOV      ES, AX  ; [F666D: 8E C0]
    RETN  ; [F666F: C3]

isr_lan_rx_frame:
    CLI  ; [F6670: FA]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6671: 60]
    PUSH     DS  ; [F6672: 1E]
    MOV      AX, 03600h  ; [F6673: B8 00 36]
    MOV      DS, AX  ; [F6676: 8E D8]
    CMP      BYTE PTR [04B91h], 00002h  ; [F6678: 80 3E 91 4B 02]
    JZ       loc_2e48  ; [F667D: 74 09]
    MOV      AX, 00770h  ; [F667F: B8 70 07]
loc_2e42:
    AND      AX, WORD PTR [000E2h]  ; [F6682: 23 06 E2 00]
    JNZ      loc_2e42  ; [F6686: 75 FA]
loc_2e48:
    MOV      AX, WORD PTR [000E0h]  ; [F6688: A1 E0 00]
    AND      AX, 0F000h  ; [F668B: 25 00 F0]
    MOV      WORD PTR [000E2h], AX  ; [F668E: A3 E2 00]
    MOV      BYTE PTR [04B91h], 00001h  ; [F6691: C6 06 91 4B 01]
    MOV      DX, 00100h  ; [F6696: BA 00 01]
    IN       AL, DX  ; [F6699: EC]
    MOV      AL, 00020h  ; [F669A: B0 20]
    OUT      00000h, AL  ; [F669C: E6 00]
    MOV      DX, 0FF22h  ; [F669E: BA 22 FF]
    MOV      AX, 08000h  ; [F66A1: B8 00 80]
    OUT      DX, AX  ; [F66A4: EF]
    POP      DS  ; [F66A5: 1F]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F66A6: 61]
    IRET  ; [F66A7: CF]

isr_lan_tx_done:
    CLI  ; [F66A8: FA]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F66A9: 60]
    PUSH     DS  ; [F66AA: 1E]
    MOV      AX, 03600h  ; [F66AB: B8 00 36]
    MOV      DS, AX  ; [F66AE: 8E D8]
loc_2e70:
    CMP      WORD PTR [000E2h], 00000h  ; [F66B0: 83 3E E2 00 00]
    JNZ      loc_2e70  ; [F66B5: 75 F9]
    MOV      AX, WORD PTR [000E0h]  ; [F66B7: A1 E0 00]
    MOV      WORD PTR [04B75h], AX  ; [F66BA: A3 75 4B]
    AND      AX, 0F000h  ; [F66BD: 25 00 F0]
    MOV      WORD PTR [000E2h], AX  ; [F66C0: A3 E2 00]
    TEST     WORD PTR [04B75h], 0A000h  ; [F66C3: F7 06 75 4B 00 A0]
    JZ       loc_2e90  ; [F66C9: 74 05]
    MOV      BYTE PTR [04B91h], 00001h  ; [F66CB: C6 06 91 4B 01]
loc_2e90:
    TEST     WORD PTR [04B75h], 05000h  ; [F66D0: F7 06 75 4B 00 50]
    JNZ      loc_2ea1  ; [F66D6: 75 09]
    OR       WORD PTR [000E2h], WORD PTR 00000h  ; [F66D8: 81 0E E2 00 00 00]
    JMP      NEAR PTR loc_2ec8  ; [F66DE: E9 27 00]

loc_2ea1:
    INC      BYTE PTR [04B92h]  ; [F66E1: FE 06 92 4B]
    MOV      BYTE PTR [04B49h], 000FFh  ; [F66E5: C6 06 49 4B FF]
    TEST     WORD PTR [04B75h], 01000h  ; [F66EA: F7 06 75 4B 00 10]
    JNZ      loc_2ebb  ; [F66F0: 75 09]
    OR       WORD PTR [000E2h], WORD PTR 00000h  ; [F66F2: 81 0E E2 00 00 00]
    JMP      NEAR PTR loc_2ec8  ; [F66F8: E9 0D 00]

loc_2ebb:
    OR       WORD PTR [000E2h], WORD PTR 00000h  ; [F66FB: 81 0E E2 00 00 00]
    MOV      BYTE PTR [04B20h], 000FFh  ; [F6701: C6 06 20 4B FF]
    JMP SHORT     loc_2ec8  ; [F6706: EB 00]

loc_2ec8:
    MOV      DX, 00100h  ; [F6708: BA 00 01]
    IN       AL, DX  ; [F670B: EC]
    MOV      AL, 00020h  ; [F670C: B0 20]
    OUT      00000h, AL  ; [F670E: E6 00]
    MOV      DX, 0FF22h  ; [F6710: BA 22 FF]
    MOV      AX, 08000h  ; [F6713: B8 00 80]
    OUT      DX, AX  ; [F6716: EF]
    POP      DS  ; [F6717: 1F]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6718: 61]
    IRET  ; [F6719: CF]

; ----------------------------------------------------------------------------
; lan_wait_tx_complete (ROM: 671Ah, FB84:2EDAh)
; Poller med timeout til isr_lan_tx_done saetter TX-faerdig flag (var_lan_frame_error_count=1)
; ----------------------------------------------------------------------------
lan_wait_tx_complete:
    MOV      WORD PTR [04B29h], 00FFFh  ; [F671A: C7 06 29 4B FF 0F]
loc_2ee0:
    CLI  ; [F6720: FA]
    CMP      BYTE PTR [04B91h], 00001h  ; [F6721: 80 3E 91 4B 01]
    JZ       loc_2ef1  ; [F6726: 74 09]
    STI  ; [F6728: FB]
    DEC      WORD PTR [04B29h]  ; [F6729: FF 0E 29 4B]
    JZ       loc_2efa  ; [F672D: 74 0B]
    JMP SHORT     loc_2ee0  ; [F672F: EB EF]

loc_2ef1:
    XOR      AL, AL  ; [F6731: 32 C0]
    MOV      BYTE PTR [04B91h], 00000h  ; [F6733: C6 06 91 4B 00]
    STI  ; [F6738: FB]
    RETN  ; [F6739: C3]

loc_2efa:
    MOV      AL, 00001h  ; [F673A: B0 01]
    RETN  ; [F673C: C3]

; ----------------------------------------------------------------------------
; lan_wait_rx_ready (ROM: 673Dh, FB84:2EFDh)
; Poller med timeout til mindst een modtaget ramme er klar (var_lan_activity_flag >= 1)
; ----------------------------------------------------------------------------
lan_wait_rx_ready:
    MOV      WORD PTR [04B29h], 00FFFh  ; [F673D: C7 06 29 4B FF 0F]
loc_2f03:
    CLI  ; [F6743: FA]
    CMP      BYTE PTR [04B92h], 00001h  ; [F6744: 80 3E 92 4B 01]
    JGE      loc_2f14  ; [F6749: 7D 09]
    STI  ; [F674B: FB]
    DEC      WORD PTR [04B29h]  ; [F674C: FF 0E 29 4B]
    JZ       loc_2f18  ; [F6750: 74 06]
    JMP SHORT     loc_2f03  ; [F6752: EB EF]

loc_2f14:
    XOR      AL, AL  ; [F6754: 32 C0]
    STI  ; [F6756: FB]
    RETN  ; [F6757: C3]

loc_2f18:
    MOV      AL, 00001h  ; [F6758: B0 01]
    RETN  ; [F675A: C3]

; ----------------------------------------------------------------------------
; lan_load_nvram_params (ROM: 675Bh, FB84:2F1Bh)
; Indlaeser netvaerksparametre (station/server/MAC-felter) fra NVRAM til 3600:4Bxx
; ----------------------------------------------------------------------------
lan_load_nvram_params:
    XOR      AH, AH  ; [F675B: 32 E4]
    MOV      AL, 0001Dh  ; [F675D: B0 1D]
    CALL     nvram_read_byte_al  ; [F675F: E8 98 0C]
    MOV      BYTE PTR [04B37h], AL  ; [F6762: A2 37 4B]
    MOV      AL, 0001Eh  ; [F6765: B0 1E]
    XOR      AH, AH  ; [F6767: 32 E4]
    CALL     nvram_read_byte_al  ; [F6769: E8 8E 0C]
    MOV      BYTE PTR [04B36h], AL  ; [F676C: A2 36 4B]
    MOV      CX, 00006h  ; [F676F: B9 06 00]
    XOR      AH, AH  ; [F6772: 32 E4]
    MOV      AL, 00001h  ; [F6774: B0 01]
    MOV      SI, 04B2Eh  ; [F6776: BE 2E 4B]
loc_2f39:
    PUSH     CX  ; [F6779: 51]
    PUSH     AX  ; [F677A: 50]
    PUSH     SI  ; [F677B: 56]
    CALL     nvram_read_byte_al  ; [F677C: E8 7B 0C]
    POP      SI  ; [F677F: 5E]
    MOV      BYTE PTR [SI], AL  ; [F6780: 88 04]
    POP      AX  ; [F6782: 58]
    POP      CX  ; [F6783: 59]
    INC      AL  ; [F6784: FE C0]
    INC      SI  ; [F6786: 46]
    LOOP     loc_2f39  ; [F6787: E2 F0]
    MOV      AL, 0001Fh  ; [F6789: B0 1F]
    CALL     nvram_read_byte_al  ; [F678B: E8 6C 0C]
    MOV      BYTE PTR [04B41h], AL  ; [F678E: A2 41 4B]
    PUSH     DS  ; [F6791: 1E]
    PUSH     ES  ; [F6792: 06]
    MOV      AX, 03600h  ; [F6793: B8 00 36]
    MOV      ES, AX  ; [F6796: 8E C0]
    MOV      SI, 03347h  ; [F6798: BE 47 33]
    MOV      DI, 04B51h  ; [F679B: BF 51 4B]
    MOV      AX, CS:WORD PTR [00000h]  ; [F679E: 2E A1 00 00]
    MOV      DS, AX  ; [F67A2: 8E D8]
    MOV      CX, 00024h  ; [F67A4: B9 24 00]
    REP MOVSB  ; [F67A7: F3 A4]
    POP      ES  ; [F67A9: 07]
    POP      DS  ; [F67AA: 1F]
    MOV      AH, 00001h  ; [F67AB: B4 01]
    MOV      AL, 0000Bh  ; [F67AD: B0 0B]
    CALL     nvram_read_byte_al  ; [F67AF: E8 48 0C]
    OR       AL, AL  ; [F67B2: 0A C0]
    JZ       loc_2f90  ; [F67B4: 74 1A]
    MOV      CX, 00008h  ; [F67B6: B9 08 00]
    MOV      AH, 00001h  ; [F67B9: B4 01]
    MOV      AL, 0000Bh  ; [F67BB: B0 0B]
    MOV      DI, 04B52h  ; [F67BD: BF 52 4B]
loc_2f80:
    PUSH     AX  ; [F67C0: 50]
    PUSH     CX  ; [F67C1: 51]
    PUSH     DI  ; [F67C2: 57]
    CALL     nvram_read_byte_al  ; [F67C3: E8 34 0C]
    POP      DI  ; [F67C6: 5F]
    POP      CX  ; [F67C7: 59]
    MOV      BYTE PTR [DI], AL  ; [F67C8: 88 05]
    POP      AX  ; [F67CA: 58]
    INC      DI  ; [F67CB: 47]
    INC      AL  ; [F67CC: FE C0]
    LOOP     loc_2f80  ; [F67CE: E2 F0]
loc_2f90:
    RETN  ; [F67D0: C3]

; ----------------------------------------------------------------------------
; lan_send_broadcast_hello (ROM: 67D1h, FB84:2F91h)
; Sender IEEE 802.2 LLC (08/08/03) broadcast-forespoergsel paa netvaerket
; ----------------------------------------------------------------------------
lan_send_broadcast_hello:
    MOV      SI, 0053Ch  ; [F67D1: BE 3C 05]
    MOV      AL, BYTE PTR [04B46h]  ; [F67D4: A0 46 4B]
    CMP      AL, 000FEh  ; [F67D7: 3C FE]
    JZ       loc_2f9f  ; [F67D9: 74 04]
    INC      BYTE PTR [04B46h]  ; [F67DB: FE 06 46 4B]
loc_2f9f:
    MOV      SI, 0053Ch  ; [F67DF: BE 3C 05]
    MOV      BYTE PTR [SI], 00008h  ; [F67E2: C6 04 08]
    MOV      BYTE PTR 00001h[SI], 00008h  ; [F67E5: C6 44 01 08]
    MOV      BYTE PTR 00002h[SI], 00003h  ; [F67E9: C6 44 02 03]
    MOV      AH, 00000h  ; [F67ED: B4 00]
    MOV      BYTE PTR 00003h[SI], AH  ; [F67EF: 88 64 03]
    MOV      BYTE PTR 00004h[SI], 00000h  ; [F67F2: C6 44 04 00]
    MOV      BYTE PTR 00005h[SI], AL  ; [F67F6: 88 44 05]
    MOV      WORD PTR 00006h[SI], 0FFFFh  ; [F67F9: C7 44 06 FF FF]
    MOV      AL, BYTE PTR [04B37h]  ; [F67FE: A0 37 4B]
    MOV      BYTE PTR 00008h[SI], AL  ; [F6801: 88 44 08]
    MOV      BX, 0053Ch  ; [F6804: BB 3C 05]
    MOV      DI, 00100h  ; [F6807: BF 00 01]
    CALL     lan_seg_off_to_24bit  ; [F680A: E8 1B FE]
    CMP      BYTE PTR [04B9Dh], 000FFh  ; [F680D: 80 3E 9D 4B FF]
    JZ       loc_2fd9  ; [F6812: 74 05]
    MOV      SI, 04B83h  ; [F6814: BE 83 4B]
    JMP SHORT     loc_2fdc  ; [F6817: EB 03]

loc_2fd9:
    MOV      SI, 04B4Ah  ; [F6819: BE 4A 4B]
loc_2fdc:
    PUSH     DS  ; [F681C: 1E]
    POP      ES  ; [F681D: 07]
    MOV      DI, 000F8h  ; [F681E: BF F8 00]
    MOV      CX, 00003h  ; [F6821: B9 03 00]
    REP MOVSW  ; [F6824: F3 A5]
    MOV      WORD PTR [00100h], 0802Eh  ; [F6826: C7 06 00 01 2E 80]
    MOV      CX, 0002Eh  ; [F682C: B9 2E 00]
    CALL     lan_tx_send_frame  ; [F682F: E8 10 F9]
    RETN  ; [F6832: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_connect_ack (ROM: 6833h, FB84:2FF3h)
; Sender LLC type 02h bekraeftelsesramme til boot-serverens MAC-adresse
; ----------------------------------------------------------------------------
lan_send_llc_connect_ack:
    MOV      SI, 00108h  ; [F6833: BE 08 01]
    MOV      BYTE PTR [SI], 00008h  ; [F6836: C6 04 08]
    MOV      BYTE PTR 00001h[SI], 00008h  ; [F6839: C6 44 01 08]
    MOV      BYTE PTR 00002h[SI], 00003h  ; [F683D: C6 44 02 03]
    MOV      AL, 00002h  ; [F6841: B0 02]
    MOV      BYTE PTR 00003h[SI], AL  ; [F6843: 88 44 03]
    MOV      AL, BYTE PTR [04B43h]  ; [F6846: A0 43 4B]
    MOV      BYTE PTR 00004h[SI], AL  ; [F6849: 88 44 04]
    MOV      AL, ES:BYTE PTR 00004h[DI]  ; [F684C: 26 8A 45 04]
    MOV      BYTE PTR 00005h[SI], AL  ; [F6850: 88 44 05]
    MOV      BX, 00108h  ; [F6853: BB 08 01]
    MOV      DI, 00100h  ; [F6856: BF 00 01]
    CALL     lan_seg_off_to_24bit  ; [F6859: E8 CC FD]
    MOV      SI, 04B4Ah  ; [F685C: BE 4A 4B]
    CALL     lan_set_tx_dest_mac  ; [F685F: E8 C1 F8]
    MOV      CX, 00006h  ; [F6862: B9 06 00]
    CALL     lan_tx_send_frame  ; [F6865: E8 DA F8]
    RETN  ; [F6868: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_data_ack (ROM: 6869h, FB84:3029h)
; Sender LLC type 04h ACK-ramme med modtaget sekvensnummer til boot-serveren
; ----------------------------------------------------------------------------
lan_send_llc_data_ack:
    MOV      SI, 00108h  ; [F6869: BE 08 01]
    MOV      BYTE PTR [SI], 00008h  ; [F686C: C6 04 08]
    MOV      BYTE PTR 00001h[SI], 00008h  ; [F686F: C6 44 01 08]
    MOV      BYTE PTR 00002h[SI], 00003h  ; [F6873: C6 44 02 03]
    MOV      AL, 00004h  ; [F6877: B0 04]
    MOV      BYTE PTR 00003h[SI], AL  ; [F6879: 88 44 03]
    MOV      AL, ES:BYTE PTR 00004h[DI]  ; [F687C: 26 8A 45 04]
    MOV      BYTE PTR 00004h[SI], AL  ; [F6880: 88 44 04]
    MOV      AL, BYTE PTR [04B42h]  ; [F6883: A0 42 4B]
    MOV      BYTE PTR 00005h[SI], AL  ; [F6886: 88 44 05]
    MOV      BX, 00108h  ; [F6889: BB 08 01]
    MOV      DI, 00100h  ; [F688C: BF 00 01]
    CALL     lan_seg_off_to_24bit  ; [F688F: E8 96 FD]
    PUSH     ES  ; [F6892: 06]
    MOV      SI, 04B4Ah  ; [F6893: BE 4A 4B]
    CALL     lan_set_tx_dest_mac  ; [F6896: E8 8A F8]
    POP      ES  ; [F6899: 07]
    MOV      CX, 00006h  ; [F689A: B9 06 00]
    CALL     lan_tx_send_frame  ; [F689D: E8 A2 F8]
    RETN  ; [F68A0: C3]

; ----------------------------------------------------------------------------
; lan_send_llc_request (ROM: 68A1h, FB84:3061h)
; Sender LLC type 03h NDOS-forespoergselsramme (indhold i 3600:0108h) til serveren
; ----------------------------------------------------------------------------
lan_send_llc_request:
    PUSH     CX  ; [F68A1: 51]
    MOV      BX, 00108h  ; [F68A2: BB 08 01]
    MOV      BYTE PTR [BX], 00008h  ; [F68A5: C6 07 08]
    MOV      BYTE PTR 00001h[BX], 00008h  ; [F68A8: C6 47 01 08]
    MOV      BYTE PTR 00002h[BX], 00003h  ; [F68AC: C6 47 02 03]
    MOV      BYTE PTR 00003h[BX], 00003h  ; [F68B0: C6 47 03 03]
    MOV      AL, BYTE PTR [04B44h]  ; [F68B4: A0 44 4B]
    MOV      BYTE PTR 00004h[BX], AL  ; [F68B7: 88 47 04]
    MOV      AL, BYTE PTR [04B42h]  ; [F68BA: A0 42 4B]
    MOV      BYTE PTR 00005h[BX], AL  ; [F68BD: 88 47 05]
    MOV      BX, 00108h  ; [F68C0: BB 08 01]
    MOV      DI, 00100h  ; [F68C3: BF 00 01]
    CALL     lan_seg_off_to_24bit  ; [F68C6: E8 5F FD]
    PUSH     ES  ; [F68C9: 06]
    MOV      SI, 04B4Ah  ; [F68CA: BE 4A 4B]
    CALL     lan_set_tx_dest_mac  ; [F68CD: E8 53 F8]
    POP      ES  ; [F68D0: 07]
    POP      CX  ; [F68D1: 59]
    CALL     lan_tx_send_frame  ; [F68D2: E8 6D F8]
    RETN  ; [F68D5: C3]

; ----------------------------------------------------------------------------
; lan_ndos_transact (ROM: 68D6h, FB84:3096h)
; Genstarter 82586 RU, sender NDOS-forespoergsel og venter paa svarramme med genudsendelser
; ----------------------------------------------------------------------------
lan_ndos_transact:
    PUSH     CX  ; [F68D6: 51]
    PUSHF  ; [F68D7: 9C]
    CLI  ; [F68D8: FA]
    MOV      WORD PTR [000E0h], 00000h  ; [F68D9: C7 06 E0 00 00 00]
    MOV      WORD PTR [000E2h], 00000h  ; [F68DF: C7 06 E2 00 00 00]
    CALL     lan_init_rx_ring_16  ; [F68E5: E8 1A FB]
    MOV      BX, 0076Ah  ; [F68E8: BB 6A 07]
    MOV      CX, 00010h  ; [F68EB: B9 10 00]
    MOV      DI, 006CAh  ; [F68EE: BF CA 06]
loc_30b1:
    PUSH     CX  ; [F68F1: 51]
    CALL     lan_seg_off_to_24bit  ; [F68F2: E8 33 FD]
    POP      CX  ; [F68F5: 59]
    ADD      DI, 0000Ah  ; [F68F6: 83 C7 0A]
    ADD      BX, 00438h  ; [F68F9: 81 C3 38 04]
    LOOP     loc_30b1  ; [F68FD: E2 F2]
    MOV      SI, WORD PTR [04B21h]  ; [F68FF: 8B 36 21 4B]
    MOV      WORD PTR [000E6h], SI  ; [F6903: 89 36 E6 00]
    MOV      WORD PTR [04B1Eh], SI  ; [F6907: 89 36 1E 4B]
    MOV      BYTE PTR [04B92h], 00000h  ; [F690B: C6 06 92 4B 00]
    MOV      BYTE PTR [04B20h], 00000h  ; [F6910: C6 06 20 4B 00]
    POPF  ; [F6915: 9D]
    MOV      AX, 00010h  ; [F6916: B8 10 00]
    CALL     lan_scb_exec_cmd  ; [F6919: E8 17 F8]
    POP      CX  ; [F691C: 59]
    MOV      BYTE PTR [04B95h], 00000h  ; [F691D: C6 06 95 4B 00]
    MOV      BYTE PTR [04B77h], 00005h  ; [F6922: C6 06 77 4B 05]
    MOV      BYTE PTR [04B95h], 00000h  ; [F6927: C6 06 95 4B 00]
loc_30ec:
    CMP      BYTE PTR [04B77h], 00000h  ; [F692C: 80 3E 77 4B 00]
    JNZ      loc_30f6  ; [F6931: 75 03]
    JMP      NEAR PTR loc_317a  ; [F6933: E9 84 00]

loc_30f6:
    DEC      BYTE PTR [04B77h]  ; [F6936: FE 0E 77 4B]
    PUSH     CX  ; [F693A: 51]
    CALL     lan_send_llc_request  ; [F693B: E8 63 FF]
    MOV      AL, 00004h  ; [F693E: B0 04]
    MOV      BYTE PTR [04B35h], AL  ; [F6940: A2 35 4B]
    PUSH     ES  ; [F6943: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F6944: 2E A1 02 00]
    MOV      ES, AX  ; [F6948: 8E C0]
    MOV      AX, ES:WORD PTR [00135h]  ; [F694A: 26 A1 35 01]
    POP      ES  ; [F694E: 07]
    MOV      WORD PTR [04B2Bh], 00014h  ; [F694F: C7 06 2B 4B 14 00]
    ADD      WORD PTR [04B2Bh], AX  ; [F6955: 01 06 2B 4B]
    CALL     lan_rx_poll_and_dispatch  ; [F6959: E8 23 F8]
    POP      CX  ; [F695C: 59]
    CMP      BYTE PTR [04B95h], 000FFh  ; [F695D: 80 3E 95 4B FF]
    JZ       loc_3128  ; [F6962: 74 04]
    OR       AL, AL  ; [F6964: 0A C0]
    JNZ      loc_30ec  ; [F6966: 75 C4]
loc_3128:
    INC      BYTE PTR [04B44h]  ; [F6968: FE 06 44 4B]
    AND      BYTE PTR [04B44h], 00001h  ; [F696C: 80 26 44 4B 01]
    CMP      BYTE PTR [04B95h], 000FFh  ; [F6971: 80 3E 95 4B FF]
    JZ       loc_315a  ; [F6976: 74 22]
    MOV      AL, 00003h  ; [F6978: B0 03]
    MOV      BYTE PTR [04B35h], AL  ; [F697A: A2 35 4B]
    PUSH     ES  ; [F697D: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F697E: 2E A1 02 00]
    MOV      ES, AX  ; [F6982: 8E C0]
    MOV      AX, ES:WORD PTR [00135h]  ; [F6984: 26 A1 35 01]
    POP      ES  ; [F6988: 07]
    MOV      WORD PTR [04B2Bh], 003E8h  ; [F6989: C7 06 2B 4B E8 03]
    ADD      WORD PTR [04B2Bh], AX  ; [F698F: 01 06 2B 4B]
    CALL     lan_rx_poll_and_dispatch  ; [F6993: E8 E9 F7]
    OR       AL, AL  ; [F6996: 0A C0]
    JNZ      loc_3168  ; [F6998: 75 0E]
loc_315a:
    CALL     lan_send_server_discovery  ; [F699A: E8 2F 00]
    MOV      ES, WORD PTR [04B25h]  ; [F699D: 8E 06 25 4B]
    MOV      DI, WORD PTR [04B27h]  ; [F69A1: 8B 3E 27 4B]
    XOR      AL, AL  ; [F69A5: 32 C0]
    RETN  ; [F69A7: C3]

loc_3168:
    MOV      AX, 03000h  ; [F69A8: B8 00 30]
    CALL     set_cursor_pos  ; [F69AB: E8 0B D1]
    MOV      AX, 03487h  ; [F69AE: B8 87 34]
    MOV      CX, 0FFFFh  ; [F69B1: B9 FF FF]
    CALL     print_string_es_ax  ; [F69B4: E8 35 D2]
    MOV      AL, 00001h  ; [F69B7: B0 01]
    RETN  ; [F69B9: C3]

loc_317a:
    MOV      AX, 03000h  ; [F69BA: B8 00 30]
    CALL     set_cursor_pos  ; [F69BD: E8 F9 D0]
    MOV      AX, 0340Eh  ; [F69C0: B8 0E 34]
    MOV      CX, 0FFFFh  ; [F69C3: B9 FF FF]
    CALL     print_string_es_ax  ; [F69C6: E8 23 D2]
    MOV      AL, 00001h  ; [F69C9: B0 01]
    RETN  ; [F69CB: C3]

; ----------------------------------------------------------------------------
; lan_send_server_discovery (ROM: 69CCh, FB84:318Ch)
; Sender broadcast hello + NDOS 4Dh server-discovery hvis timer0-timeout (1000 ticks) er naaet
; ----------------------------------------------------------------------------
lan_send_server_discovery:
    PUSH     ES  ; [F69CC: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F69CD: 2E A1 02 00]
    MOV      ES, AX  ; [F69D1: 8E C0]
    CMP      ES:WORD PTR [00135h], 003E8h  ; [F69D3: 26 81 3E 35 01 E8 03]
    POP      ES  ; [F69DA: 07]
    JGE      loc_319e  ; [F69DB: 7D 01]
    RETN  ; [F69DD: C3]

loc_319e:
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F69DE: 60]
    CALL     lan_send_broadcast_hello  ; [F69DF: E8 EF FD]
    CALL     ndos_build_discover_req  ; [F69E2: E8 7E 00]
    CALL     lan_send_llc_request  ; [F69E5: E8 B9 FE]
    MOV      BYTE PTR [04B35h], 00004h  ; [F69E8: C6 06 35 4B 04]
    PUSH     ES  ; [F69ED: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F69EE: 2E A1 02 00]
    MOV      ES, AX  ; [F69F2: 8E C0]
    MOV      AX, ES:WORD PTR [00135h]  ; [F69F4: 26 A1 35 01]
    POP      ES  ; [F69F8: 07]
    MOV      WORD PTR [04B2Bh], 00014h  ; [F69F9: C7 06 2B 4B 14 00]
    ADD      WORD PTR [04B2Bh], AX  ; [F69FF: 01 06 2B 4B]
    CALL     lan_rx_poll_and_dispatch  ; [F6A03: E8 79 F7]
    OR       AL, AL  ; [F6A06: 0A C0]
    JNZ      loc_31d3  ; [F6A08: 75 09]
    INC      BYTE PTR [04B44h]  ; [F6A0A: FE 06 44 4B]
    AND      BYTE PTR [04B44h], 00001h  ; [F6A0E: 80 26 44 4B 01]
loc_31d3:
    PUSH     ES  ; [F6A13: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F6A14: 2E A1 02 00]
    MOV      ES, AX  ; [F6A18: 8E C0]
    MOV      ES:WORD PTR [00135h], 00000h  ; [F6A1A: 26 C7 06 35 01 00 00]
    POP      ES  ; [F6A21: 07]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6A22: 61]
    RETN  ; [F6A23: C3]

; ----------------------------------------------------------------------------
; ndos_parse_os_load_header (ROM: 6A24h, FB84:31E4h)
; Udtraekker OS-loadsegment og indgangsadresse fra modtaget CP/M-86 header (offset +33h)
; ----------------------------------------------------------------------------
ndos_parse_os_load_header:
    PUSH     SI  ; [F6A24: 56]
    PUSH     BX  ; [F6A25: 53]
    MOV      SI, DI  ; [F6A26: 8B F7]
    ADD      SI, 00033h  ; [F6A28: 83 C6 33]
    CMP      ES:BYTE PTR [SI], 00001h  ; [F6A2B: 26 80 3C 01]
    JNZ      loc_321f  ; [F6A2F: 75 2E]
    MOV      BX, ES:WORD PTR 00001h[SI]  ; [F6A31: 26 8B 5C 01]
    MOV      AX, ES:WORD PTR 00003h[SI]  ; [F6A35: 26 8B 44 03]
    ADD      BX, AX  ; [F6A39: 03 D8]
    MOV      WORD PTR [04B7Bh], AX  ; [F6A3B: A3 7B 4B]
    MOV      WORD PTR [04B79h], 00000h  ; [F6A3E: C7 06 79 4B 00 00]
    SUB      AX, WORD PTR 00008h  ; [F6A44: 2D 08 00]
    MOV      WORD PTR [04B7Fh], AX  ; [F6A47: A3 7F 4B]
    MOV      WORD PTR [04B81h], 00000h  ; [F6A4A: C7 06 81 4B 00 00]
    MOV      AX, ES:WORD PTR 0000Ch[SI]  ; [F6A50: 26 8B 44 0C]
    CMP      AX, BX  ; [F6A54: 3B C3]
    JNZ      loc_321f  ; [F6A56: 75 07]
    MOV      WORD PTR [04B7Dh], AX  ; [F6A58: A3 7D 4B]
    CLC  ; [F6A5B: F8]
    POP      BX  ; [F6A5C: 5B]
    POP      SI  ; [F6A5D: 5E]
    RETN  ; [F6A5E: C3]

loc_321f:
    STC  ; [F6A5F: F9]
    POP      BX  ; [F6A60: 5B]
    POP      SI  ; [F6A61: 5E]
    RETN  ; [F6A62: C3]

; ----------------------------------------------------------------------------
; ndos_build_discover_req (ROM: 6A63h, FB84:3223h)
; Bygger NDOS funktion 4Dh forespoergselspakke (server-discovery) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_discover_req:
    MOV      BX, 00108h  ; [F6A63: BB 08 01]
    MOV      BYTE PTR 00006h[BX], 00006h  ; [F6A66: C6 47 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6A6A: A0 36 4B]
    XOR      AH, AH  ; [F6A6D: 32 E4]
    MOV      WORD PTR 00007h[BX], AX  ; [F6A6F: 89 47 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6A72: A0 37 4B]
    MOV      AH, 000FFh  ; [F6A75: B4 FF]
    MOV      WORD PTR 00009h[BX], AX  ; [F6A77: 89 47 09]
    MOV      BYTE PTR 0000Bh[BX], 0004Dh  ; [F6A7A: C6 47 0B 4D]
    MOV      WORD PTR 0000Ch[BX], 00000h  ; [F6A7E: C7 47 0C 00 00]
    MOV      BYTE PTR 0000Eh[BX], 00000h  ; [F6A83: C6 47 0E 00]
    MOV      CX, 00010h  ; [F6A87: B9 10 00]
    RETN  ; [F6A8A: C3]

; ----------------------------------------------------------------------------
; ndos_build_logon_req (ROM: 6A8Bh, FB84:324Bh)
; Bygger CP/NET NDOS funktion 40h LOGON-pakke (20 bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_logon_req:
    MOV      BYTE PTR [04B94h], 00040h  ; [F6A8B: C6 06 94 4B 40]
    MOV      BX, 00108h  ; [F6A90: BB 08 01]
    MOV      BYTE PTR 00006h[BX], 00006h  ; [F6A93: C6 47 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6A97: A0 36 4B]
    XOR      AH, AH  ; [F6A9A: 32 E4]
    MOV      WORD PTR 00007h[BX], AX  ; [F6A9C: 89 47 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6A9F: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6AA2: 8A 26 96 4B]
    MOV      WORD PTR 00009h[BX], AX  ; [F6AA6: 89 47 09]
    MOV      BYTE PTR 0000Bh[BX], 00040h  ; [F6AA9: C6 47 0B 40]
    MOV      WORD PTR 0000Ch[BX], 00014h  ; [F6AAD: C7 47 0C 14 00]
    MOV      DI, 00116h  ; [F6AB2: BF 16 01]
    MOV      SI, 04B39h  ; [F6AB5: BE 39 4B]
    PUSH     DS  ; [F6AB8: 1E]
    POP      ES  ; [F6AB9: 07]
    MOV      CX, 00008h  ; [F6ABA: B9 08 00]
    REP MOVSB  ; [F6ABD: F3 A4]
    MOV      AL, BYTE PTR [04B37h]  ; [F6ABF: A0 37 4B]
    MOV      BYTE PTR [DI], AL  ; [F6AC2: 88 05]
    INC      DI  ; [F6AC4: 47]
    MOV      WORD PTR [DI], 00000h  ; [F6AC5: C7 05 00 00]
    INC      DI  ; [F6AC9: 47]
    MOV      SI, 04B89h  ; [F6ACA: BE 89 4B]
    MOV      CX, 00008h  ; [F6ACD: B9 08 00]
    REP MOVSB  ; [F6AD0: F3 A4]
    XOR      AL, AL  ; [F6AD2: 32 C0]
    MOV      BYTE PTR [DI], AL  ; [F6AD4: 88 05]
    INC      DI  ; [F6AD6: 47]
    MOV      AL, 00002h  ; [F6AD7: B0 02]
    MOV      BYTE PTR [DI], AL  ; [F6AD9: 88 05]
    MOV      AL, 000FFh  ; [F6ADB: B0 FF]
    INC      DI  ; [F6ADD: 47]
    MOV      BYTE PTR [DI], AL  ; [F6ADE: 88 05]
    MOV      CX, 00023h  ; [F6AE0: B9 23 00]
    RETN  ; [F6AE3: C3]

; ----------------------------------------------------------------------------
; ndos_build_logoff_req (ROM: 6AE4h, FB84:32A4h)
; Bygger CP/NET NDOS funktion 41h LOGOFF-pakke (9 bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_logoff_req:
    MOV      BYTE PTR [04B94h], 00041h  ; [F6AE4: C6 06 94 4B 41]
    MOV      BX, 00108h  ; [F6AE9: BB 08 01]
    MOV      BYTE PTR 00006h[BX], 00006h  ; [F6AEC: C6 47 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6AF0: A0 36 4B]
    XOR      AH, AH  ; [F6AF3: 32 E4]
    MOV      WORD PTR 00007h[BX], AX  ; [F6AF5: 89 47 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6AF8: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6AFB: 8A 26 96 4B]
    MOV      WORD PTR 00009h[BX], AX  ; [F6AFF: 89 47 09]
    MOV      BYTE PTR 0000Bh[BX], 00041h  ; [F6B02: C6 47 0B 41]
    MOV      WORD PTR 0000Ch[BX], 00009h  ; [F6B06: C7 47 0C 09 00]
    MOV      DI, 00116h  ; [F6B0B: BF 16 01]
    MOV      SI, 04B39h  ; [F6B0E: BE 39 4B]
    PUSH     DS  ; [F6B11: 1E]
    POP      ES  ; [F6B12: 07]
    MOV      CX, 00008h  ; [F6B13: B9 08 00]
    REP MOVSB  ; [F6B16: F3 A4]
    MOV      AL, BYTE PTR [04B37h]  ; [F6B18: A0 37 4B]
    MOV      BYTE PTR [DI], AL  ; [F6B1B: 88 05]
    INC      DI  ; [F6B1D: 47]
    MOV      WORD PTR [DI], 00000h  ; [F6B1E: C7 05 00 00]
    MOV      CX, 00018h  ; [F6B22: B9 18 00]
    RETN  ; [F6B25: C3]

; ----------------------------------------------------------------------------
; ndos_build_multisector_req (ROM: 6B26h, FB84:32E6h)
; Bygger CP/NET NDOS funktion 2Ch Set Multi-Sector Count (8 sektorer = 1 KB) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_multisector_req:
    MOV      BYTE PTR [04B94h], 0002Ch  ; [F6B26: C6 06 94 4B 2C]
    MOV      DI, 00108h  ; [F6B2B: BF 08 01]
    MOV      BYTE PTR 00006h[DI], 00006h  ; [F6B2E: C6 45 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6B32: A0 36 4B]
    XOR      AH, AH  ; [F6B35: 32 E4]
    MOV      WORD PTR 00007h[DI], AX  ; [F6B37: 89 45 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6B3A: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6B3D: 8A 26 96 4B]
    MOV      WORD PTR 00009h[DI], AX  ; [F6B41: 89 45 09]
    MOV      BYTE PTR 0000Bh[DI], 0002Ch  ; [F6B44: C6 45 0B 2C]
    MOV      WORD PTR 0000Ch[DI], 00001h  ; [F6B48: C7 45 0C 01 00]
    MOV      BYTE PTR 0000Eh[DI], 00008h  ; [F6B4D: C6 45 0E 08]
    INC      DI  ; [F6B51: 47]
    MOV      BYTE PTR 0000Eh[DI], 00008h  ; [F6B52: C6 45 0E 08]
    MOV      CX, 00010h  ; [F6B56: B9 10 00]
    RETN  ; [F6B59: C3]

; ----------------------------------------------------------------------------
; ndos_build_bufsize_req (ROM: 6B5Ah, FB84:331Ah)
; Bygger CP/NET NDOS funktion 4Bh Set Buffer Size (042Eh bytes) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_bufsize_req:
    MOV      BYTE PTR [04B94h], 0004Bh  ; [F6B5A: C6 06 94 4B 4B]
    MOV      DI, 00108h  ; [F6B5F: BF 08 01]
    MOV      BYTE PTR 00006h[DI], 00006h  ; [F6B62: C6 45 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6B66: A0 36 4B]
    XOR      AH, AH  ; [F6B69: 32 E4]
    MOV      WORD PTR 00007h[DI], AX  ; [F6B6B: 89 45 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6B6E: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6B71: 8A 26 96 4B]
    MOV      WORD PTR 00009h[DI], AX  ; [F6B75: 89 45 09]
    MOV      BYTE PTR 0000Bh[DI], 0004Bh  ; [F6B78: C6 45 0B 4B]
    MOV      WORD PTR 0000Ch[DI], 00001h  ; [F6B7C: C7 45 0C 01 00]
    MOV      WORD PTR 0000Eh[DI], 0042Eh  ; [F6B81: C7 45 0E 2E 04]
    MOV      CX, 00010h  ; [F6B86: B9 10 00]
    RETN  ; [F6B89: C3]

; ----------------------------------------------------------------------------
; ndos_build_open_file_req (ROM: 6B8Ah, FB84:334Ah)
; Bygger CP/NET NDOS funktion 0Fh Open File pakke (36-byte FCB fra 4B51h) i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_open_file_req:
    MOV      BYTE PTR [04B94h], 0000Fh  ; [F6B8A: C6 06 94 4B 0F]
    MOV      DI, 00108h  ; [F6B8F: BF 08 01]
    MOV      BYTE PTR 00006h[DI], 00006h  ; [F6B92: C6 45 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6B96: A0 36 4B]
    XOR      AH, AH  ; [F6B99: 32 E4]
    MOV      WORD PTR 00007h[DI], AX  ; [F6B9B: 89 45 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6B9E: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6BA1: 8A 26 96 4B]
    MOV      WORD PTR 00009h[DI], AX  ; [F6BA5: 89 45 09]
    MOV      BYTE PTR 0000Bh[DI], 0000Fh  ; [F6BA8: C6 45 0B 0F]
    MOV      WORD PTR 0000Ch[DI], 0002Ch  ; [F6BAC: C7 45 0C 2C 00]
    MOV      BYTE PTR 0000Eh[DI], 00000h  ; [F6BB1: C6 45 0E 00]
    ADD      DI, 0000Fh  ; [F6BB5: 83 C7 0F]
    MOV      SI, 04B51h  ; [F6BB8: BE 51 4B]
    OR       BYTE PTR 00006h[SI], 00080h  ; [F6BBB: 80 4C 06 80]
    MOV      AL, BYTE PTR [04B38h]  ; [F6BBF: A0 38 4B]
    CMP      BYTE PTR [04B78h], 00000h  ; [F6BC2: 80 3E 78 4B 00]
    JZ       loc_338c  ; [F6BC7: 74 03]
    MOV      AL, BYTE PTR [04B78h]  ; [F6BC9: A0 78 4B]
loc_338c:
    INC      AL  ; [F6BCC: FE C0]
    MOV      BYTE PTR [SI], AL  ; [F6BCE: 88 04]
    PUSH     DS  ; [F6BD0: 1E]
    POP      ES  ; [F6BD1: 07]
    MOV      CX, 00024h  ; [F6BD2: B9 24 00]
    REP MOVSB  ; [F6BD5: F3 A4]
    MOV      SI, 04B89h  ; [F6BD7: BE 89 4B]
    MOV      CX, 00008h  ; [F6BDA: B9 08 00]
    REP MOVSB  ; [F6BDD: F3 A4]
    MOV      CX, 0003Bh  ; [F6BDF: B9 3B 00]
    RETN  ; [F6BE2: C3]

; ----------------------------------------------------------------------------
; ndos_build_read_seq_req (ROM: 6BE3h, FB84:33A3h)
; Bygger CP/NET NDOS funktion 14h Read Sequential pakke i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_read_seq_req:
    MOV      BYTE PTR [04B94h], 00014h  ; [F6BE3: C6 06 94 4B 14]
    MOV      DI, 00108h  ; [F6BE8: BF 08 01]
    MOV      BYTE PTR 00006h[DI], 00006h  ; [F6BEB: C6 45 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6BEF: A0 36 4B]
    XOR      AH, AH  ; [F6BF2: 32 E4]
    MOV      WORD PTR 00007h[DI], AX  ; [F6BF4: 89 45 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6BF7: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6BFA: 8A 26 96 4B]
    MOV      WORD PTR 00009h[DI], AX  ; [F6BFE: 89 45 09]
    MOV      BYTE PTR 0000Bh[DI], 00014h  ; [F6C01: C6 45 0B 14]
    MOV      WORD PTR 0000Ch[DI], 00024h  ; [F6C05: C7 45 0C 24 00]
    MOV      BYTE PTR 0000Eh[DI], 00000h  ; [F6C0A: C6 45 0E 00]
    ADD      DI, 0000Fh  ; [F6C0E: 83 C7 0F]
    PUSH     DS  ; [F6C11: 1E]
    POP      ES  ; [F6C12: 07]
    MOV      SI, 04B51h  ; [F6C13: BE 51 4B]
    MOV      CX, 00024h  ; [F6C16: B9 24 00]
    REP MOVSB  ; [F6C19: F3 A4]
    MOV      CX, 00033h  ; [F6C1B: B9 33 00]
    RETN  ; [F6C1E: C3]

; ----------------------------------------------------------------------------
; ndos_build_close_file_req (ROM: 6C1Fh, FB84:33DFh)
; Bygger CP/NET NDOS funktion 10h Close File pakke i 3600:0108h
; ----------------------------------------------------------------------------
ndos_build_close_file_req:
    MOV      BYTE PTR [04B94h], 00010h  ; [F6C1F: C6 06 94 4B 10]
    MOV      DI, 00108h  ; [F6C24: BF 08 01]
    MOV      BYTE PTR 00006h[DI], 00006h  ; [F6C27: C6 45 06 06]
    MOV      AL, BYTE PTR [04B36h]  ; [F6C2B: A0 36 4B]
    XOR      AH, AH  ; [F6C2E: 32 E4]
    MOV      WORD PTR 00007h[DI], AX  ; [F6C30: 89 45 07]
    MOV      AL, BYTE PTR [04B37h]  ; [F6C33: A0 37 4B]
    MOV      AH, BYTE PTR [04B96h]  ; [F6C36: 8A 26 96 4B]
    MOV      WORD PTR 00009h[DI], AX  ; [F6C3A: 89 45 09]
    MOV      BYTE PTR 0000Bh[DI], 00010h  ; [F6C3D: C6 45 0B 10]
    MOV      WORD PTR 0000Ch[DI], 0002Ch  ; [F6C41: C7 45 0C 2C 00]
    ADD      DI, 0000Fh  ; [F6C46: 83 C7 0F]
    MOV      SI, 04B51h  ; [F6C49: BE 51 4B]
    PUSH     DS  ; [F6C4C: 1E]
    POP      ES  ; [F6C4D: 07]
    MOV      CX, 00024h  ; [F6C4E: B9 24 00]
    REP MOVSB  ; [F6C51: F3 A4]
    MOV      CX, 0003Bh  ; [F6C53: B9 3B 00]
    RETN  ; [F6C56: C3]

; ----------------------------------------------------------------------------
; ndos_check_logon_reply (ROM: 6C57h, FB84:3417h)
; Tjekker CP/NET LOGON-svar (status=0 OK; ellers udskrives logon error 336Bh)
; ----------------------------------------------------------------------------
ndos_check_logon_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00000h  ; [F6C57: 26 80 7D 0E 00]
    JNZ      loc_3421  ; [F6C5C: 75 03]
    XOR      AL, AL  ; [F6C5E: 32 C0]
    RETN  ; [F6C60: C3]

loc_3421:
    MOV      AX, 03000h  ; [F6C61: B8 00 30]
    CALL     set_cursor_pos  ; [F6C64: E8 52 CE]
    MOV      AX, 0336Bh  ; [F6C67: B8 6B 33]
    MOV      CX, 0FFFFh  ; [F6C6A: B9 FF FF]
    CALL     print_string_es_ax  ; [F6C6D: E8 7C CF]
    MOV      AL, 00001h  ; [F6C70: B0 01]
    RETN  ; [F6C72: C3]

; ----------------------------------------------------------------------------
; ndos_check_logoff_reply_nop (ROM: 6C73h, FB84:3433h)
; Tom svarhandler for CP/NET LOGOFF (RETN)
; ----------------------------------------------------------------------------
ndos_check_logoff_reply_nop:
    RETN  ; [F6C73: C3]

; ----------------------------------------------------------------------------
; ndos_check_multisector_reply (ROM: 6C74h, FB84:3434h)
; Tjekker CP/NET multisector-svar (status=0 OK; ellers udskrives fejl 3388h)
; ----------------------------------------------------------------------------
ndos_check_multisector_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00000h  ; [F6C74: 26 80 7D 0E 00]
    JNZ      loc_343e  ; [F6C79: 75 03]
    XOR      AL, AL  ; [F6C7B: 32 C0]
    RETN  ; [F6C7D: C3]

loc_343e:
    MOV      AX, 03000h  ; [F6C7E: B8 00 30]
    CALL     set_cursor_pos  ; [F6C81: E8 35 CE]
    MOV      AX, 03388h  ; [F6C84: B8 88 33]
    MOV      CX, 0FFFFh  ; [F6C87: B9 FF FF]
    CALL     print_string_es_ax  ; [F6C8A: E8 5F CF]
    MOV      AL, 00001h  ; [F6C8D: B0 01]
    RETN  ; [F6C8F: C3]

; ----------------------------------------------------------------------------
; ndos_check_bufsize_reply (ROM: 6C90h, FB84:3450h)
; Tjekker CP/NET bufsize-svar (status=0 OK; ellers udskrives fejl 34B1h)
; ----------------------------------------------------------------------------
ndos_check_bufsize_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00000h  ; [F6C90: 26 80 7D 0E 00]
    JNZ      loc_345a  ; [F6C95: 75 03]
    XOR      AL, AL  ; [F6C97: 32 C0]
    RETN  ; [F6C99: C3]

loc_345a:
    MOV      AX, 03000h  ; [F6C9A: B8 00 30]
    CALL     set_cursor_pos  ; [F6C9D: E8 19 CE]
    MOV      AX, 034B1h  ; [F6CA0: B8 B1 34]
    MOV      CX, 0FFFFh  ; [F6CA3: B9 FF FF]
    CALL     print_string_es_ax  ; [F6CA6: E8 43 CF]
    MOV      AL, 00001h  ; [F6CA9: B0 01]
    RETN  ; [F6CAB: C3]

; ----------------------------------------------------------------------------
; ndos_handle_open_file_reply (ROM: 6CACh, FB84:346Ch)
; Behandler CP/NET Open File svar og kopierer 36-byte FCB tilbage til 4B51h
; ----------------------------------------------------------------------------
ndos_handle_open_file_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00000h  ; [F6CAC: 26 80 7D 0E 00]
    JNZ      loc_348b  ; [F6CB1: 75 18]
    PUSH     ES  ; [F6CB3: 06]
    PUSH     DS  ; [F6CB4: 1E]
    POP      ES  ; [F6CB5: 07]
    POP      DS  ; [F6CB6: 1F]
    MOV      SI, DI  ; [F6CB7: 8B F7]
    ADD      SI, 0000Fh  ; [F6CB9: 83 C6 0F]
    MOV      DI, 04B51h  ; [F6CBC: BF 51 4B]
    MOV      CX, 00024h  ; [F6CBF: B9 24 00]
    REP MOVSB  ; [F6CC2: F3 A4]
    PUSH     ES  ; [F6CC4: 06]
    PUSH     DS  ; [F6CC5: 1E]
    POP      ES  ; [F6CC6: 07]
    POP      DS  ; [F6CC7: 1F]
    XOR      AL, AL  ; [F6CC8: 32 C0]
    RETN  ; [F6CCA: C3]

loc_348b:
    CMP      BYTE PTR [04B78h], 00000h  ; [F6CCB: 80 3E 78 4B 00]
    JNZ      loc_34a8  ; [F6CD0: 75 16]
    CMP      BYTE PTR [04B9Fh], 00001h  ; [F6CD2: 80 3E 9F 4B 01]
    JZ       loc_34a8  ; [F6CD7: 74 0F]
    MOV      AX, 03000h  ; [F6CD9: B8 00 30]
    CALL     set_cursor_pos  ; [F6CDC: E8 DA CD]
    MOV      AX, 033B1h  ; [F6CDF: B8 B1 33]
    MOV      CX, 0FFFFh  ; [F6CE2: B9 FF FF]
    CALL     print_string_es_ax  ; [F6CE5: E8 04 CF]
loc_34a8:
    MOV      AL, 00001h  ; [F6CE8: B0 01]
    RETN  ; [F6CEA: C3]

; ----------------------------------------------------------------------------
; ndos_handle_read_seq_reply (ROM: 6CEBh, FB84:34ABh)
; Behandler CP/NET Read Sequential datablok (kopierer 1 KB payload, haandterer EOF og OS-header)
; ----------------------------------------------------------------------------
ndos_handle_read_seq_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00002h  ; [F6CEB: 26 80 7D 0E 02]
    JGE      loc_352c  ; [F6CF0: 7D 7A]
    CMP      ES:BYTE PTR 0000Eh[DI], 00001h  ; [F6CF2: 26 80 7D 0E 01]
    JNZ      loc_34be  ; [F6CF7: 75 05]
    MOV      BYTE PTR [04B50h], 00001h  ; [F6CF9: C6 06 50 4B 01]
loc_34be:
    CMP      BYTE PTR [04B93h], 000FFh  ; [F6CFE: 80 3E 93 4B FF]
    JNZ      loc_34e0  ; [F6D03: 75 1B]
    PUSH     DS  ; [F6D05: 1E]
    MOV      AX, 03600h  ; [F6D06: B8 00 36]
    MOV      DS, AX  ; [F6D09: 8E D8]
    CMP      BYTE PTR [04B9Fh], 00001h  ; [F6D0B: 80 3E 9F 4B 01]
    POP      DS  ; [F6D10: 1F]
    JZ       loc_34e0  ; [F6D11: 74 0D]
    CALL     ndos_parse_os_load_header  ; [F6D13: E8 0E FD]
    MOV      BYTE PTR [04B93h], 00000h  ; [F6D16: C6 06 93 4B 00]
    JNC      loc_34e0  ; [F6D1B: 73 03]
    JMP      NEAR PTR loc_3529  ; [F6D1D: E9 49 00]

loc_34e0:
    PUSH     ES  ; [F6D20: 06]
    POP      DS  ; [F6D21: 1F]
    MOV      SI, DI  ; [F6D22: 8B F7]
    MOV      AX, 03600h  ; [F6D24: B8 00 36]
    MOV      ES, AX  ; [F6D27: 8E C0]
    ADD      SI, 0000Fh  ; [F6D29: 83 C6 0F]
    MOV      DI, 04B51h  ; [F6D2C: BF 51 4B]
    MOV      CX, 00012h  ; [F6D2F: B9 12 00]
    REP MOVSW  ; [F6D32: F3 A5]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6D34: 60]
    MOV      DI, ES:WORD PTR [04B81h]  ; [F6D35: 26 8B 3E 81 4B]
    MOV      ES, ES:WORD PTR [04B7Fh]  ; [F6D3A: 26 8E 06 7F 4B]
    MOV      CX, 00200h  ; [F6D3F: B9 00 02]
    REP MOVSW  ; [F6D42: F3 A5]
    MOV      AX, 03600h  ; [F6D44: B8 00 36]
    MOV      DS, AX  ; [F6D47: 8E D8]
    CMP      WORD PTR [04B81h], 0FC00h  ; [F6D49: 81 3E 81 4B 00 FC]
    JZ       loc_3519  ; [F6D4F: 74 08]
    ADD      WORD PTR [04B81h], 00400h  ; [F6D51: 81 06 81 4B 00 04]
    JMP SHORT     loc_3525  ; [F6D57: EB 0C]

loc_3519:
    ADD      WORD PTR [04B7Fh], 01000h  ; [F6D59: 81 06 7F 4B 00 10]
    MOV      WORD PTR [04B81h], 00000h  ; [F6D5F: C7 06 81 4B 00 00]
loc_3525:
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6D65: 61]
    XOR      AL, AL  ; [F6D66: 32 C0]
    RETN  ; [F6D68: C3]

loc_3529:
    MOV      AL, 00001h  ; [F6D69: B0 01]
    RETN  ; [F6D6B: C3]

loc_352c:
    MOV      AX, 03000h  ; [F6D6C: B8 00 30]
    CALL     set_cursor_pos  ; [F6D6F: E8 47 CD]
    MOV      AX, 033D0h  ; [F6D72: B8 D0 33]
    MOV      CX, 0FFFFh  ; [F6D75: B9 FF FF]
    CALL     print_string_es_ax  ; [F6D78: E8 71 CE]
    MOV      AL, 00001h  ; [F6D7B: B0 01]
    RETN  ; [F6D7D: C3]

; ----------------------------------------------------------------------------
; ndos_check_close_file_reply (ROM: 6D7Eh, FB84:353Eh)
; Tjekker CP/NET Close File svar (status=0 OK; ellers udskrives closefile error 33EFh)
; ----------------------------------------------------------------------------
ndos_check_close_file_reply:
    CMP      ES:BYTE PTR 0000Eh[DI], 00000h  ; [F6D7E: 26 80 7D 0E 00]
    JNZ      loc_3548  ; [F6D83: 75 03]
    XOR      AL, AL  ; [F6D85: 32 C0]
    RETN  ; [F6D87: C3]

loc_3548:
    MOV      AX, 03000h  ; [F6D88: B8 00 30]
    CALL     set_cursor_pos  ; [F6D8B: E8 2B CD]
    MOV      AX, 033EFh  ; [F6D8E: B8 EF 33]
    MOV      CX, 0FFFFh  ; [F6D91: B9 FF FF]
    CALL     print_string_es_ax  ; [F6D94: E8 55 CE]
    MOV      AL, 00001h  ; [F6D97: B0 01]
    RETN  ; [F6D99: C3]

isr_net_packet_received:
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6D9A: 60]
    PUSH     DS  ; [F6D9B: 1E]
    PUSH     ES  ; [F6D9C: 06]
    PUSHF  ; [F6D9D: 9C]
    MOV      BP, SP  ; [F6D9E: 8B EC]
    MOV      AL, 0000Dh  ; [F6DA0: B0 0D]
    CALL     conout_char  ; [F6DA2: E8 33 CD]
    MOV      AL, 0000Ah  ; [F6DA5: B0 0A]
    CALL     conout_char  ; [F6DA7: E8 2E CD]
    MOV      CX, 0000Dh  ; [F6DAA: B9 0D 00]
loc_356d:
    PUSH     CX  ; [F6DAD: 51]
    MOV      AX, WORD PTR [BP]  ; [F6DAE: 8B 46 00]
    CALL     conout_hex_word  ; [F6DB1: E8 D1 CD]
    MOV      AL, 00020h  ; [F6DB4: B0 20]
    CALL     conout_char  ; [F6DB6: E8 1F CD]
    ADD      BP, 00002h  ; [F6DB9: 83 C5 02]
    POP      CX  ; [F6DBC: 59]
    LOOP     loc_356d  ; [F6DBD: E2 EE]
    POPF  ; [F6DBF: 9D]
    POP      ES  ; [F6DC0: 07]
    POP      DS  ; [F6DC1: 1F]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F6DC2: 61]
    RETF  ; [F6DC3: CB]

loc_3584:
    CLD  ; [F6DC4: FC]
    MOV      AX, CS:WORD PTR [00000h]  ; [F6DC5: 2E A1 00 00]
    MOV      DS, AX  ; [F6DC9: 8E D8]
    MOV      AX, 03600h  ; [F6DCB: B8 00 36]
    MOV      ES, AX  ; [F6DCE: 8E C0]
    MOV      SI, 0332Bh  ; [F6DD0: BE 2B 33]
    MOV      DI, 04B83h  ; [F6DD3: BF 83 4B]
    MOV      CX, 0001Ch  ; [F6DD6: B9 1C 00]
    REP MOVSB  ; [F6DD9: F3 A4]
    PUSH     DS  ; [F6DDB: 1E]
    PUSH     ES  ; [F6DDC: 06]
    POP      DS  ; [F6DDD: 1F]
    POP      ES  ; [F6DDE: 07]
    MOV      BYTE PTR [04B43h], 00000h  ; [F6DDF: C6 06 43 4B 00]
    MOV      BYTE PTR [04B34h], 00005h  ; [F6DE4: C6 06 34 4B 05]
    CALL     lan_load_nvram_params  ; [F6DE9: E8 6F F9]
    CALL     ndos_prepare_kdef_sys_fcb  ; [F6DEC: E8 CF 01]
    MOV      AL, BYTE PTR [04B36h]  ; [F6DEF: A0 36 4B]
    CMP      AL, BYTE PTR [04B37h]  ; [F6DF2: 3A 06 37 4B]
    JNZ      loc_35ca  ; [F6DF6: 75 12]
    MOV      AX, 03000h  ; [F6DF8: B8 00 30]
    CALL     set_cursor_pos  ; [F6DFB: E8 BB CC]
    MOV      AX, 03436h  ; [F6DFE: B8 36 34]
    MOV      CX, 0FFFFh  ; [F6E01: B9 FF FF]
    CALL     print_string_es_ax  ; [F6E04: E8 E5 CD]
    JMP      NEAR PTR loc_374e  ; [F6E07: E9 84 01]

loc_35ca:
    MOV      AX, 0056Ah  ; [F6E0A: B8 6A 05]
    MOV      WORD PTR [04B1Eh], AX  ; [F6E0D: A3 1E 4B]
    MOV      WORD PTR [04B21h], AX  ; [F6E10: A3 21 4B]
    MOV      AX, 006CAh  ; [F6E13: B8 CA 06]
    MOV      WORD PTR [04B23h], AX  ; [F6E16: A3 23 4B]
    CALL     lan_init_82586_tx_cb  ; [F6E19: E8 23 F5]
    MOV      BYTE PTR [04B20h], 00000h  ; [F6E1C: C6 06 20 4B 00]
    CALL     lan_setup_82586_full  ; [F6E21: E8 D0 F6]
    OR       AL, AL  ; [F6E24: 0A C0]
    JZ       loc_35eb  ; [F6E26: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6E28: E9 63 01]

loc_35eb:
    MOV      AX, 00010h  ; [F6E2B: B8 10 00]
    CALL     lan_scb_exec_cmd  ; [F6E2E: E8 02 F3]
    MOV      BYTE PTR [04B46h], 00000h  ; [F6E31: C6 06 46 4B 00]
    PUSH     ES  ; [F6E36: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F6E37: 2E A1 02 00]
    MOV      ES, AX  ; [F6E3B: 8E C0]
    MOV      ES:WORD PTR [00135h], 00000h  ; [F6E3D: 26 C7 06 35 01 00 00]
    POP      ES  ; [F6E44: 07]
loc_3605:
    DEC      BYTE PTR [04B34h]  ; [F6E45: FE 0E 34 4B]
    JZ       loc_3633  ; [F6E49: 74 28]
    CALL     lan_send_broadcast_hello  ; [F6E4B: E8 83 F9]
    MOV      AL, 00001h  ; [F6E4E: B0 01]
    MOV      BYTE PTR [04B35h], AL  ; [F6E50: A2 35 4B]
    PUSH     ES  ; [F6E53: 06]
    MOV      AX, CS:WORD PTR [00002h]  ; [F6E54: 2E A1 02 00]
    MOV      ES, AX  ; [F6E58: 8E C0]
    MOV      AX, ES:WORD PTR [00135h]  ; [F6E5A: 26 A1 35 01]
    POP      ES  ; [F6E5E: 07]
    MOV      WORD PTR [04B2Bh], 00014h  ; [F6E5F: C7 06 2B 4B 14 00]
    ADD      WORD PTR [04B2Bh], AX  ; [F6E65: 01 06 2B 4B]
    CALL     lan_rx_poll_and_dispatch  ; [F6E69: E8 13 F3]
    OR       AL, AL  ; [F6E6C: 0A C0]
    JNZ      loc_3605  ; [F6E6E: 75 D5]
    JMP      NEAR PTR loc_3645  ; [F6E70: E9 12 00]

loc_3633:
    MOV      AX, 03000h  ; [F6E73: B8 00 30]
    CALL     set_cursor_pos  ; [F6E76: E8 40 CC]
    MOV      AX, 0345Fh  ; [F6E79: B8 5F 34]
    MOV      CX, 0FFFFh  ; [F6E7C: B9 FF FF]
    CALL     print_string_es_ax  ; [F6E7F: E8 6A CD]
    JMP      NEAR PTR loc_374e  ; [F6E82: E9 09 01]

loc_3645:
    MOV      BYTE PTR [04B9Dh], 000FFh  ; [F6E85: C6 06 9D 4B FF]
    CALL     ndos_build_logon_req  ; [F6E8A: E8 FE FB]
    CALL     lan_ndos_transact  ; [F6E8D: E8 46 FA]
    OR       AL, AL  ; [F6E90: 0A C0]
    JZ       loc_3657  ; [F6E92: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6E94: E9 F7 00]

loc_3657:
    CALL     ndos_check_logon_reply  ; [F6E97: E8 BD FD]
    OR       AL, AL  ; [F6E9A: 0A C0]
    JZ       loc_3661  ; [F6E9C: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6E9E: E9 ED 00]

loc_3661:
    CALL     ndos_build_open_file_req  ; [F6EA1: E8 E6 FC]
    CALL     lan_ndos_transact  ; [F6EA4: E8 2F FA]
    OR       AL, AL  ; [F6EA7: 0A C0]
    JZ       loc_366e  ; [F6EA9: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6EAB: E9 E0 00]

loc_366e:
    CALL     ndos_handle_open_file_reply  ; [F6EAE: E8 FB FD]
    OR       AL, AL  ; [F6EB1: 0A C0]
    JZ       loc_3684  ; [F6EB3: 74 0F]
    CMP      BYTE PTR [04B78h], 00000h  ; [F6EB5: 80 3E 78 4B 00]
    MOV      BYTE PTR [04B78h], 00000h  ; [F6EBA: C6 06 78 4B 00]
    JNZ      loc_3661  ; [F6EBF: 75 E0]
    JMP      NEAR PTR loc_374e  ; [F6EC1: E9 CA 00]

loc_3684:
    CALL     ndos_build_bufsize_req  ; [F6EC4: E8 93 FC]
    CALL     lan_ndos_transact  ; [F6EC7: E8 0C FA]
    OR       AL, AL  ; [F6ECA: 0A C0]
    JZ       loc_3691  ; [F6ECC: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6ECE: E9 BD 00]

loc_3691:
    CALL     ndos_check_bufsize_reply  ; [F6ED1: E8 BC FD]
    OR       AL, AL  ; [F6ED4: 0A C0]
    JZ       loc_369b  ; [F6ED6: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6ED8: E9 B3 00]

loc_369b:
    CALL     ndos_build_multisector_req  ; [F6EDB: E8 48 FC]
    CALL     lan_ndos_transact  ; [F6EDE: E8 F5 F9]
    OR       AL, AL  ; [F6EE1: 0A C0]
    JZ       loc_36a8  ; [F6EE3: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6EE5: E9 A6 00]

loc_36a8:
    CALL     ndos_check_multisector_reply  ; [F6EE8: E8 89 FD]
    OR       AL, AL  ; [F6EEB: 0A C0]
    JZ       loc_36b2  ; [F6EED: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6EEF: E9 9C 00]

loc_36b2:
    MOV      BYTE PTR [04B50h], 00000h  ; [F6EF2: C6 06 50 4B 00]
    MOV      AX, 00300h  ; [F6EF7: B8 00 03]
    CALL     set_cursor_pos  ; [F6EFA: E8 BC CB]
loc_36bd:
    MOV      AL, 0002Ah  ; [F6EFD: B0 2A]
    CALL     conout_char  ; [F6EFF: E8 D6 CB]
    CMP      BYTE PTR [04B50h], 00001h  ; [F6F02: 80 3E 50 4B 01]
    JZ       loc_36e0  ; [F6F07: 74 17]
    CALL     ndos_build_read_seq_req  ; [F6F09: E8 D7 FC]
    CALL     lan_ndos_transact  ; [F6F0C: E8 C7 F9]
    OR       AL, AL  ; [F6F0F: 0A C0]
    JZ       loc_36d6  ; [F6F11: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6F13: E9 78 00]

loc_36d6:
    CALL     ndos_handle_read_seq_reply  ; [F6F16: E8 D2 FD]
    OR       AL, AL  ; [F6F19: 0A C0]
    JZ       loc_36bd  ; [F6F1B: 74 E0]
    JMP      NEAR PTR loc_374e  ; [F6F1D: E9 6E 00]

loc_36e0:
    CALL     ndos_build_close_file_req  ; [F6F20: E8 FC FC]
    CALL     lan_ndos_transact  ; [F6F23: E8 B0 F9]
    OR       AL, AL  ; [F6F26: 0A C0]
    JZ       loc_36ed  ; [F6F28: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6F2A: E9 61 00]

loc_36ed:
    CALL     ndos_check_close_file_reply  ; [F6F2D: E8 4E FE]
    OR       AL, AL  ; [F6F30: 0A C0]
    JZ       loc_36f7  ; [F6F32: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6F34: E9 57 00]

loc_36f7:
    CALL     ndos_build_logoff_req  ; [F6F37: E8 AA FB]
    CALL     lan_ndos_transact  ; [F6F3A: E8 99 F9]
    OR       AL, AL  ; [F6F3D: 0A C0]
    JZ       loc_3704  ; [F6F3F: 74 03]
    JMP      NEAR PTR loc_374e  ; [F6F41: E9 4A 00]

loc_3704:
    CALL     ndos_check_logoff_reply_nop  ; [F6F44: E8 2C FD]
    MOV      BX, 000E0h  ; [F6F47: BB E0 00]
    MOV      WORD PTR [BX], 00000h  ; [F6F4A: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00080h  ; [F6F4E: C7 47 02 80 00]
    MOV      DX, 00100h  ; [F6F53: BA 00 01]
    IN       AL, DX  ; [F6F56: EC]
    MOV      CX, 00064h  ; [F6F57: B9 64 00]
    LOOP     $  ; [F6F5A: E2 FE]
    PUSH     ES  ; [F6F5C: 06]
    PUSH     DS  ; [F6F5D: 1E]
    MOV      AX, 03600h  ; [F6F5E: B8 00 36]
    MOV      DS, AX  ; [F6F61: 8E D8]
    XOR      AX, AX  ; [F6F63: 33 C0]
    MOV      ES, AX  ; [F6F65: 8E C0]
    CMP      BYTE PTR [04B9Fh], 00001h  ; [F6F67: 80 3E 9F 4B 01]
    JNZ      loc_3741  ; [F6F6C: 75 13]
    MOV      BYTE PTR [04B9Fh], 00000h  ; [F6F6E: C6 06 9F 4B 00]
    MOV      AX, WORD PTR [04B81h]  ; [F6F73: A1 81 4B]
    MOV      WORD PTR [04BA2h], AX  ; [F6F76: A3 A2 4B]
    CALL     kdef_parse_and_apply_buffer  ; [F6F79: E8 D0 EA]
    POP      DS  ; [F6F7C: 1F]
    POP      ES  ; [F6F7D: 07]
    JMP      NEAR PTR loc_3584  ; [F6F7E: E9 43 FE]

loc_3741:
    POP      DS  ; [F6F81: 1F]
    POP      ES  ; [F6F82: 07]
    PUSH     DS  ; [F6F83: 1E]
    POP      ES  ; [F6F84: 07]
    MOV      DS, WORD PTR [04B7Dh]  ; [F6F85: 8E 1E 7D 4B]
    JMP     ES:DWORD PTR [04B79h]  ; [F6F89: 26 FF 2E 79 4B]

loc_374e:
    MOV      BX, 000E0h  ; [F6F8E: BB E0 00]
    MOV      WORD PTR [BX], 00000h  ; [F6F91: C7 07 00 00]
    MOV      WORD PTR 00002h[BX], 00080h  ; [F6F95: C7 47 02 80 00]
    MOV      DX, 00100h  ; [F6F9A: BA 00 01]
    IN       AL, DX  ; [F6F9D: EC]
    MOV      CX, 00064h  ; [F6F9E: B9 64 00]
    LOOP     $  ; [F6FA1: E2 FE]
    MOV      BYTE PTR [00014h], 00000h  ; [F6FA3: C6 06 14 00 00]
    CMP      BYTE PTR [04B9Fh], 00001h  ; [F6FA8: 80 3E 9F 4B 01]
    JNZ      loc_377a  ; [F6FAD: 75 0B]
    MOV      BYTE PTR [04B9Fh], 00000h  ; [F6FAF: C6 06 9F 4B 00]
    CALL     fdc_motor_off  ; [F6FB4: E8 96 05]
    JMP      NEAR PTR loc_3584  ; [F6FB7: E9 0A FE]

loc_377a:
    CALL     fdc_release_bus  ; [F6FBA: E8 A7 05]
    RETN  ; [F6FBD: C3]

; ----------------------------------------------------------------------------
; ndos_prepare_kdef_sys_fcb (ROM: 6FBEh, FB84:377Eh)
; Opsaetter FCB ved 4B52h med KDEF    SYS og bufferpointer 5517h til netvaerks-KDEF.SYS
; ----------------------------------------------------------------------------
ndos_prepare_kdef_sys_fcb:
    CMP      BYTE PTR [04B9Fh], 00001h  ; [F6FBE: 80 3E 9F 4B 01]
    JNZ      loc_37a2  ; [F6FC3: 75 1D]
    MOV      DI, 04B52h  ; [F6FC5: BF 52 4B]
    MOV      CX, 00008h  ; [F6FC8: B9 08 00]
    MOV      BX, 02F3Fh  ; [F6FCB: BB 3F 2F]
loc_378e:
    MOV      AL, ES:BYTE PTR [BX]  ; [F6FCE: 26 8A 07]
    MOV      BYTE PTR [DI], AL  ; [F6FD1: 88 05]
    INC      DI  ; [F6FD3: 47]
    INC      BX  ; [F6FD4: 43]
    LOOP     loc_378e  ; [F6FD5: E2 F7]
    MOV      AX, 05517h  ; [F6FD7: B8 17 55]
    MOV      WORD PTR [04B81h], AX  ; [F6FDA: A3 81 4B]
    MOV      AX, DS  ; [F6FDD: 8C D8]
    MOV      WORD PTR [04B7Fh], AX  ; [F6FDF: A3 7F 4B]
loc_37a2:
    RETN  ; [F6FE2: C3]

; ----------------------------------------------------------------------------
; fdc_boot_read_sector (ROM: 6FE3h, FB84:37A3h)
; ----------------------------------------------------------------------------
fdc_boot_read_sector:
    MOV      BX, 0005Fh  ; [F6FE3: BB 5F 00]
    CMP      ES:BYTE PTR [BX], 000FFh  ; [F6FE6: 26 80 3F FF]
    JZ       loc_37bc  ; [F6FEA: 74 10]
    MOV      AX, 03000h  ; [F6FEC: B8 00 30]
    CALL     set_cursor_pos  ; [F6FEF: E8 C7 CA]
    MOV      AX, 025E3h  ; [F6FF2: B8 E3 25]
    MOV      CX, 00011h  ; [F6FF5: B9 11 00]
    CALL     print_string_es_ax  ; [F6FF8: E8 F1 CB]
    RETN  ; [F6FFB: C3]

loc_37bc:
    MOV      DX, 0028Eh  ; [F6FFC: BA 8E 02]
    OUT      DX, AL  ; [F6FFF: EE]
loc_37c0:
    MOV      DX, 0028Eh  ; [F7000: BA 8E 02]
    MOV      AL, 000FFh  ; [F7003: B0 FF]
    OUT      DX, AL  ; [F7005: EE]
    IN       AL, DX  ; [F7006: EC]
    TEST     AL, 00080h  ; [F7007: A8 80]
    JNZ      loc_37c0  ; [F7009: 75 F5]
    MOV      AX, 00007h  ; [F700B: B8 07 00]
    CALL     nvram_read_byte_al  ; [F700E: E8 E9 03]
    TEST     AL, 00080h  ; [F7011: A8 80]
    JNZ      loc_37fc  ; [F7013: 75 27]
    MOV      AL, ES:BYTE PTR [00063h]  ; [F7015: 26 A0 63 00]
    CMP      AL, 00002h  ; [F7019: 3C 02]
    JZ       loc_37fc  ; [F701B: 74 1F]
    MOV      DX, 00288h  ; [F701D: BA 88 02]
    MOV      AL, 00047h  ; [F7020: B0 47]
    OUT      DX, AL  ; [F7022: EE]
    MOV      DX, 00280h  ; [F7023: BA 80 02]
    IN       AL, DX  ; [F7026: EC]
    TEST     AL, 00080h  ; [F7027: A8 80]
    JNZ      loc_37f2  ; [F7029: 75 07]
    INC      ES:BYTE PTR [00063h]  ; [F702B: 26 FE 06 63 00]
    JMP SHORT     loc_37fc  ; [F7030: EB 0A]

loc_37f2:
    CALL     fdc_wait_ready_timeout  ; [F7032: E8 07 02]
    JC       loc_37fc  ; [F7035: 72 05]
    INC      ES:BYTE PTR [00063h]  ; [F7037: 26 FE 06 63 00]
loc_37fc:
    CALL     kdef_load_and_apply_from_fdc  ; [F703C: E8 07 EA]
    CALL     fdc_recalibrate_track0  ; [F703F: E8 04 01]
    JC       loc_3852  ; [F7042: 72 4E]
    CALL     fdc_check_status  ; [F7044: E8 DA 04]
    JNC      loc_380c  ; [F7047: 73 03]
    JMP      NEAR PTR loc_3862  ; [F7049: E9 56 00]

loc_380c:
    MOV      AX, WORD PTR [000D9h]  ; [F704C: A1 D9 00]
    MOV      BX, WORD PTR [000DBh]  ; [F704F: 8B 1E DB 00]
    CALL     fdc_compute_geometry  ; [F7053: E8 8C 03]
    MOV      BX, ES:WORD PTR [0006Dh]  ; [F7056: 26 8B 1E 6D 00]
    SUB      BX, ES:WORD PTR [0006Bh]  ; [F705B: 26 2B 1E 6B 00]
    PUSH     BX  ; [F7060: 53]
    MOV      AL, 0009Ch  ; [F7061: B0 9C]
    CALL     fdc_read_sector_dma  ; [F7063: E8 2F 02]
    POP      BX  ; [F7066: 5B]
    JC       loc_3852  ; [F7067: 72 29]
    ADD      WORD PTR [00004h], BX  ; [F7069: 01 1E 04 00]
    MOV      BYTE PTR [00002h], 00001h  ; [F706D: C6 06 02 00 01]
    MOV      BX, ES:WORD PTR [0006Dh]  ; [F7072: 26 8B 1E 6D 00]
    MOV      AL, 0009Eh  ; [F7077: B0 9E]
    CALL     fdc_read_sector_dma  ; [F7079: E8 19 02]
    JC       loc_3852  ; [F707C: 72 14]
    MOV      BX, 0001Ah  ; [F707E: BB 1A 00]
    MOV      AX, WORD PTR [000DDh]  ; [F7081: A1 DD 00]
    MOV      WORD PTR [BX], AX  ; [F7084: 89 07]
    MOV      AX, WORD PTR [000D9h]  ; [F7086: A1 D9 00]
    MOV      WORD PTR 00002h[BX], AX  ; [F7089: 89 47 02]
    MOV      BYTE PTR [00014h], 000FFh  ; [F708C: C6 06 14 00 FF]
    RETN  ; [F7091: C3]

loc_3852:
    PUSH     DS  ; [F7092: 1E]
    XOR      DX, DX  ; [F7093: 33 D2]
    MOV      DS, DX  ; [F7095: 8E DA]
    CALL     fdc_decode_status_error  ; [F7097: E8 83 E7]
    POP      DS  ; [F709A: 1F]
    CALL     fdc_print_error_code  ; [F709B: E8 17 00]
    CALL     fdc_deselect_and_release  ; [F709E: E8 65 01]
    RETN  ; [F70A1: C3]

loc_3862:
    MOV      AX, 03001h  ; [F70A2: B8 01 30]
    CALL     set_cursor_pos  ; [F70A5: E8 11 CA]
    MOV      AX, 031BEh  ; [F70A8: B8 BE 31]
    MOV      CX, 00016h  ; [F70AB: B9 16 00]
    CALL     print_string_es_ax  ; [F70AE: E8 3B CB]
    CALL     fdc_deselect_and_release  ; [F70B1: E8 52 01]
    RETN  ; [F70B4: C3]

; ----------------------------------------------------------------------------
; fdc_print_error_code (ROM: 70B5h, FB84:3875h)
; Udskriver diskette-fejltekst og decimal fejlkode fra var_selftest_error_flags
; ----------------------------------------------------------------------------
fdc_print_error_code:
    MOV      AX, 03000h  ; [F70B5: B8 00 30]
    CALL     set_cursor_pos  ; [F70B8: E8 FE C9]
    MOV      AX, 023BFh  ; [F70BB: B8 BF 23]
    MOV      CX, 00007h  ; [F70BE: B9 07 00]
    CALL     print_string_es_ax  ; [F70C1: E8 28 CB]
    MOV      AL, ES:BYTE PTR [00120h]  ; [F70C4: 26 A0 20 01]
    XOR      AH, AH  ; [F70C8: 32 E4]
    CALL     conout_dec_word  ; [F70CA: E8 FE CA]
    RETN  ; [F70CD: C3]

loc_388e:
    MOV      AX, 03001h  ; [F70CE: B8 01 30]
    CALL     set_cursor_pos  ; [F70D1: E8 E5 C9]
    MOV      AX, 0319Ch  ; [F70D4: B8 9C 31]
    MOV      CX, 00013h  ; [F70D7: B9 13 00]
    CALL     print_string_es_ax  ; [F70DA: E8 0F CB]
    RETN  ; [F70DD: C3]

; ----------------------------------------------------------------------------
; validate_boot_device_char (ROM: 70DEh, FB84:389Eh)
; ----------------------------------------------------------------------------
validate_boot_device_char:
    AND      AL, 000DFh  ; [F70DE: 24 DF]
    CMP      AL, 00041h  ; [F70E0: 3C 41]
    JC       loc_38dc  ; [F70E2: 72 38]
    CMP      AL, 00044h  ; [F70E4: 3C 44]
    JA       loc_38ac  ; [F70E6: 77 04]
    SUB      AL, 00041h  ; [F70E8: 2C 41]
    CLC  ; [F70EA: F8]
    RETN  ; [F70EB: C3]

loc_38ac:
    CMP      AL, 0004Dh  ; [F70EC: 3C 4D]
    JNZ      loc_38b4  ; [F70EE: 75 04]
    CLC  ; [F70F0: F8]
    MOV      AL, 00005h  ; [F70F1: B0 05]
    RETN  ; [F70F3: C3]

loc_38b4:
    CMP      AL, 0004Eh  ; [F70F4: 3C 4E]
    JNZ      loc_38bc  ; [F70F6: 75 04]
    CLC  ; [F70F8: F8]
    MOV      AL, 00004h  ; [F70F9: B0 04]
    RETN  ; [F70FB: C3]

loc_38bc:
    CMP      AL, 0004Bh  ; [F70FC: 3C 4B]
    JNZ      loc_38c4  ; [F70FE: 75 04]
    CLC  ; [F7100: F8]
    MOV      AL, 00006h  ; [F7101: B0 06]
    RETN  ; [F7103: C3]

loc_38c4:
    CMP      AL, 00051h  ; [F7104: 3C 51]
    JNZ      loc_38cc  ; [F7106: 75 04]
    CLC  ; [F7108: F8]
    MOV      AL, 00007h  ; [F7109: B0 07]
    RETN  ; [F710B: C3]

loc_38cc:
    CMP      AL, 0004Ch  ; [F710C: 3C 4C]
    JNZ      loc_38d4  ; [F710E: 75 04]
    CLC  ; [F7110: F8]
    MOV      AL, 00008h  ; [F7111: B0 08]
    RETN  ; [F7113: C3]

loc_38d4:
    CMP      AL, 00057h  ; [F7114: 3C 57]
    JNZ      loc_38dc  ; [F7116: 75 04]
    CLC  ; [F7118: F8]
    MOV      AL, 00009h  ; [F7119: B0 09]
    RETN  ; [F711B: C3]

loc_38dc:
    STC  ; [F711C: F9]
    RETN  ; [F711D: C3]

; ----------------------------------------------------------------------------
; init_fdc_hardware (ROM: 711Eh, FB84:38DEh)
; ----------------------------------------------------------------------------
init_fdc_hardware:
    PUSH     AX  ; [F711E: 50]
    PUSH     SI  ; [F711F: 56]
    PUSH     CX  ; [F7120: 51]
    MOV      SI, 00015h  ; [F7121: BE 15 00]
    PUSH     SI  ; [F7124: 56]
    MOV      CX, 00004h  ; [F7125: B9 04 00]
loc_38e8:
    MOV      BYTE PTR [SI], 00000h  ; [F7128: C6 04 00]
    INC      SI  ; [F712B: 46]
    LOOP     loc_38e8  ; [F712C: E2 FA]
    POP      SI  ; [F712E: 5E]
    MOV      AL, ES:BYTE PTR [00063h]  ; [F712F: 26 A0 63 00]
    CMP      AL, 00000h  ; [F7133: 3C 00]
    JZ       loc_3902  ; [F7135: 74 0B]
    DEC      AL  ; [F7137: FE C8]
    MOV      BYTE PTR [SI], 00001h  ; [F7139: C6 04 01]
    JZ       loc_3902  ; [F713C: 74 04]
    MOV      BYTE PTR 00001h[SI], 00001h  ; [F713E: C6 44 01 01]
loc_3902:
    POP      CX  ; [F7142: 59]
    POP      SI  ; [F7143: 5E]
    POP      AX  ; [F7144: 58]
    RETN  ; [F7145: C3]

; ----------------------------------------------------------------------------
; fdc_recalibrate_track0 (ROM: 7146h, FB84:3906h)
; ----------------------------------------------------------------------------
fdc_recalibrate_track0:
    MOV      BYTE PTR [00000h], 00000h  ; [F7146: C6 06 00 00 00]
    MOV      BYTE PTR [00002h], 00001h  ; [F714B: C6 06 02 00 01]
    MOV      BYTE PTR [00001h], 00000h  ; [F7150: C6 06 01 00 00]
    MOV      WORD PTR [00007h], 0FFC6h  ; [F7155: C7 06 07 00 C6 FF]
    MOV      WORD PTR [00009h], 0FFC4h  ; [F715B: C7 06 09 00 C4 FF]
    MOV      WORD PTR [0000Bh], 0FFC2h  ; [F7161: C7 06 0B 00 C2 FF]
    MOV      WORD PTR [0000Dh], 0FFC0h  ; [F7167: C7 06 0D 00 C0 FF]
    MOV      WORD PTR [0000Fh], 0FFC8h  ; [F716D: C7 06 0F 00 C8 FF]
    MOV      WORD PTR [00011h], 0FFCAh  ; [F7173: C7 06 11 00 CA FF]
    MOV      AH, 00004h  ; [F7179: B4 04]
    CALL     ppi_portc_set_bits_2_3  ; [F717B: E8 57 02]
    MOV      DX, 00288h  ; [F717E: BA 88 02]
    MOV      AL, 00042h  ; [F7181: B0 42]
    CMP      BYTE PTR [00019h], 00000h  ; [F7183: 80 3E 19 00 00]
    JZ       loc_394c  ; [F7188: 74 02]
    MOV      AL, 00045h  ; [F718A: B0 45]
loc_394c:
    OUT      DX, AL  ; [F718C: EE]
    MOV      CX, 0FFFFh  ; [F718D: B9 FF FF]
loc_3950:
    PUSH     CX  ; [F7190: 51]
    MOV      CX, 0000Ah  ; [F7191: B9 0A 00]
    LOOP     $  ; [F7194: E2 FE]
    POP      CX  ; [F7196: 59]
    LOOP     loc_3950  ; [F7197: E2 F7]
    MOV      DX, 00280h  ; [F7199: BA 80 02]
    IN       AL, DX  ; [F719C: EC]
    AND      AL, 00080h  ; [F719D: 24 80]
    JZ       loc_397b  ; [F719F: 74 1A]
    MOV      AX, 03001h  ; [F71A1: B8 01 30]
    CALL     set_cursor_pos  ; [F71A4: E8 12 C9]
    MOV      AX, 031AFh  ; [F71A7: B8 AF 31]
    MOV      CX, 0000Fh  ; [F71AA: B9 0F 00]
    CALL     print_string_es_ax  ; [F71AD: E8 3C CA]
    MOV      DX, 00280h  ; [F71B0: BA 80 02]
loc_3973:
    IN       AL, DX  ; [F71B3: EC]
    AND      AL, 00080h  ; [F71B4: 24 80]
    JNZ      loc_3973  ; [F71B6: 75 FB]
    CALL     fdc_motor_off  ; [F71B8: E8 92 03]
loc_397b:
    CALL     fdc_wait_ready_timeout  ; [F71BB: E8 7E 00]
    JC       loc_39c0  ; [F71BE: 72 40]
    MOV      AX, DS  ; [F71C0: 8C D8]
    MOV      BX, 000B5h  ; [F71C2: BB B5 00]
    CALL     fdc_compute_geometry  ; [F71C5: E8 1A 02]
    MOV      BX, 00400h  ; [F71C8: BB 00 04]
    MOV      AL, 0008Ch  ; [F71CB: B0 8C]
    CALL     fdc_read_sector_dma  ; [F71CD: E8 C5 00]
    JC       loc_39c0  ; [F71D0: 72 2E]
    CALL     fdc_parse_boot_dpb  ; [F71D2: E8 5F 01]
    MOV      AX, WORD PTR [000D4h]  ; [F71D5: A1 D4 00]
    SHR      AX, 00001h  ; [F71D8: D1 E8]
    MOV      ES:WORD PTR [00075h], AX  ; [F71DA: 26 A3 75 00]
    MOV      AX, ES:WORD PTR [0006Dh]  ; [F71DE: 26 A1 6D 00]
    PUSH     AX  ; [F71E2: 50]
    MOV      CX, 00002h  ; [F71E3: B9 02 00]
    MUL      CX  ; [F71E6: F7 E1]
    XOR      DX, DX  ; [F71E8: 33 D2]
    DIV      ES:WORD PTR [0007Ah]  ; [F71EA: 26 F7 36 7A 00]
    MOV      ES:WORD PTR [0007Ch], AX  ; [F71EF: 26 A3 7C 00]
    POP      AX  ; [F71F3: 58]
    XOR      DX, DX  ; [F71F4: 33 D2]
    DIV      ES:WORD PTR [0007Ah]  ; [F71F6: 26 F7 36 7A 00]
    MOV      ES:WORD PTR [00080h], AX  ; [F71FB: 26 A3 80 00]
    CLC  ; [F71FF: F8]
loc_39c0:
    MOV      BYTE PTR [00002h], 00002h  ; [F7200: C6 06 02 00 02]
    RETN  ; [F7205: C3]

; ----------------------------------------------------------------------------
; fdc_deselect_and_release (ROM: 7206h, FB84:39C6h)
; Deaktiverer floppy-drevvalg (40h til port 0288h) og frigiver FDC-bussen
; ----------------------------------------------------------------------------
fdc_deselect_and_release:
    MOV      DX, 00288h  ; [F7206: BA 88 02]
    MOV      AL, 00040h  ; [F7209: B0 40]
    OUT      DX, AL  ; [F720B: EE]
    PUSH     ES  ; [F720C: 06]
    PUSH     DS  ; [F720D: 1E]
    MOV      AX, 03600h  ; [F720E: B8 00 36]
    MOV      DS, AX  ; [F7211: 8E D8]
    XOR      AX, AX  ; [F7213: 33 C0]
    MOV      ES, AX  ; [F7215: 8E C0]
    MOV      AL, ES:BYTE PTR [00067h]  ; [F7217: 26 A0 67 00]
    CMP      AL, 00041h  ; [F721B: 3C 41]
    JZ       loc_39f9  ; [F721D: 74 1A]
    CMP      AL, 00042h  ; [F721F: 3C 42]
    JZ       loc_39f9  ; [F7221: 74 16]
    CMP      AL, 00000h  ; [F7223: 3C 00]
    JNZ      loc_39f5  ; [F7225: 75 0E]
    MOV      AH, 00000h  ; [F7227: B4 00]
    MOV      AL, 00019h  ; [F7229: B0 19]
    CALL     nvram_read_byte_al  ; [F722B: E8 CC 01]
    CALL     validate_boot_device_char  ; [F722E: E8 AD FE]
    AND      AL, 0000Eh  ; [F7231: 24 0E]
    JZ       loc_39f9  ; [F7233: 74 04]
loc_39f5:
    MOV      DX, 00290h  ; [F7235: BA 90 02]
    OUT      DX, AL  ; [F7238: EE]
loc_39f9:
    POP      DS  ; [F7239: 1F]
    POP      ES  ; [F723A: 07]
    RETN  ; [F723B: C3]

; ----------------------------------------------------------------------------
; fdc_wait_ready_timeout (ROM: 723Ch, FB84:39FCh)
; ----------------------------------------------------------------------------
fdc_wait_ready_timeout:
    MOV      CX, 00005h  ; [F723C: B9 05 00]
loc_39ff:
    PUSH     DX  ; [F723F: 52]
    PUSH     CX  ; [F7240: 51]
    MOV      AL, 00000h  ; [F7241: B0 00]
    MOV      DX, 00280h  ; [F7243: BA 80 02]
    OUT      DX, AL  ; [F7246: EE]
    CALL     fdc_wait_cmd_done  ; [F7247: E8 87 00]
    POP      CX  ; [F724A: 59]
    POP      DX  ; [F724B: 5A]
    TEST     AL, 00004h  ; [F724C: A8 04]
    JZ       loc_3a12  ; [F724E: 74 02]
    CLC  ; [F7250: F8]
    RETN  ; [F7251: C3]

loc_3a12:
    PUSH     CX  ; [F7252: 51]
    MOV      CX, 00009h  ; [F7253: B9 09 00]
    LOOP     $  ; [F7256: E2 FE]
    POP      CX  ; [F7258: 59]
    LOOP     loc_39ff  ; [F7259: E2 E4]
    STC  ; [F725B: F9]
    RETN  ; [F725C: C3]

; ----------------------------------------------------------------------------
; fdc_seek_to_track (ROM: 725Dh, FB84:3A1Dh)
; Sammenligner WD2797 track-reg mod var_fdc_req_track og udfoerer op til 5 seek-forsoeg
; ----------------------------------------------------------------------------
fdc_seek_to_track:
    MOV      CX, 00005h  ; [F725D: B9 05 00]
    PUSH     DX  ; [F7260: 52]
    MOV      DX, 00282h  ; [F7261: BA 82 02]
    IN       AL, DX  ; [F7264: EC]
    CMP      AL, BYTE PTR [00000h]  ; [F7265: 3A 06 00 00]
    POP      DX  ; [F7269: 5A]
    JNZ      loc_3a2e  ; [F726A: 75 02]
    CLC  ; [F726C: F8]
    RETN  ; [F726D: C3]

loc_3a2e:
    PUSH     DX  ; [F726E: 52]
    PUSH     CX  ; [F726F: 51]
    MOV      AL, BYTE PTR [00000h]  ; [F7270: A0 00 00]
    MOV      DX, 00286h  ; [F7273: BA 86 02]
    OUT      DX, AL  ; [F7276: EE]
    MOV      AL, 0001Ch  ; [F7277: B0 1C]
    MOV      DX, 00280h  ; [F7279: BA 80 02]
    OUT      DX, AL  ; [F727C: EE]
    CALL     fdc_wait_cmd_done  ; [F727D: E8 51 00]
    POP      CX  ; [F7280: 59]
    POP      DX  ; [F7281: 5A]
    TEST     AL, 00099h  ; [F7282: A8 99]
    JZ       loc_3a53  ; [F7284: 74 0D]
    PUSH     CX  ; [F7286: 51]
    PUSH     AX  ; [F7287: 50]
    CALL     fdc_wait_ready_timeout  ; [F7288: E8 B1 FF]
    POP      AX  ; [F728B: 58]
    POP      CX  ; [F728C: 59]
    JC       loc_3a51  ; [F728D: 72 02]
    LOOP     loc_3a2e  ; [F728F: E2 DD]
loc_3a51:
    STC  ; [F7291: F9]
    RETN  ; [F7292: C3]

loc_3a53:
    CLC  ; [F7293: F8]
    RETN  ; [F7294: C3]

; ----------------------------------------------------------------------------
; fdc_read_sector_dma (ROM: 7295h, FB84:3A55h)
; ----------------------------------------------------------------------------
fdc_read_sector_dma:
    MOV      CX, 0000Ah  ; [F7295: B9 0A 00]
    MOV      BYTE PTR [00003h], AL  ; [F7298: A2 03 00]
loc_3a5b:
    PUSH     DX  ; [F729B: 52]
    PUSH     CX  ; [F729C: 51]
    MOV      AX, 00286h  ; [F729D: B8 86 02]
    MOV      CX, BX  ; [F72A0: 8B CB]
    CALL     dma0_program_fdc_read  ; [F72A2: E8 FE 00]
    MOV      DX, 00284h  ; [F72A5: BA 84 02]
    MOV      AL, BYTE PTR [00002h]  ; [F72A8: A0 02 00]
    OUT      DX, AL  ; [F72AB: EE]
    MOV      DX, 00280h  ; [F72AC: BA 80 02]
    MOV      AL, BYTE PTR [00003h]  ; [F72AF: A0 03 00]
    OUT      DX, AL  ; [F72B2: EE]
    CALL     fdc_wait_dma_transfer_done  ; [F72B3: E8 4D 00]
    POP      CX  ; [F72B6: 59]
    POP      DX  ; [F72B7: 5A]
    TEST     AL, 00010h  ; [F72B8: A8 10]
    JZ       loc_3a87  ; [F72BA: 74 0B]
    PUSH     AX  ; [F72BC: 50]
    MOV      DX, WORD PTR [0000Fh]  ; [F72BD: 8B 16 0F 00]
    IN       AX, DX  ; [F72C1: ED]
    OR       AX, AX  ; [F72C2: 0B C0]
    POP      AX  ; [F72C4: 58]
    JNZ      loc_3a8b  ; [F72C5: 75 04]
loc_3a87:
    TEST     AL, 0008Fh  ; [F72C7: A8 8F]
    JZ       loc_3a8f  ; [F72C9: 74 04]
loc_3a8b:
    LOOP     loc_3a5b  ; [F72CB: E2 CE]
    STC  ; [F72CD: F9]
    RETN  ; [F72CE: C3]

loc_3a8f:
    CLC  ; [F72CF: F8]
    RETN  ; [F72D0: C3]

; ----------------------------------------------------------------------------
; fdc_wait_cmd_done (ROM: 72D1h, FB84:3A91h)
; Poller WD2797 BUSY-bit 0 med timeout; sender Force Interrupt (D8h) ved timeout
; ----------------------------------------------------------------------------
fdc_wait_cmd_done:
    PUSH     CX  ; [F72D1: 51]
    PUSH     DX  ; [F72D2: 52]
    MOV      DX, 00280h  ; [F72D3: BA 80 02]
    MOV      CX, 0000Bh  ; [F72D6: B9 0B 00]
    LOOP     $  ; [F72D9: E2 FE]
    MOV      CX, 0FFFFh  ; [F72DB: B9 FF FF]
loc_3a9e:
    IN       AL, DX  ; [F72DE: EC]
    TEST     AL, 00001h  ; [F72DF: A8 01]
    JZ       loc_3ac0  ; [F72E1: 74 1D]
    LOOP     loc_3a9e  ; [F72E3: E2 F9]
    MOV      DX, 00280h  ; [F72E5: BA 80 02]
    MOV      AL, 000D8h  ; [F72E8: B0 D8]
    OUT      DX, AL  ; [F72EA: EE]
    MOV      CX, 00009h  ; [F72EB: B9 09 00]
    LOOP     $  ; [F72EE: E2 FE]
    IN       AL, DX  ; [F72F0: EC]
    PUSH     AX  ; [F72F1: 50]
    MOV      CX, 00009h  ; [F72F2: B9 09 00]
    LOOP     $  ; [F72F5: E2 FE]
    MOV      AL, 000D0h  ; [F72F7: B0 D0]
    OUT      DX, AL  ; [F72F9: EE]
    MOV      CX, 00009h  ; [F72FA: B9 09 00]
    LOOP     $  ; [F72FD: E2 FE]
    POP      AX  ; [F72FF: 58]
loc_3ac0:
    POP      DX  ; [F7300: 5A]
    POP      CX  ; [F7301: 59]
    RETN  ; [F7302: C3]

; ----------------------------------------------------------------------------
; fdc_wait_dma_transfer_done (ROM: 7303h, FB84:3AC3h)
; Venter til WD2797 BUSY=0 eller 80186 DMA0 transfer-count naar 0
; ----------------------------------------------------------------------------
fdc_wait_dma_transfer_done:
    PUSH     CX  ; [F7303: 51]
    PUSH     DX  ; [F7304: 52]
    MOV      CX, 00009h  ; [F7305: B9 09 00]
    LOOP     $  ; [F7308: E2 FE]
loc_3aca:
    MOV      DX, 00280h  ; [F730A: BA 80 02]
    IN       AL, DX  ; [F730D: EC]
    TEST     AL, 00001h  ; [F730E: A8 01]
    JZ       loc_3af1  ; [F7310: 74 1F]
    MOV      DX, WORD PTR [0000Fh]  ; [F7312: 8B 16 0F 00]
    IN       AX, DX  ; [F7316: ED]
    CMP      AX, WORD PTR 00000h  ; [F7317: 3D 00 00]
    JNZ      loc_3aca  ; [F731A: 75 EE]
    MOV      DX, 00280h  ; [F731C: BA 80 02]
    MOV      AL, 000D8h  ; [F731F: B0 D8]
    OUT      DX, AL  ; [F7321: EE]
    MOV      CX, 00009h  ; [F7322: B9 09 00]
    LOOP     $  ; [F7325: E2 FE]
    MOV      AL, 000D0h  ; [F7327: B0 D0]
    OUT      DX, AL  ; [F7329: EE]
    MOV      CX, 00009h  ; [F732A: B9 09 00]
    LOOP     $  ; [F732D: E2 FE]
    XOR      AX, AX  ; [F732F: 33 C0]
loc_3af1:
    POP      DX  ; [F7331: 5A]
    POP      CX  ; [F7332: 59]
    RETN  ; [F7333: C3]

; ----------------------------------------------------------------------------
; fdc_parse_boot_dpb (ROM: 7334h, FB84:3AF4h)
; Beregner sektor-, spor-, blok- og directory-geometri fra bootsektorens DPB (3600:00C7h..00D6h)
; ----------------------------------------------------------------------------
fdc_parse_boot_dpb:
    MOV      AX, 00001h  ; [F7334: B8 01 00]
    MOV      CL, BYTE PTR [000D6h]  ; [F7337: 8A 0E D6 00]
    SHL      AX, CL  ; [F733B: D3 E0]
    MOV      CX, 00080h  ; [F733D: B9 80 00]
    MUL      CX  ; [F7340: F7 E1]
    MOV      ES:WORD PTR [0006Bh], AX  ; [F7342: 26 A3 6B 00]
    MOV      CX, WORD PTR [000C7h]  ; [F7346: 8B 0E C7 00]
    MOV      ES:BYTE PTR [0006Ah], CL  ; [F734A: 26 88 0E 6A 00]
    MUL      CX  ; [F734F: F7 E1]
    MOV      ES:WORD PTR [0006Dh], AX  ; [F7351: 26 A3 6D 00]
    MOV      AX, 00001h  ; [F7355: B8 01 00]
    MOV      CL, BYTE PTR [000C9h]  ; [F7358: 8A 0E C9 00]
    SHL      AX, CL  ; [F735C: D3 E0]
    MOV      CX, 00080h  ; [F735E: B9 80 00]
    MUL      CX  ; [F7361: F7 E1]
    MOV      ES:WORD PTR [0007Ah], AX  ; [F7363: 26 A3 7A 00]
    MOV      AX, WORD PTR [000CEh]  ; [F7367: A1 CE 00]
    INC      AX  ; [F736A: 40]
    MOV      ES:WORD PTR [0006Fh], AX  ; [F736B: 26 A3 6F 00]
    MOV      CX, 00020h  ; [F736F: B9 20 00]
    MUL      CX  ; [F7372: F7 E1]
    MOV      ES:WORD PTR [00073h], AX  ; [F7374: 26 A3 73 00]
    MOV      DX, 00000h  ; [F7378: BA 00 00]
    MOV      CX, ES:WORD PTR [0006Bh]  ; [F737B: 26 8B 0E 6B 00]
    DIV      CX  ; [F7380: F7 F1]
    CMP      DX, 00000h  ; [F7382: 83 FA 00]
    JZ       loc_3b48  ; [F7385: 74 01]
    INC      AX  ; [F7387: 40]
loc_3b48:
    MOV      ES:WORD PTR [00071h], AX  ; [F7388: 26 A3 71 00]
    MOV      AL, BYTE PTR [000CBh]  ; [F738C: A0 CB 00]
    MOV      ES:BYTE PTR [00079h], AL  ; [F738F: 26 A2 79 00]
    MOV      AX, ES:WORD PTR [0007Ah]  ; [F7393: 26 A1 7A 00]
    XOR      DX, DX  ; [F7397: 33 D2]
    DIV      ES:WORD PTR [0006Bh]  ; [F7399: 26 F7 36 6B 00]
    MOV      ES:WORD PTR [0007Eh], AX  ; [F739E: 26 A3 7E 00]
    RETN  ; [F73A2: C3]

; ----------------------------------------------------------------------------
; dma0_program_fdc_read (ROM: 73A3h, FB84:3B63h)
; Programmerer 80186 DMA kanal 0 registre (3600:0004h..0011h) til FDC-sektorlaesning
; ----------------------------------------------------------------------------
dma0_program_fdc_read:
    PUSH     DX  ; [F73A3: 52]
    PUSH     CX  ; [F73A4: 51]
    PUSH     AX  ; [F73A5: 50]
    MOV      DX, WORD PTR [00009h]  ; [F73A6: 8B 16 09 00]
    MOV      AX, WORD PTR [00004h]  ; [F73AA: A1 04 00]
    OUT      DX, AX  ; [F73AD: EF]
    MOV      DX, WORD PTR [00007h]  ; [F73AE: 8B 16 07 00]
    XOR      AH, AH  ; [F73B2: 32 E4]
    MOV      AL, BYTE PTR [00006h]  ; [F73B4: A0 06 00]
    OUT      DX, AX  ; [F73B7: EF]
    MOV      DX, WORD PTR [0000Dh]  ; [F73B8: 8B 16 0D 00]
    POP      AX  ; [F73BC: 58]
    OUT      DX, AX  ; [F73BD: EF]
    XOR      AX, AX  ; [F73BE: 33 C0]
    MOV      DX, WORD PTR [0000Bh]  ; [F73C0: 8B 16 0B 00]
    OUT      DX, AX  ; [F73C4: EF]
    MOV      DX, WORD PTR [0000Fh]  ; [F73C5: 8B 16 0F 00]
    POP      AX  ; [F73C9: 58]
    OUT      DX, AX  ; [F73CA: EF]
    MOV      DX, WORD PTR [00011h]  ; [F73CB: 8B 16 11 00]
    MOV      AX, 0AE66h  ; [F73CF: B8 66 AE]
    OUT      DX, AX  ; [F73D2: EF]
    POP      DX  ; [F73D3: 5A]
    RETN  ; [F73D4: C3]

; ----------------------------------------------------------------------------
; ppi_portc_set_bits_2_3 (ROM: 73D5h, FB84:3B95h)
; Opdaterer bit 2-3 i 8255 PPI Port C (0074h) med vaerdien i AH
; ----------------------------------------------------------------------------
ppi_portc_set_bits_2_3:
    PUSH     CX  ; [F73D5: 51]
    MOV      CH, 000F3h  ; [F73D6: B5 F3]
    IN       AL, 00074h  ; [F73D8: E4 74]
    AND      AL, CH  ; [F73DA: 22 C5]
    OR       AL, AH  ; [F73DC: 0A C4]
    OUT      00074h, AL  ; [F73DE: E6 74]
    POP      CX  ; [F73E0: 59]
    RETN  ; [F73E1: C3]

; ----------------------------------------------------------------------------
; fdc_compute_geometry (ROM: 73E2h, FB84:3BA2h)
; ----------------------------------------------------------------------------
fdc_compute_geometry:
    MOV      CL, 00004h  ; [F73E2: B1 04]
    ROL      AX, CL  ; [F73E4: D3 C0]
    MOV      CH, AL  ; [F73E6: 8A E8]
    AND      AL, 000F0h  ; [F73E8: 24 F0]
    ADD      AX, BX  ; [F73EA: 03 C3]
    ADC      CH, 00000h  ; [F73EC: 80 D5 00]
    AND      CH, 0000Fh  ; [F73EF: 80 E5 0F]
    MOV      WORD PTR [00004h], AX  ; [F73F2: A3 04 00]
    MOV      BYTE PTR [00006h], CH  ; [F73F5: 88 2E 06 00]
    RETN  ; [F73F9: C3]

; ----------------------------------------------------------------------------
; nvram_read_byte_al (ROM: 73FAh, FB84:3BBAh)
; ----------------------------------------------------------------------------
nvram_read_byte_al:
    PUSH     DX  ; [F73FA: 52]
    PUSH     CX  ; [F73FB: 51]
    PUSH     AX  ; [F73FC: 50]
    CALL     nvram_select_bank_ah  ; [F73FD: E8 1E 00]
    MOV      DX, 00080h  ; [F7400: BA 80 00]
    POP      AX  ; [F7403: 58]
    SHL      AL, 00001h  ; [F7404: D0 E0]
    SHL      AL, 00001h  ; [F7406: D0 E0]
    XOR      AH, AH  ; [F7408: 32 E4]
    ADD      DX, AX  ; [F740A: 03 D0]
    IN       AL, DX  ; [F740C: EC]
    ADD      DX, 00002h  ; [F740D: 83 C2 02]
    XCHG     AH, AL  ; [F7410: 86 E0]
    IN       AL, DX  ; [F7412: EC]
    MOV      CL, 00004h  ; [F7413: B1 04]
    SHL      AH, CL  ; [F7415: D2 E4]
    AND      AL, 0000Fh  ; [F7417: 24 0F]
    OR       AL, AH  ; [F7419: 0A C4]
    POP      CX  ; [F741B: 59]
    POP      DX  ; [F741C: 5A]
    RETN  ; [F741D: C3]

; ----------------------------------------------------------------------------
; nvram_select_bank_ah (ROM: 741Eh, FB84:3BDEh)
; Vaelger NVRAM-bank 0..3 i bit 4-5 paa 8255 PPI Port C (0074h)
; ----------------------------------------------------------------------------
nvram_select_bank_ah:
    MOV      DX, 00074h  ; [F741E: BA 74 00]
    IN       AL, DX  ; [F7421: EC]
    AND      AL, 000CFh  ; [F7422: 24 CF]
    MOV      CL, 00004h  ; [F7424: B1 04]
    SHL      AH, CL  ; [F7426: D2 E4]
    OR       AL, AH  ; [F7428: 0A C4]
    OUT      DX, AL  ; [F742A: EE]
    RETN  ; [F742B: C3]

; ----------------------------------------------------------------------------
; nvram_write_byte_al (ROM: 742Ch, FB84:3BECh)
; ----------------------------------------------------------------------------
nvram_write_byte_al:
    CLI  ; [F742C: FA]
    MOV      DX, 00002h  ; [F742D: BA 02 00]
    MOV      AL, 000FDh  ; [F7430: B0 FD]
    OUT      DX, AL  ; [F7432: EE]
    MOV      DX, 0FF22h  ; [F7433: BA 22 FF]
    MOV      AX, 08000h  ; [F7436: B8 00 80]
    OUT      DX, AX  ; [F7439: EF]
    STI  ; [F743A: FB]
    MOV      AX, 00202h  ; [F743B: B8 02 02]
    CALL     set_cursor_pos  ; [F743E: E8 78 C6]
    MOV      CX, 00032h  ; [F7441: B9 32 00]
    MOV      AL, 00020h  ; [F7444: B0 20]
loc_3c06:
    CALL     conout_char  ; [F7446: E8 8F C6]
    LOOP     loc_3c06  ; [F7449: E2 FB]
    MOV      AX, 00202h  ; [F744B: B8 02 02]
    CALL     set_cursor_pos  ; [F744E: E8 68 C6]
    MOV      CX, 0FFFFh  ; [F7451: B9 FF FF]
    MOV      AX, 031E2h  ; [F7454: B8 E2 31]
    CALL     print_string_es_ax  ; [F7457: E8 92 C7]
    CALL     conout_crlf  ; [F745A: E8 9C 00]
    MOV      BX, 00015h  ; [F745D: BB 15 00]
    XOR      SI, SI  ; [F7460: 33 F6]
    MOV      CX, 00004h  ; [F7462: B9 04 00]
loc_3c25:
    PUSH     CX  ; [F7465: 51]
    CMP      BYTE PTR [BX], 00000h  ; [F7466: 80 3F 00]
    JZ       loc_3c2e  ; [F7469: 74 03]
    CALL     boot_print_media_option_si  ; [F746B: E8 95 00]
loc_3c2e:
    POP      CX  ; [F746E: 59]
    INC      BX  ; [F746F: 43]
    INC      SI  ; [F7470: 46]
    LOOP     loc_3c25  ; [F7471: E2 F2]
    XOR      AX, AX  ; [F7473: 33 C0]
    MOV      ES, AX  ; [F7475: 8E C0]
    CMP      ES:BYTE PTR [0005Dh], 000FFh  ; [F7477: 26 80 3E 5D 00 FF]
    JNZ      loc_3c4b  ; [F747D: 75 0C]
    MOV      SI, 00004h  ; [F747F: BE 04 00]
    CALL     boot_print_media_option_si  ; [F7482: E8 7E 00]
    MOV      SI, 00006h  ; [F7485: BE 06 00]
    CALL     boot_print_media_option_si  ; [F7488: E8 78 00]
loc_3c4b:
    CALL     rom_disk_validate_header  ; [F748B: E8 C5 EB]
    JC       loc_3c56  ; [F748E: 72 06]
    MOV      SI, 00004h  ; [F7490: BE 04 00]
    CALL     boot_print_media_option_si  ; [F7493: E8 6D 00]
loc_3c56:
    MOV      SI, 00007h  ; [F7496: BE 07 00]
    CALL     boot_print_media_option_si  ; [F7499: E8 67 00]
    MOV      SI, 00009h  ; [F749C: BE 09 00]
    CALL     boot_print_media_option_si  ; [F749F: E8 61 00]
    MOV      AX, 01402h  ; [F74A2: B8 02 14]
    CALL     set_cursor_pos  ; [F74A5: E8 11 C6]
    MOV      AX, 03323h  ; [F74A8: B8 23 33]
    MOV      CX, 00008h  ; [F74AB: B9 08 00]
    CALL     print_string_es_ax  ; [F74AE: E8 3B C7]
    PUSH     AX  ; [F74B1: 50]
loc_3c72:
    POP      AX  ; [F74B2: 58]
    CALL     read_key_poll  ; [F74B3: E8 5D C7]
    PUSH     AX  ; [F74B6: 50]
    CMP      AL, 0004Eh  ; [F74B7: 3C 4E]
    JZ       loc_3ca8  ; [F74B9: 74 2D]
    CMP      AL, 00057h  ; [F74BB: 3C 57]
    JZ       loc_3cb0  ; [F74BD: 74 31]
    CMP      AL, 0004Ch  ; [F74BF: 3C 4C]
    JZ       loc_3cb0  ; [F74C1: 74 2D]
    CMP      AL, 0004Bh  ; [F74C3: 3C 4B]
    JZ       loc_3cb0  ; [F74C5: 74 29]
    CMP      AL, 0004Dh  ; [F74C7: 3C 4D]
    JZ       loc_3cb0  ; [F74C9: 74 25]
    SUB      AL, 00041h  ; [F74CB: 2C 41]
    CMP      AL, 00003h  ; [F74CD: 3C 03]
    JG       loc_3c72  ; [F74CF: 7F E1]
    CMP      AL, 00000h  ; [F74D1: 3C 00]
    JC       loc_3c72  ; [F74D3: 72 DD]
    MOV      BX, 00015h  ; [F74D5: BB 15 00]
    DB  0D7h  ; XLAT: `XLAT` aleine gir ERROR NO 7 og `XLAT BYTE PTR BX+AL` ERROR NO 8 (maalt p17/p21); ASM86s eiga listing viser likevel korrekt 0D7h for den siste formen, men felet taler imot å bruke han  ; [F74D8: D7]
    CMP      AL, 00000h  ; [F74D9: 3C 00]
    JZ       loc_3c72  ; [F74DB: 74 D5]
    POP      AX  ; [F74DD: 58]
    PUSH     AX  ; [F74DE: 50]
    CALL     conout_char  ; [F74DF: E8 F6 C5]
    POP      AX  ; [F74E2: 58]
    MOV      ES:BYTE PTR [00067h], AL  ; [F74E3: 26 A2 67 00]
    RETN  ; [F74E7: C3]

loc_3ca8:
    CMP      ES:BYTE PTR [0005Dh], 000FFh  ; [F74E8: 26 80 3E 5D 00 FF]
    JNZ      loc_3c72  ; [F74EE: 75 C2]
loc_3cb0:
    CALL     conout_char  ; [F74F0: E8 E5 C5]
    POP      AX  ; [F74F3: 58]
    MOV      ES:BYTE PTR [00067h], AL  ; [F74F4: 26 A2 67 00]
    RETN  ; [F74F8: C3]

; ----------------------------------------------------------------------------
; conout_crlf (ROM: 74F9h, FB84:3CB9h)
; Udskriver CR+LF (31F5h) til konsollen via print_string_es_ax
; ----------------------------------------------------------------------------
conout_crlf:
    MOV      AX, 031F5h  ; [F74F9: B8 F5 31]
    MOV      CX, 0FFFFh  ; [F74FC: B9 FF FF]
    CALL     print_string_es_ax  ; [F74FF: E8 EA C6]
    RETN  ; [F7502: C3]

; ----------------------------------------------------------------------------
; boot_print_media_option_si (ROM: 7503h, FB84:3CC3h)
; Slaar boot-menupunkt SI op i boot_media_ptr_table (31F7h) og udskriver linje + CRLF
; ----------------------------------------------------------------------------
boot_print_media_option_si:
    PUSH     DS  ; [F7503: 1E]
    PUSH     BX  ; [F7504: 53]
    PUSH     AX  ; [F7505: 50]
    PUSH     SI  ; [F7506: 56]
    MOV      AX, 0F800h  ; [F7507: B8 00 F8]
    MOV      DS, AX  ; [F750A: 8E D8]
    SHL      SI, 00001h  ; [F750C: D1 E6]
    MOV      BX, 031F7h  ; [F750E: BB F7 31]
    MOV      CX, 0FFFFh  ; [F7511: B9 FF FF]
    MOV      AX, WORD PTR [BX+SI]  ; [F7514: 8B 00]
    CALL     print_string_es_ax  ; [F7516: E8 D3 C6]
    CALL     conout_crlf  ; [F7519: E8 DD FF]
    POP      SI  ; [F751C: 5E]
    POP      AX  ; [F751D: 58]
    POP      BX  ; [F751E: 5B]
    POP      DS  ; [F751F: 1F]
    RETN  ; [F7520: C3]

; ----------------------------------------------------------------------------
; fdc_check_status (ROM: 7521h, FB84:3CE1h)
; ----------------------------------------------------------------------------
fdc_check_status:
    PUSH     AX  ; [F7521: 50]
    PUSH     SI  ; [F7522: 56]
    MOV      SI, 000B5h  ; [F7523: BE B5 00]
    CLD  ; [F7526: FC]
    LODSB  ; [F7527: AC]
    CMP      AL, 00052h  ; [F7528: 3C 52]
    JNZ      loc_3d09  ; [F752A: 75 1D]
    LODSB  ; [F752C: AC]
    CMP      AL, 00043h  ; [F752D: 3C 43]
    JNZ      loc_3d09  ; [F752F: 75 18]
    LODSB  ; [F7531: AC]
    CMP      AL, 00037h  ; [F7532: 3C 37]
    JNZ      loc_3d09  ; [F7534: 75 13]
    LODSB  ; [F7536: AC]
    CMP      AL, 00035h  ; [F7537: 3C 35]
    JNZ      loc_3d09  ; [F7539: 75 0E]
    LODSB  ; [F753B: AC]
    CMP      AL, 00039h  ; [F753C: 3C 39]
    JNZ      loc_3d09  ; [F753E: 75 09]
    LODSB  ; [F7540: AC]
    CMP      AL, 00020h  ; [F7541: 3C 20]
    JNZ      loc_3d09  ; [F7543: 75 04]
    POP      SI  ; [F7545: 5E]
    POP      AX  ; [F7546: 58]
    CLC  ; [F7547: F8]
    RETN  ; [F7548: C3]

loc_3d09:
    POP      SI  ; [F7549: 5E]
    POP      AX  ; [F754A: 58]
    STC  ; [F754B: F9]
    RETN  ; [F754C: C3]

; ----------------------------------------------------------------------------
; fdc_motor_off (ROM: 754Dh, FB84:3D0Dh)
; ----------------------------------------------------------------------------
fdc_motor_off:
    PUSH     AX  ; [F754D: 50]
    PUSH     CX  ; [F754E: 51]
    MOV      AX, 03000h  ; [F754F: B8 00 30]
    CALL     set_cursor_pos  ; [F7552: E8 64 C5]
    MOV      CX, 00050h  ; [F7555: B9 50 00]
loc_3d18:
    XOR      AX, AX  ; [F7558: 33 C0]
    MOV      AL, 00020h  ; [F755A: B0 20]
    CALL     conout_char  ; [F755C: E8 79 C5]
    LOOP     loc_3d18  ; [F755F: E2 F7]
    POP      CX  ; [F7561: 59]
    POP      AX  ; [F7562: 58]
    RETN  ; [F7563: C3]

; ----------------------------------------------------------------------------
; fdc_release_bus (ROM: 7564h, FB84:3D24h)
; ----------------------------------------------------------------------------
fdc_release_bus:
    PUSH     AX  ; [F7564: 50]
    PUSH     CX  ; [F7565: 51]
    MOV      AX, 00000h  ; [F7566: B8 00 00]
    ADD      AX, 00100h  ; [F7569: 05 00 01]
    CALL     set_cursor_pos  ; [F756C: E8 4A C5]
    MOV      CX, 00780h  ; [F756F: B9 80 07]
    XOR      AX, AX  ; [F7572: 33 C0]
    MOV      AL, 00020h  ; [F7574: B0 20]
loc_3d36:
    CALL     conout_char  ; [F7576: E8 5F C5]
    LOOP     loc_3d36  ; [F7579: E2 FB]
    POP      CX  ; [F757B: 59]
    POP      AX  ; [F757C: 58]
    RETN  ; [F757D: C3]

; ----------------------------------------------------------------------------
; fdc_reserve_bus (ROM: 757Eh, FB84:3D3Eh)
; ----------------------------------------------------------------------------
fdc_reserve_bus:
    CMP      AL, 00006h  ; [F757E: 3C 06]
    JNZ      loc_3d47  ; [F7580: 75 05]
    CMP      AL, 00008h  ; [F7582: 3C 08]
    JNZ      loc_3d47  ; [F7584: 75 01]
    RETN  ; [F7586: C3]

loc_3d47:
    PUSH     DS  ; [F7587: 1E]
    PUSH     BX  ; [F7588: 53]
    PUSH     CX  ; [F7589: 51]
    PUSH     SI  ; [F758A: 56]
    PUSH     AX  ; [F758B: 50]
    MOV      AX, 00200h  ; [F758C: B8 00 02]
    CALL     set_cursor_pos  ; [F758F: E8 27 C5]
    MOV      AX, 031D4h  ; [F7592: B8 D4 31]
    MOV      CX, 0000Eh  ; [F7595: B9 0E 00]
    CALL     print_string_es_ax  ; [F7598: E8 51 C6]
    POP      SI  ; [F759B: 5E]
    PUSH     SI  ; [F759C: 56]
    MOV      AX, 0F800h  ; [F759D: B8 00 F8]
    MOV      DS, AX  ; [F75A0: 8E D8]
    MOV      BX, 031F7h  ; [F75A2: BB F7 31]
    SHL      SI, 00001h  ; [F75A5: D1 E6]
    MOV      AX, WORD PTR [BX+SI]  ; [F75A7: 8B 00]
    CMP      AX, WORD PTR 00000h  ; [F75A9: 3D 00 00]
    JZ       loc_3d77  ; [F75AC: 74 09]
    ADD      AX, WORD PTR 00003h  ; [F75AE: 05 03 00]
    MOV      CX, 0FFFFh  ; [F75B1: B9 FF FF]
    CALL     print_string_es_ax  ; [F75B4: E8 35 C6]
loc_3d77:
    POP      AX  ; [F75B7: 58]
    POP      SI  ; [F75B8: 5E]
    POP      CX  ; [F75B9: 59]
    POP      BX  ; [F75BA: 5B]
    POP      DS  ; [F75BB: 1F]
    RETN  ; [F75BC: C3]

; ----------------------------------------------------------------------------
; nvram_load_64_bytes_to_buf (ROM: 75BDh, FB84:3D7Dh)
; Laeser 64 bytes fra NVRAM bank 0+1 til skyggebuffer ved 0000:648Dh
; ----------------------------------------------------------------------------
nvram_load_64_bytes_to_buf:
    MOV      CX, 00040h  ; [F75BD: B9 40 00]
    MOV      BX, 0648Dh  ; [F75C0: BB 8D 64]
    XOR      AX, AX  ; [F75C3: 33 C0]
loc_3d85:
    CMP      CX, 00020h  ; [F75C5: 83 F9 20]
    JNZ      loc_3d8e  ; [F75C8: 75 04]
    MOV      AH, 00001h  ; [F75CA: B4 01]
    XOR      AL, AL  ; [F75CC: 32 C0]
loc_3d8e:
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F75CE: 60]
    CALL     nvram_read_byte_al  ; [F75CF: E8 28 FE]
    MOV      BYTE PTR [BX], AL  ; [F75D2: 88 07]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F75D4: 61]
    INC      BX  ; [F75D5: 43]
    INC      AX  ; [F75D6: 40]
    LOOP     loc_3d85  ; [F75D7: E2 EC]
    RETN  ; [F75D9: C3]

; ----------------------------------------------------------------------------
; nvram_save_63_bytes_from_buf (ROM: 75DAh, FB84:3D9Ah)
; Skriver 63 bytes fra skyggebuffer ved 0000:648Eh tilbage til NVRAM bank 0+1
; ----------------------------------------------------------------------------
nvram_save_63_bytes_from_buf:
    MOV      CX, 0003Fh  ; [F75DA: B9 3F 00]
    MOV      BX, 0648Eh  ; [F75DD: BB 8E 64]
    XOR      AX, AX  ; [F75E0: 33 C0]
    INC      AL  ; [F75E2: FE C0]
loc_3da4:
    CMP      CX, 00020h  ; [F75E4: 83 F9 20]
    JNZ      loc_3dad  ; [F75E7: 75 04]
    MOV      AH, 00001h  ; [F75E9: B4 01]
    XOR      AL, AL  ; [F75EB: 32 C0]
loc_3dad:
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F75ED: 60]
    MOV      CL, BYTE PTR [BX]  ; [F75EE: 8A 0F]
    CALL     boot_setup_memory_params  ; [F75F0: E8 88 00]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F75F3: 61]
    INC      BX  ; [F75F4: 43]
    INC      AL  ; [F75F5: FE C0]
    LOOP     loc_3da4  ; [F75F7: E2 EB]
    RETN  ; [F75F9: C3]

; ----------------------------------------------------------------------------
; nvram_compute_checksum (ROM: 75FAh, FB84:3DBAh)
; Beregner 8-bit kontrolsum i BL over NVRAM bank 0..2
; ----------------------------------------------------------------------------
nvram_compute_checksum:
    PUSH     AX  ; [F75FA: 50]
    MOV      AX, 00000h  ; [F75FB: B8 00 00]
    MOV      BL, 00000h  ; [F75FE: B3 00]
    MOV      BH, 00003h  ; [F7600: B7 03]
    MOV      CX, 00020h  ; [F7602: B9 20 00]
loc_3dc5:
    PUSH     AX  ; [F7605: 50]
    CALL     nvram_read_byte_al  ; [F7606: E8 F1 FD]
    ADD      BL, AL  ; [F7609: 02 D8]
    POP      AX  ; [F760B: 58]
    INC      AL  ; [F760C: FE C0]
    LOOP     loc_3dc5  ; [F760E: E2 F5]
    INC      AH  ; [F7610: FE C4]
    XOR      AL, AL  ; [F7612: 32 C0]
    MOV      CX, 00020h  ; [F7614: B9 20 00]
    DEC      BH  ; [F7617: FE CF]
    JNZ      loc_3dc5  ; [F7619: 75 EA]
    CMP      BL, 000AAh  ; [F761B: 80 FB AA]
    JZ       loc_3de3  ; [F761E: 74 03]
    STC  ; [F7620: F9]
    POP      AX  ; [F7621: 58]
    RETN  ; [F7622: C3]

loc_3de3:
    CLC  ; [F7623: F8]
    POP      AX  ; [F7624: 58]
    RETN  ; [F7625: C3]

; ----------------------------------------------------------------------------
; nvram_load_factory_defaults (ROM: 7626h, FB84:3DE6h)
; Kopierer 63 standard-NVRAM bytes fra ROM (350Ch) til skyggebuffer ved 0000:648Eh
; ----------------------------------------------------------------------------
nvram_load_factory_defaults:
    MOV      CX, 0003Fh  ; [F7626: B9 3F 00]
    MOV      DX, 0648Eh  ; [F7629: BA 8E 64]
    MOV      BX, 0350Ch  ; [F762C: BB 0C 35]
loc_3def:
    MOV      AX, ES:WORD PTR [BX]  ; [F762F: 26 8B 07]
    PUSH     BX  ; [F7632: 53]
    MOV      BX, DX  ; [F7633: 8B DA]
    MOV      WORD PTR [BX], AX  ; [F7635: 89 07]
    POP      BX  ; [F7637: 5B]
    INC      DX  ; [F7638: 42]
    INC      BX  ; [F7639: 43]
    LOOP     loc_3def  ; [F763A: E2 F3]
    RETN  ; [F763C: C3]

; ----------------------------------------------------------------------------
; nvram_clear_all_4_banks (ROM: 763Dh, FB84:3DFDh)
; Nulstiller samtlige 4 NVRAM-banker (4 x 64 bytes) og genvaelger bank 0
; ----------------------------------------------------------------------------
nvram_clear_all_4_banks:
    XOR      AH, AH  ; [F763D: 32 E4]
    CALL     nvram_select_bank_ah  ; [F763F: E8 DC FD]
    CALL     nvram_zero_current_bank  ; [F7642: E8 27 00]
    MOV      AH, 00001h  ; [F7645: B4 01]
    CALL     nvram_select_bank_ah  ; [F7647: E8 D4 FD]
    CALL     nvram_zero_current_bank  ; [F764A: E8 1F 00]
    MOV      AH, 00002h  ; [F764D: B4 02]
    CALL     nvram_select_bank_ah  ; [F764F: E8 CC FD]
    CALL     nvram_zero_current_bank  ; [F7652: E8 17 00]
    MOV      AH, 00003h  ; [F7655: B4 03]
    CALL     nvram_select_bank_ah  ; [F7657: E8 C4 FD]
    CALL     nvram_zero_current_bank  ; [F765A: E8 0F 00]
    XOR      AH, AH  ; [F765D: 32 E4]
    CALL     nvram_select_bank_ah  ; [F765F: E8 BC FD]
    MOV      DX, 00080h  ; [F7662: BA 80 00]
    MOV      AL, 0000Ah  ; [F7665: B0 0A]
    OUT      DX, AL  ; [F7667: EE]
    INC      DX  ; [F7668: 42]
    INC      DX  ; [F7669: 42]
    OUT      DX, AL  ; [F766A: EE]
    RETN  ; [F766B: C3]

; ----------------------------------------------------------------------------
; nvram_zero_current_bank (ROM: 766Ch, FB84:3E2Ch)
; Nulstiller 64 bytes i aktiv NVRAM-bank via port 0080h..00FEh
; ----------------------------------------------------------------------------
nvram_zero_current_bank:
    MOV      DX, 00080h  ; [F766C: BA 80 00]
    XOR      AL, AL  ; [F766F: 32 C0]
    MOV      CX, 00040h  ; [F7671: B9 40 00]
loc_3e34:
    OUT      DX, AL  ; [F7674: EE]
    ADD      DX, 00002h  ; [F7675: 83 C2 02]
    LOOP     loc_3e34  ; [F7678: E2 FA]
    RETN  ; [F767A: C3]

; ----------------------------------------------------------------------------
; boot_setup_memory_params (ROM: 767Bh, FB84:3E3Bh)
; ----------------------------------------------------------------------------
boot_setup_memory_params:
    PUSH     DX  ; [F767B: 52]
    PUSH     BX  ; [F767C: 53]
    PUSH     CX  ; [F767D: 51]
    PUSH     AX  ; [F767E: 50]
    CALL     nvram_read_byte_al  ; [F767F: E8 78 FD]
    MOV      BL, AL  ; [F7682: 8A D8]
    MOV      AH, 00000h  ; [F7684: B4 00]
    MOV      AL, 00000h  ; [F7686: B0 00]
    CALL     nvram_read_byte_al  ; [F7688: E8 6F FD]
    MOV      BH, AL  ; [F768B: 8A F8]
    POP      AX  ; [F768D: 58]
    PUSH     AX  ; [F768E: 50]
    CALL     nvram_select_bank_ah  ; [F768F: E8 8C FD]
    POP      AX  ; [F7692: 58]
    MOV      DX, 00080h  ; [F7693: BA 80 00]
    SHL      AL, 00001h  ; [F7696: D0 E0]
    SHL      AL, 00001h  ; [F7698: D0 E0]
    XOR      AH, AH  ; [F769A: 32 E4]
    ADD      DX, AX  ; [F769C: 03 D0]
    POP      CX  ; [F769E: 59]
    PUSH     CX  ; [F769F: 51]
    MOV      AL, CL  ; [F76A0: 8A C1]
    MOV      CL, 00004h  ; [F76A2: B1 04]
    SHR      AL, CL  ; [F76A4: D2 E8]
    OUT      DX, AL  ; [F76A6: EE]
    POP      CX  ; [F76A7: 59]
    MOV      AL, CL  ; [F76A8: 8A C1]
    AND      AL, 0000Fh  ; [F76AA: 24 0F]
    ADD      DX, 00002h  ; [F76AC: 83 C2 02]
    OUT      DX, AL  ; [F76AF: EE]
    SUB      BL, CL  ; [F76B0: 2A D9]
    ADD      BH, BL  ; [F76B2: 02 FB]
    MOV      AH, 00000h  ; [F76B4: B4 00]
    CALL     nvram_select_bank_ah  ; [F76B6: E8 65 FD]
    MOV      DX, 00080h  ; [F76B9: BA 80 00]
    MOV      AL, BH  ; [F76BC: 8A C7]
    MOV      CL, 00004h  ; [F76BE: B1 04]
    SHR      AL, CL  ; [F76C0: D2 E8]
    OUT      DX, AL  ; [F76C2: EE]
    MOV      AL, BH  ; [F76C3: 8A C7]
    AND      AL, 0000Fh  ; [F76C5: 24 0F]
    ADD      DX, 00002h  ; [F76C7: 83 C2 02]
    OUT      DX, AL  ; [F76CA: EE]
    POP      BX  ; [F76CB: 5B]
    POP      DX  ; [F76CC: 5A]
    RETN  ; [F76CD: C3]

; ----------------------------------------------------------------------------
; cfg_menu_draw_screen (ROM: 76CEh, FB84:3E8Eh)
; Tegner netvaerks- (354Bh) eller RTC-konfigurationsmenu (2F8Dh) inkl. aktuelle vaerdier
; ----------------------------------------------------------------------------
cfg_menu_draw_screen:
    CALL     fdc_release_bus  ; [F76CE: E8 93 FE]
    MOV      AX, 00000h  ; [F76D1: B8 00 00]
    CALL     set_cursor_pos  ; [F76D4: E8 E2 C3]
    MOV      AX, 0317Ah  ; [F76D7: B8 7A 31]
    MOV      CX, 0FFFFh  ; [F76DA: B9 FF FF]
    CALL     print_string_es_ax  ; [F76DD: E8 0C C5]
    MOV      AX, 00200h  ; [F76E0: B8 00 02]
    MOV      WORD PTR [06488h], AX  ; [F76E3: A3 88 64]
    CALL     set_cursor_pos  ; [F76E6: E8 D0 C3]
    MOV      AX, 037E0h  ; [F76E9: B8 E0 37]
    MOV      CX, 0FFFFh  ; [F76EC: B9 FF FF]
    CALL     print_string_es_ax  ; [F76EF: E8 FA C4]
    ADD      WORD PTR [06488h], 00200h  ; [F76F2: 81 06 88 64 00 02]
    MOV      DI, 0354Bh  ; [F76F8: BF 4B 35]
    CMP      BYTE PTR [0648Ch], 00000h  ; [F76FB: 80 3E 8C 64 00]
    JZ       loc_3ec5  ; [F7700: 74 03]
    MOV      DI, 02F8Dh  ; [F7702: BF 8D 2F]
loc_3ec5:
    MOV      AX, WORD PTR [06488h]  ; [F7705: A1 88 64]
    CALL     set_cursor_pos  ; [F7708: E8 AE C3]
    CMP      ES:BYTE PTR [DI], 000FFh  ; [F770B: 26 80 3D FF]
    JZ       loc_3f0a  ; [F770F: 74 39]
    MOV      AX, DI  ; [F7711: 8B C7]
    MOV      CX, 0FFFFh  ; [F7713: B9 FF FF]
    ADD      AX, WORD PTR 00002h  ; [F7716: 05 02 00]
    PUSH     DI  ; [F7719: 57]
    CALL     print_string_es_ax  ; [F771A: E8 CF C4]
    POP      DI  ; [F771D: 5F]
    CMP      ES:BYTE PTR 0003Ah[DI], 00005h  ; [F771E: 26 80 7D 3A 05]
    JZ       loc_3eff  ; [F7723: 74 1A]
    MOV      AX, WORD PTR [06488h]  ; [F7725: A1 88 64]
    ADD      AX, WORD PTR 00036h  ; [F7728: 05 36 00]
    CALL     set_cursor_pos  ; [F772B: E8 8B C3]
    MOV      BL, ES:BYTE PTR 0003Ah[DI]  ; [F772E: 26 8A 5D 3A]
    XOR      BH, BH  ; [F7732: 32 FF]
    SHL      BX, 00001h  ; [F7734: D1 E3]
    PUSH     DI  ; [F7736: 57]
    XOR      AL, AL  ; [F7737: 32 C0]
    CALL     CS:WORD PTR 03F99h[BX]  ; [F7739: 2E FF 97 99 3F]
    POP      DI  ; [F773E: 5F]
loc_3eff:
    ADD      DI, 0003Ch  ; [F773F: 83 C7 3C]
    ADD      WORD PTR [06488h], 00100h  ; [F7742: 81 06 88 64 00 01]
    JMP SHORT     loc_3ec5  ; [F7748: EB BB]

loc_3f0a:
    RETN  ; [F774A: C3]

; ----------------------------------------------------------------------------
; cfg_menu_prompt_select (ROM: 774Bh, FB84:3F0Bh)
; Afspiller bip, viser Select:-prompt, laeser tast og finder menupost i DI
; ----------------------------------------------------------------------------
cfg_menu_prompt_select:
    MOV      AX, 003E8h  ; [F774B: B8 E8 03]
    CALL     beep_speaker_tone_ax  ; [F774E: E8 89 C5]
    MOV      AX, 01400h  ; [F7751: B8 00 14]
    CALL     set_cursor_pos  ; [F7754: E8 62 C3]
    MOV      AX, 0380Fh  ; [F7757: B8 0F 38]
    MOV      CX, 0FFFFh  ; [F775A: B9 FF FF]
    CALL     print_string_es_ax  ; [F775D: E8 8C C4]
    CALL     read_key_poll  ; [F7760: E8 B0 C4]
    MOV      DI, 0354Bh  ; [F7763: BF 4B 35]
    CMP      BYTE PTR [0648Ch], 00000h  ; [F7766: 80 3E 8C 64 00]
    JZ       loc_3f30  ; [F776B: 74 03]
    MOV      DI, 02F8Dh  ; [F776D: BF 8D 2F]
loc_3f30:
    CMP      ES:BYTE PTR 0003Bh[DI], AL  ; [F7770: 26 38 45 3B]
    JZ       loc_3f41  ; [F7774: 74 0B]
    ADD      DI, 0003Ch  ; [F7776: 83 C7 3C]
    CMP      ES:BYTE PTR [DI], 000FFh  ; [F7779: 26 80 3D FF]
    JNZ      loc_3f30  ; [F777D: 75 F1]
    JMP SHORT     cfg_menu_prompt_select  ; [F777F: EB CA]

loc_3f41:
    PUSH     DI  ; [F7781: 57]
    CALL     fdc_release_bus  ; [F7782: E8 DF FD]
    MOV      AX, 00000h  ; [F7785: B8 00 00]
    CALL     set_cursor_pos  ; [F7788: E8 2E C3]
    MOV      AX, 0317Ah  ; [F778B: B8 7A 31]
    MOV      CX, 0FFFFh  ; [F778E: B9 FF FF]
    CALL     print_string_es_ax  ; [F7791: E8 58 C4]
    POP      DI  ; [F7794: 5F]
    RETN  ; [F7795: C3]

; ----------------------------------------------------------------------------
; cfg_menu_edit_selected_item (ROM: 7796h, FB84:3F56h)
; Viser redigeringsprompt og dispatcher valgt menupost via menu_format_vector_table
; ----------------------------------------------------------------------------
cfg_menu_edit_selected_item:
    PUSH     DI  ; [F7796: 57]
    CMP      ES:BYTE PTR 0003Ah[DI], 00005h  ; [F7797: 26 80 7D 3A 05]
    JZ       loc_3f88  ; [F779C: 74 2A]
    MOV      AX, 01400h  ; [F779E: B8 00 14]
    CALL     set_cursor_pos  ; [F77A1: E8 15 C3]
    MOV      AX, 0381Ah  ; [F77A4: B8 1A 38]
    MOV      CX, 0FFFFh  ; [F77A7: B9 FF FF]
    CALL     print_string_es_ax  ; [F77AA: E8 3F C4]
    MOV      AX, 00400h  ; [F77AD: B8 00 04]
    CALL     set_cursor_pos  ; [F77B0: E8 06 C3]
    POP      DI  ; [F77B3: 5F]
    PUSH     DI  ; [F77B4: 57]
    MOV      AX, DI  ; [F77B5: 8B C7]
    ADD      AX, WORD PTR 00005h  ; [F77B7: 05 05 00]
    MOV      CX, 0FFFFh  ; [F77BA: B9 FF FF]
    CALL     print_string_es_ax  ; [F77BD: E8 2C C4]
    POP      DI  ; [F77C0: 5F]
    PUSH     DI  ; [F77C1: 57]
    MOV      AX, 00433h  ; [F77C2: B8 33 04]
    CALL     set_cursor_pos  ; [F77C5: E8 F1 C2]
loc_3f88:
    MOV      BL, ES:BYTE PTR 0003Ah[DI]  ; [F77C8: 26 8A 5D 3A]
    XOR      BH, BH  ; [F77CC: 32 FF]
    SHL      BX, 00001h  ; [F77CE: D1 E3]
    MOV      AL, 00001h  ; [F77D0: B0 01]
    CALL     CS:WORD PTR 03F99h[BX]  ; [F77D2: 2E FF 97 99 3F]
    POP      DI  ; [F77D7: 5F]
    RETN  ; [F77D8: C3]

; ----------------------------------------------------------------------------
; menu_format_vector_table (ROM: 77D9h, FB84:3F99h)
; Skærmformat og menu dispatch-tabel for CALL [CS:BX+3F99] (FB84:3EF9, 3F92)
; ----------------------------------------------------------------------------
menu_format_vector_table DW  03FA5h  ; [3F99h] Menu 0 (3FA5h)
    DW  04088h  ; [3F9Bh] Menu 1 (4088h)
    DW  040EAh  ; [3F9Dh] Menu 2 (40EAh)
    DW  04058h  ; [3F9Fh] Menu 3 (4058h)
    DW  0402Fh  ; [3FA1h] Menu 4 (402Fh)
    DW  04164h  ; [3FA3h] Menu 5 (4164h)
; ----------------------------------------------------------------------------
; cfg_field_byte_dec (ROM: 77E5h, FB84:3FA5h)
; Menu handler 0: viser/redigerer 8-bit decimalfelt (inkl. RTC min/max-validering)
; ----------------------------------------------------------------------------
cfg_field_byte_dec:
    PUSH     DI  ; [F77E5: 57]
    PUSH     AX  ; [F77E6: 50]
    MOV      SI, 0648Dh  ; [F77E7: BE 8D 64]
    MOV      AL, ES:BYTE PTR [DI]  ; [F77EA: 26 8A 05]
    MOV      BYTE PTR [0648Bh], AL  ; [F77ED: A2 8B 64]
    XOR      AH, AH  ; [F77F0: 32 E4]
    ADD      SI, AX  ; [F77F2: 03 F0]
    MOV      BL, BYTE PTR [SI]  ; [F77F4: 8A 1C]
    XOR      BH, BH  ; [F77F6: 32 FF]
    POP      AX  ; [F77F8: 58]
    OR       AL, AL  ; [F77F9: 0A C0]
    JNZ      loc_3fc4  ; [F77FB: 75 07]
    MOV      AX, BX  ; [F77FD: 8B C3]
    CALL     conout_dec_word  ; [F77FF: E8 C9 C3]
    POP      DI  ; [F7802: 5F]
    RETN  ; [F7803: C3]

loc_3fc4:
    PUSH     BX  ; [F7804: 53]
    PUSH     SI  ; [F7805: 56]
    MOV      CX, 00001h  ; [F7806: B9 01 00]
    MOV      AX, 03808h  ; [F7809: B8 08 38]
    CALL     prompt_decimal_input  ; [F780C: E8 B9 CF]
    CMP      BYTE PTR [0648Ch], 00001h  ; [F780F: 80 3E 8C 64 01]
    JZ       loc_3ffe  ; [F7814: 74 28]
    CMP      AX, 000FFh  ; [F7816: 3D FF 00]
    JGE      loc_3fe1  ; [F7819: 7D 06]
loc_3fdb:
    POP      SI  ; [F781B: 5E]
    MOV      BYTE PTR [SI], AL  ; [F781C: 88 04]
    POP      BX  ; [F781E: 5B]
    POP      DI  ; [F781F: 5F]
    RETN  ; [F7820: C3]

loc_3fe1:
    MOV      AX, 00433h  ; [F7821: B8 33 04]
    CALL     set_cursor_pos  ; [F7824: E8 92 C2]
    MOV      CX, 0001Dh  ; [F7827: B9 1D 00]
loc_3fea:
    MOV      AL, 00020h  ; [F782A: B0 20]
    CALL     conout_char  ; [F782C: E8 A9 C2]
    LOOP     loc_3fea  ; [F782F: E2 F9]
    MOV      AX, 00433h  ; [F7831: B8 33 04]
    CALL     set_cursor_pos  ; [F7834: E8 82 C2]
    POP      SI  ; [F7837: 5E]
    POP      BX  ; [F7838: 5B]
    POP      DI  ; [F7839: 5F]
    MOV      AL, 00001h  ; [F783A: B0 01]
    JMP SHORT     cfg_field_byte_dec  ; [F783C: EB A7]

loc_3ffe:
    PUSH     BX  ; [F783E: 53]
    MOV      BX, 0316Eh  ; [F783F: BB 6E 31]
    PUSH     AX  ; [F7842: 50]
    XOR      AH, AH  ; [F7843: 32 E4]
    MOV      AL, BYTE PTR [0648Bh]  ; [F7845: A0 8B 64]
    ADD      BX, AX  ; [F7848: 03 D8]
    MOV      AL, ES:BYTE PTR [BX]  ; [F784A: 26 8A 07]
    MOV      BX, AX  ; [F784D: 8B D8]
    POP      AX  ; [F784F: 58]
    CMP      AX, BX  ; [F7850: 3B C3]
    POP      BX  ; [F7852: 5B]
    JL       loc_3fe1  ; [F7853: 7C CC]
    PUSH     BX  ; [F7855: 53]
    MOV      BX, 03174h  ; [F7856: BB 74 31]
    PUSH     AX  ; [F7859: 50]
    XOR      AH, AH  ; [F785A: 32 E4]
    MOV      AL, BYTE PTR [0648Bh]  ; [F785C: A0 8B 64]
    ADD      BX, AX  ; [F785F: 03 D8]
    MOV      AL, ES:BYTE PTR [BX]  ; [F7861: 26 8A 07]
    MOV      BX, AX  ; [F7864: 8B D8]
    POP      AX  ; [F7866: 58]
    CMP      AX, BX  ; [F7867: 3B C3]
    POP      BX  ; [F7869: 5B]
    JGE      loc_3fe1  ; [F786A: 7D B5]
    JMP      NEAR PTR loc_3fdb  ; [F786C: E9 AC FF]

; ----------------------------------------------------------------------------
; cfg_field_word_dec (ROM: 786Fh, FB84:402Fh)
; Menu handler 4: viser/redigerer 16-bit decimalfelt ved 0000:648Dh + offset
; ----------------------------------------------------------------------------
cfg_field_word_dec:
    PUSH     DI  ; [F786F: 57]
    PUSH     AX  ; [F7870: 50]
    MOV      SI, 0648Dh  ; [F7871: BE 8D 64]
    MOV      AL, ES:BYTE PTR [DI]  ; [F7874: 26 8A 05]
    XOR      AH, AH  ; [F7877: 32 E4]
    ADD      SI, AX  ; [F7879: 03 F0]
    MOV      BX, WORD PTR [SI]  ; [F787B: 8B 1C]
    POP      AX  ; [F787D: 58]
    OR       AL, AL  ; [F787E: 0A C0]
    JNZ      loc_4049  ; [F7880: 75 07]
    MOV      AX, BX  ; [F7882: 8B C3]
    CALL     conout_dec_word  ; [F7884: E8 44 C3]
    POP      DI  ; [F7887: 5F]
    RETN  ; [F7888: C3]

loc_4049:
    PUSH     SI  ; [F7889: 56]
    MOV      CX, 00001h  ; [F788A: B9 01 00]
    MOV      AX, 03808h  ; [F788D: B8 08 38]
    CALL     prompt_decimal_input  ; [F7890: E8 35 CF]
    POP      SI  ; [F7893: 5E]
    MOV      WORD PTR [SI], AX  ; [F7894: 89 04]
    POP      DI  ; [F7896: 5F]
    RETN  ; [F7897: C3]

; ----------------------------------------------------------------------------
; cfg_field_station_id (ROM: 7898h, FB84:4058h)
; Menu handler 3: viser/redigerer 16-bit felt med fast offset +02C3h (+707 dec)
; ----------------------------------------------------------------------------
cfg_field_station_id:
    PUSH     DI  ; [F7898: 57]
    PUSH     AX  ; [F7899: 50]
    MOV      SI, 0648Dh  ; [F789A: BE 8D 64]
    MOV      AL, ES:BYTE PTR [DI]  ; [F789D: 26 8A 05]
    XOR      AH, AH  ; [F78A0: 32 E4]
    ADD      SI, AX  ; [F78A2: 03 F0]
    MOV      BX, WORD PTR [SI]  ; [F78A4: 8B 1C]
    ADD      BX, 002C3h  ; [F78A6: 81 C3 C3 02]
    POP      AX  ; [F78AA: 58]
    OR       AL, AL  ; [F78AB: 0A C0]
    JNZ      loc_4076  ; [F78AD: 75 07]
    MOV      AX, BX  ; [F78AF: 8B C3]
    CALL     conout_dec_word  ; [F78B1: E8 17 C3]
    POP      DI  ; [F78B4: 5F]
    RETN  ; [F78B5: C3]

loc_4076:
    PUSH     SI  ; [F78B6: 56]
    MOV      CX, 00001h  ; [F78B7: B9 01 00]
    MOV      AX, 03808h  ; [F78BA: B8 08 38]
    CALL     prompt_decimal_input  ; [F78BD: E8 08 CF]
    SUB      AX, 002C3h  ; [F78C0: 2D C3 02]
    POP      SI  ; [F78C3: 5E]
    MOV      WORD PTR [SI], AX  ; [F78C4: 89 04]
    POP      DI  ; [F78C6: 5F]
    RETN  ; [F78C7: C3]

; ----------------------------------------------------------------------------
; cfg_field_yes_no_bit (ROM: 78C8h, FB84:4088h)
; Menu handler 1: viser/redigerer bitflag i NVRAM-buffer som Y/N
; ----------------------------------------------------------------------------
cfg_field_yes_no_bit:
    PUSH     DI  ; [F78C8: 57]
    PUSH     AX  ; [F78C9: 50]
    MOV      SI, 0648Dh  ; [F78CA: BE 8D 64]
    MOV      AL, ES:BYTE PTR [DI]  ; [F78CD: 26 8A 05]
    XOR      AH, AH  ; [F78D0: 32 E4]
    ADD      SI, AX  ; [F78D2: 03 F0]
    PUSH     SI  ; [F78D4: 56]
    MOV      AL, BYTE PTR [SI]  ; [F78D5: 8A 04]
    AND      AL, ES:BYTE PTR 00001h[DI]  ; [F78D7: 26 22 45 01]
    MOV      AX, 03805h  ; [F78DB: B8 05 38]
    JZ       loc_40a3  ; [F78DE: 74 03]
    MOV      AX, 03802h  ; [F78E0: B8 02 38]
loc_40a3:
    MOV      CX, 00001h  ; [F78E3: B9 01 00]
    CALL     print_string_es_ax  ; [F78E6: E8 03 C3]
    POP      SI  ; [F78E9: 5E]
    POP      AX  ; [F78EA: 58]
    OR       AL, AL  ; [F78EB: 0A C0]
    JNZ      loc_40b1  ; [F78ED: 75 02]
    POP      DI  ; [F78EF: 5F]
    RETN  ; [F78F0: C3]

loc_40b1:
    PUSH     SI  ; [F78F1: 56]
    MOV      AL, 0002Fh  ; [F78F2: B0 2F]
    CALL     conout_char  ; [F78F4: E8 E1 C1]
    CALL     read_key_poll  ; [F78F7: E8 19 C3]
    CMP      AL, 0000Dh  ; [F78FA: 3C 0D]
    JZ       loc_40e7  ; [F78FC: 74 29]
    PUSH     AX  ; [F78FE: 50]
    CALL     conout_char  ; [F78FF: E8 D6 C1]
    CALL     read_key_poll  ; [F7902: E8 0E C3]
    POP      AX  ; [F7905: 58]
    CMP      AL, 0004Eh  ; [F7906: 3C 4E]
    JZ       loc_40d2  ; [F7908: 74 08]
    CMP      AL, 00059h  ; [F790A: 3C 59]
    JZ       loc_40de  ; [F790C: 74 10]
    POP      SI  ; [F790E: 5E]
    POP      DI  ; [F790F: 5F]
    JMP SHORT     cfg_field_yes_no_bit  ; [F7910: EB B6]

loc_40d2:
    POP      SI  ; [F7912: 5E]
    POP      DI  ; [F7913: 5F]
    MOV      AH, ES:BYTE PTR 00001h[DI]  ; [F7914: 26 8A 65 01]
    XOR      AH, 000FFh  ; [F7918: 80 F4 FF]
    AND      BYTE PTR [SI], AH  ; [F791B: 20 24]
    RETN  ; [F791D: C3]

loc_40de:
    POP      SI  ; [F791E: 5E]
    POP      DI  ; [F791F: 5F]
    MOV      AH, ES:BYTE PTR 00001h[DI]  ; [F7920: 26 8A 65 01]
    OR       BYTE PTR [SI], AH  ; [F7924: 08 24]
    RETN  ; [F7926: C3]

loc_40e7:
    POP      SI  ; [F7927: 5E]
    POP      DI  ; [F7928: 5F]
    RETN  ; [F7929: C3]

; ----------------------------------------------------------------------------
; cfg_field_filename_str (ROM: 792Ah, FB84:40EAh)
; Menu handler 2: viser/redigerer boot-OS filnavn (standard CCPM)
; ----------------------------------------------------------------------------
cfg_field_filename_str:
    PUSH     DI  ; [F792A: 57]
    PUSH     AX  ; [F792B: 50]
    MOV      SI, 0648Dh  ; [F792C: BE 8D 64]
    MOV      AL, ES:BYTE PTR [DI]  ; [F792F: 26 8A 05]
    XOR      AH, AH  ; [F7932: 32 E4]
    ADD      SI, AX  ; [F7934: 03 F0]
    ADD      SI, 00020h  ; [F7936: 83 C6 20]
    CMP      BYTE PTR [SI], 00000h  ; [F7939: 80 3C 00]
    JNZ      loc_410e  ; [F793C: 75 10]
    MOV      AX, 03809h  ; [F793E: B8 09 38]
    MOV      CX, 0FFFFh  ; [F7941: B9 FF FF]
    CALL     print_string_es_ax  ; [F7944: E8 A5 C2]
    POP      AX  ; [F7947: 58]
    OR       AL, AL  ; [F7948: 0A C0]
    JNZ      loc_412a  ; [F794A: 75 1E]
    POP      DI  ; [F794C: 5F]
    RETN  ; [F794D: C3]

loc_410e:
    PUSH     SI  ; [F794E: 56]
    MOV      CX, 00008h  ; [F794F: B9 08 00]
    XOR      AH, AH  ; [F7952: 32 E4]
loc_4114:
    MOV      AL, BYTE PTR [SI]  ; [F7954: 8A 04]
    CMP      AL, 00020h  ; [F7956: 3C 20]
    JZ       loc_4122  ; [F7958: 74 08]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F795A: 60]
    CALL     conout_char  ; [F795B: E8 7A C1]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F795E: 61]
    INC      SI  ; [F795F: 46]
    LOOP     loc_4114  ; [F7960: E2 F2]
loc_4122:
    POP      SI  ; [F7962: 5E]
    POP      AX  ; [F7963: 58]
    OR       AL, AL  ; [F7964: 0A C0]
    JNZ      loc_412a  ; [F7966: 75 02]
    POP      DI  ; [F7968: 5F]
    RETN  ; [F7969: C3]

loc_412a:
    PUSH     SI  ; [F796A: 56]
    MOV      AL, 0002Fh  ; [F796B: B0 2F]
    CALL     conout_char  ; [F796D: E8 68 C1]
    MOV      CX, 00008h  ; [F7970: B9 08 00]
    MOV      SI, 06480h  ; [F7973: BE 80 64]
loc_4136:
    CALL     read_key_poll  ; [F7976: E8 9A C2]
    CMP      AL, 0000Dh  ; [F7979: 3C 0D]
    JZ       loc_4154  ; [F797B: 74 17]
    MOV      BYTE PTR [SI], AL  ; [F797D: 88 04]
    CALL     conout_char  ; [F797F: E8 56 C1]
    INC      SI  ; [F7982: 46]
    LOOP     loc_4136  ; [F7983: E2 F1]
loc_4145:
    POP      DI  ; [F7985: 5F]
    PUSH     ES  ; [F7986: 06]
    PUSH     DS  ; [F7987: 1E]
    POP      ES  ; [F7988: 07]
    MOV      CX, 00008h  ; [F7989: B9 08 00]
    MOV      SI, 06480h  ; [F798C: BE 80 64]
    REP MOVSB  ; [F798F: F3 A4]
    POP      ES  ; [F7991: 07]
    POP      DI  ; [F7992: 5F]
    RETN  ; [F7993: C3]

loc_4154:
    CMP      CX, 00008h  ; [F7994: 83 F9 08]
    JNZ      loc_415c  ; [F7997: 75 03]
    POP      SI  ; [F7999: 5E]
    POP      DI  ; [F799A: 5F]
    RETN  ; [F799B: C3]

loc_415c:
    MOV      BYTE PTR [SI], 00020h  ; [F799C: C6 04 20]
    INC      SI  ; [F799F: 46]
    LOOP     loc_415c  ; [F79A0: E2 FA]
    JMP SHORT     loc_4145  ; [F79A2: EB E1]

; ----------------------------------------------------------------------------
; cfg_menu_exit_or_save (ROM: 79A4h, FB84:4164h)
; Menu handler 5: afslutter konfigurationsmenu; ved Y gemmes NVRAM/RTC og skaerm ryddes
; ----------------------------------------------------------------------------
cfg_menu_exit_or_save:
    CMP      ES:BYTE PTR 0003Bh[DI], 0004Eh  ; [F79A4: 26 80 7D 3B 4E]
    JZ       loc_4175  ; [F79A9: 74 0A]
    CMP      BYTE PTR [0648Ch], 00001h  ; [F79AB: 80 3E 8C 64 01]
    JZ       loc_418b  ; [F79B0: 74 19]
    CALL     nvram_save_63_bytes_from_buf  ; [F79B2: E8 25 FC]
loc_4175:
    MOV      BYTE PTR [0648Ah], 00000h  ; [F79B5: C6 06 8A 64 00]
    MOV      AX, 00200h  ; [F79BA: B8 00 02]
    CALL     set_cursor_pos  ; [F79BD: E8 F9 C0]
    MOV      AL, 00020h  ; [F79C0: B0 20]
    MOV      CX, 00640h  ; [F79C2: B9 40 06]
loc_4185:
    CALL     conout_char  ; [F79C5: E8 10 C1]
    LOOP     loc_4185  ; [F79C8: E2 FB]
    RETN  ; [F79CA: C3]

loc_418b:
    CALL     rtc_save_date_time_from_buf  ; [F79CB: E8 5B E4]
    JMP      NEAR PTR loc_4175  ; [F79CE: E9 E4 FF]

; ----------------------------------------------------------------------------
; config_net_parameters (ROM: 79D1h, FB84:4191h)
; Boot-menupunkt 'K': Konfiguration af netværksparametre
; ----------------------------------------------------------------------------
config_net_parameters:
    PUSH     DS  ; [F79D1: 1E]
    PUSH     ES  ; [F79D2: 06]
    MOV      AX, CS:WORD PTR [00000h]  ; [F79D3: 2E A1 00 00]
    MOV      ES, AX  ; [F79D7: 8E C0]
    MOV      AX, CS:WORD PTR [00002h]  ; [F79D9: 2E A1 02 00]
    MOV      DS, AX  ; [F79DD: 8E D8]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F79DF: 60]
    MOV      BYTE PTR [0648Ch], 00000h  ; [F79E0: C6 06 8C 64 00]
    CALL     nvram_compute_checksum  ; [F79E5: E8 12 FC]
    JNC      loc_41b3  ; [F79E8: 73 09]
    CALL     nvram_clear_all_4_banks  ; [F79EA: E8 50 FC]
    CALL     nvram_load_factory_defaults  ; [F79ED: E8 36 FC]
    CALL     nvram_save_63_bytes_from_buf  ; [F79F0: E8 E7 FB]
loc_41b3:
    CALL     nvram_load_64_bytes_to_buf  ; [F79F3: E8 C7 FB]
    MOV      BYTE PTR [0648Ah], 00001h  ; [F79F6: C6 06 8A 64 01]
loc_41bb:
    CALL     cfg_menu_draw_screen  ; [F79FB: E8 D0 FC]
    CALL     cfg_menu_prompt_select  ; [F79FE: E8 4A FD]
    CALL     cfg_menu_edit_selected_item  ; [F7A01: E8 92 FD]
    CMP      BYTE PTR [0648Ah], 00001h  ; [F7A04: 80 3E 8A 64 01]
    JZ       loc_41bb  ; [F7A09: 74 F0]
    DB  061h  ; POPA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F7A0B: 61]
    POP      ES  ; [F7A0C: 07]
    POP      DS  ; [F7A0D: 1F]
    RETN  ; [F7A0E: C3]

; ----------------------------------------------------------------------------
; config_clock_date_parameters (ROM: 7A0Fh, FB84:41CFh)
; Boot-menupunkt 'W': Konfiguration af ur/dato-parametre (RTC)
; ----------------------------------------------------------------------------
config_clock_date_parameters:
    PUSH     DS  ; [F7A0F: 1E]
    PUSH     ES  ; [F7A10: 06]
    MOV      AX, CS:WORD PTR [00000h]  ; [F7A11: 2E A1 00 00]
    MOV      ES, AX  ; [F7A15: 8E C0]
    MOV      AX, CS:WORD PTR [00002h]  ; [F7A17: 2E A1 02 00]
    MOV      DS, AX  ; [F7A1B: 8E D8]
    DB  060h  ; PUSHA: 80186-instruksjon; ASM86 (8086) kjenner han ikkje — ERROR NO 1 (maalt p21)  ; [F7A1D: 60]
    MOV      BYTE PTR [0648Ch], 00001h  ; [F7A1E: C6 06 8C 64 01]
    CALL     rtc_load_date_time_to_buf  ; [F7A23: E8 7E E4]
    MOV      BYTE PTR [0648Ah], 00001h  ; [F7A26: C6 06 8A 64 01]
    JMP      NEAR PTR loc_41bb  ; [F7A2B: E9 CD FF]

; ----------------------------------------------------------------------------
; ROM Padding / Ubrugt ROM-plads (ROM 7A2Eh - 7F7Fh, 1362 bytes)
; ----------------------------------------------------------------------------
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh, 0FFh
    DB  0FFh, 0FFh

; ----------------------------------------------------------------------------
; ROM Vektorer / Tabelfarpointere (ROM 7F80h - 7F87h)
; ----------------------------------------------------------------------------
    DW  0009Eh, 0F800h  ; [7F80h] Far pointer til special_glyphs_01_to_1f
    DW  00B7Eh, 0F800h  ; [7F84h] Far pointer til font/display tabel

; ============================================================================

