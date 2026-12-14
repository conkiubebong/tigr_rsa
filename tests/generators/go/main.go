// Differential vectors from Go crypto/rsa: unusual modulus sizes (including
// bits % 8 == 1, where PSS drops a whole byte), e = 3 and 2^31-1, salt lengths.
// Usage: go run . > ../../vectors/go.tsv
package main

import (
	"crypto"
	"crypto/rand"
	"crypto/rsa"
	"crypto/sha256"
	"crypto/sha512"
	"crypto/x509"
	"fmt"
	"math/big"
)

// key returns a two-prime key of exactly `bits` bits with exponent e.
func key(bits int, e int64) *rsa.PrivateKey {
	for {
		p, _ := rand.Prime(rand.Reader, (bits+1)/2)
		q, _ := rand.Prime(rand.Reader, bits/2)
		n := new(big.Int).Mul(p, q)
		one := big.NewInt(1)
		phi := new(big.Int).Mul(new(big.Int).Sub(p, one), new(big.Int).Sub(q, one))
		d := new(big.Int).ModInverse(big.NewInt(e), phi)
		if n.BitLen() != bits || d == nil {
			continue
		}
		k := &rsa.PrivateKey{PublicKey: rsa.PublicKey{N: n, E: int(e)}, D: d, Primes: []*big.Int{p, q}}
		k.Precompute()
		return k
	}
}

func main() {
	for _, c := range []struct {
		bits int
		e    int64
	}{{2048, 3}, {2049, 65537}, {2055, 65537}, {2056, 17}, {3071, 65537}, {4095, 3}, {4096, 2147483647}} {
		k := key(c.bits, c.e)
		fmt.Printf("key\t%x\n", x509.MarshalPKCS1PublicKey(&k.PublicKey))
		for i, h := range []struct {
			name string
			id   crypto.Hash
		}{{"sha256", crypto.SHA256}, {"sha384", crypto.SHA384}, {"sha512", crypto.SHA512}} {
			msg := []byte(fmt.Sprintf("message %d %d", c.bits, i))
			var d []byte
			switch h.id {
			case crypto.SHA256:
				x := sha256.Sum256(msg)
				d = x[:]
			case crypto.SHA384:
				x := sha512.Sum384(msg)
				d = x[:]
			default:
				x := sha512.Sum512(msg)
				d = x[:]
			}
			id := fmt.Sprintf("go:%d:%s", c.bits, h.name)
			sig, err := rsa.SignPKCS1v15(rand.Reader, k, h.id, d)
			if err != nil {
				panic(err)
			}
			fmt.Printf("v15\t%s\t%x\t%x\t1\t%s\n", h.name, msg, sig, id)
			maxSalt := (c.bits-1+7)/8 - len(d) - 2
			for _, salt := range []int{len(d), 0, maxSalt} {
				opt := &rsa.PSSOptions{SaltLength: salt, Hash: h.id}
				if salt == 0 {
					// Go treats 0 as "automatic": sign the zero-salt case by hand.
					continue
				}
				s, err := rsa.SignPSS(rand.Reader, k, h.id, d, opt)
				if err != nil {
					panic(err)
				}
				fmt.Printf("pss\t%s\t%d\t%x\t%x\t1\t%s:s%d\n", h.name, salt, msg, s, id, salt)
				fmt.Printf("pss\t%s\t%d\t%x\t%x\t0\t%s:wrongsalt%d\n", h.name, salt-1, msg, s, id, salt)
			}
		}
	}
}
