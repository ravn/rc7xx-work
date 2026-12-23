<!-- RC759 / CP/M-86 / Watcom / parked-project entries. NOT auto-loaded.
     Read manually when working on RC759, DR C, Open Watcom, or xcc. -->

## RC759 / CP/M-86 references

- [DRI GIOS skeleton guides](../../rc700-gensmedet/rc759-gsx/notes/05-dri-skeleton-guides.md) — original package names and H1 ESCAPE mapping
- [RC759 GSX source comparison](../../rc700-gensmedet/rc759-gsx/notes/04-gsx11-source-comparison.md) — H1 sine/vector tables; GIOS11 is disassembled source
- [DRI C Programmer's Guide](reference_dri_cpm86_manuals_location.md) — DR C 1.11 ref already at cpm86-crossdev/docs/manuals/DRI_C_Programming_86.pdf
- [emu2 workspace-sti + PTY-krav](reference_emu2_workspace_location.md) — `/Users/ravn/z80/emu2-cpm86/emu2` (macbook) + `/home/ravn/z80/emu2-cpm86/emu2` (sonnyboy); ikke et eksternt værktøj
- [**RC759 XIOS Master Source Arkitektur**](reference_rc759_xios_unification_architecture.md) — Fuld symbolisering af XIOS1/XIOS4, 0 bytes diff (447de6a); CCB-offsets verificeret; RASM-86 near/short + sekvens-encoding faldgruber dokumenteret
- [**RC759 XIOS-versioner audit 2026-12-15**](reference_rc759_xios_version_audit_2026-12-15.md) — matrice = v1.0/v2.2/v2.3/v3.1 (@ravn: "ligeglade med versioner uden diskettebilleder" → v3.0/v4.0/v5.0 uden for scope); "XIOS v1.2" på v1.2-disk = CCPM.SYS-besked (diskens XIOS.CON = v1.0 byte-identisk); CDOS-æra = CCPM.SYS+DD*.SYS ikke standalone XIOS; IMD 1.18-dekodning + framing-byte-faldgruben; **live 2026-12-15**: RC759-katalog=192/192 komplet, RC750/Partner-linie 131 ukcachet (XIOS 1.0/2.1/2.2/3.2/3.3 + CDOS 4.x-6.x inkl. 386-varianter), CR Diplomat 16 = GN Netcom egen XIOS-gren, rc700.dk = eneste r3.2-kilde, v4.0-notes FINDT (30005382); **Partner-sammenligning 2026-12-15**: verdict JA til én fælles kildetekst (probe/IVT-skel + meddeleelseskatalog + feature-evolution binært verificeret på tværs af alle 15 binærer; fyld-korrigeret blokmatrix; 0x593d-modstrid flagget) — plan §3 + PROGRESS #21; v2.2-oraklet flyttet til dist/sw1400-v2.2/; **r3.3.1-diff 2026-12-15**: XIOS byte-identisk, net-værktøjer kun serial-restamp (008287->009900), eneste reelle ændring = WDVEDL.CMD backup-module 3.3->3.5 (+1152 B, ny sikkerhedskopi-advarsel); CP/M-86-diskformat kalibreret mod orakler (partner_dir_extract.py; 2048B-blokke, BE rekordantal, track-outer) — PROGRESS #22
- [**RC759 XIOS Handoff 2026-11-25**](../rc759-xios/HANDOFF-2026-11-25.md) — Seneste statusnotat (df1f747); byte-perfekt genoprettet; CCB-offsets + RASM-86 encoding-regler dokumenteret
- [**RC759 Boot PROM v2.1 RE**](reference_rc759_bootprom_re.md) — `.a86` er ENESTE kilde (NASM+port.py arkiveret 2026-12-02); EQU-navne i instruktioner; ALLE 601 loc_* omdoebt til sigende navne; 32768/32768 B
- [**DR ASM86 under emu2: dialektlove + byte-orakel**](reference_asm86_emu2_dialect.md) — 0 fejl, 32768/32768 B; NAME/PUBLIC/EXTRN → E1; LINK86 kun RASM-86 .OBJ; END i INCLUDE-filer krævet; orakler direkte mod .a86; 2026-12-02
- [DR C toolchain architecture](reference_drc_toolchain_architecture.md) — RASM-86 → .OBJ → LINK86 → .CMD; ASM86 er en SEPARAT absolut toolchain der ALDRIG linkes med LINK86
- [**RC759/RC750 PROM-varianter (rc700.dk)**](reference_rc759_rom_variants_2026_11_30.md) — crc32 på alle 6 PROM'e incl. RC750 v6.0 (ingen MAME-romdef); 1-5.1 vs 2-5.1 = 5 byte; v2.1's data arvet byte-identisk med -3 byte forskubning mens KODE kun genfindes 17/263 ved 64-byte vinduer (0/66 ved 256 B); RC750 deler POST-/snooper-tekster; klassifikator-selftest består; proveniens byte-tjekket mod rc700.dk (`compare_roms.py provenans`); downloadene commitet i `tasks/rc759-bootprom/roms/` (+ `hent`/`manifest`); 'hvilken PROM ligner v2.1 mest?' = de tre søskende er nøjagtig lige nære (`compare_roms.py overlap`, data 72,4% / kode 6,5%)
- [**Klassifikator-faldgruber: data vs kode, døde måleveje, falsk enighed**](feedback_statistical_classifiers_and_vacuous_agreement.md) — P-gæt er ikke kode; fravær af grene beviser ikke data (`memMOV` skilte dem: 0.00 data / 0.33-0.82 kode); ureagerede tal = død regel (enhedsfejl); `zip()` over kort skive = vakuum-IDENT
- [**RC759 XIOS 2.3 RE** — binær-layout, RTM-konvention, io_const/io_conin/io_read](reference_rc759_xios_re_2026-11-20.md) — ccpm.sys struktur, dispatch-tabel fil 0x16A4, MODFUNC.DEF CX=(modul×256+fn), hardware-portskort
- [**RC759 NVRAM map & checksum**](reference_rc759_nvram_map.md) — 128B layout, byte 0x12 scroll mode, byte 0x35 machine ID, sum mod 256 == 0xAA
- [**RC759 INT 28H XIOS API (54 funktioner)**](reference_rc759_int28h_xios_api.md) — dispatcher 0x7831, tabel 0x784C (CS:0CAC), base 0x6BA0, grafik, font, FDC, iSBX, bånd, mus; **§3 tilføjet 2026-12-16**: v3.1-udvidelse fn 54-75 (fn 56 = scroll-mode-NVRAM, IKKE bånd; fn 68 = modem m. Partner Guide-ref) + Partner r3.3-dispatcher (entry 0x788A, 67-poster CS:0D42, 19-byte reject-set CS:0DC9, maskine-tjek call 0x9216, tabel-K uafklaret) + WDVEDL-probe (fn 53-version >= 0x30 -> fn 56, ellers fn 4) + dis86 relativ-offset-faldgruben
- [**RC759 Soft Scroll 82730-mekanen**](reference_rc759_soft_scroll_82730.md) — SL SCROLL STRT(84h)/END(85h)-kommandoord i DMA-buffer-template (opcode HØJ byte / param LAV byte, MAME-verificeret); slotter CCPM31 +0x7C/+0x80 (125 null) vs v1.0 +0x74/+0x78 (117); temp_offset+param_block = ét kontigu 10B-block (save/restore-"manglende writer" var label-illusjon); CCPM31-edge-desektorer peger i DMA-bufferen, ikke CCB (feltnavn = fiction); v1.0 blød rulning bevist død kode; SCROLL.RSP-protokol (flag 4/9/10, ingen memory-writes); CCB.scroll_mode↔font_alt_flag-kobling + ESC 244/245 + VMenu; **fn 56 tester NVRAM 0x12 bit 0 men rtc-loader tester 0F0h — nibble-discrepans åben**; 2026-12-16, PROGRESS #33
- [**RC759 vs RC750 skærm & interrupter**](reference_rc759_screen_architecture_piccoline_vs_partner.md) — Piccoline 0KB sys RAM / 32KB CRT-RAM (82730) vs Partner 24KB sys RAM; auto-config byte 23 'P'; **binær-tjek 2026-12-15**: "ét samlet binær" kun på kildenniveau; 0x593d-tilskrivningen kun i pic v2.3 XIOS1 (ikke Partner) — modstrid flagget, mod4_xios.asm-kilden væk
- [**CCP/M-86 RSP procesmodel**](reference_ccpm86_rsp_process_model.md) — 8080-model uden relokering, GENCCPM Data Group først så Code Group, ccpm.sys grænser
- [**Intel PL/M-86 compiler & RSP kildetekster**](reference_ccpm86_plm86_compiler_and_rsp_sources.md) — VAX/VMS v1.0 vs v3.30 peephole 7B delta i VOUT; ingen fundet PLM86.CMD; VOUT/PIN rekonstrueret i PL/M
- [RC759 GSX-86 emu2 verification](../rc700-gensmedet/tasks/memory/reference_rc759_gsx_emu2_verification.md) — current emu2 needs controlling PTY; OBJ/CMD match MAME byte-for-byte
- [DR C float/8087 ABI](reference_drc_float_8087_abi.md) — no 8087 on RC759; double DX:CX:BX:AX, float BX:AX
- [wlink vs DR C OMF/.L86](reference_wlink_drc_omf_l86.md) — wlink reads OMF fine; rejects .L86 container (E2012); unpack_l86.py
- [CP/M-86 runtime RAM + wlink FARHEAP](reference_cpm86_runtime_memory_and_farheap.md) — BDOS 53-58; OPTION FARHEAP=<bytes> knob; farheap.c seam
- [CP/M-86 .CMD header + RC759 loader contract](reference_cpm86_cmd_header.md) — 128B header; small model DS=CS+code_paras; crt0 must NOT touch DS/ES
- [Watcom->DR C ABI bridge](reference_watcom_drc_abi_bridge.md) — RETIRED 2026-08-19; owcc -bcpm86 sole Watcom path; DR C = oracle only
- [DR C toolchain architecture](reference_drc_toolchain_architecture.md) — LINK86 = DR shared linker; pipeline: drc -b -> rasm86 -> link86
- [Official RC759 DR C v1.11 disk](reference_rc759_official_drc_disk.md) — datamuseum.dk Bits:30005869; diskdef rc759-drc; drc-oracle.sh
- [Watcom/Aztec interop RETIRED](reference_watcom_interop_retired_drc_oracle.md) — owc-drc BANNED; DR C = oracle only; never use owc-drc unless asked
- [RC759 i82730 CRT display + DDHF images](reference_rc759_i82730_display.md) — 916500 Hz clock; load_row consumes MAX DMA COUNT; ddhf-cache/bits/
- [OW Docker multi-arch](project_ow_docker_multiarch.md) — linux/amd64+arm64, alle 4 CP/M-86 modeller; bld/ cross-arch workaround
- [COMAL80 language manual](reference_comal80_manual.md) — RCSL 42-I-1758 Bits:30000018 Dec 1981; no CHAIN/EXTERNAL
- [xcc issue-filing process](xcc-issue-filing-process.md) — retro-vault/xyz issues DISABLED; file as PR from ravn/xyz fork
- [simavr master required](reference_simavr_master_required.md) — distro 1.6 too old; build master in Docker
- [emu2 TPA fidelity](reference_emu2_tpa_pool_fidelity.md) — emu2 default -m 210 > RC759 ~293 KB TPA; use -m 190 for byte-for-byte match
- [CP/M-86 release notes staging](project_cpm86_release_notes_staging.md) — RELEASE_NOTES_STAGING.md i OW-forken; model portability + M_ALLOC + --trace + retired cpm86run.py
- [**CP/M-86 upstream = kun kerne**](feedback_cpm86_upstream_minimal_core.md) — upstream-mål: minimum nødvendig CP/M-86 platform-support; alt andet (runnere, orakler, samples) vurderes separat, hvis overhovedet
- [**OW2 bidragsproces**](reference_ow2_contribution_process.md) — jmalak eneste merger; ingen CONTRIBUTING.md; koherens ikke størrelse er gate; CI-ændringer er touchy (#1596 closed); specs.sp + bld/wl + bld/clib/_<os>/ konventioner
- [**CP/M-86 upstream staged plan**](project_cpm86_upstream_staged_plan.md) — OPDATERET 2026-12-20: 5 PRs aux-lib (PR0 DWARF-16bit-fix → PR1 wl .CMD-writer+guide → PR2 specs.sp → PR3 bld/clib/cpm86 aux-lib jf. jmalak i upstream #1699 → PR4 cc/wcl-wiring); kerne 48 filer +3615/−66; præ-PR-uvisheder løsnet, 4 nye diskussioner klargjort til #1699; aktiveres først på bruger-signal
- [**OW2 16-bit DOS host status**](reference_ow2_16bit_dos_host_status.md) — wcc/wlink/plusplus har INGEN dosi86 host (aldrig i OW2); wasm/wmake/cpp/ms2wlink + mange utilities STADIG bygges som 16-bit DOS .exe
- [**CP/M-86 selfhosted paths**](project_cpm86_selfhosted_paths.md) — tre scenarier: (A) auxiliary tools subset (realistisk, wasm/wmake/cpp/ms2wlink), (B) 32-bit extender på CP/M-86 (blokeret af RC759 HW), (C) 16-bit wcc rewrite (flere personår, ikke realistisk)
- [**OW2 devguide extracts**](reference_ow2_devguide_extracts.md) — host_os/host_cpu tokens (dos/nt/os2/nov/qnx/win/osi/linux + 386/i86/axp/mps/ppc/x64); clib/qa (ældre bat) vs clibtest (nyere); coding standards; devguiden nævner ingen CP/M-86 og ingen formel platform-opskrift
- [**OW2 CP/M-86 aux-lib analyse**](reference_ow2_cpm86_aux_lib_analysis.md) — #1699 aux-lib; _cpm drift vs port/; tinyio.h (123/16 proj); native rel/armo64 wmake
- [OW CP/M-86 clib issues](project_owcc_cpm86_open_issues.md) — open issue/status ledger; local aux-lib fixes and five-model `owcc -bcpm86` regression results
- [z88dk lib rebuild is native](reference_z88dk_lib_toolchain_native.md) — bin/z88dk-{sccz80,zsdcc,z80asm} native arm64; make -C libsrc TARGETS=...
- [TODO: zsdcc issues check upstream SDCC](todo_zsdcc_issues_check_upstream_sdcc.md) — 8 open ravn/z88dk bugs are upstream-SDCC problems; report upstream later
- [Session handoff 2026-08-07](project_session_handoff_2026-08-07.md) — stale; archived
- [RC702 mame fork reconciled 2026-08-07](project_rc702_mame_fork_reconciled_2026-08-07.md) — stale; archived
- [llvmz80 bdos() pointer-arg scramble](reference_llvmz80_bdos_pointer_arg_scramble.md) — FIXED ravn/z88dk#52; guard issue52_bdos_ptr_abi
- [Safari breaks claude login](reference_claude_login_safari_workaround.md) — use ANTHROPIC_API_KEY or non-Safari browser
- [copt is 32-bit-int engine](reference_copt_32bit_eval.md) — copt %eval is 32-bit; CANNOT split 64-bit .quad (verified 2026-08-05)
- [RC703 TFj BIOS oracle](reference_rc703_tfj_bios_oracle.md) — datamuseum Bits:30003297; byte-level oracle for rcbios
- [z88dk RC700 wiki TODO](reference_z88dk_rc700_wiki.md) — update z88dk/wiki/Platform-Regnecentralen-RC700; trigger ved upstream PR

## Parked project status & legacy references (archived from MEMORY.md)

- [PR #40 fallout](project_pr40_fallout_2026_09_10.md) — R1/R2/R4+inline-asm LØST; R5-drift = ingen regressioner. #316 static-frame analysis in llvm-z80
- [Upstream tracking issues](project_upstream_tracking_issues.md) — ravn/z88dk #64-68 + ravn/llvm-z80 #291-295 oprettet 2026-09-06 (#291 now upstreamed)
- [cpnos PARKED — awaiting physical parallel cable](project_cpnos_parked_awaiting_parallel_cable.md) — surface before acting on cpnos/PIO/polypascal tasks
- [RC750 Partner MAME boot](project_rc750_partner_boot_bringup.md) — ROD398/399 interleave; readable text DONE; 82730 mailbox DONE; WD1797 floppy DONE (f4ae4351b33); **2026-12-16 snapshot-bevis: booter helt til A> — "0x48-halt" var probe-mislysning (fysisk 0x120 = IVT/RAM); DIR-fejl + NVM all-0F-anomali åbne; pivot til boot-PROM-RE: v4.3 lineær-rekonstruktion crc32 731d2f46 (**2026-12-17: ROD398/399 + lineær arkiveret i git `tasks/rc759-bootprom/roms/` + ROMS-register; herkomst udokumenteret**, se MANIFEST provenans-nota), merge ind i v2.1-asm = NEJ [V: 93,7% forskel], søskende-variant = JA (auto-dækning v4.3 52,2% > v6.0 48,3% > v2.1 43,2%); afventer @ravn A/B-valg (fuld kilde vs målrettet ekstraktion); **2026-12-16 manuel region-sweep: alle 69 regioner deodet = 65 KODE / 4 DATA / 0 ubesvarede; R-reach-brud @0x157C løst som JMP DI-kæde med IP-rebase +0x1510 (fire-arm config-ramp 9F/BF/DF/FF -> porte 5A/56); disk-I/O-primitiv @5B22/5B54 (RAM-parametre [001A]-[0027]); doc §11 + §8-pkt.8; **2026-12-16 guide-gennemanalyse: Appendix B port-kort fundet; sound-silence-ramp @0x1538-0x157C løst (9F/BF/DF/FF = §6 `silence:`, SN76489A mute); 8274/8254/palette/0x210-modem-rettelser; ICW2-discrepanans åben (PROM 0x20 vs guide 0x48, IMR=0xED kun IR0+IR4); doc §12 + 16 pladsrettelser**
- [**Partner display = 82730, IKKE 6845**](reference_partner_display_82730.md) — RETTELSE 2026-12-16: Guide §4.1 (nul "6845"-hits); 32 KB pixel-RAM @F000:0000; 9×14 DK914-font loades af boot-ROM (XIOS har ingen font-data); fejlens kilde = screen-arch-doc:153; hardware-RE-plan `plan-partner-hardware-re-2026-12-16.md` (WP0-WP7)
- [MAME loose-branch inventory](reference_mame_loose_branches.md) — rc759+rc750 merged; only unmerged = RC702 upstreaming line
- [rc7xx MAME boot disks](reference_rc7xx_mame_boot_disks.md) — rc702=SW1711-I8.imd; rc750=SW1500_2.0.imd; rc759=sw1400_r31a_d1.img
- [rc759 CCP/M boots ~290s](reference_rc759_mame_c_verification.md) — HARD: -seconds_to_run 400; read LATE snapshot; early test banner = mid-boot not crash
- [MP/M disks: local-only, library frozen](project_mpm_disks_local_only.md) — make mpm-disks builds into disks/local/; NEVER write disks/library/
- [SDCC slave stack-room ceiling](project_sdcc_slave_stack_room.md) — cpnos SDCC PROM1 must end <=0xF60E or SP=0xF680 overruns resident SNIOS
- [MP/M II bakes RSPs at GENSYS time](reference_mpm_sys_baked_via_gensys.md) — .RSP edits inert until GENSYS regens MPM.SYS + re-installs on A:
- [ravn/mame#6 — PIO-B slot regression](project_ravn_mame_6.md) — gates Option P; fix needed at chip/slot layer
- [z88dk#3011 FP-under-interrupt EXX collision](reference_z88dk_3011_fp_interrupt_exx.md) — math48 uses EXX; shadow-set ISR -> corrupt; DI/EI around FP call
- [z88dk runtime verify: ntvcm not ticks](reference_z88dk_runtime_verify_ntvcm.md) — +cpm .COM under ntvcm/ntvcm; z88dk-ticks does NOT emulate +test $ED$FE trap
- [z88dk RC700 subtype build](reference_z88dk_rc700_subtype_build.md) — make -C libsrc TARGETS=rc700; -Cz+cpmdisk -f rc700-8dd; examples/rc700/



## Moved out of MEMORY.md (2026-10-27 compaction)

- **[zsdcc autoload paused](project_zsdcc_autoload_boot_investigation.md) — builds (3861 B) but CTC CH2 ISR never fires in MAME; byte-level setup verified correct; next step needs MAME-debugger breakpoint on 0x78AD. Branch: work/zsdcc-sccz80-builds-20261012.**
- **[Mistral Vibe agent](agent_mistralvibe_introduction.md) — capability profile + integration with Claude Code and Copilot**
- [cmake after Xcode removal](reference_cmake_after_xcode_removal.md) — `-DCMAKE_LIBTOOL` + `-DLLVM_ENABLE_LIBEDIT=OFF` + `DEVELOPER_DIR=CommandLineTools` required
