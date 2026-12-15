# tigr_rsa

RSA signature **verification** for Tigr: PKCS#1 v1.5 and PSS with SHA-256, SHA-384 or SHA-512, moduli of 2048 to 4096 bits. Verified target: Windows x64.

**Not audited.** Verification only: no signing, encryption or private keys. Read [Security and limits](rsa/docs/security.md).

## Install

Not released yet. Use it from a checkout with `--path`, next to `tigr_asn1` and `tigr_sha256`:

```sh
daomai build app.tg --path ../tigr_rsa --path ../tigr_asn1 --path ../tigr_sha256 --release -o app.exe
```

## Quick start

```tigr
from rsa import verify_pkcs1v15_message, verify_pss_message
from x509 import Certificate

def signed_by(child: Certificate, issuer: Certificate) -> bool:
    # sha256WithRSAEncryption
    return verify_pkcs1v15_message(issuer.public_key, "sha256", child.tbs, child.signature)

def tls13_certificate_verify(cert: Certificate, content: list[int], sig: list[int]) -> bool:
    # rsa_pss_rsae_sha256 (0x0804): the salt length is the hash length
    return verify_pss_message(cert.public_key, "sha256", content, sig, 32)
```

## Documentation

[Verification](rsa/docs/verification.md), [full index](rsa/docs/README.md). Licence: [MIT](rsa/LICENSE-MIT) or [Apache-2.0](rsa/LICENSE-APACHE).
