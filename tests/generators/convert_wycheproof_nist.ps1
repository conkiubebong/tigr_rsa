# Turns the official RSA vectors into tests/vectors/*.tsv.
#   -Wycheproof: folder with the testvectors_v1 rsa_*.json files of github.com/C2SP/wycheproof
#   -Nist: folder with SigVer15_186-3.rsp and SigVerPSS_186-3.rsp of NIST CAVP 186-3rsatestvectors.zip
# Lines: key <DER> | keyne <n> <e> | v15 <hash> <msg> <sig> <0|1> <id> |
#        pss <hash> <saltlen> <msg> <sig> <0|1> <id>   (tab separated)
# Wycheproof "acceptable" cases (DigestInfo without NULL) are expected to be REJECTED.
param([Parameter(Mandatory)][string]$Wycheproof, [Parameter(Mandatory)][string]$Nist)
$ErrorActionPreference = 'Stop'
$out = Join-Path (Split-Path $PSScriptRoot -Parent) 'vectors'
New-Item -ItemType Directory -Force $out | Out-Null
$hashes = @{ 'SHA-256' = 'sha256'; 'SHA-384' = 'sha384'; 'SHA-512' = 'sha512' }

$lines = New-Object System.Collections.Generic.List[string]
$skipped = 0
foreach ($file in Get-ChildItem $Wycheproof -Filter 'rsa_*.json' | Sort-Object Name) {
    $j = Get-Content $file.FullName -Raw | ConvertFrom-Json
    $pss = $j.algorithm -like '*PSS*' -or $file.Name -like 'rsa_pss*'
    foreach ($g in $j.testGroups) {
        if (-not $hashes.ContainsKey($g.sha) -or ($pss -and ($g.mgf -ne 'MGF1' -or $g.mgfSha -ne $g.sha)) -or $g.keySize -lt 2048 -or $g.keySize -gt 4096) {
            $skipped += $g.tests.Count
            continue
        }
        $lines.Add("key`t$($g.publicKeyAsn)")
        foreach ($t in $g.tests) {
            $exp = if ($t.result -eq 'valid') { 1 } else { 0 }
            $id = "$($file.BaseName):$($t.tcId)"
            if ($pss) { $lines.Add("pss`t$($hashes[$g.sha])`t$($g.sLen)`t$($t.msg)`t$($t.sig)`t$exp`t$id") }
            else { $lines.Add("v15`t$($hashes[$g.sha])`t$($t.msg)`t$($t.sig)`t$exp`t$id") }
        }
    }
}
[IO.File]::WriteAllText("$out\wycheproof.tsv", ($lines -join "`n") + "`n")
Write-Host "wycheproof: skipped $skipped cases (SHA-1/224, truncated hashes, other MGF hash, key size)"

$lines = New-Object System.Collections.Generic.List[string]
foreach ($name in 'SigVer15_186-3.rsp', 'SigVerPSS_186-3.rsp') {
    $mod = 0; $v = @{}; $num = 0; $lastKey = ''
    foreach ($line in Get-Content (Join-Path $Nist $name)) {
        if ($line -match '^\[mod = (\d+)\]') { $mod = [int]$Matches[1]; continue }
        if ($line -notmatch '^(\w+) = (\S+)') { continue }
        $k = $Matches[1]; $v[$k] = $Matches[2]
        if ($k -ne 'Result') { continue }
        $hash = @{ SHA256 = 'sha256'; SHA384 = 'sha384'; SHA512 = 'sha512' }[$v['SHAAlg']]
        if ($mod -lt 2048 -or -not $hash) { continue }
        $num++
        # NIST prints numbers, so leading zeros may be missing: pad to whole bytes
        $n = $v['n']; if ($n.Length % 2) { $n = "0$n" }
        $e = $v['e']; if ($e.Length % 2) { $e = "0$e" }
        $v['S'] = $v['S'].PadLeft($n.Length, '0')
        $msg = $v['Msg']; if ($msg.Length % 2) { $msg = "0$msg" }
        $key = "keyne`t$n`t$e"
        if ($key -ne $lastKey) { $lines.Add($key); $lastKey = $key }
        $exp = if ($v['Result'] -eq 'P') { 1 } else { 0 }
        if ($name -like '*PSS*') {
            $salt = if ($v['SaltVal'] -eq '00') { 0 } else { $v['SaltVal'].Length / 2 }
            $lines.Add("pss`t$hash`t$salt`t$msg`t$($v['S'])`t$exp`tnist-pss:$num")
        } else {
            $lines.Add("v15`t$hash`t$msg`t$($v['S'])`t$exp`tnist-v15:$num")
        }
    }
}
[IO.File]::WriteAllText("$out\nist.tsv", ($lines -join "`n") + "`n")
