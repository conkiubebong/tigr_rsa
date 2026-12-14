# Testing and timings

Run `tests/run_tests.ps1`. Results on 2026-12-15, Windows x64, Xeon E5-2686 v4 2.30 GHz:

| Source | Cases | Valid | Invalid |
|---|---|---|---|
| NIST CAVP 186-3 SigVer (PKCS#1 v1.5 and PSS; mod 2048, 3072) | 216 | 36 | 180 |
| Wycheproof `testvectors_v1` (mod 2048, 3072, 4096) | 3236 | 658 | 2578 |
| Go `crypto/rsa` differential (2048 to 4096 bits, incl. 2049, e = 3 and 2^31-1) | 105 | 63 | 42 |

All 3557 pass, plus 43 hand-written checks (3600 checks, 0 failures).

- Wycheproof "acceptable" cases (`DigestInfo` without `NULL`) are expected to be rejected, and are.
- 132 Wycheproof cases are not run: SHA-1, SHA-224 or truncated hashes, a different MGF hash, or a key size outside 2048 to 4096.
- NIST 1024-bit and SHA-1/224 cases are not run.

## Time per verification (e = 65537)

| Modulus | Time |
|---|---|
| 2048 | 0.8 ms |
| 3072 | 1.5 ms |
| 4096 | 2.6 ms |

## Sources

- https://github.com/C2SP/wycheproof (Apache-2.0), `testvectors_v1`
- https://csrc.nist.gov/projects/cryptographic-algorithm-validation-program, `186-3rsatestvectors.zip`

`tests/generators/convert_wycheproof_nist.ps1` rebuilds `tests/vectors/`; `tests/generators/go` makes `go.tsv`.
