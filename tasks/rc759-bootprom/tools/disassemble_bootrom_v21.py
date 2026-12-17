#!/usr/bin/env python3
"""
disassemble_bootrom.py — 1-til-1 disassembler og annotering af RC759 Piccoline Boot PROM v2.1.
Genererer en komplet, annoteret assembly-fil samt symbol- og funktionskort.
"""

import os
import sys
import struct
import ctypes
import re

class DisOp(ctypes.Structure):
    _fields_ = [
        ("flags", ctypes.c_uint),
        ("seg", ctypes.c_uint),
        ("ip", ctypes.c_ushort),
        ("dat_n", ctypes.c_uint),
        ("dat", ctypes.c_ubyte * 16),
        ("op", ctypes.c_char * 64),
        ("arg_n", ctypes.c_uint),
        ("arg1", ctypes.c_char * 64),
        ("arg2", ctypes.c_char * 64),
    ]

def workspace_root():
    # Samme konvention som compare_roms.py: roden ligger 3 niveau over tools/
    # (tasks/rc759-bootprom/tools), så værktøjet kan køre fra enhver cwd.
    # RC7XX_ROOT overstyrer.
    env = os.environ.get("RC7XX_ROOT")
    if env:
        return env
    guess = os.path.dirname(os.path.dirname(os.path.dirname(
        os.path.dirname(os.path.abspath(__file__)))))
    if os.path.isdir(os.path.join(guess, "mame", "roms")):
        return guess
    return os.getcwd()


HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = workspace_root()
ROM_PATH = os.path.join(ROOT, "mame/roms/rc759/rc759-1-2.1.rom")
# e86-dekoderen findes både her (den verificerede kopi) og i scratch/. DIS86_LIB
# overstyrer; kilden er ikke i workspacet [UVERIFICT].
LIB_PATH = next((p for p in (os.environ.get("DIS86_LIB"),
                             os.path.join(HERE, "libdis86.dylib"),
                             os.path.join(ROOT, "scratch/rc759-bootprom/libdis86.dylib"))
                if p and os.path.exists(p)), os.path.join(HERE, "libdis86.dylib"))
OUT_ASM  = os.path.join(ROOT, "tasks/rc759-bootprom/rc759_bootloader_v2.1.asm")
OUT_MAP  = os.path.join(ROOT, "tasks/rc759-bootprom/bootprom_map.txt")
TASK_DIR = os.path.dirname(OUT_ASM)

# Known labels (code offset in segment FB84 -> name)
KNOWN_CODE_LABELS = {
    0x0004: "cold_boot_entry",
    0x003B: "mute_sn76494_channel",
    0x005F: "init_interrupt_controllers",
    0x0084: "init_pic_8259",
    0x008D: "check_isbx_baud_rate_timer",
    0x00A3: "init_i186_timer0",
    0x00BC: "check_isbx_module_present",
    0x00D9: "init_palette",
    0x011C: "serial_tx_banner_loop",
    0x013F: "serial_tx_hex_word",
    0x0187: "char_out_helper",
    0x01BF: "clear_screen_or_cursor",
    0x0279: "set_cursor_pos",
    0x0298: "conout_char",
    0x0345: "conout_hex_word",
    0x03AC: "print_string_es_ax",
    0x03C9: "wait_key_press",
    0x03D3: "read_key_poll",
    0x03F6: "check_hotkey_ctrl_alt_del",
    0x0428: "isr_keyboard_int1",
    0x04D1: "test_prom_checksum",
    0x0524: "diag_test_init_dummy",
    0x0548: "test_crt_vram_start",
    0x056E: "test_crt_vram_verify",
    0x05B2: "error_crt_vram",
    0x066C: "init_video_and_fonts",
    0x0677: "init_vram_clear_and_fonts",
    0x06A9: "load_fonts_50hz",
    0x06DB: "load_fonts_60hz",
    0x0736: "init_82730_buffers",
    0x076F: "setup_82730_cb_scb",
    0x0828: "check_warm_boot_skip_memtest",
    0x0831: "delay_40k_and_show_banner",
    0x086B: "test_system_ram_start",
    0x0896: "ram_write_loop",
    0x0918: "ram_verify_loop",
    0x0988: "error_ram_memory",
    0x098C: "ram_test_passed",
    0x0A44: "post_ram_test_return",
    0x0A4F: "skip_memtest_dest",
    0x0A60: "isr_82730_command_done",
    0x0AE5: "issue_82730_channel_attention",
    0x0B2B: "setup_interrupt_vectors",
    0x0B5B: "clear_memory_words",
    0x0BBE: "busy_loop_delay_ax",
    0x0BC8: "timer_tick_wait_ax",
    0x0BD7: "init_video_buffers_and_selftest",
    0x0CFF: "selftest_countdown_loop",
    0x0D28: "start_bootloader_sequence",
    0x0D61: "snooper_read_hex_input",
    0x0DC7: "snooper_main_loop",
    0x1110: "selftest_check_keyboard",
    0x117C: "menu_list_of_tests",
    0x12DE: "menu_show_hw_config",
    0x1354: "cursor_blink_handler",
    0x1436: "mute_sound_chip",
    0x144F: "selftest_status_display",
    0x1470: "selftest_poll_devices",
    0x14D6: "diag_test_ram_refresh",
    0x1530: "diag_test_i186_timers",
    0x1693: "diag_test_i186_dma",
    0x170C: "diag_test_8259_pic",
    0x1752: "diag_test_i186_interrupts",
    0x17B6: "diag_test_keyboard",
    0x186E: "diag_test_82586_lan",
    0x1A79: "diag_test_8255_ppi",
    0x1ADA: "diag_test_nvram",
    0x1AF6: "diag_test_centronics_local",
    0x1B89: "diag_test_cassette",
    0x1C59: "diag_test_82730_crt",
    0x1D88: "diag_test_centronics_remote",
    0x1EE3: "diag_test_wd2797_fdc",
    0x2178: "menu_enter_snooper",
    0x2700: "bootloader_main_entry",
    0x278C: "boot_device_table",
    0x27AC: "boot_from_floppy_a_or_b",
    0x27CE: "boot_device_invalid_fallback",
    0x27EE: "boot_from_rom_disk",
    0x28BD: "boot_from_network",
    0x37A3: "fdc_boot_read_sector",
    0x389E: "validate_boot_device_char",
    0x38DE: "init_fdc_hardware",
    0x3906: "fdc_recalibrate_track0",
    0x39FC: "fdc_wait_ready_timeout",
    0x3A55: "fdc_read_sector_dma",
    0x3BA2: "fdc_compute_geometry",
    0x3BBA: "nvram_read_byte_al",
    0x3BEC: "nvram_write_byte_al",
    0x3CE1: "fdc_check_status",
    0x3D0D: "fdc_motor_off",
    0x3D24: "fdc_release_bus",
    0x3D3E: "fdc_reserve_bus",
    0x3E3B: "boot_setup_memory_params",
    0x4191: "boot_from_winchester",
}

# Known data labels (ROM offset -> name)
KNOWN_DATA_LABELS = {
    0x0000: "rom_header_signature",
    0x0002: "isbx_uart_init_stream",
    0x0005: "i82730_scb_block",
    0x000C: "i82730_cb_block",
    0x0032: "i82730_mode_params_50hz",
    0x0068: "i82730_mode_params_60hz",
    0x009E: "special_glyphs_01_to_1f",
    0x01DD: "font_table_50hz",
    0x0D40: "font_table_60hz",
    0x2162: "table_keyboard_scancodes",
    0x21D2: "str_prom_checksum_error",
    0x21E9: "str_ram_memory_error",
    0x21FC: "str_memory_test_header",
    0x2248: "prototype_ivt_table",
    0x22B8: "str_snooper_banner",
    0x2379: "str_piccoline_test_banner",
    0x2396: "str_piccoline_selftest_banner",
    0x23CD: "str_error_details_format",
    0x2609: "diag_test_table",
    # De 14 selftest-titler (adresser fra diag_test_descriptor_table @ 264Bh)
    0x26E7: "str_test_ram_refresh",
    0x2708: "str_test_i186_timers",
    0x272C: "str_test_i186_dma",
    0x2764: "str_test_8259_pic",
    0x2779: "str_test_i186_interrupts",
    0x27E1: "str_test_keyboard",
    0x280C: "str_test_82586_lan",
    0x28F5: "str_test_ppi_8255",
    0x2910: "str_test_nvram",
    0x2939: "str_test_centronics_local",
    0x297B: "str_test_cassette",
    0x29A2: "str_test_display_crt",
    0x29CC: "str_test_centronics_remote",
    0x2A0F: "str_test_flexible_disk",
    0x317A: "str_bootloader_banner",
    0x319C: "str_error_non_existing_medium",
    0x31AF: "str_error_insert_diskette",
    0x31BE: "str_error_diskette_not_formatted",
    0x31D2: "str_error_loadmedium_select",
    0x320C: "str_load_medium_options",
    0x3348: "str_default_os_filename",
    0x336B: "str_network_boot_errors",
    0x35E0: "str_net_params_menu",
    0x3840: "rom_segment_header_f800",
    0x7F88: "reset_entry_fff8_0008",
    0x7FF0: "reset_vector_ffff_0000",
}

# I/O port equates and hardware symbols
IO_PORT_SYMBOLS = {
    0x0000: ("io_pic_icw1", "8259A PIC ICW1 (Base port 00h)"),
    0x0002: ("io_pic_icw2_ocw", "8259A PIC ICW2/OCW (Base vector 20h)"),
    0x0020: ("io_kbd_data", "Keyboard Data / Status register"),
    0x0056: ("io_sn76494_sound", "SN76494 Sound Generator (Volume / Frequency)"),
    0x005A: ("io_rtc_data", "MM58167 RTC Data register"),
    0x005C: ("io_rtc_addr", "MM58167 RTC Address / Control register"),
    0x0060: ("io_i82730_ca", "82730 Channel Attention (CA) trigger"),
    0x0070: ("io_ppi_porta", "8255 PPI Port A (Memory size, Cassette, iSBX)"),
    0x0072: ("io_ppi_portb", "8255 PPI Port B (Status: iSBX bit 7, 50/60Hz bit 6, RTC bit 1)"),
    0x0074: ("io_ppi_portc", "8255 PPI Port C (Kbd enable, Gfx mode, NVRAM bank)"),
    0x0076: ("io_ppi_ctrl", "8255 PPI Control word (Mode setup)"),
    0x0080: ("io_nvram_base", "NVRAM start (128 bytes bank-switched, 80h-FFh)"),
    0x0100: ("io_lan_ca_pulse", "Intel 82586 Ethernet Channel Attention / Trigger pulse"),
    0x0180: ("io_palette_base", "Palette RAM base (180h - 19Fh)"),
    0x0230: ("io_i82730_reset", "Intel 82730 CRT Text Coprocessor Reset (IRST)"),
    0x0240: ("io_i82730_ca_pulse", "Intel 82730 Channel Attention (CA pulse)"),
    0x0250: ("io_centronics_data", "Centronics Printer Data register"),
    0x0260: ("io_centronics_ctrl", "Centronics Printer Control register"),
    0x0280: ("io_wd2797_status_cmd", "WD2797 FDC Status / Command register"),
    0x0282: ("io_wd2797_track", "WD2797 FDC Track register"),
    0x0284: ("io_wd2797_sector", "WD2797 FDC Sector register"),
    0x0286: ("io_wd2797_data", "WD2797 FDC Data register"),
    0x0288: ("io_floppy_ctrl", "Floppy Control register (Motor 0/1, Drive sel, DDEN)"),
    0x028A: ("io_floppy_test_ctrl", "WD2797 Floppy Test / Motor control register"),
    0x028C: ("io_floppy_ext", "Floppy Extended register"),
    0x028E: ("io_floppy_reserve_ack", "Floppy Reserve / Acknowledge register"),
    0x0290: ("io_floppy_release", "Floppy Release register"),
    0x0292: ("io_floppy_status_aux", "Floppy Auxiliary Status register"),
    0x0294: ("io_floppy_param", "Floppy Parameter register"),
    0x0300: ("io_isbx0_data", "iSBX Multimodule Slot 0 Data (8274 / 8251 serial)"),
    0x0302: ("io_isbx0_ctrl", "iSBX Multimodule Slot 0 Control / Status"),
    0x0314: ("io_isbx1_data", "iSBX Multimodule Slot 1 Data"),
    0x0316: ("io_isbx1_ctrl", "iSBX Multimodule Slot 1 Control / Status"),
    0xFF22: ("io_i186_eoi", "80186 INTC End-Of-Interrupt (EOI) register"),
    0xFF28: ("io_i186_int_mask", "80186 INTC Interrupt Mask register"),
    0xFF2C: ("io_i186_int_in_service", "80186 INTC In-Service register"),
    0xFF30: ("io_i186_timer_int_ctrl", "80186 INTC Timer Interrupt Control register"),
    0xFF32: ("io_i186_dma0_int_ctrl", "80186 INTC DMA 0 Interrupt Control register"),
    0xFF34: ("io_i186_dma1_int_ctrl", "80186 INTC DMA 1 Interrupt Control register"),
    0xFF38: ("io_i186_int1_ctrl", "80186 INTC INT 1 Control register"),
    0xFF3A: ("io_i186_int2_ctrl", "80186 INTC INT 2 Control register"),
    0xFF3E: ("io_i186_int_poll", "80186 INTC Interrupt Poll register"),
    0xFF50: ("io_i186_timer0_count", "80186 Timer 0 Count register (T0CNT)"),
    0xFF52: ("io_i186_timer0_max_a", "80186 Timer 0 Max Count A register (T0CMPA)"),
    0xFF54: ("io_i186_timer0_max_b", "80186 Timer 0 Max Count B register (T0CMPB)"),
    0xFF56: ("io_i186_timer0_ctrl", "80186 Timer 0 Mode / Control register (T0CON)"),
    0xFF58: ("io_i186_timer1_count", "80186 Timer 1 Count register (T1CNT)"),
    0xFF5A: ("io_i186_timer1_max_a", "80186 Timer 1 Max Count A register (T1CMPA)"),
    0xFF5C: ("io_i186_timer1_max_b", "80186 Timer 1 Max Count B register (T1CMPB)"),
    0xFF5E: ("io_i186_timer1_ctrl", "80186 Timer 1 Mode / Control register (T1CON)"),
    0xFF60: ("io_i186_timer2_count", "80186 Timer 2 Count register (T2CNT)"),
    0xFF62: ("io_i186_timer2_max_a", "80186 Timer 2 Max Count A register (T2CMPA)"),
    0xFF66: ("io_i186_timer2_ctrl", "80186 Timer 2 Mode / Control register (T2CON)"),
    0xFFA0: ("io_i186_umcs", "80186 UMCS (Upper Memory Chip Select: Boot ROM 32KB)"),
    0xFFA2: ("io_i186_pacs", "80186 PACS (Peripheral Chip Select: Base 0000h)"),
    0xFFA4: ("io_i186_lmcs", "80186 LMCS (Lower Memory Chip Select: Base RAM)"),
    0xFFA6: ("io_i186_mpcs", "80186 MPCS (Mid-Range Memory / Peripheral Chip Select)"),
    0xFFA8: ("io_i186_mmcs", "80186 MMCS (Mid-Range Memory Chip Select: CRT-RAM D0000h)"),
    0xFFC0: ("io_i186_dma0_src_lo", "80186 DMA 0 Lower Source Address"),
    0xFFC2: ("io_i186_dma0_src_hi", "80186 DMA 0 Upper Source Address"),
    0xFFC4: ("io_i186_dma0_dst_lo", "80186 DMA 0 Lower Destination Address"),
    0xFFC6: ("io_i186_dma0_dst_hi", "80186 DMA 0 Upper Destination Address"),
    0xFFC8: ("io_i186_dma0_count", "80186 DMA 0 Transfer Count"),
    0xFFCA: ("io_i186_dma0_ctrl", "80186 DMA 0 Control register"),
    0xFFD0: ("io_i186_dma1_src_lo", "80186 DMA 1 Lower Source Address"),
    0xFFD2: ("io_i186_dma1_src_hi", "80186 DMA 1 Upper Source Address"),
    0xFFD4: ("io_i186_dma1_dst_lo", "80186 DMA 1 Lower Destination Address"),
    0xFFD6: ("io_i186_dma1_dst_hi", "80186 DMA 1 Upper Destination Address"),
    0xFFD8: ("io_i186_dma1_count", "80186 DMA 1 Transfer Count"),
    0xFFDA: ("io_i186_dma1_ctrl", "80186 DMA 1 Control register"),
    0xFFFE: ("io_i186_pcb_reloc", "80186 PCB Relocation Register"),
}

def replace_io_symbols(mnemonic, args_str):
    """Replace raw I/O port numbers with symbolic equates."""
    op = mnemonic.strip().upper()
    if op == "MOV":
        m = re.match(r"^DX\s*,\s*0*([0-9A-Fa-f]{1,4})[Hh]?$", args_str.strip(), re.IGNORECASE)
        if m:
            val = int(m.group(1), 16)
            if val in IO_PORT_SYMBOLS:
                return f"DX, {IO_PORT_SYMBOLS[val][0]}"
    elif op == "IN":
        m = re.match(r"^(AL|AX)\s*,\s*0*([0-9A-Fa-f]{1,4})[Hh]?$", args_str.strip(), re.IGNORECASE)
        if m:
            val = int(m.group(2), 16)
            if val in IO_PORT_SYMBOLS:
                return f"{m.group(1)}, {IO_PORT_SYMBOLS[val][0]}"
    elif op == "OUT":
        m = re.match(r"^0*([0-9A-Fa-f]{1,4})[Hh]?\s*,\s*(AL|AX)$", args_str.strip(), re.IGNORECASE)
        if m:
            val = int(m.group(1), 16)
            if val in IO_PORT_SYMBOLS:
                return f"{IO_PORT_SYMBOLS[val][0]}, {m.group(2)}"
    return args_str

def render_bits8(b):
    return "".join("#" if (b & (1 << (7 - i))) else "." for i in range(8))


def emit_string_bytes(text_bytes, base_off):
    """Udskriver bytes som DB 'str'-linjer med [XXXXh]-annotation paa foerste byte.
    Ikke-printable bytes faar individuelle DB med annotation.  Enkelt-byte
    printable faar ogsaa individuel DB for overskuelighed."""
    out = []
    i = 0
    while i < len(text_bytes):
        j = i
        # 0x27 (enkelt-anfoerselstegn) emittes som hex for at undgaa ASM86-citerings-
        # problemer med '''' (asm86_port.py tolker det forkert).
        # 0x27 (') og 0x22 (") undgaas i string-literals: begge foraarsager
        # citerings-problemer i asm86_port.py (0x22 -> DB ''', 0x27 -> fejl).
        while j < len(text_bytes) and 32 <= text_bytes[j] < 127 \
                and text_bytes[j] not in (0x22, 0x27):
            j += 1
        run = text_bytes[i:j]
        if run:
            ann = f"[{base_off+i:04X}h]"
            out.append(f"    DB  '{run.decode('latin-1')}'  ; {ann}")
            i = j
            continue
        b = text_bytes[i]
        note = {0x0D: 'CR', 0x0A: 'LF', 0xFF: 'end-marker',
                0x27: "enkelt-anfoerselstegn",
                0x22: "dobbelt-anfoerselstegn"}.get(b, f'0{b:02X}h')
        out.append(f"    DB  0{b:02X}h                  ; {note} [{base_off+i:04X}h]")
        i += 1
    return out


def format_pascal_region(rom, start, end, pascal_map, test_map, plain_map,
                         known_labels):
    """Formatter til data-regioner med Pascal-strenge og klartekst-strenge.

    pascal_map:  {length_byte_addr: (err_code, text_string)}
    test_map:    {text_start_addr: (text_len, test_name_comment)}
    plain_map:   {text_start_addr: (text_len, label_or_None)}
    known_labels: dict der maappes addr -> label-navn (for label-emission)
    """
    out = []
    p = start
    while p < end:
        # Ekstern label fra known_labels (som IKKE er region-etiketten selv)
        lbl = known_labels.get(p)

        # Kendt Pascal-streng (laengde-byte ved p)
        if p in pascal_map:
            err_code, ptext = pascal_map[p]
            str_len = rom[p]
            str_start = p + 1
            out.append(f"; Pascal-streng kode={err_code:02X}h: \"{ptext.strip()}\" ({str_len} tegn)")
            out.append(f"    DB  0{str_len:02X}h                  ; Laengde: {str_len} tegn [{p:04X}h]")
            if lbl:
                out.append(f"{lbl}:")
            # label paa tekststarten hvis der er en
            txt_lbl = known_labels.get(str_start)
            if txt_lbl:
                out.append(f"{txt_lbl}:")
            out.extend(emit_string_bytes(bytes(rom[str_start:str_start + str_len]),
                                         str_start))
            out.append("")
            p = str_start + str_len
            continue

        # Testbeskrivelse (plain string fra diag_test_descriptor_table)
        if p in test_map:
            tlen, tname = test_map[p]
            out.append(f"; Testbeskrivelse: \"{tname}\"")
            if lbl:
                out.append(f"{lbl}:")
            out.extend(emit_string_bytes(bytes(rom[p:p + tlen]), p))
            out.append("")
            p += tlen
            continue

        # Kendt plain-string (fx ':Memory test :')
        if p in plain_map:
            plen, plbl = plain_map[p]
            if lbl:
                out.append(f"{lbl}:")
            if plbl and plbl != lbl:
                out.append(f"{plbl}:")
            out.extend(emit_string_bytes(bytes(rom[p:p + plen]), p))
            out.append("")
            p += plen
            continue

        # Heuristik: ser ud som Pascal-streng?
        # Guard: spring over hvis spændet [next_p, next_p+b) overlapper en KENDT
        # indgang (ellers kan mellemrum 20h sluge fx str_test_82586_lan @ 280Ch).
        b = rom[p]
        next_p = p + 1
        if (1 <= b <= 40 and next_p + b <= end
                and not any(
                    q in pascal_map or q in test_map
                    or q in plain_map or q in known_labels
                    for q in range(next_p, next_p + b)
                )):
            potential = bytes(rom[next_p:next_p + b])
            if all(32 <= c < 128 for c in potential):
                hdr_lbl = known_labels.get(next_p)
                out.append(f"    DB  0{b:02X}h                  ; Laengde: {b} tegn [{p:04X}h]")
                if lbl:
                    out.append(f"{lbl}:")
                if hdr_lbl:
                    out.append(f"{hdr_lbl}:")
                out.extend(emit_string_bytes(potential, next_p))
                out.append("")
                p += 1 + b
                continue

        # Enkelt-byte (separatortegn, end-marker osv.)
        note = {0xFF: 'end-marker', 0x00: 'terminator'}.get(
            b, f"'{chr(b)}'" if 32 <= b < 127 else 'separatortegn')
        if lbl:
            out.append(f"{lbl}:")
        out.append(f"    DB  0{b:02X}h                  ; {note} [{p:04X}h]")
        p += 1
    return out

# Maalt 2026-11-30 (tools/data_shapes.py font): begge chargen-tabeller (DK710
# 50 Hz og DK914 60 Hz) bruger dansker-national tegnsats (ISO 646-DK) paa de
# seks koder - glyferne er laesbare som AE/O-streg/A-ring hhv. ae/o-streg/a-ring.
# ASCII-punktegningen alene er derfor forkert her. 80h-FFh-gaetterne nedenfor er
# derimod IKKE verifikerede (vaeret aendringer i post-formatet, ej tegnsats).
DK_NATIONAL = {0x5B: "'AE'", 0x5C: "'OE' (O med streg)", 0x5D: "'AA' (A med ring)",
               0x7B: "'ae'", 0x7C: "'oe' (o med streg)", 0x7D: "'aa' (a med ring)"}

def format_char_desc(c):
    if c in DK_NATIONAL:
        return f"{chr(c)} / {DK_NATIONAL[c]} (DK-national)"
    if 32 <= c <= 126:
        return f"'{chr(c)}'"
    elif c == 0x86:
        return "'æ' / 'å'"
    elif c == 0x8F:
        return "'Å'"
    elif c == 0x91:
        return "'æ'"
    elif c == 0x92:
        return "'Æ'"
    elif c == 0x9B:
        return "'ø'"
    elif c == 0x9D:
        return "'Ø'"
    else:
        return f"char {c:02X}h"


def format_text_crlf_region(rom, start, end, known_labels=None):
    """Tekst-region formateret saa CR+LF (0Dh, 0Ah) altid staar sidst paa linjen.
    Hvert logisk linje-indhold faar sin egen DB-saetning.
    0x27 (') og 0x22 (") emitteres som hex (asm86_port.py-bug).
    0FFh (RC759 display-formatkode) faar kommentar.
    Pascal-laengde-heuristik: byte b (1-40, ikke CR/LF/FF) efterfulgt af netop b
    printbare tegn der slutter med et ikke-printbart tegn eller region-ende ->
    emitteres som DB laengde, 'tekst'.
    """
    out = []
    known_labels = known_labels or {}
    p = start
    while p < end:
        # Sub-label fra known_labels (undtagen regionens startadresse)
        if p != start and p in known_labels:
            lbl = known_labels[p]
            out.append(f"{lbl}:")
        b = rom[p]
        # Pascal-laengde-heuristik: 1-40, ikke styretegn
        if (1 <= b <= 40 and b not in (0x0D, 0x0A, 0xFF)
                and p + 1 + b <= end):
            potential = bytes(rom[p + 1 : p + 1 + b])
            after = rom[p + 1 + b] if p + 1 + b < end else 0x00
            # Alle tegn printbare OG ikke ' eller ", og naeste tegn er ikke printbart
            if (all(32 <= c < 128 and c not in (0x22, 0x27) for c in potential)
                    and not (32 <= after < 127)):
                txt = potential.decode('latin-1')
                out.append(f"    DB  0{b:02X}h , '{txt}'  ; laengde {b}")
                p += 1 + b
                continue
        # Byg en printbar run (uden ' og "); stop ogsaa ved kendte sub-labels.
        # Foerste tegn (b) er altid med; sub-label check starter fra byte nr. 2.
        if 32 <= b < 127 and b not in (0x22, 0x27):
            run = [chr(b)]
            p += 1
            while p < end and 32 <= rom[p] < 127 and rom[p] not in (0x22, 0x27):
                if p in known_labels:
                    break  # sub-label: afslut run saa labelen emitteres naeste iteration
                run.append(chr(rom[p]))
                p += 1
            text = ''.join(run)
            # Check for CR/LF suffix
            suffix = ""
            if p + 1 < end and rom[p] == 0x0D and rom[p + 1] == 0x0A:
                suffix = " , 0Dh  , 0Ah"
                p += 2
            elif p < end and rom[p] == 0x0A:
                suffix = " , 0Ah"
                p += 1
            elif p < end and rom[p] == 0x0D:
                suffix = " , 0Dh"
                p += 1

            # Del i bidder af max 48 tegn saa linjer altid er under ~65 kolonner
            while len(text) > 48:
                out.append(f"    DB  '{text[:48]}'")
                text = text[48:]
            if text:
                out.append(f"    DB  '{text}'{suffix}")
            elif suffix:
                out.append(f"    DB {suffix.lstrip(' ,')}")
        elif b == 0x0D and p + 1 < end and rom[p + 1] == 0x0A:
            out.append("    DB  0Dh  , 0Ah")
            p += 2
        elif b == 0x0D:
            out.append("    DB  0Dh")
            p += 1
        elif b == 0x0A:
            out.append("    DB  0Ah")
            p += 1
        elif b == 0xFF:
            out.append("    DB  0FFh                       ; RC759 display format-/slut-kode")
            p += 1
        else:
            out.append(f"    DB  0{b:02X}h")
            p += 1
    return out


# RAM scratchpad variables and hardware data allocations (Segment 0000h)
RAM_SCRATCHPAD_SYMBOLS = {
    # System base segments (defined at FB84:0000 and FB84:0002 in code segment)
    0x0000: ("rom_segment_base", "DW", "Base segment for ROM data (F800h)"),
    0x0002: ("ram_segment_base", "DW", "Base segment for RAM (0000h)"),

    # DMA Channel 0 cached I/O registers & accumulators (0001h - 0013h)
    0x0001: ("var_dma0_status", "DB", "DMA Channel 0 statusflag"),
    0x0003: ("var_dma0_channel_id", "DB", "DMA aktiv kanal-ID"),
    0x0004: ("var_dma0_byte_count", "DW", "DMA overførsels-akkumulator"),
    0x0006: ("var_dma0_mode_flags", "DB", "DMA mode kontrolflag"),
    0x0007: ("var_dma0_reg_dest_hi", "DW", "Cached I/O port: FFC6h (DMA 0 Dest Hi)"),
    0x0009: ("var_dma0_reg_dest_lo", "DW", "Cached I/O port: FFC4h (DMA 0 Dest Lo)"),
    0x000B: ("var_dma0_reg_src_hi", "DW", "Cached I/O port: FFC2h (DMA 0 Src Hi)"),
    0x000D: ("var_dma0_reg_src_lo", "DW", "Cached I/O port: FFC0h (DMA 0 Src Lo)"),
    0x000F: ("var_dma0_reg_count", "DW", "Cached I/O port: FFC8h (DMA 0 Transfer Count)"),
    0x0011: ("var_dma0_reg_control", "DW", "Cached I/O port: FFCAh (DMA 0 Control Word)"),

    # Boot loader / Drive parameters (0014h - 001Dh)
    0x0014: ("var_boot_status", "DB", "Resultat af sektor 1 indlæsning (FFh = gyldig bootsektor)"),
    0x0015: ("var_boot_drive_table", "BYTES 4", "Drev-tabel og status for floppy drev A, B, C, D (4 bytes, 0015h-0018h)"),
    0x0019: ("var_boot_device_char", "DB", "Aktivt boot-medie tegn ('A'=Floppy, 'N'=Net, 'M'=PROM)"),
    0x001A: ("var_boot_entry_addr", "DD", "32-bit far pointer til startadresse for indlæst bootsektor"),

    # Floppy configuration & parameters (005Dh - 0081h)
    0x005D: ("var_boot_retry_counter", "DB", "Antal gensøgningsforsøg ved diskfejl"),
    0x005E: ("var_boot_step_rate", "DB", "FDC stepping rate parameter"),
    0x005F: ("var_boot_head_settle", "DB", "FDC head settle time parameter"),
    0x0060: ("var_floppy_motor_off_delay", "DW", "FDC motor-off forsinkelsestæller"),
    0x0062: ("var_floppy_motor_timer", "DB", "Diskette motor off timeout"),
    0x0063: ("var_floppy_target_drive", "DB", "Valgt diskettedrev buffer (0=A, 1=B, 2=C, 3=D)"),
    0x0064: ("var_floppy_current_drive", "DB", "Nuværende aktive diskettedrev"),
    0x0065: ("var_nvram_valid_magic", "DB", "NVRAM valideringsbyte (skal matche AAh)"),
    0x0066: ("var_nvram_checksum", "DB", "NVRAM beregnet kontrolsum"),
    0x0067: ("var_boot_drive_preselect", "DB", "Forvalgt bootdrev fra tastatur under countdown ('A', 'B', ...)"),
    0x0068: ("var_floppy_boot_unit", "DB", "Diskette bootdrev enhedsnummer"),
    0x0069: ("var_floppy_boot_flag", "DB", "Diskette boot aktiv flag (sat til 1 ved boot)"),
    0x006A: ("var_floppy_drive_type", "DB", "Diskettedrev type (3.5 / 5.25 tommer)"),
    0x006B: ("var_floppy_sector_num", "DW", "Sektornummer til diskette-læsning"),
    0x006D: ("var_floppy_buffer_ptr", "DW", "RAM-bufferadresse til indlæst diskettesektor"),
    0x006F: ("var_floppy_head_num", "DW", "Aktivt diskettehoved (0 eller 1)"),
    0x0071: ("var_floppy_media_density", "DW", "Diskette mediadensitet (FM / MFM)"),
    0x0073: ("var_floppy_track_num", "DW", "Spurnummer til diskette-læsning"),
    0x0075: ("var_floppy_last_seek", "DW", "Sidste søgte spor / kalibrering"),
    0x0077: ("var_floppy_step_delay", "DW", "FDC stepping forsinkelse ord"),
    0x0079: ("var_floppy_bytes_per_sec", "DB", "Bytes pr. sektor kode"),
    0x007A: ("var_floppy_sectors_per_trk", "DW", "Sektorer pr. spor"),
    0x007C: ("var_floppy_gap_length", "DW", "FDC gap length parameter"),
    0x007E: ("var_floppy_data_length", "DW", "FDC data length parameter"),
    # Dual-use: boot PROM bruger 0080h som var_nvram_boot_default (DW) under POST.
    # CCPM installerer INT 20H-27H (8259A IRQ0-7) og INT 28H-30H (XIOS/Net/IMC)
    # her ved boot-tid -- kilde: Piccoline/Partner Programmers Guide Appendix C.
    0x0080: ("var_nvram_boot_default", "DW", "Boot PROM: standard boot-enhed fra NVRAM; CCPM: INT 20H IP (IRQ0 Floppy 0000:0080H)"),
    0x0082: ("ivt_int20_cs", "DW", "CCPM runtime: INT 20H CS (Floppy controller, 8259A IR0, 0000:0082H)"),
    0x0084: ("ivt_int21_ip", "DW", "CCPM runtime: INT 21H IP (Tastaturinterface, 8259A IR1, 0000:0084H)"),
    0x0086: ("ivt_int21_cs", "DW", "CCPM runtime: INT 21H CS (Tastaturinterface, 0000:0086H)"),
    0x0088: ("ivt_int22_ip", "DW", "CCPM runtime: INT 22H IP (DPC interface, 8259A IR2, 0000:0088H)"),
    0x008A: ("ivt_int22_cs", "DW", "CCPM runtime: INT 22H CS (DPC interface, 0000:008AH)"),
    0x008C: ("ivt_int23_ip", "DW", "CCPM runtime: INT 23H IP (Realtidsur RTC, 8259A IR3, 0000:008CH)"),
    0x008E: ("ivt_int23_cs", "DW", "CCPM runtime: INT 23H CS (Realtidsur, 0000:008EH)"),
    0x0090: ("ivt_int24_ip", "DW", "CCPM runtime: INT 24H IP (CRT 82730, 8259A IR4, 0000:0090H)"),
    0x0092: ("ivt_int24_cs", "DW", "CCPM runtime: INT 24H CS (CRT 82730, 0000:0092H)"),
    0x0094: ("ivt_int25_ip", "DW", "CCPM runtime: INT 25H IP (Netvaerkscontroller, 8259A IR5, 0000:0094H)"),
    0x0096: ("ivt_int25_cs", "DW", "CCPM runtime: INT 25H CS (Netvaerkscontroller, 0000:0096H)"),
    0x0098: ("ivt_int26_ip", "DW", "CCPM runtime: INT 26H IP (Parallelinterface, 8259A IR6, 0000:0098H)"),
    0x009A: ("ivt_int26_cs", "DW", "CCPM runtime: INT 26H CS (Parallelinterface, 0000:009AH)"),
    0x009C: ("ivt_int27_ip", "DW", "CCPM runtime: INT 27H IP (ubrugt, 8259A IR7, 0000:009CH)"),
    0x009E: ("ivt_int27_cs", "DW", "CCPM runtime: INT 27H CS (ubrugt, 0000:009EH)"),
    0x00A0: ("ivt_int28_ip", "DW", "CCPM runtime: INT 28H IP (XIOS-funktionskald, 0000:00A0H)"),
    0x00A2: ("ivt_int28_cs", "DW", "CCPM runtime: INT 28H CS (XIOS-funktionskald, 0000:00A2H)"),
    0x00A4: ("ivt_int29_ip", "DW", "CCPM runtime: INT 29H IP (Netvaerksdriver, 0000:00A4H)"),
    0x00A6: ("ivt_int29_cs", "DW", "CCPM runtime: INT 29H CS (Netvaerksdriver, 0000:00A6H)"),
    0x00A8: ("ivt_int30_ip", "DW", "CCPM runtime: INT 30H IP (IMC, 0000:00A8H)"),
    0x00AA: ("ivt_int30_cs", "DW", "CCPM runtime: INT 30H CS (IMC, 0000:00AAH)"),

    # Screen / 82730 Display parameters (00C7h - 011Fh)
    0x00C7: ("var_screen_tab_stop", "DW", "Tabulatorstop interval"),
    0x00C9: ("var_screen_bell_duration", "DB", "Bip-varighed for skærm-klokke"),
    0x00CA: ("var_screen_bell_pitch", "DB", "Tonehøjde for skærm-klokke"),
    0x00CB: ("var_screen_esc_state", "DB", "ANSI / VT escape-sekvens dekodningstilstand"),
    0x00CC: ("var_screen_esc_param1", "DB", "ANSI escape parameter 1"),
    0x00CD: ("var_screen_esc_param2", "DB", "ANSI escape parameter 2"),
    0x00CE: ("var_screen_char_temp", "DB", "Midlertidigt skærmtegn"),
    0x00CF: ("var_screen_attrib_temp", "DB", "Midlertidig skærm-attribut"),
    0x00D0: ("var_screen_insert_mode", "DB", "Indsætningstilstand (insert mode) flag"),
    0x00D1: ("var_screen_keyclick_en", "DB", "Tastatur-klik lyd aktiveringsflag"),
    0x00D2: ("var_screen_cursor_type", "DW", "Markørtype (blok / understregning / skjult)"),
    0x00D4: ("var_screen_page_offset", "DW", "Side-offset i skærmhukommelse"),
    0x00D6: ("var_screen_line_wrap", "DB", "Automatisk linjeskift flag"),
    0x00D7: ("var_screen_reverse_video", "DB", "Inverteret video (reverse) flag"),
    0x00D8: ("var_screen_charset_mode", "DB", "Tegnsæt-tilstand (G0/G1/grafik)"),
    0x00D9: ("var_screen_field_attr", "DB", "Aktivt feltattribut"),
    0x00DA: ("var_screen_underl_attr", "DB", "Understregnings-attribut"),
    0x00DB: ("var_screen_font_select", "DB", "Aktivt skærmtegnsæt (50Hz / 60Hz)"),
    0x00DC: ("var_screen_dim_attr", "DB", "Dæmpet/halv lysstyrke attribut"),
    0x00DD: ("var_screen_color_mode", "DB", "Farve / monokrom tilstand"),
    0x00DE: ("var_screen_active_page", "DB", "Aktiv skærmside nummer"),
    0x00DF: ("var_screen_display_flags", "DB", "Skærm-status og opdateringsflag"),
    0x00E0: ("var_screen_cursor_col", "DW", "Aktiv tekstmarkør kolonneposition (0 - 79)"),
    0x00E2: ("var_screen_cursor_row", "DW", "Aktiv tekstmarkør rækkeposition (0 - 24)"),
    0x00E4: ("var_screen_buffer_base", "DW", "Skærmbuffer basesegment i RAM (3000h)"),
    0x00E6: ("var_screen_attribute", "DW", "Aktiv skærm-attribut (farve, fremhævning, inverteret)"),
    0x00E8: ("var_screen_window_top", "DW", "Skærmvindue top-linje"),
    0x00EA: ("var_screen_window_bottom", "DW", "Skærmvindue bund-linje"),
    0x00EC: ("var_screen_window_left", "DW", "Skærmvindue venstre kolonne"),
    0x00EE: ("var_screen_window_right", "DW", "Skærmvindue højre kolonne"),
    0x00F0: ("var_screen_scroll_count", "DW", "Antal linjer der skal scrolles"),
    0x00F2: ("var_screen_scroll_direction", "DW", "Scroll-retning (0=op, 1=ned)"),
    0x00F4: ("var_screen_fill_char", "DW", "Udfyldningstegn ved scroll / ryd"),
    0x00F6: ("var_screen_fill_attr", "DW", "Udfyldningsattribut"),
    0x00F8: ("var_screen_status_buffer", "BYTES 6", "Skærm-status descriptor buffer (6 bytes, 00F8h-00FDh)"),
    0x00FE: ("var_82730_row_table_ptr", "DW", "Pointer til aktiv rækketabel i 82730 displaybuffer"),
    0x0100: ("var_82730_row_attrib", "DW", "82730 rækkeattribut ord"),
    0x0102: ("var_82730_ctrl_flags", "DW", "82730 interne kontrolflag"),
    0x0104: ("var_82730_sync_status", "DW", "82730 synkroniseringsstatus"),
    0x0106: ("var_82730_frame_count", "DW", "82730 billedtæller / VSYNC frames"),
    0x0108: ("var_lan_packet_header", "BYTES 24", "Netværks/konsol pakkestyreblok (24 bytes, 0108h-011Fh)"),

    # Selftest & POST diagnostics (0120h - 013Fh)
    0x0120: ("var_selftest_error_flags", "DB", "Diagnostisk fejlstatus (00h = alt OK, 01h = fejl)"),
    0x0121: ("var_selftest_error_subcode", "DB", "Detaljeret fejlkode / fejlet register for hardwaretest"),
    0x0122: ("var_selftest_failing_reg", "DB", "Fejlet register-ID under selftest"),
    0x0123: ("var_selftest_error_count", "DW", "Akkumuleret antal hardwarefejl under selftest"),
    0x0125: ("var_selftest_failing_dev", "DB", "ID på fejlet hardware-enhed (FDC, LAN, Timer, DMA, etc.)"),
    0x0126: ("var_selftest_dev_subindex", "DB", "Underindeks på fejlet hardwareenhed"),
    0x0127: ("var_selftest_loop_count", "DW", "Løkke-tæller ved gentagne diagnostiske tests"),
    0x0129: ("var_selftest_pattern", "DW", "Diagnostisk testmønster ord"),
    0x012B: ("var_selftest_dma_timer", "DW", "Diagnostisk DMA/timer timeout tæller"),
    0x012D: ("var_boot_status_flags", "DW", "Boot-status & warm-boot flag word (bit 9=spring RAM-test over, bit 11=fortsæt)"),
    0x012F: ("var_kbd_ctrl_alt_state", "DB", "Tastatur modifier status (Ctrl + Alt detektering)"),
    0x0130: ("var_kbd_shift_state", "DB", "Tastatur Shift-tast tracking"),
    0x0131: ("var_kbd_caps_lock_state", "DB", "Tastatur Caps Lock tilstand"),
    0x0132: ("var_kbd_key_ready", "DB", "Tastatur event-flag (FFh = tastetryk klar i buffer)"),
    0x0133: ("var_kbd_ascii_char", "DB", "Modtaget ASCII tegn fra tastaturet"),
    0x0134: ("var_kbd_raw_scancode", "DB", "Rå scancode fra tastatur-controller"),
    0x0135: ("var_timer0_tick_count", "DW", "Timer 0 interrupt tæller (opdateres hvert 10 ms af timer ISR)"),
    0x0137: ("var_console_cursor_pos", "DW", "Aktiv konsol markørposition (AL=kolonne, AH=række)"),
    0x0139: ("var_boot_countdown_sec", "DB", "Nedtællingssekunder for bootprompt (10 sekunder nedtælling)"),
    0x0400: ("var_dram_refresh_test_buffer", "BYTES 8192", "DRAM refresh test buffer (0400h - 23FFh, 8 KB)"),

    # Network / LAN 82586 Subsystem (Segment 0000:4Bxx)
    0x4B00: ("var_lan_rx_base_buf", "BYTES 24", "LAN modtagebuffer startområde (24 bytes, 4B00h-4B17h)"),
    0x4B18: ("var_lan_desc_ptr", "DW", "LAN buffer descriptor pointer"),
    0x4B1A: ("var_lan_desc_len", "DW", "LAN buffer descriptor længde"),
    0x4B1C: ("var_lan_desc_flags", "DW", "LAN buffer descriptor kontrolflag"),
    0x4B1E: ("var_lan_station_id", "DW", "Ethernet/LAN lokal maskin-adresse (82586 station ID)"),
    0x4B20: ("var_lan_server_id", "DB", "Ethernet/LAN boot-server adresse"),
    0x4B21: ("var_lan_client_ip_lo", "DW", "Klient netværksadresse lav"),
    0x4B23: ("var_lan_client_ip_hi", "DW", "Klient netværksadresse høj"),
    0x4B25: ("var_lan_subnet_mask", "DW", "Netværks subnet maske"),
    0x4B27: ("var_lan_gateway_id", "DW", "Netværks gateway station"),
    0x4B29: ("var_lan_retry_limit", "DW", "Maksimalt antal genudsendelser"),
    0x4B2B: ("var_lan_packet_len", "DW", "Modtaget netværkspakke længde"),
    0x4B2D: ("var_lan_rx_status", "DW", "Netværks modtage-status flag"),
    0x4B2F: ("var_lan_response_buf", "BYTES 5", "Netværks svarmodtagelse buffer (5 bytes, 4B2Fh-4B33h)"),
    0x4B34: ("var_lan_tx_timeout", "DB", "Sende-timeout tæller"),
    0x4B35: ("var_lan_protocol_type", "DB", "Protokoltype (NDOS / CCP/M Net)"),
    0x4B36: ("var_lan_buffer_offset", "DB", "Netværks DMA buffer-adresse"),
    0x4B37: ("var_lan_command_code", "DB", "Netværks kommando / NDOS protokolkode"),
    0x4B38: ("var_lan_sub_command", "DB", "Netværks underkommando"),
    0x4B39: ("var_lan_param_buf", "BYTES 8", "Netværks parameter buffer (8 bytes, 4B39h-4B40h)"),
    0x4B41: ("var_lan_window_size", "DB", "Pakkestrøm vinduesstørrelse"),
    0x4B42: ("var_lan_ack_expected", "DB", "Forventet kvitteringsnummer"),
    0x4B43: ("var_lan_last_ack", "DB", "Sidst modtagne kvittering"),
    0x4B44: ("var_lan_sequence_num", "DB", "Netværkspakke sekvensnummer"),
    0x4B45: ("var_lan_tx_packets", "DB", "Sendte pakker tæller"),
    0x4B46: ("var_lan_rx_packets", "DB", "Modtagne pakker tæller"),
    0x4B47: ("var_lan_nak_count", "DB", "Modtagne NAK tæller"),
    0x4B48: ("var_lan_crc_error_count", "DB", "Modtagne CRC fejl tæller"),
    0x4B49: ("var_lan_collision_count", "DB", "Ethernet kollisionstæller"),
    0x4B4A: ("var_lan_mac_address", "BYTES 6", "Ethernet hardware MAC-adresse (6 bytes, 4B4Ah-4B4Fh)"),
    0x4B50: ("var_lan_multicast_flag", "DB", "Multicast modtageflag"),
    0x4B51: ("var_lan_tx_packet_buf", "BYTES 36", "Netværks sendepakkebuffer (36 bytes, 4B51h-4B74h)"),
    0x4B75: ("var_lan_scb_status", "DW", "82586 System Control Block status"),
    0x4B77: ("var_lan_scb_command", "DB", "82586 SCB kommandoord"),
    0x4B78: ("var_lan_timeout_counter", "DB", "Timeout tæller for netværkssvar"),
    0x4B79: ("var_lan_boot_entry", "DW", "32-bit entry point for netværks-bootet OS"),
    0x4B7B: ("var_lan_dma_channel", "DW", "DMA kanal til 82586"),
    0x4B7D: ("var_lan_irq_vector", "DW", "Afbrudsvektor for LAN interrupt"),
    0x4B7F: ("var_lan_tx_buffer_ptr", "DW", "Sendebuffer pointer"),
    0x4B81: ("var_lan_rx_buffer_ptr", "DW", "Modtagebuffer pointer"),
    0x4B83: ("var_lan_alt_mac_addr", "BYTES 6", "Alternativ Ethernet MAC-adresse (6 bytes, 4B83h-4B88h)"),
    0x4B89: ("var_lan_conn_state_block", "BYTES 8", "Netværks forbindelsesblok (8 bytes, 4B89h-4B90h)"),
    0x4B91: ("var_lan_frame_error_count", "DB", "Modtagne fejlrammer (CRC / Alignment)"),
    0x4B92: ("var_lan_activity_flag", "DB", "Netværksaktivitets-indikator"),
    0x4B93: ("var_lan_link_status", "DB", "Fysisk kabel / link status"),
    0x4B94: ("var_lan_last_error", "DB", "Sidste rapporterede netværksfejlkode"),
    0x4B95: ("var_lan_connection_state", "DB", "Forbindelsestilstand"),
    0x4B96: ("var_lan_remote_port", "DB", "Fjernport nummer"),
    0x4B97: ("var_lan_remote_node_params", "BYTES 6", "Fjernstations parametre (6 bytes, 4B97h-4B9Ch)"),
    0x4B9D: ("var_lan_local_port", "DB", "Lokal port nummer"),
    0x4B9E: ("var_lan_tx_retry_count", "DB", "Sendeforsøg tæller"),
    0x4B9F: ("var_lan_rx_ready_flag", "DB", "Pakke modtaget og klar til behandling"),
    0x4BA0: ("var_lan_rx_retries", "DW", "Gensendelsesforsøg"),
    0x4BA2: ("var_lan_transfer_len", "DW", "Netværks overførselslængde"),
    0x4BA4: ("var_lan_boot_file_desc", "BYTES 12", "Bootfil descriptor blok (12 bytes, 4BA4h-4BAFh)"),
    0x4BB0: ("var_lan_block_index", "DB", "Nuværende blokindeks i bootfil"),
    0x4BB1: ("var_lan_file_eof_flag", "DW", "Slut på bootfil (EOF) flag"),
    0x4BB3: ("var_lan_data_byte_count", "DW", "Antal databytes i modtaget blok"),
    0x4BB5: ("var_lan_buf_pointer", "DW", "Aktiv bufferpointer i modtaget datablok"),
    0x4BB7: ("var_lan_payload_buffer", "BYTES 128", "Bootfil data payload buffer (128 bytes, 4BB7h-4C36h)"),

    # Floppy Disk Controller subsystem (Segment 0000:64xx)
    0x6400: ("var_fdc_text_work_buffer", "BYTES 10", "Tekst/diagnostik arbejdsbuffer (10 bytes, 6400h-6409h)"),
    0x640A: ("var_fdc_cmd_desc_block", "BYTES 16", "Diskette kommandoblok (16 bytes, 640Ah-6419h)"),
    0x641A: ("var_fdc_result_phase_buf", "BYTES 30", "FDC resultatfase buffer (30 bytes, 641Ah-6437h)"),
    0x6438: ("var_fdc_geometry_params", "BYTES 20", "Diskette geometriparametre (20 bytes, 6438h-644Bh)"),
    0x644C: ("var_fdc_calibration_block", "BYTES 42", "Drev kalibrerings- og statusblok (42 bytes, 644Ch-6475h)"),
    0x6476: ("var_fdc_status_word", "DW", "Diskette-controller statusord"),
    0x6478: ("var_fdc_busy_state", "DB", "Diskette-operation tilstand (FFh=i gang, 01h=færdig, 00h=fejl)"),
    0x6479: ("var_fdc_error_phase", "DB", "Fejlfase under disketteoperation"),
    0x647A: ("var_fdc_timeout_accum", "DW", "FDC timeout akkumulator ord"),
    0x647C: ("var_fdc_seek_target_trk", "DW", "FDC søgemål cylinder/spor ord"),
    0x647E: ("var_fdc_head_settle_cnt", "DW", "FDC head settle tæller ord"),
    0x6480: ("var_fdc_motor_state", "DW", "Diskettedrev motor-tilstand ord"),
    0x6482: ("var_fdc_step_rate_cached", "DW", "Cached stepping rate ord"),
    0x6484: ("var_fdc_head_load_time", "DW", "FDC head load tid ord"),
    0x6486: ("var_fdc_dma_buffer_seg", "DW", "Diskette DMA buffer segment i RAM"),
    0x6488: ("var_fdc_transfer_len", "DW", "Antal bytes overført via DMA til/fra diskette"),
    0x648A: ("var_fdc_cylinder_num", "DB", "Aktiv diskette cylinder/spor"),
    0x648B: ("var_fdc_head_sector", "DB", "Aktivt diskette hoved og sektornummer"),
    0x648C: ("var_fdc_drive_unit", "DB", "Aktivt diskettedrev (0=A:, 1=B:, 2=C:, 3=D:)"),
    0x648D: ("var_fdc_retry_count", "DB", "Akkumuleret diskette genprøvningstæller"),
    0x648E: ("var_fdc_last_error_code", "DB", "Sidste rapporterede diskette controller fejlkode"),
}

def replace_ram_symbols(args_str):
    """Replace raw memory addresses with meaningful symbol names."""
    def repl(m):
        size = m.group(1) or ""
        seg = m.group(2) or ""
        addr = m.group(3)
        try:
            val = int(addr, 16)
            if val in RAM_SCRATCHPAD_SYMBOLS:
                sym_name = RAM_SCRATCHPAD_SYMBOLS[val][0]
                return f"[{size}{seg}{sym_name}]"
            elif val == 0x0F86:
                return f"[{size}{seg}decimal_base_ten_const]"
        except ValueError:
            pass
        return m.group(0)
    
    return re.sub(r"\[((?:BYTE|WORD|DWORD)\s+)?((?:CS|DS|ES|SS):\s*)?0*([0-9A-Fa-f]{1,4})[Hh]?\]", repl, args_str)

INSTRUCTION_ANNOTATIONS = {
    # -------------------------------------------------------------------------
    # Koldstart hardware-initialisering (FB84:0004 - 0039)
    # -------------------------------------------------------------------------
    0x0007: "8255 PPI Kontrolord: Mode 0, Port A/B input, Port C output (1001 0010b)",
    0x000D: "8255 Port C: Sæt bit 3 (08h = NVRAM skrivebeskyttelse off)",
    0x0013: "8255 BSR: Sæt Port C bit 1 (03h = Båndoptager motor off)",
    0x0016: "8255 BSR: Nulstil Port C bit 0 (00h = Båndoptager interface disable)",
    0x0019: "8255 BSR: Sæt Port C bit 6 (0Dh = Skærm 15/22 kHz format kontrol)",
    0x001C: "8255 BSR: Sæt Port C bit 7 (0Fh = Tastatur interface enable)",
    0x001F: "SN76494 Kanal 0 dæmpning (1001 1111b = kanal 0, max attenuation / mute)",
    0x0026: "SN76494 Kanal 1 dæmpning (1011 1111b = kanal 1, max attenuation / mute)",
    0x002D: "SN76494 Kanal 2 dæmpning (1101 1111b = kanal 2, max attenuation / mute)",
    0x0034: "SN76494 Kanal 3 dæmpning (1111 1111b = støjkanal, max attenuation / mute)",

    # -------------------------------------------------------------------------
    # RTC og afbrydelsescontrollere (FB84:0044 - 009C)
    # -------------------------------------------------------------------------
    0x0044: "MM58167 RTC register-pointer 00h (Millisekunder / status)",
    0x0062: "80186 INTC INT1 kontrol: Level-triggered, maskeret, prioritet 7",
    0x0069: "80186 INTC INT2 kontrol: Maskeret, prioritet 7",
    0x0074: "80186 INTC Maskeregister: Maskér Timer, DMA 0/1, INT 2/3 (00CDh)",
    0x0078: "8259A ICW1: Edge-triggered, interval 8, cascade mode, ICW4 kræves (19h)",
    0x007E: "8259A ICW2: Base afbrydelsesvektor 20h for IR0-IR7",
    0x0084: "8259A ICW3: Master uden slave-PICs på IR-indgange (00h)",
    0x0087: "8259A ICW4: 8086 mode, Special Fully Nested, Buffered Master (1Dh)",
    0x008A: "8259A OCW1: Maskér alle IRQs undtagen IR1 tastatur og IR4 CRT (EDh)",
    0x008D: "8255 Port B bit 7: Test for iSBX modul / remote debug (0 = tilstede)",
    0x0093: "iSBX Slot 1 8253: Counter 2, Mode 3 firkantbølge, LSB/MSB (B6h)",
    0x009C: "iSBX Slot 1 8253: Baud-rate divisor = 32 decimal (0020h)",

    # -------------------------------------------------------------------------
    # Timere, iSBX Init og Palet (FB84:00A6 - 01E5)
    # -------------------------------------------------------------------------
    0x00A6: "80186 Timer 1 start-tæller T1CNT (0000h)",
    0x00AD: "80186 Timer 1 komparator T1CMPA (1000 decimal ticks / 1 ms)",
    0x00B8: "80186 Timer 1 kontrol T1CON: Enable, continuous run, intern prescaler (C002h)",
    0x00BC: "8255 Port B bit 7: Test for iSBX modul / remote debug (0 = tilstede)",
    0x00C8: "isbx_uart_init_stream: 8251A UART init-sekvens i ROM (FAh, 37h, FFh)",
    0x00DF: "Palette RAM init-mønster (F0h / 0Fh invertering)",
    0x011C: "8255 Port B bit 7: Send kun banner hvis iSBX modul er tilstede",
    0x013F: "8255 Port B bit 7: Send kun diagnostik hvis iSBX modul er tilstede",
    0x018B: "8255 Port B bit 7: Send kun tegn hvis iSBX modul er tilstede",
    0x01E5: "80186 Timer kontrol nulstilling (C0h)",

    # -------------------------------------------------------------------------
    # Timer & EOI Rutiner (FB84:04A0 - 0B22)
    # -------------------------------------------------------------------------
    0x0484: "8255 Port B bit 7: Modtag seriel data fra iSBX modul som tastaturtegn",
    0x04A0: "80186 Timer 2 start-tæller T2CNT (0000h)",
    0x04B0: "80186 Timer 2 kontrol T2CON: Enable, prescaled clock (C003h)",
    0x04BA: "80186 Timer 2 kontrol T2CON: Enable, continuous run (C002h)",
    0x06A1: "8255 Port B bit 6: Skærmfrekvens (0 = 50 Hz DK710 Piccoline, 40h = 60 Hz DK914 Partner)",
    0x079B: "8255 Port B bit 6: Vælg 82730 displayparametre (0 = 50 Hz, 40h = 60 Hz)",
    0x0AEA: "8259A OCW3: Læs In-Service Register ISR (0Bh)",
    0x0B02: "8259A OCW2: Non-Specific End-Of-Interrupt / EOI (20h)",
    0x0B22: "80186 EOI register: Non-Specific End-Of-Interrupt (8000h)",
    0x0C20: "8255 Port B bit 6: Display timing (0 = 50 Hz, 40h = 60 Hz)",

    # -------------------------------------------------------------------------
    # Selftest og Diagnostik (FB84:128F - 1F20)
    # -------------------------------------------------------------------------
    0x1228: "8255 Port B bit 1: RTC type (0 = MM58167, 02h = CDP1879)",
    0x128F: "Floppy Reserve: Reserver diskettebus til selftest (FFh)",
    0x12A9: "Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h)",
    0x12C7: "Floppy Control: Motor 0 ON, Drev A, DDEN, 2MHz ur (46h)",
    0x1533: "80186 Timer 2 test: Nulstil tæller T2CNT (0000h)",
    0x153A: "80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h)",
    0x1544: "80186 Timer 2 test: T2CON enable continuous (C000h)",
    0x157B: "80186 Timer 1 test: Nulstil tæller T1CNT (0000h)",
    0x1582: "80186 Timer 1 test: T1CMPA = 5 ticks (0005h)",
    0x158C: "80186 Timer 1 test: T1CON enable med prescaler (C008h)",
    0x1593: "80186 Timer 2 test: Nulstil tæller T2CNT (0000h)",
    0x159A: "80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h)",
    0x15A1: "80186 Timer 2 test: T2CON enable continuous (C000h)",
    0x15C6: "80186 Timer 2 test: Nulstil tæller T2CNT (0000h)",
    0x15CD: "80186 Timer 2 test: T2CMPA = 10.000 decimal ticks (2710h)",
    0x15D4: "80186 Timer 2 test: T2CON enable continuous (C000h)",
    0x15DB: "80186 Timer 1 test: Nulstil tæller T1CNT (0000h)",
    0x15E2: "80186 Timer 1 test: T1CMPA = 1000 decimal ticks (03E8h)",
    0x15ED: "80186 Timer 1 test: T1CON enable continuous (C002h)",
    0x1609: "80186 DMA 0 test: Kildeadresse lav word (0400h)",
    0x161C: "80186 DMA 0 test: Destinationsadresse lav word (2400h)",
    0x1632: "80186 DMA 0 test: Transfer count = 1000h ord (4 KB)",
    0x163B: "80186 DMA 0 test: Kontrolord (Mem-to-Mem, word, start = B606h)",
    0x164F: "80186 DMA 1 test: Kildeadresse lav word (0400h)",
    0x1665: "80186 DMA 1 test: Destinationsadresse lav word (4400h)",
    0x167E: "80186 DMA 1 test: Transfer count = 1000h ord (4 KB)",
    0x1687: "80186 DMA 1 test: Kontrolord (Mem-to-Mem, word, start = DA06h)",
    0x173D: "80186 Timer 2 test: Nulstil tæller T2CNT (0000h)",
    0x1744: "80186 Timer 2 test: T2CMPA = 1 tick (0001h)",
    0x174B: "80186 Timer 2 test: T2CON enable med interrupt (E000h)",
    0x177A: "80186 INTC test: Maskér alle undtagen Timer 0/1 (00FCh)",
    0x18F3: "8259A OCW1: Unmask IR5 (WD2797 FDC) til LAN/FDC selftest (DFh)",
    0x1992: "8255 Port B bit 7: Sæt 'R' (Remote debug) i konfigurationstabel hvis tilstede",
    0x1B8C: "8255 BSR: Sæt Port C bit 1 (Båndoptager motor off)",
    0x1B8F: "8255 BSR: Nulstil Port C bit 0 (Båndoptager interface disable)",
    0x1B95: "80186 Timer 0 test: T0CMPA = 750 decimal ticks (02EEh)",
    0x1B9C: "80186 Timer 0 test: T0CMPB = 750 decimal ticks (02EEh)",
    0x1BA3: "80186 Timer 0 test: T0CON enable continuous mode (C013h)",
    0x1BAA: "8255 BSR: Sæt Port C bit 0 (Båndoptager interface enable)",
    0x1BB8: "80186 Timer 0 kontrol: Genstart tæller (C013h)",
    0x1BE9: "80186 Timer 0 kontrol: Genstart tæller (C013h)",
    0x1BFA: "8255 BSR: Nulstil Port C bit 0 (Båndoptager interface disable)",
    0x1C87: "8255 Port B bit 6: Vælg font (0 = 15 kHz DK710 Piccoline, 40h = 22 kHz DK914 Partner)",
    0x1CD1: "Intel 82730 Display test: Palet-testmønster (F0h)",
    0x1D53: "8255 BSR: Nulstil Port C bit 6 (Skærm timing test)",
    0x1D69: "8255 BSR: Sæt Port C bit 6 (Skærm timing test)",
    0x1D75: "Palette RAM testmønster (F0h)",
    0x1DA3: "Centronics printer test: Send FFh til databus",
    0x1E67: "Floppy Control: Motor 0 ON, Drev A, DDEN, 2MHz ur (46h)",
    0x1E7E: "Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h)",
    0x1E9E: "Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h)",
    0x1EFE: "Floppy Reserve: Reserver FDC-bus (FFh)",
    0x1F20: "Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h)",

    # -------------------------------------------------------------------------
    # Bootloader og Diskettedrev (FB84:2720 - 3E25)
    # -------------------------------------------------------------------------
    0x2720: "80186 DMA 0 kontrol: Stop DMA transfer (0004h)",
    0x272B: "8259A OCW1: Maskér alle undtagen IR1 tastatur (FDh)",
    0x2731: "80186 EOI: Non-specific End-Of-Interrupt (8000h)",
    0x2D79: "8259A OCW1: Unmask IR4 CRT og IR5 Floppy (CFh)",
    0x2E5A: "8259A OCW2: Non-specific EOI til 8259A (20h)",
    0x2E61: "80186 EOI: Non-specific EOI til 80186 (8000h)",
    0x2ECC: "8259A OCW2: Non-specific EOI til 8259A (20h)",
    0x2ED3: "80186 EOI: Non-specific EOI til 80186 (8000h)",
    0x37C3: "Floppy Reserve: Reserver diskettedrev-controller bus (FFh)",
    0x37E0: "Floppy Control: Motor 0 ON, Drev B, DDEN, 2MHz ur (47h)",
    0x3941: "Floppy Control: Motor 0 ON, Drev A, Single Density FM (42h)",
    0x394A: "Floppy Control: Motor 0 ON, Drev A, Double Density MFM (45h)",
    0x39C9: "Floppy Control: Sluk diskettemotorer (40h)",
    0x3A01: "WD2797 Kommando 00h: Restore (seek til spor 0, recalibrate)",
    0x3A37: "WD2797 Kommando 1Ch: Seek med verify og 30ms step rate",
    0x3AA8: "WD2797 Kommando D8h: Force Interrupt på Index puls",
    0x3AB7: "WD2797 Kommando D0h: Force Interrupt (afbryd igangværende kommando)",
    0x3ADF: "WD2797 Kommando D8h: Force Interrupt på Index puls",
    0x3AE7: "WD2797 Kommando D0h: Force Interrupt (afbryd igangværende kommando)",
    0x3B8F: "80186 DMA 0 kontrol: I/O-to-Memory, byte transfer, TC interrupt (AE66h)",
    0x3BF0: "8259A OCW1: Maskér alle undtagen IR1 tastatur (FDh)",
    0x3BF6: "80186 EOI: Non-specific End-Of-Interrupt (8000h)",
    0x3E25: "NVRAM register 0Ah (Lager-enhed / boot parameter)",
}

RESET_STUB_ANNOTATIONS = {
    0x0038: "80186 UMCS: 32 KB Boot ROM (Base F8000h, 3 wait states = F838h)",
    0x003C: "80186 LMCS: 256 KB Base RAM (Base 00000h, 2 wait states = 003Ah)",
    0x0043: "80186 MMCS: 32 KB CRT-VRAM (Base D0000h, 2 wait states = 90BAh)",
    0x004D: "80186 MPCS: Peripheral chip selects I/O mode, 7 blokke à 128B (01F8h)",
    0x0054: "80186 PACS: Peripheral chip selects base 0000h, 3 wait states (3FF8h)",
}

CODE_BLOCK_COMMENTS = {
    0x0004: [
        "; Koldstart (Power-On Reset):",
        "; Initialiserer 8255 PPI og dæmper de 4 lydkanaler på SN76494 lydgeneratoren.",
        "; SN76494 har ingen hardware-reset og starter i tilfældig tilstand ved power-on.",
        "; Uden øjeblikkelig dæmpning vil chippen støje eller hyle med udefinerede toner.",
        "; Da CPU-stacken (SS:SP) endnu ikke er oprettet, bruges DI som link-register for retur.",
    ],
    0x003B: [
        "; SN76494 Lydgenerator Mute / Write Helper:",
        "; Skriver dæmpningsværdi i AL til port 0056h (SN76494) med indskudte delay-loops.",
        "; SN76494 afspiller toner autonomt i hardwaren; programmeret musik og dynamiske lyde",
        "; styres i baggrunden via timer-interrupts (f.eks. 80186 Timer 0/2 eller XIOS tick).",
        "; Afslutter med JMP DI (coroutine-retur til kalderens registrerede returadresse).",
    ],
    0x005F: [
        "; Initialisering af afbrydelsescontrollere:",
        "; Konfigurerer 80186 integrerede INTC (INT 1/2 kontrol, poll og maske)",
        "; samt ekstern 8259A Master PIC (ICW1 = 19h, ICW2 = 20h base vektor).",
    ],
    0x008D: [
        "; iSBX Slot 1 Baud-rate Generator Check:",
        "; Læser 8255 PPI Port B bit 7. Hvis et iSBX multimodul er monteret (bit 7 = 0),",
        "; konfigureres 8253 timeren på Slot 1 med divisor 32 for at levere baud-rate",
        "; clock til den serielle kommunikationskanal.",
    ],
    0x00BC: [
        "; iSBX Multimodule Detektering og Initialisering:",
        "; Læser 8255 PPI Port B bit 7. Hvis bit 7 = 0 (aktiv lav), er et iSBX serielt modul",
        "; (f.eks. Intel iSBX 351) tilsluttet. Koden sender initialiseringssekvensen i ROM",
        "; (isbx_uart_init_stream: FAh, 37h) til UART kontrolporten på iSBX Slot 0 (port 0302h)",
        "; for at opsætte 8251A USART (8 databits, 2 stopbits, Tx/Rx enable).",
        "; Hvis modulet ikke er monteret (bit 7 = 1), springes direkte til init_palette.",
    ],
    0x013F: [
        "; Seriel Hex Word Transmit (iSBX Slot 0 Debug):",
        "; Tester PPI Port B bit 7 (remote debug enable). Hvis aktiv, konverteres 16-bit",
        "; ordet i CX til 4 ASCII hexcifre ('0'-'9', 'A'-'F') og sendes via iSBX serielporten.",
        "; Afslutter med JMP DI for coroutine-retur.",
    ],
}

def annotate_instruction(op_str, args_str, code_ip=None, section=3):
    """Add explanatory hardware comments to instruction."""
    comments = []
    op_upper = op_str.strip().upper()
    args_upper = args_str.upper()

    if section == 3 and code_ip is not None and code_ip in INSTRUCTION_ANNOTATIONS:
        comments.append(INSTRUCTION_ANNOTATIONS[code_ip])
    elif section == 4 and code_ip is not None and code_ip in RESET_STUB_ANNOTATIONS:
        comments.append(RESET_STUB_ANNOTATIONS[code_ip])
    
    # Check for I/O ports when instruction is IN/OUT or loading DX with an immediate port number
    if op_upper in ("IN", "OUT") or (op_upper == "MOV" and re.match(r"^DX\s*,\s*0*[0-9A-F]+H?$", args_upper)):
        for port, (sym_name, desc) in IO_PORT_SYMBOLS.items():
            pattern = rf"\b0*{port:02X}H?\b" if port < 0x100 else rf"\b0*{port:04X}H?\b"
            if re.search(pattern, args_upper):
                comments.append(desc)
                break
            
    # Check for NVRAM and RAM scratch variables in memory references
    if re.search(r"\[.*?(?:0019|019H).*?\]", args_upper):
        comments.append("NVRAM Byte 25 (0x19): Boot device parameter ('A'=Floppy, 'N'=Net)")
    elif re.search(r"\[.*?(?:0065|065H).*?\]", args_upper):
        comments.append("NVRAM Magic byte 0xAA validation")
    elif re.search(r"\[.*?(?:0067|067H).*?\]", args_upper):
        comments.append("Boot drive preselection buffer ('A', 'B', etc.)")
    elif re.search(r"\[.*?(?:0120|120H).*?\]", args_upper):
        comments.append("Selftest error flags buffer")
    elif re.search(r"\[.*?(?:012D|12DH).*?\]", args_upper):
        comments.append("Selftest status / warm-boot flag word (bit 9 = skip memtest)")
    elif re.search(r"\[.*?(?:012F|12FH).*?\]", args_upper):
        comments.append("Keyboard modifier counter (Ctrl + Alt)")
    elif re.search(r"\[.*?(?:0132|132H).*?\]", args_upper):
        comments.append("Keyboard event flag (FFh = key pressed)")
    elif re.search(r"\[.*?(?:0133|133H).*?\]", args_upper):
        comments.append("Keyboard ASCII char buffer")
    elif re.search(r"\[.*?(?:0134|134H).*?\]", args_upper):
        comments.append("Keyboard raw scancode buffer")
    elif re.search(r"\[.*?(?:0135|135H).*?\]", args_upper):
        comments.append("Timer 0 tick counter (incremented by timer ISR)")
        
    return "; ".join(comments)

def replace_segment_equates(mnemonic, args):
    """Replace literal memory segment base numbers with calculated/symbolic equates."""
    if mnemonic == "MOV":
        if args == "AX, F800":
            return "AX, ROM_DATA_SEGMENT"
        args = re.sub(r"\bD000\b", "CRT_VRAM_SEGMENT", args)
        args = re.sub(r"\b3600\b", "LAN_BUFFER_SEGMENT", args)
        args = re.sub(r"\b3000\b", "LAN_BUFFER_ALT_SEGMENT", args)
    return args

DISPATCH_TABLE_SYMBOLS = {
    "262D": "diag_test_jump_table",
    "2935": "diag_test_handler_vector_table",
    "3F99": "menu_format_vector_table",
    "037F": "decimal_divisor_table",
}

def replace_table_symbols(args):
    """Replace hardcoded table offsets in indexed jumps/calls with symbolic names."""
    for hex_addr, sym in DISPATCH_TABLE_SYMBOLS.items():
        args = args.replace(hex_addr, sym)
    return args

IVT_ISR_LABELS = {
    0x0428: "isr_keyboard_scancode",
    0x0483: "isr_fdc_wd2797",
    0x0A60: "isr_82730_command_done",
    0x0AB5: "isr_default_trap",
    0x0ABB: "isr_82730_attention_done",
    0x0AC1: "isr_nmi",
    0x0AD7: "isr_hardware_irq_default",
    0x1703: "isr_dma0_selftest",
    0x17DE: "isr_lan_selftest",
    0x2E30: "isr_lan_rx_frame",
    0x2E68: "isr_lan_tx_done",
    0x355A: "isr_net_packet_received",
    0x41CF: "boot_from_winchester_alt",
}

NAMED_CODE_LABELS = {
    # Early boot sound mute coroutine continuations
    0x0026: "mute_sound_channel_1",
    0x002D: "mute_sound_channel_2",
    0x0034: "mute_sound_channel_3",
    # Early hardware init loops
    0x00CE: "isbx_init_stream_loop",
    0x00E1: "init_palette_loop",
    0x00F8: "clear_bank_headers_loop",
    0x00FD: "clear_bank_header_word",
    0x010A: "post_send_selftest_banner",
    0x0125: "isbx_tx_poll_loop",
    0x013D: "serial_tx_banner_done",
    0x0185: "serial_tx_hex_done",
    # CRT VRAM selftest error reporting sequence (serial debug)
    0x0518: "post_report_crt_vram_error",
    0x05CA: "post_report_vram_err_segment",
    0x05D6: "post_report_vram_err_print_seg",
    0x05F4: "post_report_vram_err_subcode",
    0x0600: "post_report_vram_err_print_subcode",
    0x0618: "post_report_vram_err_count",
    0x0624: "post_report_vram_err_print_count",
    0x063C: "post_report_vram_err_device",
    0x0648: "post_report_vram_err_print_dev",
    0x0660: "post_report_vram_err_crlf",
    # On-screen POST error dump sequence
    0x09CE: "post_screen_dump_subcode",
    0x09EA: "post_screen_dump_count",
    0x0A0F: "post_screen_dump_device",
    0x0A34: "post_screen_dump_crlf",
}

LINK_REGISTER_DI_SYMBOLS = {
    "0002": "isbx_uart_init_stream",
    "0026": "mute_sound_channel_1",
    "002D": "mute_sound_channel_2",
    "0034": "mute_sound_channel_3",
    "005F": "init_interrupt_controllers",
    "04D1": "test_prom_checksum",
    "0518": "post_report_crt_vram_error",
    "05CA": "post_report_vram_err_segment",
    "05D6": "post_report_vram_err_print_seg",
    "05F4": "post_report_vram_err_subcode",
    "0600": "post_report_vram_err_print_subcode",
    "0618": "post_report_vram_err_count",
    "0624": "post_report_vram_err_print_count",
    "063C": "post_report_vram_err_device",
    "0648": "post_report_vram_err_print_dev",
    "0660": "post_report_vram_err_crlf",
    "0677": "init_vram_clear_and_fonts",
    "09CE": "post_screen_dump_subcode",
    "09EA": "post_screen_dump_count",
    "0A0F": "post_screen_dump_device",
    "0A34": "post_screen_dump_crlf",
}

ISR_REGISTER_AX_SYMBOLS = {
    "17DE": "isr_lan_selftest",
    "2E30": "isr_lan_rx_frame",
    "2E68": "isr_lan_tx_done",
}

def replace_code_pointer_symbols(mnemonic, args):
    """Replace immediate code/continuation addresses loaded into registers with symbolic labels."""
    if mnemonic == "MOV":
        for hex_addr, sym in LINK_REGISTER_DI_SYMBOLS.items():
            args = re.sub(rf"\bDI,\s*{hex_addr}\b", f"DI, {sym}", args, flags=re.IGNORECASE)
        for hex_addr, sym in ISR_REGISTER_AX_SYMBOLS.items():
            args = re.sub(rf"\bAX,\s*{hex_addr}\b", f"AX, {sym}", args, flags=re.IGNORECASE)
    return args

def main():
    if not os.path.exists(LIB_PATH):
        print(f"Error: {LIB_PATH} not found", file=sys.stderr)
        sys.exit(1)

    lib = ctypes.CDLL(LIB_PATH)
    lib.e86_disasm.argtypes = [ctypes.POINTER(DisOp), ctypes.c_char_p, ctypes.c_ushort]
    lib.e86_disasm.restype = None

    with open(ROM_PATH, "rb") as f:
        rom = f.read()

    assert len(rom) == 32768, f"Unexpected ROM size: {len(rom)}"

    CODE_EMBEDDED_DATA = {
        0x037F: {
            "name": "decimal_divisor_table",
            "desc": "16-bit divisortabel for binær-til-decimal ASCII rutine (FB84:0393)",
            "type": "words",
            "len": 10,
            "comments": ["10000 decimal", "1000 decimal", "100 decimal", "10 decimal", "1 decimal"]
        },
        0x04C1: {
            "name": "ram_top_segment_table",
            "desc": "RAM top-segmenter ud fra Port 70h DIP-switches (FB84:0884)",
            "type": "words",
            "len": 16,
            "comments": [
                "0000h (Reserved/Invalid)", "1000h (64 KB)", "2000h (128 KB)", "3000h (192 KB)",
                "4000h (256 KB)", "5000h (320 KB)", "6000h (384 KB)", "7000h (448 KB)",
                "8000h (512 KB)", "9000h (576 KB)", "A000h (640 KB)", "B000h (704 KB)",
                "C000h (768 KB)", "D000h (832 KB)", "E000h (896 KB)", "F000h (960 KB)"
            ]
        },
        0x0D51: {
            "name": "ascii_hex_digits_table",
            "desc": "ASCII heksadecimale cifre opslagstabel (FB84:0D8D, FB84:22EC)",
            "type": "bytes",
            "len": 16,
            "comments": ["'0'", "'1'", "'2'", "'3'", "'4'", "'5'", "'6'", "'7'", "'8'", "'9'", "'A'", "'B'", "'C'", "'D'", "'E'", "'F'"]
        },
        0x0F86: {
            "name": "decimal_base_ten_const",
            "desc": "Inline konstant 10 decimal efter RETN instruktion (FB84:0FAC, FB84:0FC2)",
            "type": "words",
            "len": 2,
            "comments": ["10 decimal (div/mul base)"]
        },
        0x278C: {
            "name": "boot_device_vector_table",
            "desc": "Boot device funktionstabeller for CALL [CS:DI] (FB84:277C)",
            "type": "words",
            "len": 20,
            "comments": [
                "Boot Medium 'A': Floppy A (27ACh)",
                "Boot Medium 'B': Floppy B (27ACh)",
                "Boot Medium 'C': Floppy C (27ACh)",
                "Boot Medium 'D': Floppy D (27ACh)",
                "Boot Medium 'N': Net (28BDh)",
                "Boot Medium 'M': ROM-disk (27EEh)",
                "Boot Medium 'W': Winchester (4191h)",
                "Boot Medium Default/Invalid (27CEh)",
                "Boot Medium Default/Invalid (27CEh)",
                "Boot Medium Winchester Alt (41CFh)"
            ]
        },
        0x2935: {
            "name": "diag_test_handler_vector_table",
            "desc": "Selftest sub-handler funktionstabel for CALL [CS:BX+2935] (FB84:299D)",
            "type": "words",
            "len": 10,
            "comments": ["Handler 0 (29FCh)", "Handler 1 (29FDh)", "Handler 2 (29FCh)", "Handler 3 (2A96h)", "Handler 4 (2A73h)"]
        },
        0x3F99: {
            "name": "menu_format_vector_table",
            "desc": "Skærmformat og menu dispatch-tabel for CALL [CS:BX+3F99] (FB84:3EF9, 3F92)",
            "type": "words",
            "len": 12,
            "comments": ["Menu 0 (3FA5h)", "Menu 1 (4088h)", "Menu 2 (40EAh)", "Menu 3 (4058h)", "Menu 4 (402Fh)", "Menu 5 (4164h)"]
        }
    }

    BRANCH_OPS = {'CALL', 'JMP', 'JMPS', 'JMPN', 'JZ', 'JNZ', 'JC', 'JNC', 'JA', 'JAE', 'JB', 'JBE', 
                  'JG', 'JGE', 'JL', 'JLE', 'JS', 'JNS', 'JO', 'JNO', 'JP', 'JNP', 
                  'LOOP', 'LOOPE', 'LOOPNE', 'JCXZ'}
    UNCOND_OPS = {'JMP', 'JMPS', 'JMPN', 'JMPF', 'RET', 'RETN', 'RETF', 'IRET'}

    call_targets = set()
    jump_targets = set()
    table_targets = set()

    # Targets from Section 2 diag_test_jump_table (262Dh - 264Bh)
    for i in range(0x262D, 0x264B, 2):
        table_targets.add(rom[i] | (rom[i+1] << 8))

    # Targets from Section 3 tables
    for tbl_ip in (0x278C, 0x2935, 0x3F99):
        tbl_info = CODE_EMBEDDED_DATA[tbl_ip]
        tbl_rom = 0x3840 + tbl_ip
        for i in range(tbl_rom, tbl_rom + tbl_info["len"], 2):
            table_targets.add(rom[i] | (rom[i+1] << 8))

    op_scan = DisOp()
    scan_pos = 0x3844
    prev_was_uncond = False

    while scan_pos < 0x7F88:
        scan_ip = scan_pos - 0x3840
        if scan_pos == 0x7A2E:
            break
        if scan_ip in CODE_EMBEDDED_DATA:
            scan_pos += CODE_EMBEDDED_DATA[scan_ip]["len"]
            prev_was_uncond = False
            continue

        if prev_was_uncond:
            jump_targets.add(scan_ip)

        raw_slice = rom[scan_pos:min(scan_pos+16, len(rom))]
        buf = raw_slice + b"\x90" * (16 - len(raw_slice))
        lib.e86_disasm(ctypes.byref(op_scan), buf, scan_ip)
        n = min(op_scan.dat_n if op_scan.dat_n > 0 else 1, len(raw_slice))
        mnem = op_scan.op.decode("latin1", errors="replace")
        a1 = op_scan.arg1.decode("latin1", errors="replace")
        if mnem == "CALL" and len(a1) == 4:
            try:
                call_targets.add(int(a1, 16))
            except ValueError:
                pass
        elif mnem in BRANCH_OPS and len(a1) == 4:
            try:
                target = int(a1, 16)
                if mnem == "LOOP" and target == scan_ip:
                    pass  # Self-loop busy-wait delay: rendered as LOOP $ without dummy label
                else:
                    jump_targets.add(target)
            except ValueError:
                pass

        prev_was_uncond = (mnem in UNCOND_OPS)
        scan_pos += n

    all_labels = dict(KNOWN_CODE_LABELS)
    all_labels.update(IVT_ISR_LABELS)
    all_labels.update(NAMED_CODE_LABELS)

    for t in sorted(table_targets | call_targets):
        if t not in all_labels:
            all_labels[t] = f"sub_{t:04x}"
    for t in sorted(jump_targets):
        if t not in all_labels:
            all_labels[t] = f"loc_{t:04x}"

    lines = []
    lines.append("; ============================================================================")
    lines.append("; REGNECENTRALEN RC759 PICCOLINE BOOT PROM VERSION 2.1 (32 KB)")
    lines.append("; Binary: mame/roms/rc759/rc759-1-2.1.rom (CRC32: 3a777d56, SHA1: a8592d61...)")
    lines.append(";         commitet arkiv-kopi (rc700.dk's filnavn): tasks/rc759-bootprom/roms/")
    lines.append("; EPROM: ROA955 (Low Byte) + ROA956 (High Byte) interleaved")
    lines.append(";")
    lines.append("; MEMORY ARCHITECTURE:")
    lines.append(";   Physical mapping:  0xF8000 - 0xFFFFF (32 KB, mirrored at 0xE8000)")
    lines.append(";   Data Segment:      F800h (Offset == ROM file offset 0000h - 7FFFh)")
    lines.append(";   Code Segment:      FB84h (Physical 0xFB840, ROM file offset 3840h)")
    lines.append(";   Reset Entry:       FFF8:0008h (Physical 0xFFF88, ROM file offset 7F88h)")
    lines.append(";   Reset Vector:      FFFF:0000h (Physical 0xFFFF0, ROM file offset 7FF0h)")
    lines.append("; ============================================================================")
    lines.append("")
    lines.append("; ============================================================================")
    lines.append("; MEMORY ARCHITECTURE & SEGMENT CALCULATION EQUATES")
    lines.append("; ============================================================================")
    lines.append("ROM_SIZE_BYTES          EQU 08000h                       ; 32 KB Boot PROM")
    lines.append("ROM_BASE_PHYSICAL       EQU (0100000h - ROM_SIZE_BYTES)  ; 0F8000h (Toppen af 1 MB CPU-adresserum)")
    lines.append("ROM_DATA_SEGMENT        EQU (ROM_BASE_PHYSICAL >> 4)     ; 0F800h (Fuld PROM dækkes fra offset 0000h)")
    lines.append("")
    lines.append("; Datasektion (0000h - 383Bh) og beregning af kodesegment-base via 16-byte paragrafjustering (ALIGN 16)")
    lines.append("ROM_DATA_SIZE_BYTES     EQU 0383Ch                       ; Datasektionens faktiske slutning før padding")
    lines.append("ROM_CODE_OFFSET         EQU ((ROM_DATA_SIZE_BYTES + 15) & ~15) ; 03840h (Næste paragrafgrænse, ALIGN 16)")
    lines.append("ROM_CODE_PHYSICAL       EQU (ROM_BASE_PHYSICAL + ROM_CODE_OFFSET) ; 0FB840h")
    lines.append("CODE_SEGMENT_BASE       EQU (ROM_CODE_PHYSICAL >> 4)     ; 0FB84h")
    lines.append("")
    lines.append("; 80186 Reset-stub (initial far jump target fra CPU reset-vektor)")
    lines.append("RESET_ENTRY_ROM_OFFSET  EQU 07F88h                       ; 80186 Reset-stub filoffset i PROM")
    lines.append("RESET_STUB_PHYSICAL     EQU (ROM_BASE_PHYSICAL + RESET_ENTRY_ROM_OFFSET) ; 0FFF88h")
    lines.append("RESET_STUB_IP           EQU 00008h                       ; Entry offset i reset-stub segmentet")
    lines.append("RESET_STUB_SEGMENT      EQU ((RESET_STUB_PHYSICAL - RESET_STUB_IP) >> 4) ; 0FFF8h")
    lines.append("")
    lines.append("; 80186 CPU Power-On Reset Vektor (fysisk fastlagt af CPU-arkitekturen til CS:IP = FFFF:0000h)")
    lines.append("CPU_RESET_PHYSICAL      EQU 0FFFF0h                      ; CPU Power-on hardware reset entry")
    lines.append("RESET_VECTOR_ROM_OFFSET EQU (CPU_RESET_PHYSICAL - ROM_BASE_PHYSICAL) ; 07FF0h (ROM filoffset for reset-vektor)")
    lines.append("RESET_VECTOR_SEGMENT    EQU (CPU_RESET_PHYSICAL >> 4)    ; 0FFFFh")
    lines.append("")
    lines.append("; Eksterne hardware- og buffersegmenter")
    lines.append("CRT_VRAM_SEGMENT        EQU 0D000h                       ; Intel 82730 VRAM & display-controller styreblok (D000:0000)")
    lines.append("LAN_BUFFER_SEGMENT      EQU 03600h                       ; Intel 82586 Ethernet LAN controller buffersegment (3600:0000)")
    lines.append("LAN_BUFFER_ALT_SEGMENT  EQU 03000h                       ; Intel 82586 LAN buffer / alternativt testområde (3000:0000)")
    lines.append("")

    # Section 1: Display Coprocessor Blocks & Font Tables (0000h - 2161h)
    lines.append("; ============================================================================")
    lines.append("; SECTION 1: INTEL 82730 DISPLAY BLOCKS & FONT TABLES (ROM 0000h - 2161h)")
    lines.append("; ============================================================================")
    lines.append("SEGMENT DATA_F800 AT ROM_DATA_SEGMENT")
    lines.append("ORG 0000h")
    lines.append("")
    lines.append("rom_header_signature:")
    lines.append("    DB  059h, 0F4h                     ; ROM signatur ('Y', F4h)")
    lines.append("isbx_uart_init_stream:")
    lines.append("    DB  0FAh, 037h, 0FFh               ; iSBX Slot 0 (8251A UART): Mode (FAh), Command (37h), End-of-Stream (FFh)")
    lines.append("")
    lines.append("i82730_scb_block:")
    lines.append("    ; Intel 82730 System Configuration Block (SCB, 7 bytes) -> kopieres til D000:6000")
    lines.append("    DB  001h, 000h, 000h, 020h, 00Dh, 000h, 061h")
    lines.append("")
    lines.append("i82730_cb_block:")
    lines.append("    ; Intel 82730 General Command Block (CB, 38 bytes) -> kopieres til D000:2000")
    p = 0x000C
    cb_end = 0x0032
    while p < cb_end:
        chunk = rom[p:min(p+16, cb_end)]
        hex_b = ", ".join(f"0{b:02X}h" for b in chunk)
        lines.append(f"    DB  {hex_b}")
        p += len(chunk)
    lines.append("")

    def format_82730_mode_block(offset, label, monitor_desc):
        mb = rom[offset:offset+54]
        res = []
        res.append(f"{label}:")
        res.append(f"    ; Intel 82730 Mode Block ({monitor_desc}, 54 bytes)")
        res.append(f"    ; Kopieres af bootprom (FB84:07B5) til D000:2026 i display controllerens styreblok")
        
        # Word 0: DMA Burst
        w = mb[0] | (mb[1] << 8)
        res.append(f"    DB  0{mb[0]:02X}h, 0{mb[1]:02X}h            ; +00h: DMA Burst Space={w&0x7F}, Burst Length={(w>>8)&0x7F}")
        
        # Word 1: HSync / Line length
        w = mb[2] | (mb[3] << 8)
        res.append(f"    DB  0{mb[2]:02X}h, 0{mb[3]:02X}h            ; +02h: HSync Stop={w&0xFF} tegn, Linjelængde={(w>>8)&0xFF} tegn ({(w>>8)&0xFF}*16 clocks)")
        
        # Word 2: H Field
        w = mb[4] | (mb[5] << 8)
        res.append(f"    DB  0{mb[4]:02X}h, 0{mb[5]:02X}h            ; +04h: H-Field Stop kolonne {w&0xFF}, Start kolonne {(w>>8)&0xFF} ({(w&0xFF)-((w>>8)&0xFF)} tegn aktiv bredde)")
        
        # Word 3: H Border
        w = mb[6] | (mb[7] << 8)
        res.append(f"    DB  0{mb[6]:02X}h, 0{mb[7]:02X}h            ; +06h: H-Border Stop {w&0xFF}, Start {(w>>8)&0xFF}")
        
        # Word 4: Scroll margin
        w = mb[8] | (mb[9] << 8)
        res.append(f"    DB  0{mb[8]:02X}h, 0{mb[9]:02X}h            ; +08h: Blød scroll margin ({w&0x1F} scanlines)")
        
        # Word 5: Lines per row (lpr)
        w = mb[10] | (mb[11] << 8)
        res.append(f"    DB  0{mb[10]:02X}h, 0{mb[11]:02X}h            ; +0Ah: Lines Per Row (lpr)={w&0x1F} ({(w&0x1F)+1} scanlines pr. tekstlinje)")
        
        # Word 6: Normal sub/super start/stop
        w = mb[12] | (mb[13] << 8)
        res.append(f"    DB  0{mb[12]:02X}h, 0{mb[13]:02X}h            ; +0Ch: Normal tekst start scanline {(w>>8)&0x1F}, stop {w&0x1F}")
        
        # Word 7: Superscript start/stop
        w = mb[14] | (mb[15] << 8)
        res.append(f"    DB  0{mb[14]:02X}h, 0{mb[15]:02X}h            ; +0Eh: Hævet skrift (superscript) start {(w>>8)&0x1F}, stop {w&0x1F}")
        
        # Word 8: Subscript start/stop
        w = mb[16] | (mb[17] << 8)
        res.append(f"    DB  0{mb[16]:02X}h, 0{mb[17]:02X}h            ; +10h: Sænket skrift (subscript) start {(w>>8)&0x1F}, stop {w&0x1F}")
        
        # Word 9: Cursor 1 start/stop
        w = mb[18] | (mb[19] << 8)
        res.append(f"    DB  0{mb[18]:02X}h, 0{mb[19]:02X}h            ; +12h: Markør 1 (understregning): start scanline {(w>>8)&0x1F}, stop {w&0x1F}")
        
        # Word 10: Cursor 2 start/stop
        w = mb[20] | (mb[21] << 8)
        res.append(f"    DB  0{mb[20]:02X}h, 0{mb[21]:02X}h            ; +14h: Markør 2 (blokmarkør): start scanline {(w>>8)&0x1F}, stop {w&0x1F}")
        
        # Word 11: Underline line select
        w = mb[22] | (mb[23] << 8)
        res.append(f"    DB  0{mb[22]:02X}h, 0{mb[23]:02X}h            ; +16h: Understregning linjeplacering: U1={w&0x1F}, U2={(w>>8)&0x1F}")
        
        # Word 12: Field attribute mask
        w = mb[24] | (mb[25] << 8)
        res.append(f"    DB  0{mb[24]:02X}h, 0{mb[25]:02X}h            ; +18h: Feltattribut-maske ({w:04X}h = default)")
        
        # Word 13: Frame length
        w = mb[26] | (mb[27] << 8)
        res.append(f"    DB  0{mb[26]:02X}h, 0{mb[27]:02X}h            ; +1Ah: Billedhøjde (Frame length)={w&0x7FF} scanlines total")
        
        # Word 14: VSync stop
        w = mb[28] | (mb[29] << 8)
        res.append(f"    DB  0{mb[28]:02X}h, 0{mb[29]:02X}h            ; +1Ch: VSync Stop={w&0x7FF} scanlines")
        
        # Word 15: V Field start
        w = mb[30] | (mb[31] << 8)
        res.append(f"    DB  0{mb[30]:02X}h, 0{mb[31]:02X}h            ; +1Eh: V-Field Start scanline {w&0x7FF}")
        
        # Word 16: V Field stop
        w = mb[32] | (mb[33] << 8)
        v_start = (mb[30] | (mb[31] << 8)) & 0x7FF
        v_stop = w & 0x7FF
        res.append(f"    DB  0{mb[32]:02X}h, 0{mb[33]:02X}h            ; +20h: V-Field Stop scanline {v_stop} ({v_stop-v_start} aktive scanlines)")
        
        # Word 17 & 18: Reserved
        res.append(f"    DB  0{mb[34]:02X}h, 0{mb[35]:02X}h            ; +22h: Reserveret")
        res.append(f"    DB  0{mb[36]:02X}h, 0{mb[37]:02X}h            ; +24h: Reserveret")
        
        # Word 19: Cursor blink & duty cycle
        w = mb[38] | (mb[39] << 8)
        res.append(f"    DB  0{mb[38]:02X}h, 0{mb[39]:02X}h            ; +26h: Markør-blink: FrameIntCount={(w&0xF)}, Rate={((w>>8)&0xF)}, Duty={((w>>12)&0xF)}")
        
        # Word 20: Character blink & display flags
        w = mb[40] | (mb[41] << 8)
        res.append(f"    DB  0{mb[40]:02X}h, 0{mb[41]:02X}h            ; +28h: Tegn-blink: Mode-flag={w&0xFF:02X}h, Rate={((w>>8)&0xF)}, Duty={((w>>12)&0xF)}")
        
        # Word 21: Attributes / underlines
        res.append(f"    DB  0{mb[42]:02X}h, 0{mb[43]:02X}h            ; +2Ah: Attributkontrol / usynlige tegn / linjetæller")
        
        # Word 22..26: DMA channel & buffer config
        w = mb[44] | (mb[45] << 8)
        res.append(f"    DB  0{mb[44]:02X}h, 0{mb[45]:02X}h            ; +2Ch: Display kanal / FIFO timing ({w:04X}h)")
        w = mb[46] | (mb[47] << 8)
        res.append(f"    DB  0{mb[46]:02X}h, 0{mb[47]:02X}h            ; +2Eh: Display buffer basesegment i RAM ({w:04X}h)")
        w = mb[48] | (mb[49] << 8)
        res.append(f"    DB  0{mb[48]:02X}h, 0{mb[49]:02X}h            ; +30h: Row table pointer / kanalstyring ({w:04X}h)")
        w = mb[50] | (mb[51] << 8)
        res.append(f"    DB  0{mb[50]:02X}h, 0{mb[51]:02X}h            ; +32h: Skærmhukommelse / VRAM offset ({w:04X}h)")
        w = mb[52] | (mb[53] << 8)
        res.append(f"    DB  0{mb[52]:02X}h, 0{mb[53]:02X}h            ; +34h: Slutparameter ({w:04X}h)")
        res.append("")
        return res

    lines.extend(format_82730_mode_block(0x0032, "i82730_mode_params_50hz", "15 kHz DK710 Piccoline / 50 Hz PAL"))
    lines.extend(format_82730_mode_block(0x0068, "i82730_mode_params_60hz", "22 kHz DK914 Partner / 60 Hz"))

    lines.append("special_glyphs_01_to_1f:")
    lines.append("; Specialtegn og grafik-ikoner (ROM 009Eh-01DCh)")
    lines.append("; MAALT 2026-11-30 (data_shapes.py + manuel trace): stride 11 = tegnkode [0] +")
    lines.append("; 10 scanlinjer [1-10] (8 pixel pr. linje, MSB = vinstre). 29 poster, koder")
    lines.append("; 00h-1Fh UDEN 07h (BEL), 0Ah (LF) og 0Dh (CR). Farpointer: [7F80h] = 009Eh:F800h.")
    lines.append("; Poster laeses via tegnkodebyteen - koder er IKKE i stigende raekkefoelge.")
    _SG_CTRL = {
        0x00: 'NUL', 0x01: 'SOH', 0x02: 'STX', 0x03: 'ETX',
        0x04: 'EOT', 0x05: 'ENQ', 0x06: 'ACK',
        0x08: 'BS',  0x09: 'HT',  0x0B: 'VT',
        0x0C: 'FF',  0x0E: 'SO',  0x0F: 'SI',
        0x10: 'DLE', 0x11: 'DC1', 0x12: 'DC2', 0x13: 'DC3',
        0x14: 'DC4', 0x15: 'NAK', 0x16: 'SYN', 0x17: 'ETB',
        0x18: 'CAN', 0x19: 'EM',  0x1A: 'SUB', 0x1B: 'ESC',
        0x1C: 'FS',  0x1D: 'GS',  0x1E: 'RS',  0x1F: 'US',
    }
    p = 0x009E
    sg_end = 0x01DD
    while p < sg_end:
        code = rom[p]
        name = _SG_CTRL.get(code, f'ctrl_{code:02X}h')
        lines.append(f"; --- Glyf 0{code:02X}h ({name}) [{p:04X}h] ---")
        lines.append(f"    DB  0{code:02X}h                  ; Tegnkode {code:02X}h ({name}) [{p:04X}h]")
        for scan_idx in range(10):
            q = p + 1 + scan_idx
            b = rom[q]
            lines.append(f"    DB  0{b:02X}h                  ; {render_bits8(b)} [{q:04X}h]")
        lines.append("")
        p += 11

    # File paths for include files
    FONT_50HZ_INC = os.path.join(TASK_DIR, "font_50hz_dk710.inc")
    FONT_60HZ_INC = os.path.join(TASK_DIR, "font_60hz_dk914.inc")

    # Generate 50 Hz Font Include File
    lines_50hz = []
    lines_50hz.append("; ============================================================================")
    lines_50hz.append("; REGNECENTRALEN RC759 PICCOLINE - 15 kHz SKÆRMFONT (DK710, 7x10 MATRIX)")
    lines_50hz.append("; MÅLT 2026-11-30 (tools/data_shapes.py font):")
    lines_50hz.append(";   Del 1  01DDh-0B7Ch: stride 11 = tegnkode + 10 scanlines; 224 poster,")
    lines_50hz.append(";          koder 20h-FFh, terminator 00h @0B7Dh. 7 pixel, MSB = vinstre.")
    lines_50hz.append(";   (0B8Dh og frem tilhoerer DERIMOD 60 Hz-tabellen - se font_60hz_dk914.inc)")
    lines_50hz.append("; Tegn 5Bh/5Ch/5Dh og 7Bh/7Ch/7Dh er AE/OE-streg/AA og ae/oe-streg/aa")
    lines_50hz.append("; (DK-national tegnsats, ISO 646-DK) - se format_char_desc().")
    lines_50hz.append("; ============================================================================")
    lines_50hz.append("")
    lines_50hz.append("font_table_50hz:")
    # Maalt 2026-11-30: tabellen er stride 11 (tegnkode + 10 scanlines) og gaar
    # 01DDh-0B7Ch; terminator 00h @0B7Dh, de naeste 16 byte (til 0B8Dh) er 00h-
    # padding. 0B8Dh og fremtil er 60 Hz-tabellen og hoerer IKKE til her.
    p = 0x01DD
    while p < 0x0B7D and rom[p] != 0:
        c = rom[p]
        desc = format_char_desc(c)
        lines_50hz.append(f"; --- Tegn 0{c:02X}h ({desc}) ---")
        lines_50hz.append(f"    DB  0{c:02X}h                  ; Tegnkode {c:02X}h ({desc})")
        p += 1
        for line_idx in range(10):
            b = rom[p]
            lines_50hz.append(f"    DB  0{b:02X}h                  ; {render_bits8(b)}")
            p += 1
        lines_50hz.append("")

    if p <= 0x0B7D and rom[p] == 0:
        lines_50hz.append(f"    DB  000h                  ; Slutmarkør for 15 kHz fonttabel [{p:04X}h]")
        p += 1
        lines_50hz.append("    ; Padding (00h) frem til 60 Hz-tabellen, der starter 0B8Dh")
        while p < 0x0B8D:
            b = rom[p]
            lines_50hz.append(f"    DB  0{b:02X}h")
            p += 1
    lines_50hz.append("")

    with open(FONT_50HZ_INC, "w", encoding="utf-8") as f:
        f.write("\n".join(lines_50hz) + "\n")
    print(f"Generated {FONT_50HZ_INC} ({len(lines_50hz)} lines)")

    # Generate 60 Hz Partner Font Include File
    lines_60hz = []
    lines_60hz.append("; ============================================================================")
    lines_60hz.append("; REGNECENTRALEN RC750 PARTNER - 22 kHz SKÆRMFONT (DK914, 9x14 MATRIX)")
    lines_60hz.append("; MÅLT 2026-11-30 (tools/data_shapes.py font):")
    lines_60hz.append(";   Del 1  0B8Dh-12C1h: stride 15 = tegnkode + 14 scanlines (8 pixel, MSB")
    lines_60hz.append(";          = vinstre); 123 poster, koder 01h-7Eh UDEN 0Ah, 0Dh og 5Fh. Den")
    lines_60hz.append(";          BEGYNDER på styrtegnene 01h-1Fh (29 poster) og dobringer 20h-7Eh")
    lines_60hz.append(";          (94 poster, altså 0D40h som første printbare poster). Terminator")
    lines_60hz.append(";          00h @12C2h. Rækkefølgen er tabellens EGEN: 2Ah -> 2Dh -> 2Bh ->")
    lines_60hz.append(";          2Ch -> 2Eh, så position og tegnkode må ikke læses som ASCII.")
    lines_60hz.append(";   Del 2  12E0h-215Fh: stride 29 = tegnkode + 14 16-bit ord; 128 poster,")
    lines_60hz.append(";          koder 80h-FFh, terminator 00h @2160h. MØNSTRET STÅR I HØJE BYTE")
    lines_60hz.append(";          (7 pixel, MSB = vinstre); lave byte er ATTRIBUT (3Fh normal,")
    lines_60hz.append(";          BFh/FFh blok/høj intensitet). 12C3h-12DFh er en ubenyttet post.")
    lines_60hz.append(";   5Bh/5Ch/5Dh og 7Bh/7Ch/7Dh er AE/OE-streg/AA og ae/oe-streg/aa")
    lines_60hz.append(";   (DK-national tegnsats, ISO 646-DK) - IKKE []\\{}| som ASCII ellers antyder.")
    lines_60hz.append("; ============================================================================")
    lines_60hz.append("")
    lines_60hz.append("font_table_60hz:")
    # Maalt 2026-11-30 (tools/data_shapes.py font): del 1 er EN tabel med stride 15
    # = tegnkode + 14 scanlines (8 pixel, MSB = vinstre). Den STARTER paa styrtegnene
    # 01h-1Fh og dobringer saa 20h-7Eh: 123 poster, koder 0Ah/0Dh/5Fh mangler,
    # terminator 00h @12C2h. Raekkefoelgen er tabellens egen (2Ah -> 2Dh -> 2Bh ->
    # 2Ch -> 2Eh), saa indeks og tegnkode maales ikke som ASCII-stigning.
    p = 0x0B8D
    while p < 0x12C2 and rom[p] != 0:
        c = rom[p]
        desc = format_char_desc(c)
        lines_60hz.append(f"; --- Tegn 0{c:02X}h ({desc}) ---")
        lines_60hz.append(f"    DB  0{c:02X}h                  ; Tegnkode {c:02X}h ({desc})")
        p += 1
        for line_idx in range(14):
            b = rom[p]
            lines_60hz.append(f"    DB  0{b:02X}h                  ; {render_bits8(b)}")
            p += 1
        lines_60hz.append("")

    if p <= 0x12C2 and rom[p] == 0:
        lines_60hz.append(f"    DB  000h                  ; Slutmarkør for 22 kHz standardfont [{p:04X}h]")
        lines_60hz.append("")
        # 12C3h-12DFh: ubenyttet post i del 2's format (tegnkode 5Fh / underscore).
        # Alle 14 scanlinjer er blank-attribut (003Fh) naer rad 13 (0FFBFh).
        # Koden 5Fh er UDELADT fra del 1 (stride 15) -- reference_piccoline_bootprom.md §3.1.
        lines_60hz.append("; --- Tegn 05Fh ('_' / ubenyttet post) [16-bit bredde] [12C3h] ---")
        lines_60hz.append(f"    DB  05Fh                  ; Tegnkode 5Fh (ubenyttet post) [12C3h]")
        p_gap = 0x12C4
        for rad in range(14):
            lo = rom[p_gap]
            hi = rom[p_gap + 1]
            w = lo | (hi << 8)
            lines_60hz.append(f"    DW  0{w:04X}h                ; rad {rad+1:2d} (attr: 0{w & 0x3FFF:02X}h) [{p_gap:04X}h]")
            p_gap += 2
        lines_60hz.append("")
        lines_60hz.append("    ; Del 2: 80h-FFh - stride 29 = tegnkode + 14 16-bit ord. MØNSTRET STÅR I")
        lines_60hz.append("    ; HØJE BYTE (7 pixel, MSB = vinstre); lave byte er ATTRIBUT (3Fh normal,")
        lines_60hz.append("    ; BFh/FFh blok/høj intensitet). 128 poster, terminator 00h @2160h.")
        p = 0x12E0
        while p < 0x2160 and rom[p] != 0:
            c = rom[p]
            desc = format_char_desc(c)
            lines_60hz.append(f"; --- Tegn 0{c:02X}h ({desc}) [16-bit bredde] ---")
            lines_60hz.append(f"    DB  0{c:02X}h                  ; Tegnkode {c:02X}h ({desc})")
            p += 1
            for line_idx in range(14):
                if p + 1 < len(rom):
                    w = rom[p] | (rom[p+1] << 8)
                    lo = rom[p]
                    hi = rom[p+1]
                    p += 2
                    lines_60hz.append(f"    DW  0{w:04X}h                ; {render_bits8(hi)} (attr: 0{lo:02X}h)")
                else:
                    break
            lines_60hz.append("")

    if p < 0x2162 and rom[p] == 0:
        lines_60hz.append(f"    DB  000h                  ; Slutmarkør for udvidet tegnsæt [{p:04X}h]")
        p += 1
    while p < 0x2162:
        b = rom[p]
        lines_60hz.append(f"    DB  0{b:02X}h                  ; padding [{p:04X}h]")
        p += 1
    lines_60hz.append("")

    with open(FONT_60HZ_INC, "w", encoding="utf-8") as f:
        f.write("\n".join(lines_60hz) + "\n")
    print(f"Generated {FONT_60HZ_INC} ({len(lines_60hz)} lines)")

    # Reference includes in main ASM file
    lines.append("; ----------------------------------------------------------------------------")
    lines.append("; 15 kHz Piccoline skærmfont (DK710, 10 scanlines pr. tegn, ROM 01DDh - 0B8Ch)")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append('%include "font_50hz_dk710.inc"')
    lines.append("")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append("; 22 kHz Partner-skærm font (DK914, 14 scanlines pr. tegn, ROM 0B8Dh - 2161h)")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append('%include "font_60hz_dk914.inc"')
    lines.append("")

    lines.append("; ============================================================================")
    lines.append("; SECTION 2: LOOKUP TABLES, SYSTEM STRINGS & IVT PROTOTYPE (2162h - 383Fh)")
    lines.append("; ============================================================================")

    # Byg pascal_map: {laengde-byte-adresse: (fejlkode, tekst)} fra diag_error_code_table
    _pascal_map = {}
    _ep = 0x2683 + 3  # spring tabel-header over
    while _ep < 0x26E7 and rom[_ep] != 0:
        _ec = rom[_ep]
        _ptr = rom[_ep+1] | (rom[_ep+2] << 8)
        _slen = rom[_ptr]
        _stxt = bytes(rom[_ptr+1:_ptr+1+_slen]).decode('latin-1', errors='replace')
        _pascal_map[_ptr] = (_ec, _stxt)
        _ep += 3

    # Byg test_map: {tekst-start-adresse: (laengde, testnavn)} fra diag_test_descriptor_table
    _test_map = {}
    _tp = 0x264B
    while _tp < 0x2683:
        _tptr = rom[_tp] | (rom[_tp+1] << 8)
        _tlen = rom[_tp+2] | (rom[_tp+3] << 8)
        _ttxt = bytes(rom[_tptr:_tptr+_tlen]).decode('latin-1', errors='replace')
        _test_map[_tptr] = (_tlen, _ttxt)
        _tp += 4

    # Kendte plain-strenge (ikke Pascal, ikke testbeskrivelse): adresse -> (laengde, label/None)
    # ':Memory test :' referenceres som:
    #   21FBh: DB ':' (1 byte prefix, refereret af POST CRT-VRAM fejlsti CX=1)
    #   21FCh: str_memory_test_header (13 tegn 'Memory test :', refereret af CX=0Dh)
    _plain_map = {
        0x21FB: (1,  None),                       # ':' prefix-byte
        0x21FC: (13, 'str_memory_test_header'),   # 'Memory test :' med label
        0x27F8: (20, None),                       # 'no result received, ' (ref FB84:17C5, CX=14h)
        0x2817: (23, None),                       # 'No Network Controller\r\n' (ref FB84:1875, CX=FFFFh)
        0x29B0: (28, None),                       # 'type <1> : to freeze picture' (ref FB84:1C71, CX=1Ch)
    }

    data_ranges = [
        (0x2162, 0x21D1, "table_keyboard_scancodes", "Scancode til ASCII / styretaster konverteringstabel"),
        (0x21D1, 0x2248, "str_selftest_error_messages", "Selftest og POST fejlmeddelelser (Pascal counted strings)"),
        (0x2248, 0x22B8, "prototype_ivt_table", "Initialiseringsvektorer for Interrupt Vector Table (IVT 0000:0000)"),
        (0x22B8, 0x2379, "str_snooper_commands", "Snooper monitor / memory debugger prompt-tekster"),
        (0x2379, 0x2396, "str_piccoline_test_banner", "Banner: *** PICCOLINE TEST, V.2.1 ***"),
        (0x2396, 0x23CD, "str_piccoline_selftest_banner", "Banner: *** PICCOLINE, PC, Selftest, V.2.1 ***"),
        # 23CDh-24A3h: fast-bred felt-formatskabelon + menu-optioner + 0FFh-separator.
        # Grænse ved 24A4h (efter 0FFh) er naturlig -- foerst CRLF-menu fra 24A4h.
        # Tidl. grænser ved 247Ah og 2512h skaer midt i ord ("chec|k", "chang|e");
        # ingen af disse adresser er refereret fra kode.
        (0x23CD, 0x24A4, "str_error_formatting", "Register-/fejlformat-skabelon + fast-bred selftest-optioner"),
        (0x24A4, 0x2609, "str_selftest_menu", "Selftest menu-tekster (CRLF-afgraenset fra 24A4h til 2609h)"),
        (0x2609, 0x262D, "diag_test_menu_config", "Selftest menustyring og konfigurationsparametre"),
        (0x262D, 0x264B, "diag_test_jump_table", "Tabel over de 15 POST selftest-funktioner i FB84-segmentet (CALL [ES:DI+262Dh])"),
        (0x264B, 0x2683, "diag_test_descriptor_table", "Deskriptorer for de 14 selftest-titler (DW text_ptr, DW text_len)"),
        (0x2683, 0x26E7, "diag_error_code_table", "Selftest fejlkodetabel med pointere til fejltekster (DB kode, DW str_ptr)"),
        (0x26E7, 0x289B, "str_diagnostic_tests", "Tekster for RAM refresh, Timer, DMA, 8259, Keyboard og LAN 82586"),
        (0x289B, 0x28F5, "data_lan_82586_descriptors", "Intel 82586 LAN selftest kontrolblokke og deskriptorer"),
        (0x28F5, 0x2A62, "str_diagnostic_tests_peripherals", "Tekster for PPI 8255, NVRAM, Centronics, Cassette, Display og FDC"),
        (0x2A62, 0x317A, "data_subsystems_and_messages", "Undersystem-parametre, FDC-tabeller og perifere konfigurationsblokke"),
        # str_bootloader_banner+fejltekster: 317Ah-31F6h er ét sammenhaengende
        # tekstblok (banner + 4 fejlmeddelelser back-to-back uden CRLF-afgraensning).
        # Tidl. graense ved 31B0h skaer midt i ord ("MEDIUM|INSERT").
        # 319Ch og 31BEh er refereret fra kode (FB84:28D1h, FB84:3868h m.fl.).
        (0x317A, 0x31F7, "str_bootloader_banner", "Banner + bootloader-fejlmeddelelser (PICCOLINE BOOTLOADER + NON EXISTING MEDIUM + INSERT DISKETTE + ...)"),
        # Binær pointer-tabel: 0x0B (antal?) + 10 LE-ord med adresser i boot-menu.
        (0x31F7, 0x320C, "boot_media_ptr_table", "Binær pointer-tabel til boot-menu tekster"),
        (0x320C, 0x3348, "str_boot_media_menu", "Boot-medier (A: DRIVE A, B: DRIVE B, N: NET, M: PROM, etc.)"),
        (0x3348, 0x336B, "str_default_boot_os", "Standard OS filnavn: 'CCPM    SYS'"),
        (0x336B, 0x35E0, "str_network_boot_errors", "Netværks-boot fejlmeddelelser og NDOS protokol"),
        (0x35E0, 0x383C, "str_net_params_config", "Konfigurationsmenu for netværk og maskin-ID"),
    ]

    # Kilde: Piccoline Programmer's Guide v2 Appendix C + Partner Programmer's Guide v3 Appendix C.
    # Type-numre er DECIMALE tal i manualen (Type 8 = INT 08H, Type 18 = INT 12H osv.).
    # 8259A ekstern IRQ0-7 (INT 20H-27H, adresser 0000:0080H-009CH) er IKKE i prototypen
    # -- de installeres af CCPM ved boot-tid.  INT 28H=XIOS, 29H=Net, 30H=IMC ligesaa.
    IVT_COMMENTS = [
        "Int 00h (0000:0000h): Divisionsfejl exception (CPU)",
        "Int 01h (0000:0004h): Enkeltskridt / Debug (CPU)",
        "Int 02h (0000:0008h): NMI ikke-maskerbar afbrydelse (CPU)",
        "Int 03h (0000:000Ch): Brudpunkt (CPU)",
        "Int 04h (0000:0010h): Overflow / INTO (CPU)",
        "Int 05h (0000:0014h): BOUND arraygr\xe6nsefejl exception (CPU)",
        "Int 06h (0000:0018h): Ugyldig opkode exception (CPU)",
        "Int 07h (0000:001Ch): ESC opkode exception / 8087 ikke tilstede (CPU)",
        "Int 08h (0000:0020h): 80186 intern Timer 0 afbrydelse (Appendix C type 8)",
        "Int 09h (0000:0024h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_82730_attention_done",
        "Int 0Ah (0000:0028h): 80186 intern DMA kanal 0 afbrydelse (Appendix C type 10)",
        "Int 0Bh (0000:002Ch): 80186 intern DMA kanal 1 afbrydelse (Appendix C type 11)",
        "Int 0Ch (0000:0030h): 80186 INT0 ekstern pin (Appendix C type 12)",
        "Int 0Dh (0000:0034h): 80186 INT1 ekstern pin / iSBX INTRO (Appendix C type 13)",
        "Int 0Eh (0000:0038h): 80186 INT2 ekstern pin (Appendix C type 14)",
        "Int 0Fh (0000:003Ch): 80186 INT3 ekstern pin / iSBX INTR1 (Appendix C type 15)",
        "Int 10h (0000:0040h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 11h (0000:0044h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 12h (0000:0048h): 80186 intern Timer 1 afbrydelse (Appendix C type 18)",
        "Int 13h (0000:004Ch): 80186 intern Timer 2 afbrydelse (Appendix C type 19)",
        "Int 14h (0000:0050h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 15h (0000:0054h): 80186 reserveret -- ikke defineret i Appendix C; prototype: isr_keyboard_scancode (FB84:0428h)",
        "Int 16h (0000:0058h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 17h (0000:005Ch): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 18h (0000:0060h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 19h (0000:0064h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 1Ah (0000:0068h): 80186 reserveret -- ikke defineret i Appendix C",
        "Int 1Bh (0000:006Ch): 80186 reserveret -- ikke defineret i Appendix C",
    ]

    DIAG_TEST_NAMES = [
        "Selftest initialisering / dummy",
        "RAM refresh & hukommelsestest (FB84:14D6h)",
        "Intel 8255 PPI interface test (FB84:1A79h)",
        "Lokal Centronics printerport test (FB84:1AF6h)",
        "Non-volatile memory (NVRAM) test (FB84:1ADAh)",
        "80186 Timer 0/1/2 test (FB84:1530h)",
        "80186 DMA kanal 0/1 test (FB84:1693h)",
        "80186 Interne afbrydelser test (FB84:1752h)",
        "Intel 8259A PIC afbrydelsestest (FB84:170Ch)",
        "Tastatur-interface test (FB84:17B6h)",
        "Båndoptager (Cassette) interface test (FB84:1B89h)",
        "Ekstern Centronics printerport test (FB84:1D88h)",
        "Intel 82586 Ethernet LAN controller test (FB84:186Eh)",
        "Diskette-controller (WD2797 FDC) test (FB84:1EE3h)",
        "Intel 82730 Display tekstcontroller test (FB84:1C59h)",
    ]

    for start_off, end_off, lbl, desc in data_ranges:
        lines.append(f"; --- {lbl}: {desc} ({start_off:04X}h - {end_off:04X}h) ---")
        lines.append(f"{lbl}:")

        if lbl == "prototype_ivt_table":
            for i in range(start_off, end_off, 4):
                ip = rom[i] | (rom[i+1] << 8)
                cs = rom[i+2] | (rom[i+3] << 8)
                vec = (i - start_off) // 4
                desc_c = IVT_COMMENTS[vec]
                cs_str = "CODE_SEGMENT_BASE" if cs == 0xFB84 else f"0{cs:04X}h"
                ip_str = all_labels[ip] if ip in all_labels else f"0{ip:04X}h"
                lines.append(f"    DW  {ip_str:<24}, {cs_str:<18} ; {desc_c} ({cs:04X}:{ip:04X}h)")
        elif lbl == "diag_test_jump_table":
            for idx, i in enumerate(range(start_off, end_off, 2)):
                w = rom[i] | (rom[i+1] << 8)
                val_str = all_labels[w] if w in all_labels else f"0{w:04X}h"
                lines.append(f"    DW  {val_str:<28} ; Test {idx:2d}: {DIAG_TEST_NAMES[idx]}")
        elif lbl == "diag_test_descriptor_table":
            for idx, i in enumerate(range(start_off, end_off, 4)):
                w1 = rom[i] | (rom[i+1] << 8)
                w2 = rom[i+2] | (rom[i+3] << 8)
                txt = "".join(chr(rom[w1+k]) if 32 <= rom[w1+k] < 127 else "." for k in range(w2))
                ptr_str = KNOWN_DATA_LABELS.get(w1, f"0{w1:04X}h")
                lines.append(f"    DW  {ptr_str:<28}, 0{w2:04X}h ; Test {idx+1:2d}: \"{txt}\"")
        elif lbl == "diag_error_code_table":
            p = start_off
            lines.append(f"    DB  0{rom[p]:02X}h, 0{rom[p+1]:02X}h, 0{rom[p+2]:02X}h            ; Tabel-header ({rom[p+1]|(rom[p+2]<<8):04X}h)")
            p += 3
            while p < end_off and rom[p] != 0:
                err_code = rom[p]
                str_ptr = rom[p+1] | (rom[p+2] << 8)
                str_len = rom[str_ptr]
                txt = "".join(chr(rom[str_ptr+1+k]) if 32 <= rom[str_ptr+1+k] < 127 else "." for k in range(str_len))
                lines.append(f"    DB  0{err_code:02X}h, 0{rom[p+1]:02X}h, 0{rom[p+2]:02X}h      ; Fejlkode {err_code:02X}h: \"{txt.strip()}\" ({str_ptr:04X}h)")
                p += 3
            if p < end_off:
                lines.append(f"    DB  000h                           ; Afslutning på fejlkodetabel ({p:04X}h)")
        elif lbl == "table_keyboard_scancodes":
            # Par-opslag [position_code, ascii_char] soegt lineaert, 00h = terminator.
            # Kilde: Piccoline Prog. Guide §4.7 + ISR-kode (FB84:0428h) + MAME rc759_kbd.cpp.
            # Kun POST-taster: cifre, store bogstaver, piltaster og specialfunktioner.
            # ISR: pos >= E4h -> NVRAM-kommando; pos >= F5h -> key-release (NOT).
            # Piltaster -> 0x90-0x93 (RC759-specifikke cursor-koder).
            # pos=55 (Alt) -> 0x1B: boot-PROM kender ikke modifier-state, Alt giver ESC.
            # pos=14 (Backspace) -> 'X': menuens cancel/exit-tast (pos=45 'x' giver ogsaa 'X').
            _KBD_NAMES = {
                 0:'(ubrugt)',   1:'Tab',       2:'1',    3:'2',    4:'3',    5:'4',
                 6:'5',          7:'6',          8:'7',    9:'8',   10:'9',   11:'0',
                12:'_/=',       13:'backtick',  14:'Backspace', 15:'Esc',
                16:'q',  17:'w', 18:'e', 19:'r', 20:'t', 21:'y', 22:'u', 23:'i',
                24:'o',  25:'p', 26:'ae/AE', 27:'aa/AA', 28:'Enter', 29:'Ctrl',
                30:'a',  31:'s', 32:'d',  33:'f',  34:'g', 35:'h', 36:'j',
                37:'k',  38:'l', 39:';/+', 40:'CapsLock', 41:':/*', 42:'LShift',
                43:'oe/OE', 44:'z', 45:'x', 46:'c', 47:'v',
                48:'b',  49:'n', 50:'m', 51:',',  52:'.',  53:'/', 54:'RShift',
                55:'Alt', 56:'ue/UE', 57:'Space', 58:'Print',
                59:'F1', 60:'F2', 61:'F3', 62:'F4', 63:'F5',
                64:'F6', 65:'F7', 66:'F8', 67:'F9', 68:'F10', 69:'F11', 70:'F12',
                71:'Insert', 72:'A1', 73:'A2', 74:'A3', 75:'A4', 76:'Bell',
                77:'PilVenstre', 78:'PilHoejre', 79:'PilOp', 80:'PilNed',
                81:'Home', 82:'Delete',
                83:'Num7', 84:'Num8', 85:'Num9', 86:'Num-', 87:'Num+',
                88:'Num4', 89:'Num5', 90:'Num6', 91:'Num,', 92:'NumTab',
                93:'Num1', 94:'Num2', 95:'Num3', 96:'NumEnter', 97:'Num0', 98:'Num.',
            }
            p = start_off
            while p < end_off:
                pos = rom[p]
                if pos == 0:
                    lines.append(f"    DB  000h                  ; terminator [{p:04X}h]")
                    p += 1
                    continue
                if p + 1 >= end_off:
                    lines.append(f"    DB  0{pos:02X}h                  ; (afkortet) [{p:04X}h]")
                    p += 1
                    continue
                asc = rom[p + 1]
                kname = _KBD_NAMES.get(pos, f'pos{pos}')
                asc_s = f"'{chr(asc)}'" if 32 <= asc < 127 else f"0{asc:02X}h"
                lines.append(f"    DB  0{pos:02X}h, 0{asc:02X}h  ; pos={pos:2d} ({kname}) -> {asc_s} [{p:04X}h]")
                p += 2
        elif lbl in ("str_selftest_error_messages",
                     "str_diagnostic_tests",
                     "str_diagnostic_tests_peripherals"):
            # Regioner med Pascal-strenge fra diag_error_code_table og testbeskrivelser
            # fra diag_test_descriptor_table.  Brug format_pascal_region() for korrekt
            # typning: DB laengde-byte + DB 'tekst' pr. streng.
            lines.extend(format_pascal_region(
                rom, start_off, end_off,
                _pascal_map, _test_map, _plain_map,
                KNOWN_DATA_LABELS))
        elif lbl.startswith("str_"):
            # Tekst-streng-regioner: CRLF-opmaeркsom formattering saa 0Dh+0Ah
            # altid staar sidst paa den individuelle DB-linje.
            lines.extend(format_text_crlf_region(
                rom, start_off, end_off, KNOWN_DATA_LABELS))
        else:
            p = start_off
            while p < end_off:
                chunk = rom[p:min(p+16, end_off)]
                # Check if printable ascii
                printable = all(32 <= b < 127 or b in (10, 13) for b in chunk)
                if printable and len(chunk) > 4:
                    # Format as string
                    s = "".join(chr(b) if 32 <= b < 127 else f"' , {b:02X}h , '" for b in chunk)
                    s = f"'{s}'".replace("'', ", "").replace(", ''", "")
                    lines.append(f"    DB  {s}")
                else:
                    hex_b = ", ".join(f"0{b:02X}h" for b in chunk)
                    lines.append(f"    DB  {hex_b}")
                p += len(chunk)
        lines.append("")

    lines.append("; ----------------------------------------------------------------------------")
    lines.append("; Datasektionens afslutning og paragraf-justering (ROM 383Ch - 383Fh, 4 bytes padding)")
    lines.append("; Sørger for at CODE_SEGMENT_BASE / rom_code_start flugter med en 16-byte paragrafgrænse")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append("data_section_end:")
    lines.append("    ALIGN   16, DB 0FFh                          ; 4 bytes padding (0383Ch - 0383Fh) til 16-byte paragrafgrænse")
    lines.append("")

    # Section 3: Primary Code Segment (3840h - 7F87h) -> FB84:0000 - 4747h
    lines.append("; ============================================================================")
    lines.append("; SECTION 3: PRIMARY CODE SEGMENT (ROM offset 3840h - 7F87h)")
    lines.append("; Segment FB84h (CS:0000h = Physical 0xFB840 = ROM offset 3840h)")
    lines.append("; Indeholder koldstarts-initialisering, POST, RAM-test, skærmopsætning og bootloader")
    lines.append("; ============================================================================")
    lines.append("")
    lines.append("; ============================================================================")
    lines.append("; RAM SCRATCHPAD & HARDWARE VARIABLES (Segment 0000h)")
    lines.append("; ============================================================================")
    lines.append("SEGMENT RAM_0000 AT 0000h")
    lines.append("")
    curr_addr = None
    for addr in sorted(RAM_SCRATCHPAD_SYMBOLS.keys()):
        if addr in (0x0000, 0x0002):
            continue  # Defined as real labels at FB84:0000 and FB84:0002 below
        sym_name, dtype, desc = RAM_SCRATCHPAD_SYMBOLS[addr]
        if curr_addr != addr:
            hex_addr = f"0{addr:04X}h" if addr >= 0xA000 else f"{addr:04X}h"
            lines.append(f"ORG {hex_addr}")
        lbl = sym_name + ":"
        if dtype.startswith("BYTES "):
            count = int(dtype.split()[1])
            lines.append(f"{lbl:<28} TIMES {count} DB 0               ; [{addr:04X}h] {desc}")
            size = count
        else:
            lines.append(f"{lbl:<28} {dtype:<4} 0                           ; [{addr:04X}h] {desc}")
            size = 1 if dtype == "DB" else (2 if dtype == "DW" else 4)
        curr_addr = addr + size
    lines.append("")
    lines.append("; ============================================================================")
    lines.append("; I/O PORT EQUATES & HARDWARE REGISTERS")
    lines.append("; ============================================================================")
    for port in sorted(IO_PORT_SYMBOLS.keys()):
        sym_name, desc = IO_PORT_SYMBOLS[port]
        hex_val = f"0{port:04X}h" if port >= 0xA000 else f"{port:04X}h"
        lines.append(f"{sym_name:<26} EQU  {hex_val}    ; {desc}")
    lines.append("")
    lines.append("SEGMENT CODE_FB84 AT CODE_SEGMENT_BASE")
    lines.append("ORG 0000h")
    lines.append("")

    # Offset 3840h has [CS:0000] and [CS:0002]
    lines.append("rom_segment_base:")
    lines.append("    DW  ROM_DATA_SEGMENT       ; [CS:0000] = Base segment for ROM data (F800h)")
    lines.append("ram_segment_base:")
    lines.append("    DW  0000h                  ; [CS:0002] = Base segment for RAM (0000h)")
    lines.append("")

    op = DisOp()
    pos = 0x3844
    code_end = 0x7F88

    while pos < code_end:
        code_ip = pos - 0x3840

        # Check for ROM padding between code end (7A2Eh) and 7F80h
        if pos == 0x7A2E:
            pad_len = 0x7F80 - 0x7A2E
            if lines and lines[-1] != "":
                lines.append("")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"; ROM Padding / Ubrugt ROM-plads (ROM 7A2Eh - 7F7Fh, {pad_len} bytes)")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"    TIMES {pad_len} DB 0FFh")
            lines.append("")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"; ROM Vektorer / Tabelfarpointere (ROM 7F80h - 7F87h)")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"    DW  0009Eh, ROM_DATA_SEGMENT ; [7F80h] Far pointer til special_glyphs_01_to_1f")
            lines.append(f"    DW  00B7Eh, ROM_DATA_SEGMENT ; [7F84h] Far pointer til font/display tabel")
            pos = 0x7F88
            break

        # Check for embedded data table in code segment
        if code_ip in CODE_EMBEDDED_DATA:
            tbl = CODE_EMBEDDED_DATA[code_ip]
            if lines and lines[-1] != "":
                lines.append("")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"; {tbl['name']} (ROM: {pos:04X}h, FB84:{code_ip:04X}h)")
            lines.append(f"; {tbl['desc']}")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"{tbl['name']}:")
            tbl_len = tbl["len"]
            tbl_type = tbl["type"]
            comments = tbl["comments"]
            
            if tbl_type == "words":
                for w_idx in range(tbl_len // 2):
                    w_pos = pos + w_idx * 2
                    w = rom[w_pos] | (rom[w_pos+1] << 8)
                    c_text = comments[w_idx] if w_idx < len(comments) else ""
                    val_str = all_labels[w] if w in all_labels else f"0{w:04X}h"
                    lines.append(f"    DW  {val_str:<28} ; [{code_ip + w_idx*2:04X}h] {c_text}")
            elif tbl_type == "bytes":
                # Check if all bytes are printable ASCII -> emit as single string literal
                raw = bytes(rom[pos:pos+tbl_len])
                if all(32 <= c < 127 for c in raw):
                    s = raw.decode('latin-1').replace("'", "''")
                    lines.append(f"    DB  '{s}'  ; [{code_ip:04X}h]")
                else:
                    for b_idx in range(tbl_len):
                        b_pos = pos + b_idx
                        b = rom[b_pos]
                        c_text = comments[b_idx] if b_idx < len(comments) else ""
                        lines.append(f"    DB  0{b:02X}h                    ; [{code_ip + b_idx:04X}h] {c_text}")
            
            pos += tbl_len
            continue

        # Check for label
        if code_ip in all_labels:
            lbl = all_labels[code_ip]
            if code_ip in CODE_BLOCK_COMMENTS:
                if lines and lines[-1] != "":
                    lines.append("")
                lines.append(f"; ----------------------------------------------------------------------------")
                lines.append(f"; {lbl} (ROM: {pos:04X}h, FB84:{code_ip:04X}h)")
                for c_line in CODE_BLOCK_COMMENTS[code_ip]:
                    lines.append(c_line)
                lines.append(f"; ----------------------------------------------------------------------------")
                lines.append(f"{lbl}:")
            elif code_ip in KNOWN_CODE_LABELS:
                if lines and lines[-1] != "":
                    lines.append("")
                lines.append(f"; ----------------------------------------------------------------------------")
                lines.append(f"; {lbl} (ROM: {pos:04X}h, FB84:{code_ip:04X}h)")
                lines.append(f"; ----------------------------------------------------------------------------")
                lines.append(f"{lbl}:")
            else:
                lines.append(f"{lbl}:")

        raw_slice = rom[pos:min(pos+16, len(rom))]
        buf = raw_slice + b"\x90" * (16 - len(raw_slice))
        lib.e86_disasm(ctypes.byref(op), buf, code_ip)

        n = min(op.dat_n if op.dat_n > 0 else 1, len(raw_slice))
        dat_bytes = [raw_slice[i] for i in range(n)]
        hex_bytes = " ".join(f"{b:02X}" for b in dat_bytes)

        mnemonic = op.op.decode("latin1", errors="replace")
        arg1 = op.arg1.decode("latin1", errors="replace")
        arg2 = op.arg2.decode("latin1", errors="replace")

        # Resolve branch targets to symbolic labels
        delay_comment = None
        if mnemonic in BRANCH_OPS and len(arg1) == 4:
            try:
                target_ip = int(arg1, 16)
                if mnemonic == "LOOP" and target_ip == code_ip:
                    arg1 = "$"
                    # Beregn varighed ud fra forudgående MOV CX, imm16
                    if pos >= 0x3843 and rom[pos - 3] == 0xB9:
                        cx_val = rom[pos - 2] | (rom[pos - 1] << 8)
                        cycles = cx_val * 6
                        us_time = cycles / 6.0
                        if us_time >= 1000.0:
                            delay_comment = f"Busy-wait delay: {cx_val} loops ({cycles} CPU-cykler = {us_time/1000.0:.1f} ms ved 6 MHz)"
                        else:
                            delay_comment = f"Busy-wait delay: {cx_val} loops ({cycles} CPU-cykler = {us_time:.1f} µs ved 6 MHz)"
                elif target_ip in all_labels:
                    arg1 = all_labels[target_ip]
            except ValueError:
                pass

        args = ""
        if op.arg_n == 1:
            args = arg1
        elif op.arg_n >= 2:
            args = f"{arg1}, {arg2}"

        comment = delay_comment if delay_comment else annotate_instruction(mnemonic, args, code_ip, section=3)
        comment_str = f" ; {comment}" if comment else ""

        args = replace_ram_symbols(args)
        args = replace_io_symbols(mnemonic, args)
        args = replace_segment_equates(mnemonic, args)
        args = replace_table_symbols(args)
        args = replace_code_pointer_symbols(mnemonic, args)
        asm_line = f"    {mnemonic:<7} {args:<28}{comment_str}"
        lines.append(f"{asm_line:<60} ; [{code_ip:04X}: {hex_bytes}]")

        if mnemonic in UNCOND_OPS and (pos + n) < code_end:
            if lines and lines[-1] != "":
                lines.append("")

        pos += n

    # Section 4: 80186 Reset Entry Stub (7F88h - 7FDFh) -> FFF8:0008 - 005Fh
    if lines and lines[-1] != "":
        lines.append("")
    lines.append("; ============================================================================")
    lines.append("; SECTION 4: 80186 RESET ENTRY STUB (ROM offset 7F88h - 7FDFh)")
    lines.append("; Target for initial far jump from reset vector (FFFF:0000h)")
    lines.append("; Konfigurerer 80186 integrerede Peripheral Control Block (PCB) chip-selects")
    lines.append("; ============================================================================")
    lines.append("SEGMENT RESET_FFF8 AT RESET_STUB_SEGMENT")
    lines.append("ORG RESET_STUB_IP")
    lines.append("")
    lines.append("reset_entry_fff8_0008:")

    pos = 0x7F88
    reset_stub_end = 0x7FF0
    while pos < reset_stub_end:
        if pos == 0x7FDD:
            pad_len = 0x7FF0 - 0x7FDD
            if lines and lines[-1] != "":
                lines.append("")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"; Reset Stub Padding (ROM 7FDDh - 7FEFh, {pad_len} bytes)")
            lines.append(f"; ----------------------------------------------------------------------------")
            lines.append(f"    TIMES {pad_len} DB 0FFh")
            pos = 0x7FF0
            break

        code_ip = (pos - 0x7F88) + 8
        if code_ip == 0x0015:
            lines.append("reset_check_test_lock:")
        elif code_ip == 0x0035:
            lines.append("reset_config_pcb_chips:")

        raw_slice = rom[pos:min(pos+16, len(rom))]
        buf = raw_slice + b"\x90" * (16 - len(raw_slice))
        lib.e86_disasm(ctypes.byref(op), buf, code_ip)

        n = min(op.dat_n if op.dat_n > 0 else 1, len(raw_slice))
        dat_bytes = [raw_slice[i] for i in range(n)]
        hex_bytes = " ".join(f"{b:02X}" for b in dat_bytes)

        mnemonic = op.op.decode("latin1", errors="replace")
        arg1 = op.arg1.decode("latin1", errors="replace")
        arg2 = op.arg2.decode("latin1", errors="replace")

        if mnemonic == "JNC" and arg1 == "0035":
            arg1 = "reset_config_pcb_chips"
        elif mnemonic == "JZ" and arg1 == "0015":
            arg1 = "reset_check_test_lock"
        elif mnemonic == "JMPF" and "FB84:0004" in arg1:
            arg1 = "CODE_SEGMENT_BASE:cold_boot_entry"

        args = ""
        if op.arg_n == 1:
            args = arg1
        elif op.arg_n >= 2:
            args = f"{arg1}, {arg2}"

        comment = annotate_instruction(mnemonic, args, code_ip, section=4)
        comment_str = f" ; {comment}" if comment else ""

        args = replace_ram_symbols(args)
        args = replace_io_symbols(mnemonic, args)
        args = replace_segment_equates(mnemonic, args)
        args = replace_table_symbols(args)
        args = replace_code_pointer_symbols(mnemonic, args)
        asm_line = f"    {mnemonic:<7} {args:<28}{comment_str}"
        lines.append(f"{asm_line:<60} ; [{code_ip:04X}: {hex_bytes}]")

        if mnemonic in UNCOND_OPS and (pos + n) < reset_stub_end:
            if lines and lines[-1] != "":
                lines.append("")

        pos += n

    # Section 5: Reset Vector and Intel 82730 SCP (7FF0h - 7FFFh) -> FFFF:0000h
    if lines and lines[-1] != "":
        lines.append("")
    lines.append("; ============================================================================")
    lines.append("; SECTION 5: 80186 RESET VECTOR & INTEL 82730 SCP (ROM offset 7FF0h - 7FFFh)")
    lines.append("; Fysisk adresse 0xFFFF0 (CPU opstartsadresse efter hardware RESET)")
    lines.append("; ============================================================================")
    lines.append("SEGMENT RESET_FFFF AT RESET_VECTOR_SEGMENT")
    lines.append("ORG 0000h")
    lines.append("")
    lines.append("reset_vector_ffff_0000:")
    lines.append("    CLI                                                      ; [0000: FA]")
    lines.append("    JMPF    RESET_STUB_SEGMENT:reset_entry_fff8_0008         ; [0001: EA 08 00 F8 FF]")
    lines.append("")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append("; Intel 82730 System Configuration Pointer (SCP)")
    lines.append("; Fast placering i toppen af hukommelsen (fysisk 0xFFFF6 - 0xFFFFFh).")
    lines.append("; Intel 82730 Text Coprocessor læser denne blok ved RESET / initial Channel")
    lines.append("; Attention (CA-puls på port 0240h) for at bestemme busbredde og finde IBP/SCB.")
    lines.append("; ----------------------------------------------------------------------------")
    lines.append("i82730_system_configuration_pointer:")
    lines.append("    DB  001h                                                 ; [0006: 01] SYSBUS: 16-bit system bus mode (bit 0 = 1)")
    lines.append("    DB  0FFh, 000h, 000h, 000h, 000h                         ; [0007: FF 00 00 00 00] Reserveret / padding")
    lines.append("    DW  06000h                                               ; [000C: 00 60] IBP base address lav word")
    lines.append("    DW  0000Dh                                               ; [000E: 0D 00] IBP base address høj word -> fysisk 0D6000h (D000:6000h)")


    # Write output ASM
    out_asm_content = "\n".join(lines) + "\n"
    with open(OUT_ASM, "w", encoding="utf-8") as f:
        f.write(out_asm_content)

    print(f"Generated {OUT_ASM} ({len(lines)} lines, {len(out_asm_content)} bytes)")

if __name__ == "__main__":
    main()
