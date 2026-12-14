# Architecture

- `rsa/__init__.tg`: key parsing, `sig^e mod n`, the two encodings.
- `rsa/bignum.tg`: modular arithmetic in Montgomery form, used here and by `tigr_p384`.

## rsa.bignum

Variable time, public data only.

| Name | Meaning |
|---|---|
| `BigMont(modulus)` | context for an odd modulus given as big-endian bytes |
| `add`, `sub`, `mul` | on `k`-limb numbers below the modulus; `mul` is `a*b/R mod n` |
| `to_mont`, `from_mont` | enter and leave Montgomery form |
| `pow(a, exponent)` | `a` in Montgomery form, exponent as big-endian bytes |
| `limbs_from_bytes_be`, `limbs_to_bytes_be` | byte conversion |
| `limbs_cmp`, `limbs_is_zero` | comparison |

Limbs have 30 bits so that a limb product plus carries fits a signed 64-bit `int`.
