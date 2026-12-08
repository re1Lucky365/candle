#!/usr/bin/env python3
"""Decrypt files you encrypted yourself with `openssl enc`.

Handles the files `openssl enc` writes with a salt, i.e. what you get from:

    openssl enc -aes-256-cbc -pbkdf2 -salt -in file.txt -out file.txt.encrypted

(detected by the "Salted__" header openssl puts at the start of the file),
plus the same command with -aes-128-cbc.

You supply the passphrase you already have. This tool does not guess,
brute-force or recover a password, and it refuses any file it cannot identify.

Usage:
    python3 tools/decrypt_files.py secret.txt.encrypted
    python3 tools/decrypt_files.py -p 'passphrase' -o out.txt secret.txt.encrypted
    python3 tools/decrypt_files.py --pass-file pass.txt *.encrypted

The passphrase is never put on a command line (where `ps` would see it) and
never written to disk.

Other formats — the tool names the right command instead of guessing:
  gpg   gpg -o OUT -d secret.gpg
  age   age -d -i key.txt -o OUT secret.age
  zip   7z x -pPASSWORD archive.zip -oOUTDIR
"""

import argparse
import getpass
import os
import shutil
import subprocess
import sys
from pathlib import Path

STRIP_SUFFIXES = (".encrypted", ".enc", ".crypt", ".aes")
SALTED = b"Salted__"

OTHER_FORMATS = {
    "gpg": "OpenPGP — decrypt with: gpg -o OUT -d FILE",
    "age": "age — decrypt with: age -d -i key.txt -o OUT FILE",
    "zip": "ZIP - decrypt with: 7z x -pPASSWORD archive.zip -oOUTDIR",
    "7z": "7z - extract with: 7z x -pPASSWORD archive.7z",
}


def kind_from_magic(head):
    if head.startswith((b"\x8c", b"\x8d", b"\xa3", b"-----BEGIN PGP MESSAGE-----")):
        return "gpg"
    if head.startswith(b"age-encryption.org/v1"):
        return "age"
    if head.startswith(b"PK\x03\x04"):
        return "zip"
    if head.startswith(b"7z\xbc\xaf\x27\x1c"):
        return "7z"
    return ""


def decrypt_openssl(src, out, password):
    """Try the block ciphers `openssl enc` writes. Returns (ok, detail).

    A stream cipher (-ctr) is deliberately not tried: it "succeeds" with a
    wrong passphrase and returns noise, which is worse than an error.
    """
    env = dict(os.environ, DECRYPT_PW=password)
    detail = "failed"
    for cipher in ("aes-256-cbc", "aes-128-cbc"):
        done = subprocess.run(
            ["openssl", "enc", "-d", f"-{cipher}", "-pbkdf2",
             "-in", str(src), "-out", str(out), "-pass", "env:DECRYPT_PW"],
            capture_output=True, env=env)
        if done.returncode == 0:
            return True, cipher
        lines = done.stderr.decode(errors="replace").strip().splitlines()
        detail = lines[-1] if lines else "exit %d" % done.returncode
        if out.exists():
            out.unlink()  # openssl leaves partial output behind on failure
    return False, detail


def default_out(src):
    for suffix in STRIP_SUFFIXES:
        if src.name.lower().endswith(suffix):
            return src.with_name(src.name[: -len(suffix)])
    return src.with_name(src.name + ".decrypted")


def main():
    parser = argparse.ArgumentParser(
        description="Decrypt files you encrypted yourself with `openssl enc`.")
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("-o", "--out", type=Path, help="output path (single input only)")
    parser.add_argument("-p", "--password", help="passphrase")
    parser.add_argument("--pass-file", type=Path, help="file containing the passphrase")
    parser.add_argument("--overwrite", action="store_true", help="replace existing output")
    args = parser.parse_args()

    if args.out and len(args.files) > 1:
        parser.error("-o takes one input file; otherwise each file names its own output")
    if not shutil.which("openssl"):
        sys.exit("error: openssl is not installed")

    password = args.password
    if args.pass_file:
        password = args.pass_file.read_text().rstrip("\r\n")
    if not password:
        try:
            password = getpass.getpass("Passphrase: ")
        except EOFError:
            sys.exit("error: no passphrase given (use -p or --pass-file)")

    failures = 0
    for src in args.files:
        if not src.is_file():
            print(f"fail {src}: no such file")
            failures += 1
            continue

        head = src.read_bytes()[:32]
        if not head.startswith(SALTED):
            hint = OTHER_FORMATS.get(kind_from_magic(head), "")
            print(f"fail {src.name}: not an `openssl enc` file" + (f" — {hint}" if hint else ""))
            failures += 1
            continue

        out = args.out or default_out(src)
        if out.exists() and not args.overwrite:
            print(f"skip {src.name}: {out.name} already exists (use --overwrite)")
            failures += 1
            continue

        ok, detail = decrypt_openssl(src, out, password)
        print(f"ok   {src.name} -> {out} ({detail})" if ok else f"fail {src.name}: {detail}")
        if not ok:
            failures += 1

    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
