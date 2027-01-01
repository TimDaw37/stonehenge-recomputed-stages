$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$dateMap = @{}
foreach ($r in $allDates) {
    if ($r.uncal_age_bp -match '^\d+(\.\d+)?$' -and $r.uncal_error -match '^\d+(\.\d+)?$') {
        $dateMap[$r.lab_code] = $r
    }
}

function Get-RD([string]$code) {
    $r = $dateMap[$code]
    if (-not $r) { throw "Missing lab code: $code" }
    return $eng.MakeDate($code, [double]$r.uncal_age_bp, [double]$r.uncal_error, $false)
}
function Get-Comb([string]$name, [string[]]$codes) {
    $bps = [double[]]@($codes | ForEach-Object { [double]$dateMap[$_].uncal_age_bp })
    $errs = [double[]]@($codes | ForEach-Object { [double]$dateMap[$_].uncal_error })
    $m = 0.0; $e = 0.0; $t = 0.0
    $rd = $eng.MakeCombined($name, $bps, $errs, [ref]$m, [ref]$e, [ref]$t)
    Write-Host ("  [R_Combine] {0,-26}: {1:F1}+/-{2:F1} BP (T'={3:F2}, n={4})" -f $name, $m, $e, $t, $codes.Count)
    return $rd
}
function Make-Phase([string]$name, [RDate[]]$dates, [RDate[]]$tpqs = @()) {
    $ph = New-Object PhaseSpec; $ph.Name = $name
    foreach ($d in $dates) { if ($d) { $ph.Dates.Add($d) } }
    foreach ($t in $tpqs) { if ($t) { $ph.TPQs.Add($t) } }
    return $ph
}
function Make-PhaseList([PhaseSpec[]]$arr) {
    $list = New-Object 'System.Collections.Generic.List[PhaseSpec]'
    foreach ($p in $arr) { $list.Add($p) }
    return $list
}
function Print-Model($res, [string[]]$keys = $null) {
    Write-Host "`n======================================================================"
    Write-Host "MODEL: $($res.ModelName)"
    Write-Host ("A_overall = {0:F1}% | Max 2-chain median diff = {1} yr" -f $res.AOverall, $res.MaxChainDiffYears)
    Write-Host "----------------------------------------------------------------------"
    $ks = if ($keys) { $keys } else { $res.Posteriors.Keys }
    foreach ($k in $ks) {
        if ($res.Posteriors.ContainsKey($k)) {
            $ag = if ($res.Agreement.ContainsKey($k)) { (" [A={0:F0}%]" -f $res.Agreement[$k]) } else { "" }
            Write-Host ("  {0,-34} : {1}{2}" -f $k, $eng.SummarizePosterior($res.Posteriors[$k], $true), $ag)
        }
    }
}

Write-Host "=== Replicate Combinations Across Landscape ==="
$gCursusPick = Get-Comb "GreaterCursus_SF17" @('OxA-17953','OxA-17954')
$lCursusRake = Get-Comb "LesserCursus_SF217" @('OxA-1405','OxA-22238')
$wdhA10 = Get-Comb "WDH_A10" @('ETH-104541','GrM-21409')
$wdhB11 = Get-Comb "WDH_B11" @('ETH-104543','GrM-21411')
$wdhC6  = Get-Comb "WDH_C6"  @('ETH-104544','GrM-21412')
$wdhC10 = Get-Comb "WDH_C10" @('ETH-104545','GrM-21413')
$wdhC15 = Get-Comb "WDH_C15" @('ETH-104546','GrM-21414')
$bshSF491 = Get-Comb "BSH_SF491_Ditch" @('OxA-20351','OxA-20357','SUERC-23207')
$combBeakerOx = Get-Comb "SH_BeakerBurial_Ox" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046')
$combPit056 = Get-Comb "SH_AvenuePit056" @('OxA-20011','OxA-20350','SUERC-23205')
$combBurial007 = Get-Comb "SH_Burial007" @('SUERC-30410','OxA-27086')

# 1. CURSUS & CUCKOO STONE
Write-Host "`n=== 1. Cursus & Cuckoo Stone (IntCal20) ==="
Write-Host ("  Greater Cursus SF17 (Sound)        : " + $eng.SummarizePosterior($gCursusPick.UnmodProb, $true))
Write-Host ("  Greater Cursus Embayment OxA-1403  : " + $eng.SummarizePosterior((Get-RD 'OxA-1403').UnmodProb, $true))
$resLCursus = $eng.RunSequencePhases("Lesser Cursus (Ph1 OxA-1404 -> Ph2 Rake)", (Make-PhaseList @(
    (Make-Phase "LC Phase 1" @((Get-RD 'OxA-1404'))),
    (Make-Phase "LC Phase 2" @($lCursusRake))
)), $true, 30000, 120000)
Print-Model $resLCursus @('OxA-1404','LesserCursus_SF217')

$resCuckoo = $eng.RunSequencePhases("Cuckoo Stone Pits (2 dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Cuckoo Stone" @((Get-RD 'OxA-18940'), (Get-RD 'SUERC-46473')))
)), $false, 30000, 120000)
Print-Model $resCuckoo @('Cuckoo Stone Start','Cuckoo Stone First','Cuckoo Stone Last','Cuckoo Stone End','OxA-18940','SUERC-46473')

# 2. WOODHENGE (Marshall et al. 2024 on IntCal20)
# Timber Circle (6 oak sapwood posts: A10, B10, B11, C6, C10, C15) -> Henge Bank & Ditch (curated older antlers + SUERC-32161 as TPQs; ETH-103635 dating ditch)
# BM-677 and BM-678 removed (1 January 2027): both are Not reliable for this claim for the Woodhenge ditch claim WDH-C08 in Wessex Neolithic Dates v4.3.
# BM-678 was the only date in the Primary Silt phase, so that phase is omitted.
$wdhPosts = @($wdhA10, (Get-RD 'ETH-104542'), $wdhB11, $wdhC6, $wdhC10, $wdhC15)
$wdhDitchTPQ = @((Get-RD 'GrM-21326'), (Get-RD 'GrM-21325'), (Get-RD 'GrM-21327'), (Get-RD 'ETH-103636'), (Get-RD 'SUERC-32161'))
$resWDH = $eng.RunSequencePhases("Woodhenge (Timber Rings A-C -> Henge Ditch & Silting, IntCal20)", (Make-PhaseList @(
    (Make-Phase "WDH Timber Rings" $wdhPosts),
    (Make-Phase "WDH C14 Cremation" @((Get-RD 'OxA-19047'))),
    (Make-Phase "WDH Henge Ditch" @((Get-RD 'ETH-103635')) $wdhDitchTPQ)
)), $false, 50000, 200000)
Print-Model $resWDH @('WDH Timber Rings Start','WDH Timber Rings End','OxA-19047','WDH Henge Ditch Start','WDH Henge Ditch End','ETH-103635')

# Also unitary timber felling estimate (Ditch-like model where all 6 sapwood posts precede felling boundary, constrained by C14 cremation TAQ!)
$wdhPostList = New-Object 'System.Collections.Generic.List[RDate]'
foreach ($p in $wdhPosts) { $wdhPostList.Add($p) }
$wdhC14TAQ = New-Object 'System.Collections.Generic.List[RDate]'
$wdhC14TAQ.Add((Get-RD 'OxA-19047'))
$resWDHUnitary = $eng.RunDitchModel("Woodhenge Timber Circle Unitary Construction (6 posts + C14 TAQ)", $wdhPostList, $wdhC14TAQ)
Print-Model $resWDHUnitary @('Start Antlers','Digging of Ditch')

# 3. DURRINGTON WALLS (IntCal20)
# 3a. MoD Post Alignments (Barclay et al. 2018)
$durModCodes = @('SUERC-50618','SUERC-50614','SUERC-50619','SUERC-36558','SUERC-50621','SUERC-50623','SUERC-50631','SUERC-50622','SUERC-50624')
$resDurMoD = $eng.RunSequencePhases("Durrington MoD Post Alignments (9 dates, Barclay 2018, IntCal20)", (Make-PhaseList @(
    (Make-Phase "MoD Posts" ($durModCodes | ForEach-Object { Get-RD $_ }))
)), $false, 30000, 150000)
Print-Model $resDurMoD @('MoD Posts Start','MoD Posts First','MoD Posts Last','MoD Posts End')

# 3b. Durrington Walls Settlement & SRP Core (35 tight Late Neolithic dates 4066-3908 BP; excl SUERC-30994 4210 & abraded femur OxA-14800 4101)
$durSrpCodes = @(
    'OxA-18943','SUERC-30991','SUERC-32170','OxA-14801','SUERC-32163','OxA-V-2232-42','SUERC-30992','OxA-V-2232-41',
    'OxA-18929','SUERC-34614','OxA-18944','OxA-18938','OxA-18907','OxA-18933','OxA-18906','OxA-18903',
    'OxA-18902','SUERC-32166','OxA-18904','OxA-18905','OxA-18909','OxA-18941','OxA-18930','OxA-14976',
    'OxA-18936','OxA-18908','SUERC-30987','OxA-18942','OxA-18679','OxA-18935','SUERC-30993',
    'OxA-18937','OxA-18932','OxA-18934','OxA-18931'
)
$resDurSrp = $eng.RunSequencePhases("Durrington Walls Settlement/SRP Core (35 dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "DUR Settlement" ($durSrpCodes | ForEach-Object { Get-RD $_ }))
)), $false, 40000, 180000)
Print-Model $resDurSrp @('DUR Settlement Start','DUR Settlement First','DUR Settlement Last','DUR Settlement End')

# 3c. Primary-published Durrington Henge Ditch + Southern Circle Ph2 + Settlement (excluding p3k14c-only dates!)
$durPubSettle = @('OxA-14801','OxA-V-2232-42','OxA-V-2232-41','SUERC-34614','OxA-14976') | ForEach-Object { Get-RD $_ }
$durHengeDitch = @('BM-400','BM-399','BM-398') | ForEach-Object { Get-RD $_ }
$durSouthCirc2 = @('BM-396','BM-395','BM-397','OxA-14976') | ForEach-Object { Get-RD $_ }
$resDurPub = $eng.RunSequencePhases("Durrington Primary-Published Core (5 settlement/SC dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "DUR Pub Core" $durPubSettle)
)), $false, 30000, 150000)
Print-Model $resDurPub @('DUR Pub Core Start','DUR Pub Core First','DUR Pub Core Last','DUR Pub Core End')

$resDurDitch = $eng.RunSequencePhases("Durrington Main Henge Ditch (BM-398/399/400, IntCal20)", (Make-PhaseList @(
    (Make-Phase "DUR Ditch" $durHengeDitch)
)), $false, 30000, 150000)
Print-Model $resDurDitch @('DUR Ditch Start','DUR Ditch First','DUR Ditch Last','DUR Ditch End')

$resDurEBA = $eng.RunSequencePhases("Durrington EBA Hearths & PH79 Skulls (4 dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "DUR EBA" (@('BM-286','BM-285','OxA-V-2232-43','OxA-V-2232-44') | ForEach-Object { Get-RD $_ }))
)), $false, 30000, 150000)
Print-Model $resDurEBA @('DUR EBA Start','DUR EBA First','DUR EBA Last','DUR EBA End')

# 4. BLUESTONEHENGE (Dismantling & Henge Ditch -- SUERC-26460 strictly TPQ!)
$resBSHDism = $eng.RunSequencePhases("Bluestonehenge Dismantling & Henge Ditch (SF491 comb + 3 dates; SUERC-26460 TPQ)", (Make-PhaseList @(
    (Make-Phase "BSH Dismantling" @($bshSF491, (Get-RD 'SUERC-32162'), (Get-RD 'OxA-21278'), (Get-RD 'SUERC-27051')) @((Get-RD 'SUERC-26460')))
)), $false, 40000, 180000)
Print-Model $resBSHDism @('BSH Dismantling Start','BSH Dismantling First','BSH Dismantling Last','BSH Dismantling End','BSH_SF491_Ditch','SUERC-32162','OxA-21278','SUERC-27051')

# 5. RE-RUN STONEHENGE M6 + DITCH + CREMATIONS + AVENUE FOR DIRECT CROSS-COMPARISON & JSON EXPORT
$ditchSound5 = New-Object 'System.Collections.Generic.List[RDate]'
@('UB-3787','UB-3788','UB-3790','UB-3792','UB-3793') | ForEach-Object { $ditchSound5.Add((Get-RD $_)) }
$ditchTAQ = New-Object 'System.Collections.Generic.List[RDate]'
@('OxA-5981','OxA-5982','SUERC-42882') | ForEach-Object { $ditchTAQ.Add((Get-RD $_)) }
$resSHDitch = $eng.RunDitchModel("Stonehenge Ditch (5 Sound UB)", $ditchSound5, $ditchTAQ)

$resSHM6 = $eng.RunSequencePhases("Stonehenge M6 (Strict Audit)", (Make-PhaseList @(
    (Make-Phase "Stage 1" @($ditchSound5)),
    (Make-Phase "Stage 2" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840')) @((Get-RD 'OxA-V-2232-51'))),
    (Make-Phase "Stage 3" @((Get-RD 'OxA-4839'), (Get-RD 'OxA-4838'), $combBeakerOx, (Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056) @((Get-RD 'OxA-4837'), (Get-RD 'OxA-4901'))),
    (Make-Phase "Stage 4" @((Get-RD 'OxA-4878'), (Get-RD 'OxA-4877')) @((Get-RD 'OxA-4900'))),
    (Make-Phase "Stage 5a" @((Get-RD 'OxA-4836'))),
    (Make-Phase "Stage 5b" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)), $false, 50000, 200000)

$resSHAve = $eng.RunSequencePhases("Stonehenge Avenue", (Make-PhaseList @(
    (Make-Phase "Avenue Construction" @((Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056)),
    (Make-Phase "Avenue Re-cut" @((Get-RD 'HAR-2013'), (Get-RD 'BM-1164')))
)), $false, 40000, 180000)

# ============================================================================
# 6. CROSS-MONUMENT ORDERING PROBABILITY MATRIX (IntCal20)
# ============================================================================
Write-Host "`n======================================================================"
Write-Host "CROSS-MONUMENT ORDERING PROBABILITIES (P(Event A older than Event B))"
Write-Host "======================================================================"
$durPit8A = (Get-RD 'SUERC-92470').UnmodProb
$pairs = @(
    @("Stonehenge Ditch (med 2969)", $resSHDitch.Posteriors["Digging of Ditch"], "Cuckoo Stone First", $resCuckoo.Posteriors["Cuckoo Stone First"]),
    @("Woodhenge Timber Unitary", $resWDHUnitary.Posteriors["Digging of Ditch"], "Stonehenge Stage 2 Start (M6)", $resSHM6.Posteriors["Stage 2 Start"]),
    @("Woodhenge Timber Unitary", $resWDHUnitary.Posteriors["Digging of Ditch"], "Stonehenge Sarsen Circle UB-3821", $resSHM6.Posteriors["UB-3821"]),
    @("Woodhenge Timber Unitary", $resWDHUnitary.Posteriors["Digging of Ditch"], "Durrington Settlement Start (SRP)", $resDurSrp.Posteriors["DUR Settlement Start"]),
    @("Durrington MoD Posts First", $resDurMoD.Posteriors["MoD Posts First"], "Woodhenge Timber Unitary", $resWDHUnitary.Posteriors["Digging of Ditch"]),
    @("Durrington Settlement Start (SRP)", $resDurSrp.Posteriors["DUR Settlement Start"], "Stonehenge Sarsen Circle UB-3821", $resSHM6.Posteriors["UB-3821"]),
    @("Stonehenge Sarsen Circle UB-3821", $resSHM6.Posteriors["UB-3821"], "Durrington Settlement End (SRP)", $resDurSrp.Posteriors["DUR Settlement End"]),
    @("Stonehenge Trilithon OxA-4840", $resSHM6.Posteriors["OxA-4840"], "Durrington Settlement End (SRP)", $resDurSrp.Posteriors["DUR Settlement End"]),
    @("Durrington Settlement End (SRP)", $resDurSrp.Posteriors["DUR Settlement End"], "Woodhenge Henge Ditch Start", $resWDH.Posteriors["WDH Henge Ditch Start"]),
    @("Durrington Settlement End (SRP)", $resDurSrp.Posteriors["DUR Settlement End"], "Bluestonehenge Dismantling Start", $resBSHDism.Posteriors["BSH Dismantling Start"]),
    @("Durrington Settlement End (SRP)", $resDurSrp.Posteriors["DUR Settlement End"], "Durrington Pit Circle 8A (SUERC-92470)", $durPit8A),
    @("Stonehenge Stage 2 End (M6)", $resSHM6.Posteriors["Stage 2 End"], "Bluestonehenge Dismantling Start", $resBSHDism.Posteriors["BSH Dismantling Start"]),
    @("Bluestonehenge Dismantling First", $resBSHDism.Posteriors["BSH Dismantling First"], "Stonehenge Avenue Start", $resSHAve.Posteriors["Avenue Construction Start"]),
    @("Bluestonehenge Dismantling End", $resBSHDism.Posteriors["BSH Dismantling End"], "Stonehenge Stage 4 Bluestones Start", $resSHM6.Posteriors["Stage 4 Start"]),
    @("Woodhenge Henge Ditch (ETH-103635)", $resWDH.Posteriors["ETH-103635"], "Bluestonehenge Dismantling First", $resBSHDism.Posteriors["BSH Dismantling First"]),
    @("Durrington Pit Circle 8A", $durPit8A, "Stonehenge Stage 4 Bluestones Start", $resSHM6.Posteriors["Stage 4 Start"]),
    @("Stonehenge Stage 5a Z Holes (OxA-4836)", $resSHM6.Posteriors["OxA-4836"], "Durrington EBA PH79 Skulls First", $resDurEBA.Posteriors["DUR EBA First"])
)
foreach ($pr in $pairs) {
    $prob = $eng.ProbOlder($pr[1], $pr[3]) * 100.0
    Write-Host ("  P({0,-38} > {1,-38}) = {2,5:F1}%" -f $pr[0], $pr[2], $prob)
}

# ============================================================================
# 7. EXPORT COMPACT 20-YEAR BINNED POSTERIOR & SPD JSON FOR INTERACTIVE VIZ!
# ============================================================================
function Bin-Curve([double[]]$arr, [int]$lo=1300, [int]$hi=3700, [int]$step=20) {
    $out = @()
    for ($y = $hi; $y -gt $lo; $y -= $step) {
        $s = 0.0
        for ($yr = $y; $yr -gt $y - $step; $yr--) {
            $idx = $yr - $eng.LoBC
            if ($idx -ge 0 -and $idx -lt $arr.Length) { $s += $arr[$idx] }
        }
        $out += [math]::Round($s, 5)
    }
    return $out
}

function Build-SPD([RDate[]]$dlist) {
    $arr = New-Object 'double[]' $eng.NYears
    foreach ($d in $dlist) {
        for ($i = 0; $i -lt $eng.NYears; $i++) { $arr[$i] += $d.UnmodProb[$i] }
    }
    return $arr
}

# Build clean deduplicated SPDs for the 4 main monuments!
$cremAll = @(
    (Get-RD 'OxA-26962'), (Get-RD 'OxA-26963'), (Get-RD 'OxA-26964'), (Get-RD 'OxA-26965'),
    (Get-Comb 'S227' @('OxA-26966','SUERC-42892')), (Get-RD 'OxA-27045'),
    (Get-Comb 'S255' @('OxA-27046','SUERC-42893')), (Get-RD 'OxA-27047'), (Get-RD 'OxA-27048'), (Get-RD 'OxA-27049'),
    (Get-Comb 'S307' @('OxA-27077','SUERC-42885')), (Get-RD 'OxA-27078'),
    (Get-Comb 'S334' @('OxA-27079','SUERC-42883')), (Get-Comb 'S357' @('OxA-27080','SUERC-42895')),
    (Get-RD 'OxA-27081'), (Get-RD 'OxA-27082'), (Get-Comb 'S390b' @('OxA-27083','OxA-27091')),
    (Get-RD 'OxA-27084'), (Get-RD 'OxA-27085'), (Get-RD 'OxA-27089'), (Get-RD 'SUERC-42886'),
    (Get-RD 'OxA-27090'), (Get-RD 'OxA-27092'), (Get-RD 'OxA-27093'), (Get-RD 'OxA-30294'),
    $combBurial007, (Get-RD 'OxA-18036'), (Get-RD 'SUERC-42882'), (Get-RD 'OxA-17957'),
    (Get-RD 'OxA-V-2232-46'), (Get-RD 'OxA-V-2232-47'), (Get-RD 'OxA-17958')
)
$shStructList = @(
    $ditchSound5[0], $ditchSound5[1], $ditchSound5[2], $ditchSound5[3], $ditchSound5[4],
    (Get-RD 'UB-3789'), (Get-RD 'UB-3794'),
    (Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'),
    (Get-RD 'OxA-4839'), (Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056,
    (Get-RD 'OxA-4901'), (Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'), (Get-RD 'OxA-4877'),
    (Get-RD 'HAR-2013'), (Get-RD 'BM-1164'), (Get-RD 'I-2384'),
    (Get-RD 'OxA-4836'), (Get-RD 'UB-3824'), (Get-RD 'UB-3822'), (Get-RD 'UB-3823'), (Get-RD 'I-2445')
)
$shAllList = $shStructList + $cremAll + @($combBeakerOx, (Get-RD 'OxA-V-2232-51'), (Get-RD 'OxA-V-2232-50'), (Get-RD 'SUERC-32164'), (Get-RD 'SUERC-32160'))
$durSpdList = ($durSrpCodes + $durModCodes + @('BM-400','BM-399','BM-398','BM-396','BM-395','BM-397','NPL-240','SUERC-92470','BM-286','BM-285','OxA-V-2232-43','OxA-V-2232-44')) | ForEach-Object { Get-RD $_ }
$wdhSpdList = $wdhPosts + @((Get-RD 'OxA-19047'), (Get-RD 'SUERC-32161'), (Get-RD 'GrM-21326'), (Get-RD 'GrM-21325'), (Get-RD 'GrM-21327'), (Get-RD 'ETH-103636'), (Get-RD 'ETH-103635'))
$bshSpdList = @($bshSF491, (Get-RD 'SUERC-32162'), (Get-RD 'OxA-21278'), (Get-RD 'SUERC-27051'), (Get-RD 'SUERC-26460'))

$vizObj = @{
    binStart = 3700
    binEnd = 1300
    binStep = 20
    spds = @{
        sh_struct = (Bin-Curve (Build-SPD $shStructList))
        sh_all    = (Bin-Curve (Build-SPD $shAllList))
        durrington = (Bin-Curve (Build-SPD $durSpdList))
        woodhenge  = (Bin-Curve (Build-SPD $wdhSpdList))
        bluestonehenge = (Bin-Curve (Build-SPD $bshSpdList))
    }
    keyPosteriors = @{
        sh_ditch = (Bin-Curve $resSHDitch.Posteriors["Digging of Ditch"])
        sh_s2_start = (Bin-Curve $resSHM6.Posteriors["Stage 2 Start"])
        sh_s2_end   = (Bin-Curve $resSHM6.Posteriors["Stage 2 End"])
        sh_s3_start = (Bin-Curve $resSHM6.Posteriors["Stage 3 Start"])
        sh_s3_end   = (Bin-Curve $resSHM6.Posteriors["Stage 3 End"])
        sh_s4_start = (Bin-Curve $resSHM6.Posteriors["Stage 4 Start"])
        sh_s4_end   = (Bin-Curve $resSHM6.Posteriors["Stage 4 End"])
        sh_z_hole   = (Bin-Curve $resSHM6.Posteriors["OxA-4836"])
        sh_y_hole   = (Bin-Curve $resSHM6.Posteriors["UB-3823"])
        wdh_timber  = (Bin-Curve $resWDHUnitary.Posteriors["Digging of Ditch"])
        wdh_ditch   = (Bin-Curve $resWDH.Posteriors["ETH-103635"])
        dur_start   = (Bin-Curve $resDurSrp.Posteriors["DUR Settlement Start"])
        dur_end     = (Bin-Curve $resDurSrp.Posteriors["DUR Settlement End"])
        bsh_dism    = (Bin-Curve $resBSHDism.Posteriors["BSH Dismantling First"])
    }
}
$vizObj | ConvertTo-Json -Depth 4 -Compress | Out-File "$scratch\viz_data.json" -Encoding UTF8
Write-Host "`nExported viz_data.json cleanly ($((Get-Item "$scratch\viz_data.json").Length) bytes)"
