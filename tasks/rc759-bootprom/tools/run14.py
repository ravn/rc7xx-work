#!/usr/bin/env python3
"""Minimal emu2 runner for RASM-86 v1.4a (PC-DOS) probes (modeled on asm86_run.py).

RASM-86 v1.4a (PC-DOS EXE) er ikke en committet binær; den stammer fra Nov-1988
Concurrent DOS Programmer's Toolkit (bitsavers). Placer den i build-mappen eller
peg RASM14_EXE på den. Build-mappen (hvor .A86/.OBJ/.LST skrives) sættes med
RASM14_BUILD. emu2 kræver TTY på stdin -> PTY-drift (se reference_emu2_workspace_location).
"""
import fcntl, functools, os, pty, termios, select, signal, subprocess, sys, time
from pathlib import Path

HER = Path(__file__).resolve().parent       # tools/
ROT = HER.parents[2]                        # tools -> rc759-bootprom -> tasks -> rod
EMU2 = ROT / 'emu2-cpm86/emu2'
BUILD = Path(os.environ.get('RASM14_BUILD')
             or ROT / 'scratch/tmp/asm-research/rasm14_probe/build')
RASM = Path(os.environ.get('RASM14_EXE') or BUILD / 'RASM86.EXE')

def _tty(sfd):
    os.setsid()
    fcntl.ioctl(sfd, termios.TIOCSCTTY, 0)

def koer(progname, kilde, sporg, timeout=120.0):
    mfd, sfd = pty.openpty()
    miljo = dict(os.environ,
                 EMU2_DRIVE_D=str(BUILD),
                 EMU2_DEFAULT_DRIVE='d',
                 EMU2_PROGNAME='d:\\' + progname,
                 TERM='dumb')
    tail = kilde if isinstance(kilde, list) else [kilde]
    dbg = os.environ.get('EMU2_DBG', '').split()
    proc = subprocess.Popen([str(EMU2), '-P', '255'] + dbg + [str(BUILD / progname)] + tail,
                            cwd=str(BUILD), stdin=sfd, stdout=sfd, stderr=sfd,
                            close_fds=True, preexec_fn=functools.partial(_tty, sfd),
                            env=miljo)
    os.close(sfd)
    out = bytearray()
    svar = list(sporg_prompts(sporg)) if False else list(sporg)
    t0 = time.time()
    toemt = False
    while True:
        laes, _, _ = select.select([mfd], [], [], 0.4)
        if laes:
            try:
                chunk = os.read(mfd, 65536)
            except OSError:
                chunk = b''
            if not chunk:
                toemt = True
            else:
                out += chunk
                if chunk.rstrip(b'\r\n ').endswith(b'?') and svar:
                    os.write(mfd, (svar.pop(0) + '\r').encode())
        if proc.poll() is not None and (toemt or not laes):
            break
        if time.time() - t0 > timeout:
            try:
                os.killpg(os.getpgid(proc.pid), signal.SIGKILL)
            except (ProcessLookupError, PermissionError):
                pass
            out += b'\n[TIMEOUT]\n'
            break
    try:
        os.close(mfd)
    except OSError:
        pass
    kode = proc.poll()
    return out.decode('latin-1', 'replace').replace('\r\n', '\n'), (kode if kode is not None else -1)

if __name__ == '__main__':
    tail = sys.argv[1:]
    prompts = (os.environ.get('PROMPTS') or ',,,').split(',')
    tekst, kode = koer(RASM.name, tail, prompts)
    print(tekst[-4000:])
    print('EXIT', kode)
    for f in sorted(BUILD.iterdir()):
        print('BUILD:', f.name, f.stat().st_size)