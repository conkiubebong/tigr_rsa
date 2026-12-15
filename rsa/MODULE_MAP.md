# Module map

**tigr_rsa**: RSA signature verification.

- Distribution: `tigr_rsa`. Import: `rsa` (and `rsa.bignum`).
- Dependencies: `tigr_asn1` (`asn1`), `tigr_sha256` (`sha2.new_hasher`, `subtle.ct_eq_bytes`).

| Task | Public API | Source owner |
| --- | --- | --- |
| Verify PKCS#1 v1.5 and PSS, parse keys | see [docs](docs/verification.md) | `rsa/__init__.tg` |
| Variable-time modular arithmetic | `BigMont`, `limbs_*` | `rsa/bignum.tg` |
