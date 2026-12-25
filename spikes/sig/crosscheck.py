"""Cross-check Blood's Ed25519 against Python's cryptography package.
Usage: python3 -I crosscheck.py <blood-built sig binary> <file>"""
import os, subprocess, sys
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey, Ed25519PublicKey
from cryptography.hazmat.primitives import serialization
from cryptography.exceptions import InvalidSignature

binary, path = sys.argv[1], sys.argv[2]
ok = 0
for _ in range(20):
    seed = os.urandom(32)
    out = subprocess.run([binary, seed.hex(), path], capture_output=True, text=True, check=True).stdout.split()
    blood_pub, blood_sig = bytes.fromhex(out[0]), bytes.fromhex(out[1])
    py_key = Ed25519PrivateKey.from_private_bytes(seed)
    py_pub = py_key.public_key().public_bytes(serialization.Encoding.Raw, serialization.PublicFormat.Raw)
    msg = open(path, "rb").read()
    assert blood_pub == py_pub, "public key differs"
    assert blood_sig == py_key.sign(msg), "signature differs"
    Ed25519PublicKey.from_public_bytes(blood_pub).verify(blood_sig, msg)
    try:
        Ed25519PublicKey.from_public_bytes(blood_pub).verify(blood_sig, msg + b"x")
        raise SystemExit("tampered message verified")
    except InvalidSignature:
        pass
    ok += 1
print(f"ok: {ok}/20 random keys, Blood and Python agree on key, signature and verification ({len(msg)} bytes)")
