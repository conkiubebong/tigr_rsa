# Verification

All values are `list[int]` of bytes (0 to 255).

## Public keys

`public_der` is the DER `RSAPublicKey` `SEQUENCE { modulus, publicExponent }`. That is what `x509` puts in `Certificate.public_key` for a certificate with key algorithm `rsaEncryption`. A full `SubjectPublicKeyInfo` is **not** accepted.

`parse_public_key(der) -> RsaPublicKey` (fields `n`, `e`, `bits`) raises `ValueError` unless:

- the DER is strict, with exactly two non-negative `INTEGER`s and no trailing bytes;
- the modulus is odd and 2048 to 4096 bits;
- the exponent is odd, at least 3 and at most 4 bytes.

## Functions

| Function | Input |
|---|---|
| `verify_pkcs1v15(public_der, hash_name, digest, sig)` | digest of the message |
| `verify_pkcs1v15_message(public_der, hash_name, message, sig)` | the message |
| `verify_pss(public_der, hash_name, digest, sig, salt_len)` | digest of the message |
| `verify_pss_message(public_der, hash_name, message, sig, salt_len)` | the message |

`hash_name` is `"sha256"`, `"sha384"` or `"sha512"`. Any other name raises `ValueError`. Every other problem (bad key, wrong digest length, wrong signature length, signature not below the modulus, bad padding) returns `False`.

The signature must be exactly as long as the modulus.

## PKCS#1 v1.5

The module builds the one expected encoded message and compares all of it. `DigestInfo` must carry the `NULL` parameters; the variant without them is rejected.

## PSS

MGF1 uses the same hash as the message. `salt_len` is exact; there is no automatic detection.

## Mapping

| Protocol value | Call |
|---|---|
| X.509 `sha256/384/512WithRSAEncryption` | `verify_pkcs1v15_message(..., child.tbs, child.signature)` |
| TLS `rsa_pss_rsae_sha256` 0x0804 | PSS, `"sha256"`, salt 32 |
| TLS `rsa_pss_rsae_sha384` 0x0805 | PSS, `"sha384"`, salt 48 |
| TLS `rsa_pss_rsae_sha512` 0x0806 | PSS, `"sha512"`, salt 64 |

TLS 1.3 forbids the `rsa_pkcs1_*` schemes in `CertificateVerify`; use PKCS#1 v1.5 only for certificate signatures there.
