# ============================================
# FRESHROUTE - TEST SUITE (PowerShell)
# ============================================
$env:PGPASSWORD = "admin123"
$PASS = 0; $FAIL = 0; $START = Get-Date

function Test-Result($label, $cond) {
    if ($cond) { Write-Host "  [PASS] $label" -ForegroundColor Green; $script:PASS++ }
    else { Write-Host "  [FAIL] $label" -ForegroundColor Red; $script:FAIL++ }
}

function Get-Count($hostname, $db, $query) {
    $r = docker exec -e PGPASSWORD=admin123 $hostname psql -U admin -d $db -tA -c $query 2>&1
    return $r.Trim()
}

# ═══════════════════════════════════════════
Write-Host "+------------------------------------------+" -ForegroundColor Cyan
Write-Host "|      FRESHROUTE - TEST SUITE             |" -ForegroundColor Cyan
Write-Host "+------------------------------------------+" -ForegroundColor Cyan
Write-Host ""

# ─── 1. INFRASTRUCTURE ─────────────────────
Write-Host "`n--- Test 1: Infrastructure ---" -ForegroundColor Yellow
foreach ($node in @("postgres-pusat","postgres-jawa","postgres-sumatera","postgres-kalimantan","postgres-sulawesi","postgres-papua")) {
    $ok = docker exec $node pg_isready -U admin 2>$null
    Test-Result "$node sehat" ($LASTEXITCODE -eq 0)
}
$ok = docker exec redis-cache redis-cli PING 2>$null
Test-Result "redis-cache merespon" ($ok -match "PONG")

# ─── 2. PUSAT DATA ────────────────────────
Write-Host "`n--- Test 2: Pusat Data ---" -ForegroundColor Yellow
Test-Result "15 komoditas" ((Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM komoditas;") -eq "15")
Test-Result "5 wilayah" ((Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM wilayah;") -eq "5")
Test-Result "harga patokan > 0" (([int](Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM harga_patokan;")) -gt 0)
Test-Result "stok_replika terisi" (([int](Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM stok_replika;")) -gt 0)

# ─── 3. WILAYAH DATA ──────────────────────
Write-Host "`n--- Test 3: Data Wilayah ---" -ForegroundColor Yellow
$expectedPetani = @{ "jawa"=5; "sumatera"=5; "kalimantan"=4; "sulawesi"=4; "papua"=4 }
$wilayahNama = @{ "jawa"="Jawa"; "sumatera"="Sumatera"; "kalimantan"="Kalimantan"; "sulawesi"="Sulawesi"; "papua"="Papua" }
foreach ($w in $expectedPetani.Keys) {
    $n = $wilayahNama[$w]
    $c = Get-Count "postgres-$w" "freshroute_$w" "SELECT COUNT(*) FROM petani;"
    Test-Result "$n petani >= $($expectedPetani[$w])" (([int]$c) -ge $expectedPetani[$w])
    $s = Get-Count "postgres-$w" "freshroute_$w" "SELECT COUNT(*) FROM stok;"
    Test-Result "$n stok terisi" (([int]$s) -gt 0)
}

# ─── 4. ISOLASI DATA ──────────────────────
Write-Host "`n--- Test 4: Isolasi Data ---" -ForegroundColor Yellow
$ada = Get-Count postgres-sumatera freshroute_sumatera "SELECT COUNT(*) FROM petani WHERE id_petani='JWA001';"
Test-Result "Data Jawa tidak terlihat dari Sumatera" ($ada -eq "0")
$ada2 = Get-Count postgres-kalimantan freshroute_kalimantan "SELECT COUNT(*) FROM petani WHERE id_petani='SMT001';"
Test-Result "Data Sumatera tidak terlihat dari Kalimantan" ($ada2 -eq "0")

# ─── 5. FDW ──────────────────────────────
Write-Host "`n--- Test 5: FDW ---" -ForegroundColor Yellow
$stok = Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM stok_all_wilayah;"
Test-Result "stok_all_wilayah > 0" (([int]$stok) -gt 0)
$petani = Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM petani_all_wilayah;"
Test-Result "petani_all_wilayah terisi" (([int]$petani) -gt 0)
$panen = Get-Count postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM panen_all_wilayah;"
Test-Result "panen_all_wilayah terisi" (([int]$panen) -gt 0)
$wil = docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(DISTINCT asal_wilayah) FROM stok_all_wilayah;" 2>&1
Test-Result "Query lintas 5 wilayah" (($wil.Trim()) -eq "5")

# ─── 6. UNIQUE CONSTRAINT ─────────────────
Write-Host "`n--- Test 6: Constraints ---" -ForegroundColor Yellow
$ok = $true
foreach ($w in $expectedPetani.Keys) {
    $dup = docker exec "postgres-$w" psql -U admin -d "freshroute_$w" -tA -c "SELECT COUNT(*) FROM (SELECT komoditas_id FROM stok GROUP BY komoditas_id HAVING COUNT(*)>1) x;" 2>&1
    if ($dup.Trim() -ne "0") { $ok = $false }
}
Test-Result "Tidak ada duplikasi stok per wilayah" $ok

# ═══════════════════════════════════════════
$END = Get-Date
$DURATION = [math]::Round(($END - $START).TotalSeconds, 1)
Write-Host "`n+-----------------------------------------+" -ForegroundColor Cyan
Write-Host " HASIL: $PASS PASS, $FAIL FAIL (${DURATION}s)" -ForegroundColor $(if ($FAIL -eq 0) { "Green" } else { "Red" })
Write-Host "+-----------------------------------------+" -ForegroundColor Cyan
if ($FAIL -eq 0) { exit 0 } else { exit 1 }
