"""Audit PE executables for instructions a Sandy Bridge (AVX1 + SSE4.2, no F16C) CPU lacks.

Scans each x64 function listed in the exception directory (.pdata) and reports
instruction forms outside the Sandy Bridge set used by ivb_lower.py. CRT helpers
compiled with runtime CPUID dispatch (e.g. MSVC __isa_available guards) can show
AVX2/FMA/F16C here; BMI2 (shlx/shrx/bzhi/pdep/pext) in ordinary code is fatal on
Sandy Bridge and is counted separately.

Usage: py -3.12 tools/ivb/scan_legacy_pe.py <pe> [<pe> ...]
Exit code 0 when no BMI2 sites are found, 1 otherwise.
"""
import collections
import struct
import sys
from pathlib import Path

from iced_x86 import CpuidFeature, Decoder, Mnemonic

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ivb_lower as L

FEAT = {getattr(CpuidFeature, k): k for k in dir(CpuidFeature) if k.isupper()}
SUP = L.IVB_SUPPORTED
BMI2_MNEMONICS = {
    Mnemonic.SHLX, Mnemonic.SHRX, Mnemonic.SARX, Mnemonic.BZHI,
    Mnemonic.PDEP, Mnemonic.PEXT, Mnemonic.MULX,
}


def parse(data: bytes):
    pe = struct.unpack_from('<I', data, 0x3C)[0]
    nsec = struct.unpack_from('<H', data, pe + 6)[0]
    optsz = struct.unpack_from('<H', data, pe + 20)[0]
    opt = pe + 24
    secs = []
    execs = []
    for i in range(nsec):
        at = opt + optsz + i * 40
        name = data[at:at + 8].rstrip(b'\0').decode('ascii', 'replace')
        vsize, va, rsize, roff = struct.unpack_from('<IIII', data, at + 8)
        fl = struct.unpack_from('<I', data, at + 36)[0]
        secs.append((name, va, vsize, roff, rsize, fl))
        if fl & 0x20000000 and rsize:
            execs.append((va, min(vsize, rsize), roff))
    exc_rva, exc_size = struct.unpack_from('<II', data, opt + 112 + 8 * 3)
    funcs = []
    if exc_rva and exc_size:
        for _, va, vsize, roff, rsize, _ in secs:
            if va <= exc_rva < va + min(vsize, rsize):
                off = roff + (exc_rva - va)
                funcs = list(struct.iter_unpack('<III', data[off:off + exc_size]))
                break
    return execs, funcs


def scan(path: Path):
    data = path.read_bytes()
    execs, funcs = parse(data)
    feats = collections.Counter()
    bmi2 = collections.Counter()
    total = 0
    for s, e, _ in funcs:
        for va, sz, roff in execs:
            if va <= s < e <= va + sz:
                code = data[roff + (s - va):roff + (e - va)]
                for ins in Decoder(64, code, ip=s):
                    if ins.is_invalid:
                        break
                    total += 1
                    if ins.mnemonic in BMI2_MNEMONICS:
                        bmi2[str(ins.mnemonic)] += 1
                    bad = [FEAT.get(f, str(f)) for f in ins.cpuid_features()
                           if FEAT.get(f, str(f)) not in SUP]
                    for b in bad:
                        feats[b] += 1
                break
    print(f'{path.name}: funcs={len(funcs)} insns={total} unsupported={sum(feats.values())} '
          f'features={dict(feats)} bmi2={dict(bmi2)}')
    return sum(bmi2.values())


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    bad = sum(scan(Path(p)) for p in sys.argv[1:])
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
