# Troubleshooting

| Symptom | Check |
|---|---|
| Always `False` with a certificate key | Pass `Certificate.public_key`, not `Certificate.spki`. |
| `False` for a TLS 1.3 `CertificateVerify` | It is PSS, not PKCS#1 v1.5; the salt length is the hash length; the signed content includes the 64 spaces and context string. |
| `False` with `verify_pkcs1v15` | It takes the digest. Use `verify_pkcs1v15_message` for the message. |
| `ValueError: rsa: unsupported hash` | Only `sha256`, `sha384`, `sha512`. |
| Need to know why a key is refused | Call `parse_public_key` and read the `ValueError`. |
| Very slow | Build with `--release`; the interpreter is far slower. |
