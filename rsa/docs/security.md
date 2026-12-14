# Security and limits

## Not audited

No independent security review has been done. The evidence is the test vectors in [Testing](testing.md).

## Not constant time

Everything, including `rsa.bignum`, branches on values. That is acceptable for verification, where key, message and signature are public. **Never** use this code with a private exponent, a nonce or any other secret.

## Limits

- Verification only. No signing, encryption, key generation or private keys.
- Moduli of 2048 to 4096 bits; 1024-bit and 8192-bit keys are rejected.
- Exponents up to 4 bytes.
- SHA-256, SHA-384, SHA-512 only. No SHA-1.
- Keys with the `id-RSASSA-PSS` algorithm identifier carry parameters this module does not read or enforce.
- A `True` result says only that the signature matches the key. Certificate chains, validity, names, key usage and trust are the caller's job.
- The modulus is not checked for factorability or other weaknesses.
