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
UASM="${UASM:-$ROOT_DIR/scratch/tools/uasm}"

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

if [ ! -x "$UASM" ]; then
    echo "FEJL: uasm ikke fundet eller ikke eksekverbar ved $UASM" >&2
    exit 1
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
# 4. Kernegenerering via GENCCPM (CCPM1.SYS)
# -----------------------------------------------------------------------------
echo ""
echo "--- [4/4] Genererer CCPM1.SYS via DRI GENCCPM.CMD ---"

GC_DIR="$TMP_DIR/genccpm_run"
mkdir -p "$GC_DIR"

cp "$DIST_KIT"/* "$GC_DIR/" 2>/dev/null || true
# Overskriv de 6 DRI kerne-moduler med dem vi lige har bygget fra kildekode:
for m in sup rtm mem cio bdos sysdat; do
    cp "$SCRIPT_DIR/dri/con/$m.con" "$GC_DIR/$m.con"
done
# Overskriv XIOS og de 5 inkluderede RSP'er med dem vi lige har bygget:
cp "$TMP_DIR/xios1.cmd" "$GC_DIR/xios.con"
for rsp in tmp759 clock pin vout scroll; do
    cp "$TMP_DIR/${rsp}.rsp" "$GC_DIR/${rsp}.rsp"
done
cp "$GENCCPM" "$GC_DIR/genccpm.cmd"

cat << 'EOF' > "$GC_DIR/input.txt"
verb=y
dest=a:
delete=n
sysparams
sys=a: tmp=a: cmd=n mem=3000 nq=30 qb=800 nf=ff
osstart=48

oslabel
System med 1 konsol

rsps
exclude=*
include=tmp759.rsp,clock.rsp,pin.rsp,vout.rsp,scroll.rsp

mem
d=1 a=1400,4000,200 a=4000,8000,400 a=8000,c000,1000

gensys
EOF

(
    cd "$GC_DIR"
    "$EMU2" genccpm.cmd < input.txt > /dev/null 2>&1 || true
    for f in [cC][cC][pP][mM].[sS][yY][sS]; do
        [ -f "$f" ] && [ "$f" != "ccpm.sys" ] && mv -f "$f" "ccpm.sys"
        break
    done
)

EXPECTED_CCPM_SHA="cff62227a6241dd7ed244f769028d0731569059c733354172c04d0e8958be7c5"
if [ -f "$GC_DIR/ccpm.sys" ]; then
    sz=$(wc -c < "$GC_DIR/ccpm.sys" | tr -d ' ')
    sha=$(shasum -a 256 "$GC_DIR/ccpm.sys" | awk '{print $1}')
    if [ "$sz" -eq 77568 ] && [ "$sha" = "$EXPECTED_CCPM_SHA" ]; then
        echo "  [OK] GENCCPM genererede CCPM1.SYS ($sz bytes, sha256=$sha) — 100% match mod dokumenteret baseline"
    else
        echo "  [FEJL] CCPM1.SYS afviger: size=$sz (forventet 77568), sha256=$sha (forventet $EXPECTED_CCPM_SHA)" >&2
        FAIL=1
    fi
else
    echo "  [FEJL] CCPM1.SYS mangler!" >&2
    FAIL=1
fi

echo ""
echo "=================================================================="
if [ "$FAIL" -eq 0 ]; then
    echo "  STATUS: SUCCESS — Alle XIOS- og RSP-moduler samt CCPM1.SYS verificeret!"
else
    echo "  STATUS: FEJL — Én eller flere moduler fejlede!"
fi
echo "=================================================================="

exit "$FAIL"
