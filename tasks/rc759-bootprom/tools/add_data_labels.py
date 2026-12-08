#!/usr/bin/env python3
"""Tilfoej alle manglende DATA-labels og erstat 99 raa adresser med navngivne labels."""
import sys, re

ASM = '/Users/ravn/z80/tasks/rc759-bootprom/rc759_bootloader_v2.1.asm'
with open(ASM, encoding='utf-8') as f:
    src = f.read()

changes = [0]

def replace_once(old, new, ctx=''):
    global src
    if old not in src:
        return  # allerede udfoert (idempotent)
    n = src.count(old)
    if n > 1:
        print(f'FEJL {n}x fundet: {old[:70]!r}  ({ctx})')
        sys.exit(1)
    src = src.replace(old, new, 1)
    changes[0] += 1

def replace_mov(raw_hex, label_name):
    global src
    # Instruktioner bruger hex-literal uden h-suffiks (f.eks. 'MOV SI, 2298')
    for form in [raw_hex.upper(), raw_hex.lower(), raw_hex.upper()+'h', raw_hex.upper()+'H']:
        pattern = r'(MOV\s+\w+,\s*)' + re.escape(form) + r'(?=\s|;|$)'
        new_src, n = re.subn(pattern, r'\g<1>' + label_name, src)
        if n > 0:
            src = new_src
            changes[0] += n
            return
    print(f'  ADVARSEL: ingen erstatning for {raw_hex} -> {label_name}')

# ---- A: EQU-blok ----
NEW_EQUS = """; Skaermplade-cursorpositioner (set_cursor_pos AX: AH=raekke, AL=kolonne)
CURSOR_ROW48_COL01      EQU  3001h    ; set_cursor_pos: raekke 48, kolonne 1
CURSOR_ROW48_COL02      EQU  3002h    ; set_cursor_pos: raekke 48, kolonne 2
CURSOR_ROW48_COL04      EQU  3004h    ; set_cursor_pos: raekke 48, kolonne 4
CURSOR_ROW48_COL39      EQU  3039h    ; set_cursor_pos: raekke 48, kolonne 57
; VRAM-offsets inden for segment LAN_BUFFER_ALT_SEGMENT (3000h)
VRAM_PLANE0_ROW0        EQU  30A4h    ; 82730 display plane 0, raekke 0 offset
VRAM_PLANE0_ROW1        EQU  3144h    ; 82730 display plane 0, raekke 1 offset
; Hardwarekonst.
TIMER_10MS_COUNT        EQU  2710h    ; Timer-sammenligner 10 ms (10000 decimal)
RAM_DMA_TEST_ADDR       EQU  2400h    ; DMA-testbuffer i RAM (0000:2400h)
"""
replace_once('SEGMENT CODE_FB84 AT CODE_SEGMENT_BASE',
             NEW_EQUS + 'SEGMENT CODE_FB84 AT CODE_SEGMENT_BASE', 'EQU-blok')

# ---- B: DATA sub-labels ----
replace_once(
    '    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 14h (0000:0050h)',
    'prototype_ivt_int14_entries:\n    DW  isr_hardware_irq_default, CODE_SEGMENT_BASE  ; Int 14h (0000:0050h)',
    '2298h')

replace_once(
    "    DB  '>> End of snooper' , 0Dh  , 0Ah",
    "str_snooper_exit_hdr:\n    DB  '>> End of snooper' , 0Dh  , 0Ah", '22C4h')

replace_once(
    "    DB  0Dh  , 0Ah\n    DB  '<O> : output to port'",
    "str_snooper_command_list:\n    DB  0Dh  , 0Ah\n    DB  '<O> : output to port'", '22D7h')

replace_once(
    "    DB  'port : data :segm.:'",
    "str_snooper_mem_port_hdr:\n    DB  'port :'\nstr_snooper_mem_data_hdr:\n    DB  ' data :'\nstr_snooper_mem_segm_hdr:\n    DB  'segm.:'",
    '2366-2373h')

replace_once(
    "    DB  '*** PICCOLINE, PC, Selftest, V.2.1 ***' , 0Dh  , 0Ah",
    "    DB  '*** PICCOLINE, PC, Selftest, V.2.1 ***'\nstr_selftest_error_halt:\n    DB  0Dh  , 0Ah",
    '23BDh')

replace_once(
    "    DB  ' error ' , 0Dh  , 0Ah\n    DB  'END'",
    "str_selftest_error_indicator:\n    DB  ' error ' , 0Dh  , 0Ah\nstr_selftest_end_text:\n    DB  'END'",
    '23BF-23C8h')

replace_once(
    "    DB  '  drive: ? <Y/N>, > Parameters <' , 0Dh , 0Ah",
    "str_drive_prompt_line:\n    DB  '  drive:'\nstr_drive_prompt_query:\n    DB  ' ? <Y/N>, '\nstr_param_menu_title:\n    DB  '> Parameters <' , 0Dh , 0Ah",
    '2405-2417h')

replace_once(
    "    DB  'halt on error        '  ; [2427h]",
    "str_selftest_opt_halt:\n    DB  'halt on error        '  ; [2427h]", '2427h')
replace_once(
    "    DB  'loop in test         '  ; [243Ch]",
    "str_selftest_opt_loop:\n    DB  'loop in test         '  ; [243Ch]", '243Ch')
replace_once(
    "    DB  'boot after test      '  ; [2451h]",
    "str_selftest_opt_boot:\n    DB  'boot after test      '  ; [2451h]", '2451h')
replace_once(
    "    DB  'suppress status check'  ; [2466h]",
    "str_selftest_opt_nostatus:\n    DB  'suppress status check'  ; [2466h]", '2466h')
replace_once(
    "    DB  'suppress data check  '  ; [247Bh]",
    "str_selftest_opt_nodata:\n    DB  'suppress data check  '  ; [247Bh]", '247Bh')

replace_once(
    "    DB  '**** pass :' , 0Dh  , 0Ah",
    "str_selftest_pass_line:\n    DB  '**** pass :'\nstr_selftest_menu_body:\n    DB  0Dh  , 0Ah",
    '24B0-24BBh')

replace_once(
    "    DB  '<1>: list of tests' , 0Dh  , 0Ah",
    "    DB  '<1>: '\nstr_selftest_list_title:\n    DB  'list of tests' , 0Dh  , 0Ah", '24E5h')

replace_once(
    "    DB  'RAM size, NET, DPA ADAPTER, iSBX controller' , 0Dh  , 0Ah",
    "str_hw_config_data_header:\n    DB  'RAM size, NET, DPA ADAPTER, iSBX controller' , 0Dh  , 0Ah", '256Ch')

replace_once(
    "    DB  ' KB  YES     KB  NO       YES          NO       '",
    "    DB  ' KB  YES     KB  NO       '\nstr_hw_status_col2:\n    DB  'YES          NO       '", '25B1h')

replace_once(
    "    DB  005h                  ; separatortegn [275Fh]\n    DB  003h                  ; separatortegn [2760h]",
    "    DB  005h                  ; separatortegn [275Fh]\ndiag_i186_int_test_entry:\n    DB  003h                  ; separatortegn [2760h]",
    '2760h')

replace_once(
    "    DB  002h                  ; separatortegn [2972h]\n    DB  000h                  ; terminator [2973h]",
    "    DB  002h                  ; separatortegn [2972h]\nstr_centronics_local_test_params:\n    DB  000h                  ; terminator [2973h]",
    '2973h')

# 2A07h: allerede tilfoejt manuelt (str_flexible_disk_test_params)

replace_once(
    "    ; 2) 82586 CONFIGURE Command Block (18 bytes, 28ABh -> 0000:641Ah, ref FB84:191C)\n    DB  000h, 000h             ; +00h: Status = 0000h [28ABh]",
    "    ; 2) 82586 CONFIGURE Command Block (18 bytes, 28ABh -> 0000:641Ah, ref FB84:191C)\nlan_cfg_cmd_block:\n    DB  000h, 000h             ; +00h: Status = 0000h [28ABh]",
    '28ABh')
replace_once(
    "    ; 4) 82586 TBD - Transmit Buffer Descriptor (8 bytes, 28CDh -> 0000:6438h, ref FB84:19CF)\n    DB  010h, 080h             ; +00h: ActCount = 8010h (EOF=1, 16 bytes) [28CDh]",
    "    ; 4) 82586 TBD - Transmit Buffer Descriptor (8 bytes, 28CDh -> 0000:6438h, ref FB84:19CF)\nlan_tbd:\n    DB  010h, 080h             ; +00h: ActCount = 8010h (EOF=1, 16 bytes) [28CDh]",
    '28CDh')
replace_once(
    "    ; 5) 82586 RFD (22 B) + RBD (10 B) (32 bytes, 28D5h -> 0000:644Ch, ref FB84:19B9)\n    DB  000h, 000h             ; RFD +00h: Status = 0000h [28D5h]",
    "    ; 5) 82586 RFD (22 B) + RBD (10 B) (32 bytes, 28D5h -> 0000:644Ch, ref FB84:19B9)\nlan_rfd_rbd:\n    DB  000h, 000h             ; RFD +00h: Status = 0000h [28D5h]",
    '28D5h')

replace_once(
    "str_sys_config_undefined:\n    DB  'UNDEFINED' , 000h            ; [2F35h] NUL-termineret streng",
    "str_sys_config_undefined:\n    DB  'UNDEFINED'\nkdef_sys_fcb:\n    DB  000h                         ; [2F3Eh] FCB drive=0 foer str_kdef_sys_filename",
    '2F3Eh')

replace_once(
    "str_error_diskette_not_formatted:\n    DB  'DISKETTE NOT FORMATTED  '",
    "str_error_diskette_not_formatted:\n    DB  'DISKETTE NOT FORMATTED'\nstr_wait_loadmedium:\n    DB  '  '",
    '31D4h')

replace_once(
    "str_select_loadmedium:\n    DB  'SELECT LOADMEDIUM: ' , 0Dh  , 0Ah",
    "str_select_loadmedium:\n    DB  'SELECT LOADMEDIUM: '\nstr_crlf:\n    DB  0Dh  , 0Ah",
    '31F5h')

replace_once(
    "    DB  'SELECT: '\n    DB  003h",
    "str_boot_select_prompt:\n    DB  'SELECT: '\nboot_select_data:\n    DB  003h",
    '3323-332Bh')

replace_once(
    "    DB  01Eh\n    DB  000h\n\n; --- str_default_boot_os:",
    "    DB  01Eh\nfcb_default_boot_os:\n    DB  000h\n\n; --- str_default_boot_os:",
    '3347h')

# str_network_boot_errors sub-labels
replace_once(
    "    DB  'error: 42    NDOS error (multisector)  ' , 0Dh  , 0Ah",
    "err_net_ndos_multisector:\n    DB  'error: 42    NDOS error (multisector)  ' , 0Dh  , 0Ah", '3388h')
replace_once(
    "    DB  'error: 42    openfile error  ' , 0Dh  , 0Ah",
    "err_net_openfile:\n    DB  'error: 42    openfile error  ' , 0Dh  , 0Ah", '33B1h')
replace_once(
    "    DB  'error: 42    readfile error  ' , 0Dh  , 0Ah",
    "err_net_readfile:\n    DB  'error: 42    readfile error  ' , 0Dh  , 0Ah", '33D0h')
replace_once(
    "    DB  'error: 42    closefile error ' , 0Dh  , 0Ah",
    "err_net_closefile:\n    DB  'error: 42    closefile error ' , 0Dh  , 0Ah", '33EFh')
replace_once(
    "    DB  'error: 41    transmission error       ' , 0Dh  , 0Ah",
    "err_net_transmission:\n    DB  'error: 41    transmission error       ' , 0Dh  , 0Ah", '340Eh')
replace_once(
    "    DB  'error: 43    node  conflict error      ' , 0Dh  , 0Ah",
    "err_net_node_conflict:\n    DB  'error: 43    node  conflict error      ' , 0Dh  , 0Ah", '3436h')
replace_once(
    "    DB  'error: 44    no connection to server  ' , 0Dh  , 0Ah",
    "err_net_no_connection:\n    DB  'error: 44    no connection to server  ' , 0Dh  , 0Ah", '345Fh')
replace_once(
    "    DB  'error: 45    no NDOS-answer from server ' , 0Dh  , 0Ah",
    "err_net_no_ndos:\n    DB  'error: 45    no NDOS-answer from server ' , 0Dh  , 0Ah", '3487h')
replace_once(
    "    DB  'error: 42    NDOS error (bufsize)' , 0Dh  , 0Ah",
    "err_net_ndos_bufsize:\n    DB  'error: 42    NDOS error (bufsize)' , 0Dh  , 0Ah", '34B1h')
replace_once(
    "    DB  'error: 46    Ethernet controller initialization '",
    "err_net_ethernet_init:\n    DB  'error: 46    Ethernet controller initialization '", '34D4h')

# ndos_factory_defaults + net_config_menu_entries
replace_once(
    "    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  000h\n    DB  000h\n    DB  'G'",
    "ndos_factory_defaults:\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  000h\n    DB  000h\n    DB  'G'",
    '350Ch')

replace_once(
    "    DB  01Dh\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  '<1> Local node id.",
    "    DB  01Dh\nnet_config_menu_entries:\n    DB  0FFh                       ; RC759 display format-/slut-kode\n    DB  '<1> Local node id.",
    '354Bh')

# str_net_params_config sub-labels
replace_once(
    "    DB  'Configuration of Net Parameters:' , 0Dh  , 0Ah",
    "str_net_config_header:\n    DB  'Configuration of Net Parameters:' , 0Dh  , 0Ah", '37E0h')

replace_once(
    "    DB  'Y' , 0Dh  , 0Ah\n    DB  'N' , 0Dh  , 0Ah",
    "str_net_yn_yes:\n    DB  'Y' , 0Dh  , 0Ah\nstr_net_yn_no:\n    DB  'N' , 0Dh  , 0Ah", '3802-3805h')

replace_once(
    "    DB  ' CCPM' , 0Dh  , 0Ah",
    "str_net_yn_ccpm:\n    DB  ' '\nstr_net_ccpm_text:\n    DB  'CCPM' , 0Dh  , 0Ah", '3808-3809h')

replace_once(
    "    DB  'Select:  ' , 0Dh  , 0Ah",
    "str_net_select_prompt:\n    DB  'Select:  ' , 0Dh  , 0Ah", '380Fh')

replace_once(
    "    DB  'Type new value or press <RETURN>' , 0Dh  , 0Ah\n\n; -----------",
    "str_net_type_new_value:\n    DB  'Type new value or press <RETURN>' , 0Dh  , 0Ah\n\n; -----------",
    '381Ah')

# ---- C: MOV-erstatninger ----
replace_mov('2298', 'prototype_ivt_int14_entries')
replace_mov('22C4', 'str_snooper_exit_hdr')
replace_mov('22D7', 'str_snooper_command_list')
replace_mov('2366', 'str_snooper_mem_port_hdr')
replace_mov('236C', 'str_snooper_mem_data_hdr')
replace_mov('2373', 'str_snooper_mem_segm_hdr')
replace_mov('23BD', 'str_selftest_error_halt')
replace_mov('23BF', 'str_selftest_error_indicator')
replace_mov('23C8', 'str_selftest_end_text')
replace_mov('240D', 'str_drive_prompt_query')
replace_mov('2417', 'str_param_menu_title')
replace_mov('2427', 'str_selftest_opt_halt')
replace_mov('243C', 'str_selftest_opt_loop')
replace_mov('2451', 'str_selftest_opt_boot')
replace_mov('2466', 'str_selftest_opt_nostatus')
replace_mov('247B', 'str_selftest_opt_nodata')
replace_mov('24B0', 'str_selftest_pass_line')
replace_mov('24BB', 'str_selftest_menu_body')
replace_mov('24E5', 'str_selftest_list_title')
replace_mov('256C', 'str_hw_config_data_header')
replace_mov('2599', 'str_hw_config_data_header')
replace_mov('25B1', 'str_hw_status_col2')
replace_mov('25C9', 'str_hw_config_data_header')
replace_mov('25E3', 'str_hw_config_data_header')
replace_mov('25F4', 'str_hw_config_data_header')
replace_mov('2760', 'diag_i186_int_test_entry')
replace_mov('2973', 'str_centronics_local_test_params')
replace_mov('2A07', 'str_flexible_disk_test_params')
replace_mov('28AB', 'lan_cfg_cmd_block')
replace_mov('28CD', 'lan_tbd')
replace_mov('28D5', 'lan_rfd_rbd')
replace_mov('2F3E', 'kdef_sys_fcb')
replace_mov('31D4', 'str_wait_loadmedium')
replace_mov('31F5', 'str_crlf')
replace_mov('3323', 'str_boot_select_prompt')
replace_mov('332B', 'boot_select_data')
replace_mov('3347', 'fcb_default_boot_os')
replace_mov('3388', 'err_net_ndos_multisector')
replace_mov('33B1', 'err_net_openfile')
replace_mov('33D0', 'err_net_readfile')
replace_mov('33EF', 'err_net_closefile')
replace_mov('340E', 'err_net_transmission')
replace_mov('3436', 'err_net_node_conflict')
replace_mov('345F', 'err_net_no_connection')
replace_mov('3487', 'err_net_no_ndos')
replace_mov('34B1', 'err_net_ndos_bufsize')
replace_mov('34D4', 'err_net_ethernet_init')
replace_mov('350C', 'ndos_factory_defaults')
replace_mov('354B', 'net_config_menu_entries')
replace_mov('37E0', 'str_net_config_header')
replace_mov('3802', 'str_net_yn_yes')
replace_mov('3805', 'str_net_yn_no')
replace_mov('3808', 'str_net_yn_ccpm')
replace_mov('3809', 'str_net_ccpm_text')
replace_mov('380F', 'str_net_select_prompt')
replace_mov('381A', 'str_net_type_new_value')
replace_mov('2405', 'str_drive_prompt_line')
replace_mov('30A4', 'VRAM_PLANE0_ROW0')
replace_mov('3144', 'VRAM_PLANE0_ROW1')
replace_mov('2710', 'TIMER_10MS_COUNT')
replace_mov('2400', 'RAM_DMA_TEST_ADDR')
replace_mov('3001', 'CURSOR_ROW48_COL01')
replace_mov('3002', 'CURSOR_ROW48_COL02')
replace_mov('3004', 'CURSOR_ROW48_COL04')
replace_mov('3039', 'CURSOR_ROW48_COL39')

# Tjek resterende raa adresser i 2162h-383Bh
remaining = []
for m in re.finditer(r'MOV\s+\w+,\s*([0-9A-Fa-f]{4})[Hh]\b', src):
    val = int(m.group(1), 16)
    if 0x2162 <= val <= 0x383B:
        line = src[max(0,m.start()-5):m.end()+60].strip()
        remaining.append((val, line[:80]))

if remaining:
    print(f'\nTILBAGEVAERENDE ({len(remaining)}):')
    seen = set()
    for v, l in sorted(remaining):
        if (v, l[:30]) not in seen:
            seen.add((v, l[:30]))
            print(f'  {v:04X}h: {l}')

with open(ASM, 'w', encoding='utf-8') as f:
    f.write(src)
print(f'\nFaerdig: {changes[0]} aendringer')
