#!/usr/bin/env bash
# =============================================================================
# build_all.sh — RC75x Concurrent CP/M-86 3.1 Byggestyring
#
# Bygger og verificerer samtlige moduler og kerner udelukkende via Digital
# Researchs originale værktøjer (RASM-86 v1.2 + LINK-86 v1.4 + GENCCPM.CMD)
# afviklet via emu2:
#
# 1. Digital Research kerne-moduler (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
# 2. RC759 XIOS1.CON (1 konsol) og XIOS4.CON (4 konsoller) via UASM + LINK-86
# 3. RC759 Standalone RSP-processer (CLOCK, SCROLL, VOUT, PIN, TMP759, NETDRV, NETDRVB) via UASM + LINK-86
# 4. Systemgenerering via GENCCPM (CCPM1.SYS)
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

EMU2="${EMU2:-$ROOT_DIR/emu2-cpm86/emu2}"
UASM_SRC="$SCRIPT_DIR/tools/uasm"
if [ "$(uname -s)" = "Darwin" ]; then
    UASM_MAK="Makefile-Linux-Clang-64.mak"
    UASM_DEF="$UASM_SRC/ClangUnixR/uasm"
else
    UASM_MAK="Makefile-Linux-GCC-64.mak"
    UASM_DEF="$UASM_SRC/GccUnixR/uasm"
fi
UASM="${UASM:-$UASM_DEF}"

TMP_DIR="$ROOT_DIR/scratch/tmp/rc75x_build_$$"
mkdir -p "$TMP_DIR"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=================================================================="
echo "  RC75x Concurrent CP/M-86 3.1 — Fuld systembygning & verifikation"
echo "  (DRI kerne + UASM + LINK-86 v1.4 + GENCCPM.CMD)"
echo "=================================================================="

# Kontrollér og byg emu2 automatisk hvis den mangler
if [ ! -x "$EMU2" ]; then
    echo "emu2 ikke fundet ved $EMU2 — forsøger at bygge den via make..."
    if [ -f "$ROOT_DIR/emu2-cpm86/GNUmakefile" ] || [ -f "$ROOT_DIR/emu2-cpm86/Makefile" ]; then
        make -C "$ROOT_DIR/emu2-cpm86" -j$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)
    fi
    if [ ! -x "$EMU2" ]; then
        echo "FEJL: emu2 kunne ikke findes eller bygges ved $EMU2" >&2
        exit 1
    fi
    echo "emu2 bygget succesfuldt!"
fi

RASM86="$SCRIPT_DIR/dri/tools/rasm86.cmd"
LINK86="$SCRIPT_DIR/dri/tools/link86.cmd"
GENCCPM="$SCRIPT_DIR/dri/tools/genccpm.cmd"

if [ ! -x "$UASM" ] && [ -f "$UASM_SRC/$UASM_MAK" ] && [ "$UASM" = "$UASM_DEF" ]; then
    echo "uasm ikke fundet ved $UASM — bygger fra vendoret kilde i $UASM_SRC..."
    make -C "$UASM_SRC" -f "$UASM_MAK" -j$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)
fi
if [ ! -x "$UASM" ]; then
    if command -v uasm >/dev/null 2>&1; then
        UASM="$(command -v uasm)"
    elif [ -x "$ROOT_DIR/scratch/tools/uasm" ]; then
        UASM="$ROOT_DIR/scratch/tools/uasm"
    else
        echo "FEJL: uasm ikke fundet eller ikke eksekverbar ved $UASM" >&2
        exit 1
    fi
fi

if [ ! -f "$RASM86" ] || [ ! -f "$LINK86" ] || [ ! -f "$GENCCPM" ]; then
    echo "FEJL: DRI værktøjer mangler i $SCRIPT_DIR/dri/tools/" >&2
    exit 1
fi

DIST_KIT="$SCRIPT_DIR/dist/genccpm-kit"
FAIL=0

cp "$RASM86" "$TMP_DIR/rasm86.cmd"
cp "$LINK86" "$TMP_DIR/link86.cmd"

# -----------------------------------------------------------------------------
# 1. DRI kerne-moduler (SUP, RTM, MEM, CIO, BDOS, SYSDAT)
# -----------------------------------------------------------------------------
echo ""
echo "--- [1/4] Bygger DRI kerne-moduler fra kildekode ---"
"$SCRIPT_DIR/dri/build_dri.sh"

# -----------------------------------------------------------------------------
# 2. Byg RC759 XIOS moduler med UASM og LINK-86
# -----------------------------------------------------------------------------
echo ""
echo "--- [2/4] Bygger RC759 XIOS moduler (UASM + LINK-86 v1.4) ---"

XIOS_DIR="$SCRIPT_DIR/rc/rc759/xios"
XIOS_MODULES=(header keyboard display window mouse disk serial rtc init cassette crtdata)

build_xios_variant() {
    local ncons="$1"
    local outname="$2"
    local oracle="$3"
    local lower
    lower="$(echo "$outname" | tr '[:upper:]' '[:lower:]')"

    local objs=()
    for mod in "${XIOS_MODULES[@]}"; do
        local up
        up="$(echo "$mod" | tr '[:lower:]' '[:upper:]')"
        (
            cd "$XIOS_DIR"
            "$UASM" -q -nomlib -omf -DNUM_VIR_CONS="$ncons" -I. \
                -Fo="$TMP_DIR/${up}.OBJ" "${mod}.asm"
        )
        objs+=("$up")
    done

    local link_list
    link_list="$(IFS=,; echo "${objs[*]}")"

    (
        cd "$TMP_DIR"
        "$EMU2" link86.cmd "${outname}=${link_list} [DATA[ORIGIN[0]]]" > /dev/null
        for f in [xX][iI][oO][sS]"$ncons".[cC][mM][dD]; do
            if [ -f "$f" ] && [ "$f" != "${lower}.cmd" ]; then
                mv -f "$f" "${lower}.cmd"
            fi
            break
        done
    )

    if cmp -s "$TMP_DIR/${lower}.cmd" "$oracle"; then
        local sz
        sz=$(wc -c < "$TMP_DIR/${lower}.cmd" | tr -d ' ')
        echo "  [OK] ${outname}.CON ($sz bytes) — 100% byte-match mod distributionen"
    else
        echo "  [FEJL] ${outname}.CON afviger fra oraklet!" >&2
        FAIL=1
    fi
}

build_xios_variant 1 "XIOS1" "$DIST_KIT/xios1.con"
build_xios_variant 4 "XIOS4" "$DIST_KIT/xios4.con"

# -----------------------------------------------------------------------------
# 3. Byg og verificér samtlige 7 RC759 RSP-processer med UASM + LINK-86
# -----------------------------------------------------------------------------
echo ""
echo "--- [3/4] Bygger samtlige 7 RC759 RSP-processer (UASM + LINK-86 v1.4) ---"

for item in \
    "clock:CLOCK:clock:clock.asm:" \
    "scroll:SCROLL:scroll:scroll.asm:" \
    "vout:VOUT:vout:vout.asm:" \
    "pin:PIN:pin:pin.asm:" \
    "tmp759:TMP759:tmp759:tmp759.asm:" \
    "netdrv:NETDRV:netdrv:netdrv.asm:-DNETDRV_REV=1" \
    "netdrvb:NETDRVB:netdrv:netdrv.asm:-DNETDRV_REV=2"
do
    IFS=":" read -r name modname subdir src def <<< "$item"
    rsp_dir="$SCRIPT_DIR/rc/rc759/rsp/${subdir}"
    (
        cd "$rsp_dir"
        if [ -n "$def" ]; then
            "$UASM" -q -nomlib -omf "$def" -I. -Fo="$TMP_DIR/${modname}.OBJ" "$src"
        else
            "$UASM" -q -nomlib -omf -I. -Fo="$TMP_DIR/${modname}.OBJ" "$src"
        fi
    )

    (
        cd "$TMP_DIR"
        "$EMU2" link86.cmd "${modname}.RSP=${modname} [DATA[ORIGIN[0]]]" > /dev/null
        for f in [!a-z]*.[rR][sS][pP] [a-z]*.[rR][sS][pP]; do
            if [ -f "$f" ] && [ "$(echo "$f" | tr "[:upper:]" "[:lower:]")" = "${name}.rsp" ]; then
                [ "$f" != "${name}.rsp" ] && mv -f "$f" "${name}.rsp"
                break
            fi
        done
    )

    out="$TMP_DIR/${name}.rsp"
    oracle="$DIST_KIT/${name}.rsp"
    if cmp -s "$out" "$oracle"; then
        sz=$(wc -c < "$out" | tr -d ' ')
        echo "  [OK] ${name}.rsp ($sz bytes) — 100% byte-match"
    else
        echo "  [FEJL] ${name}.rsp afviger fra oraklet!" >&2
        FAIL=1
    fi
done

# -----------------------------------------------------------------------------
# 4. Kernegenerering via GENCCPM (10 SW1400 v2.3-varianter: 4 rene + 6 net)
# -----------------------------------------------------------------------------
echo ""
echo "--- [4/4] Genererer og verificerer 10 SW1400 v2.3-varianter via GENCCPM.CMD ---"

V23_DIR="$SCRIPT_DIR/dist/sw1400-v2.3"

# Byg v2.3 DRI kerne-moduler (serienummer 006461) til trin [4/4]
DRI_V23=1 DRI_OUT_DIR="$TMP_DIR/dri_v23" "$SCRIPT_DIR/dri/build_dri.sh" > /dev/null

# Byg PIN.RSP med PIN_SYS_PRIOR (0xB9) som brugt i de prægenererede v2.3 CCPM*.SYS-filer
(
    cd "$SCRIPT_DIR/rc/rc759/rsp/pin"
    "$UASM" -q -nomlib -omf -DPIN_SYS_PRIOR -I. -Fo="$TMP_DIR/PIN_SYS.OBJ" pin.asm
)
(
    cd "$TMP_DIR"
    "$EMU2" link86.cmd "PIN_SYS.RSP=PIN_SYS [DATA[ORIGIN[0]]]" > /dev/null
    for f in [pP][iI][nN]_[sS][yY][sS].[rR][sS][pP]; do
        [ -f "$f" ] && [ "$f" != "pin_sys.rsp" ] && mv -f "$f" "pin_sys.rsp"
        break
    done
)

prep_genccpm_dir() {
    local gc_dir="$1"
    local xios_cmd="$2"
    local konf_file="$3"

    mkdir -p "$gc_dir"
    for m in sup rtm mem cio bdos sysdat; do
        cp "$TMP_DIR/dri_v23/$m.con" "$gc_dir/$m.con"
    done
    cp "$TMP_DIR/$xios_cmd" "$gc_dir/xios.con"
    for rsp in tmp759 clock vout scroll netdrv; do
        cp "$TMP_DIR/${rsp}.rsp" "$gc_dir/${rsp}.rsp"
    done
    cp "$TMP_DIR/pin_sys.rsp" "$gc_dir/pin.rsp"
    cp "$GENCCPM" "$gc_dir/genccpm.cmd"

    (
        cd "$gc_dir"
        "$EMU2" genccpm.cmd < "$SCRIPT_DIR/configs/$konf_file" > /dev/null 2>&1 || true
        for f in [cC][cC][pP][mM].[sS][yY][sS]; do
            [ -f "$f" ] && [ "$f" != "ccpm.sys" ] && mv -f "$f" "ccpm.sys"
            break
        done
    )
}

build_and_verify_sys() {
    local label="$1"
    local xios_cmd="$2"
    local konf_file="$3"
    local oracle="$4"

    local gc_dir="$TMP_DIR/genccpm_${label}"
    prep_genccpm_dir "$gc_dir" "$xios_cmd" "$konf_file"

    if [ ! -f "$gc_dir/ccpm.sys" ]; then
        echo "  [FEJL] ${label}: CCPM.SYS mangler!" >&2
        FAIL=1
        return
    fi

    if cmp -s "$gc_dir/ccpm.sys" "$oracle"; then
        local sz
        sz=$(wc -c < "$gc_dir/ccpm.sys" | tr -d ' ')
        echo "  [OK] ${label} (${sz} bytes) — 100% byte-identisk mod sw1400-v2.3!"
    else
        local sz_b sz_o ndiff
        sz_b=$(wc -c < "$gc_dir/ccpm.sys" | tr -d ' ')
        sz_o=$(wc -c < "$oracle" | tr -d ' ')
        ndiff=$(cmp -l "$gc_dir/ccpm.sys" "$oracle" 2>/dev/null | wc -l | tr -d ' ' || true)
        echo "  [FEJL] ${label} afviger! built=${sz_b}B oracle=${sz_o}B diffs=${ndiff}" >&2
        FAIL=1
    fi
}

build_and_verify_sys "disk3/ccpm1.sys" "xios1.cmd" "ccpm1.konf"        "$V23_DIR/disk3/ccpm1.sys"
build_and_verify_sys "disk3/ccpm4.sys" "xios4.cmd" "ccpm4.konf"        "$V23_DIR/disk3/ccpm4.sys"
build_and_verify_sys "disk2/ccpm1.sys" "xios1.cmd" "ccpm1_netdrv.konf" "$V23_DIR/disk2/ccpm1.sys"
build_and_verify_sys "disk2/ccpm4.sys" "xios4.cmd" "ccpm4_netdrv.konf" "$V23_DIR/disk2/ccpm4.sys"

# Byg DRNET.CMD-varianter via CPGENNET.CMD direkte fra dri/con/{rdef1,rdef4,sdef,rsdef1,rsdef4}
CPGEN_DIR="$TMP_DIR/cpgennet"
mkdir -p "$CPGEN_DIR"
for f in cpgennet.cmd rnet.cmd snet.cmd rsnet.cmd nios.cmd nios1.cmd; do
    cp "$V23_DIR/disk2/$f" "$CPGEN_DIR/$f"
done

build_drnet() {
    local tag="$1"
    local def_file="$2"
    (
        cd "$CPGEN_DIR"
        rm -f [dD][rR][nN][eE][tT].[cC][mM][dD]
        tr -d '\r' < "$SCRIPT_DIR/dri/con/$def_file" | "$EMU2" cpgennet.cmd > /dev/null 2>&1 || true
        for f in [dD][rR][nN][eE][tT].[cC][mM][dD]; do
            [ -f "$f" ] && cp "$f" "$TMP_DIR/drnet_${tag}.cmd"
            break
        done
    )
}

build_drnet "r1"  "rdef1"
build_drnet "r4"  "rdef4"
build_drnet "s"   "sdef"
build_drnet "rs1" "rsdef1"
build_drnet "rs4" "rsdef4"

build_and_verify_net_sys() {
    local label="$1"
    local xios_cmd="$2"
    local konf_file="$3"
    local drnet_tag="$4"
    local oracle="$5"

    local safe_lbl="${label//\//_}"
    local gc_dir="$TMP_DIR/genccpm_${safe_lbl}"
    local merge_dir="$gc_dir/merge"
    mkdir -p "$merge_dir"

    prep_genccpm_dir "$gc_dir" "$xios_cmd" "$konf_file"

    if [ -f "$gc_dir/ccpm.sys" ] && [ -f "$TMP_DIR/drnet_${drnet_tag}.cmd" ]; then
        cp "$gc_dir/ccpm.sys" "$merge_dir/ccpm.sys"
        cp "$V23_DIR/disk2/cpaddnet.cmd" "$merge_dir/cpaddnet.cmd"
        cp "$TMP_DIR/drnet_${drnet_tag}.cmd" "$merge_dir/drnet.cmd"
        (
            cd "$merge_dir"
            "$EMU2" cpaddnet.cmd < /dev/null > /dev/null 2>&1 || true
            for f in [cC][cC][pP][mM].[sS][yY][sS]; do
                [ -f "$f" ] && [ "$f" != "ccpm.sys" ] && mv -f "$f" "ccpm.sys"
                break
            done
        )
    fi

    if [ ! -f "$merge_dir/ccpm.sys" ]; then
        echo "  [FEJL] ${label}: CCPM.SYS mangler!" >&2
        FAIL=1
        return
    fi

    local sz_b sz_o defined_bytes slack
    sz_b=$(wc -c < "$merge_dir/ccpm.sys" | tr -d ' ')
    sz_o=$(wc -c < "$oracle" | tr -d ' ')
    # Beregn definerede bytes direkte fra CMD-headeren (grp0+grp1 i paragraffer):
    # DRNET-tabellen slutter 11 B før paragrafgrænsen; resten er uinitialiseret RAM-slack.
    defined_bytes=$(python3 -c '
import struct, sys
d = open(sys.argv[1], "rb").read(18)
g0, g1 = struct.unpack("<H", d[1:3])[0], struct.unpack("<H", d[10:12])[0]
print(0x80 + (g0 + g1) * 16 - 11)
' "$oracle")
    slack=$((sz_o - defined_bytes))
    if [ "$sz_b" = "$sz_o" ] && cmp -n "$defined_bytes" -s "$merge_dir/ccpm.sys" "$oracle"; then
        echo "  [OK] ${label} (${sz_b} bytes) — 100% byte-identisk på alle ${defined_bytes} definerede bytes (+ ${slack} B RAM-slack)"
    else
        echo "  [FEJL] ${label} afviger! built=${sz_b}B oracle=${sz_o}B" >&2
        FAIL=1
    fi
}

build_and_verify_net_sys "disk3/ccpm1r.sys"  "xios1.cmd" "ccpm1r.konf"  "r1"  "$V23_DIR/disk3/ccpm1r.sys"
build_and_verify_net_sys "disk3/ccpm4r.sys"  "xios4.cmd" "ccpm4r.konf"  "r4"  "$V23_DIR/disk3/ccpm4r.sys"
build_and_verify_net_sys "disk3/ccpm1s.sys"  "xios1.cmd" "ccpm1s.konf"  "s"   "$V23_DIR/disk3/ccpm1s.sys"
build_and_verify_net_sys "disk3/ccpm4s.sys"  "xios4.cmd" "ccpm4s.konf"  "s"   "$V23_DIR/disk3/ccpm4s.sys"
build_and_verify_net_sys "disk3/ccpm1rs.sys" "xios1.cmd" "ccpm1rs.konf" "rs1" "$V23_DIR/disk3/ccpm1rs.sys"
build_and_verify_net_sys "disk3/ccpm4rs.sys" "xios4.cmd" "ccpm4rs.konf" "rs4" "$V23_DIR/disk3/ccpm4rs.sys"

echo ""
echo "=================================================================="
if [ "$FAIL" -eq 0 ]; then
    echo "  STATUS: SUCCESS — Alle XIOS-, RSP- og 10 v2.3 CCPM-varianter verificeret!"
else
    echo "  STATUS: FEJL — Én eller flere moduler fejlede!"
fi
echo "=================================================================="

exit "$FAIL"
