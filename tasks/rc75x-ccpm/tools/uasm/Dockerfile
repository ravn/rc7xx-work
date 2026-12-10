# UASM (MASM-kompatibel assembler) fra Arch Linux' `uasm`-pakke (extra, x86_64).
# Bruges af tasks/rc75x-ccpm til RC759 XIOS og RSP'er (-omf + DRI LINK-86).
#
# Byg:   docker build -t uasm tasks/rc75x-ccpm/tools/uasm
# Brug:  docker run --rm -v "$PWD":/work uasm -q -nomlib -omf -I. -Fo=X.OBJ x.asm
#
# Imaget er linux/amd64 (pakken findes kun til x86_64); koerer under
# emulering paa arm64-vaerter. Version = hvad Arch har paa byggetidspunktet.

FROM --platform=linux/amd64 archlinux:latest

# pacman's seccomp-sandbox virker ikke under amd64-emulering -> --disable-sandbox.
RUN pacman --disable-sandbox -Syu --noconfirm uasm \
    && rm -rf /var/cache/pacman/pkg/* /var/lib/pacman/sync/*

WORKDIR /work
ENTRYPOINT ["uasm"]
