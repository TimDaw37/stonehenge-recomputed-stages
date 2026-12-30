$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$dm = @{}
foreach ($r in $allDates) { if ($r.uncal_age_bp -match '^\d+(\.\d+)?$' -and $r.uncal_error -match '^\d+(\.\d+)?$') { $dm[$r.lab_code] = $r } }

function GetRD([string]$c) { $r = $dm[$c]; if (-not $r) { throw "Missing $c" }; return $eng.MakeDate($c, [double]$r.uncal_age_bp, [double]$r.uncal_error) }
function Comb([string]$n, [string[]]$cs) {
    $bps = [double[]]@($cs | ForEach-Object { [double]$dm[$_].uncal_age_bp })
    $es  = [double[]]@($cs | ForEach-Object { [double]$dm[$_].uncal_error })
    $m=0.0; $e=0.0; $t=0.0
    $rd = $eng.MakeCombined($n, $bps, $es, [ref]$m, [ref]$e, [ref]$t)
    Write-Host ("  [R_Combine] {0,-24}: {1:F1}+/-{2:F1} BP (T'={3:F2}, n={4})" -f $n, $m, $e, $t, $cs.Count)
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

Write-Host "=== Replicate Combinations ==="
$mtpPick37 = Comb "MTP_Henge_CII_L8" @('OxA-35737','UBA-34291','SUERC-72733','ETH-86493')
$mtpPick39 = Comb "MTP_Henge_CXXIX" @('OxA-35739','UBA-34292','ETH-86494')
$mtpPick38 = Comb "MTP_Henge_DTN" @('OxA-35738','ETH-86492')
$mtpPal294 = Comb "MTP_Pal_CXXI" @('UBA-34294','ETH-86489')
$aveGray136 = Comb "AVE_Gray136" @('OxA-12555','OxA-12556')
$fslA2Rep  = Comb "FSL_A2_Rep" @('GrA-23195','OxA-13185')
$fslDRep   = Comb "FSL_D_Rep" @('GrA-23183','OxA-12281')
$hmbInfRep = Comb "HMB_Inf_Rep" @('OxA-7768','OxA-7769')
$hmbSkelRep = Comb "HMB_Skel_Rep" @('OxA-7773','OxA-7774')
$hmbBos1   = Comb "HMB_Bos1_Rep" @('OxA-7015','OxA-7016')
$hmbBos2   = Comb "HMB_Bos2_Rep" @('OxA-7022','OxA-7023')

# 1. MOUNT PLEASANT CLEAN (Pre-bank OLS TPQs separated; primary AMS antlers only; Layer 5 Beaker burning)
$mtpHengePicks = @((GetRD 'SUERC-73732'), (GetRD 'SUERC-72738'), $mtpPick37, $mtpPick39, $mtpPick38)
$mtpOLSTPQs    = @((GetRD 'OxA-35703'), (GetRD 'UBA-34511'), (GetRD 'ETH-86490'))
$mtpPalPicks   = @((GetRD 'SUERC-72739'), (GetRD 'SUERC-72734'), (GetRD 'UBA-34293'), (GetRD 'OxA-35741'), $mtpPal294)
$mtpS4Picks    = @((GetRD 'SUERC-72730'), (GetRD 'SUERC-72731'), (GetRD 'OxA-35735'), (GetRD 'ETH-86487'), (GetRD 'OxA-35736'))
$mtpLayer5     = @((GetRD 'ETH-92535'), (GetRD 'ETH-92536'), (GetRD 'ETH-92537'))

$resMTPClean = $eng.RunSequencePhases("Mount Pleasant Clean Audited (OLS TPQ -> Henge -> Palisade -> Site IV -> L5 Beaker)", (Make-PhaseList @(
    (Make-Phase "MTP Henge Ditch" $mtpHengePicks $mtpOLSTPQs),
    (Make-Phase "MTP Palisade" $mtpPalPicks),
    (Make-Phase "MTP Site IV Ditch" $mtpS4Picks),
    (Make-Phase "MTP Layer 5 Beaker" $mtpLayer5)
)), $false, 50000, 200000)
Print-Model $resMTPClean @('MTP Henge Ditch Start','MTP Henge Ditch End','MTP Palisade Start','MTP Palisade End','MTP Site IV Ditch Start','MTP Site IV Ditch End','MTP Layer 5 Beaker Start','MTP Layer 5 Beaker End')

# 2. AVEBURY HENGE DITCH CLEAN (OLS under bank as TPQs; 2 primary shed red deer antler picks!)
$resAVEClean = $eng.RunSequencePhases("Avebury Henge Ditch Clean (OLS TPQs + 2 primary antler picks)", (Make-PhaseList @(
    (Make-Phase "Avebury Ditch" @($aveGray136, (GetRD 'OxA-12557')) @((GetRD 'HAR-10325'), (GetRD 'HAR-10063'), (GetRD 'HAR-10500'), (GetRD 'HAR-10326')))
)), $false, 40000, 160000)
Print-Model $resAVEClean @('Avebury Ditch Start','Avebury Ditch First','Avebury Ditch Last','Avebury Ditch End','AVE_Gray136','OxA-12557')

# 3. FUSSELL'S LODGE MODEL 3 CLEAN (3 older curated ancestral femurs OxA-13174/GrA-28219/OxA-12278 as TPQs!)
$fslCurated = @((GetRD 'OxA-13174'), (GetRD 'GrA-28219'), (GetRD 'OxA-12278'))
$fslMortClean = @((GetRD 'OxA-12280'), (GetRD 'OxA-12277'), $fslA2Rep, $fslDRep, (GetRD 'GrA-28208'), (GetRD 'GrA-28174'), (GetRD 'OxA-13187'), (GetRD 'OxA-13329'), (GetRD 'OxA-14480'), (GetRD 'GrA-28290'), (GetRD 'OxA-14458'), (GetRD 'OxA-12279'), (GetRD 'GrA-28175'), (GetRD 'OxA-13186'))
$fslBarrow = @((GetRD 'OxA-13205'), (GetRD 'GrA-28199'), (GetRD 'GrA-28218'), (GetRD 'OxA-13173'), (GetRD 'OxA-13206'), (GetRD 'OxA-13326'))
$resFSLClean = $eng.RunSequencePhases("Fussell's Lodge Model 3 Clean (3 ancestral femurs TPQ -> Mortuary -> Barrow)", (Make-PhaseList @(
    (Make-Phase "FSL Mortuary" $fslMortClean $fslCurated),
    (Make-Phase "FSL Barrow Build" $fslBarrow)
)), $true, 40000, 180000)
Print-Model $resFSLClean @('FSL Mortuary Start','Transition FSL Mortuary -> FSL Barrow Build','FSL Barrow Build End')

# 4. HAMBLEDON HILL MAIN ENCLOSURE CLEAN (Primary articulated bones & short-lived silt samples only; excl late HAR-1882/2377/2375)
$hmbPrimary = @(
    $hmbBos2, (GetRD 'OxA-7099'), (GetRD 'OxA-7775'), (GetRD 'OxA-7771'), (GetRD 'OxA-8906'),
    $hmbInfRep, (GetRD 'OxA-8855'), (GetRD 'OxA-8853'), $hmbSkelRep, $hmbBos1,
    (GetRD 'OxA-7028'), (GetRD 'OxA-7772'), (GetRD 'OxA-7767'), (GetRD 'OxA-7766'), (GetRD 'OxA-7765'),
    (GetRD 'OxA-7824'), (GetRD 'OxA-7027')
)
$resHMBClean = $eng.RunSequencePhases("Hambledon Hill Main Enclosure Clean (17 primary articulated/short-lived)", (Make-PhaseList @(
    (Make-Phase "HMB Main Primary" $hmbPrimary)
)), $false, 40000, 160000)
Print-Model $resHMBClean @('HMB Main Primary Start','HMB Main Primary First','HMB Main Primary Last','HMB Main Primary End')

# 5. UPDATED MEGA-HENGE SYNCHRONIZATION MATRIX (IntCal20!)
Write-Host "`n======================================================================"
Write-Host "CLEAN MEGA-HENGE & PALISADE SYNCHRONIZATION PROBABILITIES (IntCal20)"
Write-Host "======================================================================"
$shSarsen = (GetRD 'UB-3821').UnmodProb
$pairs = @(
    @("Mount Pleasant Henge End (build)", $resMTPClean.Posteriors["MTP Henge Ditch End"], "Stonehenge Sarsen Circle UB-3821", $shSarsen),
    @("Mount Pleasant Henge Start", $resMTPClean.Posteriors["MTP Henge Ditch Start"], "Avebury Ditch First", $resAVEClean.Posteriors["Avebury Ditch First"]),
    @("Avebury Ditch First", $resAVEClean.Posteriors["Avebury Ditch First"], "Stonehenge Sarsen Circle UB-3821", $shSarsen),
    @("Mount Pleasant Palisade End", $resMTPClean.Posteriors["MTP Palisade End"], "Stonehenge Sarsen Circle UB-3821", $shSarsen),
    @("Stonehenge Sarsen Circle UB-3821", $shSarsen, "Mount Pleasant Site IV End", $resMTPClean.Posteriors["MTP Site IV Ditch End"]),
    @("Mount Pleasant Layer 5 Beaker First", $resMTPClean.Posteriors["MTP Layer 5 Beaker First"], "Bluestonehenge SF491", (Comb "BSH_SF491_ref" @('OxA-20351','OxA-20357','SUERC-23207')).UnmodProb),
    @("Fussell's Lodge Mortuary Start", $resFSLClean.Posteriors["FSL Mortuary Start"], "Hambledon Hill Main Start", $resHMBClean.Posteriors["HMB Main Primary Start"])
)
foreach ($pr in $pairs) {
    $p = $eng.ProbOlder($pr[1], $pr[3]) * 100.0
    Write-Host ("  P({0,-38} > {1,-38}) = {2,5:F1}%" -f $pr[0], $pr[2], $p)
}
