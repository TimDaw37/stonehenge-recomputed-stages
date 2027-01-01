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
    return $eng.MakeCombined($n, $bps, $es, [ref]$m, [ref]$e, [ref]$t)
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

$diffCode = @"
using System;
public class FreshDiff {
    public static string Span(double[] startP, double[] endP) {
        int N = startP.Length;
        double[] d = new double[2*N+1];
        for (int i=0;i<N;i++) { if (startP[i]<1e-12) continue; for (int j=0;j<N;j++) { if (endP[j]<1e-12) continue; d[(i-j)+N] += startP[i]*endP[j]; } }
        double c=0; int q025=-N, q50=-N, q975=-N;
        for (int k=-N;k<=N;k++) { c += d[k+N]; if(q025==-N && c>=0.025) q025=k; if(q50==-N && c>=0.5) q50=k; if(q975==-N && c>=0.975) q975=k; }
        return string.Format("med={0} yr (95%: {1} to {2} yr)", q50, q025, q975);
    }
}
"@
Add-Type -TypeDefinition $diffCode

# ============================================================================
# TEST 1: STONEHENGE DITCH -- ALL FRESH (Incl. 4 Ditch-Terminal Cattle/Deer Bones + All 7 UB + 2 BM Antlers!)
# ============================================================================
# Subtest 1A: All 13 primary ditch-base dates (4 ox/deer bones + 9 antlers) in ONE uniform ditch-digging/use phase (NO curation excuse!)
$shDitchAll13 = @('OxA-4833','OxA-4842','OxA-4834','OxA-4835','UB-3794','BM-1583','UB-3793','BM-1617','UB-3788','UB-3787','UB-3790','UB-3792','UB-3789') | ForEach-Object { GetRD $_ }
$resSH1A = $eng.RunSequencePhases("TEST 1A: Stonehenge Ditch ALL FRESH (4 Terminal Bones + 9 Antlers = 1 Phase)", (Make-PhaseList @(
    (Make-Phase "Ditch Primary All Fresh" $shDitchAll13)
)), $false, 40000, 180000)
Print-Model $resSH1A @('Ditch Primary All Fresh Start','Ditch Primary All Fresh First','Ditch Primary All Fresh Last','Ditch Primary All Fresh End','OxA-4833','OxA-4834','UB-3794','UB-3789')
Write-Host ("  => Implied Ditch Primary Duration (First -> Last) : " + [FreshDiff]::Span($resSH1A.Posteriors["Ditch Primary All Fresh First"], $resSH1A.Posteriors["Ditch Primary All Fresh Last"]))

# Subtest 1B: Two-Phase Ditch (Fresh Terminal Bones = Original Ditch Digging ~3200 BC -> Fresh Antlers = Later Scouring/Recut ~2970 BC!)
$shTerm4 = @('OxA-4833','OxA-4842','OxA-4834','OxA-4835') | ForEach-Object { GetRD $_ }
$shAnt9  = @('UB-3794','BM-1583','UB-3793','BM-1617','UB-3788','UB-3787','UB-3790','UB-3792','UB-3789') | ForEach-Object { GetRD $_ }
$resSH1B = $eng.RunSequencePhases("TEST 1B: Stonehenge 2-Phase Ditch (Fresh Bones = Dig 1 -> Fresh Antlers = Recut)", (Make-PhaseList @(
    (Make-Phase "Ditch Dig 1 (Fresh Bones)" $shTerm4),
    (Make-Phase "Ditch Recut (Fresh Antlers)" $shAnt9)
)), $false, 40000, 180000)
Print-Model $resSH1B @('Ditch Dig 1 (Fresh Bones) Start','Ditch Dig 1 (Fresh Bones) End','Ditch Recut (Fresh Antlers) Start','Ditch Recut (Fresh Antlers) End','UB-3794','UB-3789')

# Subtest 1C: All 7 Belfast Antlers ONLY -- Fresh episodic digging (no dropping UB-3794 or UB-3789!)
$shAnt7 = @('UB-3794','UB-3793','UB-3788','UB-3787','UB-3790','UB-3792','UB-3789') | ForEach-Object { GetRD $_ }
$resSH1C = $eng.RunSequencePhases("TEST 1C: Stonehenge 7 UB Antlers ALL FRESH (Episodic Digging Span)", (Make-PhaseList @(
    (Make-Phase "7 UB Antlers Fresh" $shAnt7)
)), $false, 40000, 180000)
Print-Model $resSH1C @('7 UB Antlers Fresh Start','7 UB Antlers Fresh First','7 UB Antlers Fresh Last','7 UB Antlers Fresh End','UB-3794','UB-3789')
Write-Host ("  => Implied 7-Antler Digging Span (First -> Last)  : " + [FreshDiff]::Span($resSH1C.Posteriors["7 UB Antlers Fresh First"], $resSH1C.Posteriors["7 UB Antlers Fresh Last"]))

# ============================================================================
# TEST 2: STONEHENGE FULL MONUMENT -- ZERO CURATION / ZERO RESIDUALITY ALLOWED!
# Every single date placed in its physical context as FRESH (NO TPQs!)
# - Stage 1a: Ditch Dig 1 (Fresh terminal bones) -> Stage 1b: Ditch Recut/Antlers + AH32/B007
# - Stage 2: Sarsen Circle (UB-3821) + Trilithon 53/54 (OxA-4840) + Stonehole E (OxA-4837, OxA-4838 BOTH fresh!)
# - Stage 3: Avenue + WA 2448 + Beaker + Q-Hole Slighting (OxA-4901)
# - Stage 4: Bluestone Circle 40c (OxA-4900 & OxA-4878 BOTH fresh!) + Horseshoe (OxA-4877)
# - Stage 5a: Z Holes (OxA-4836 fresh)
# - Stage 5b: Y Hole 30 (UB-3824, UB-3822, UB-3823 ALL THREE fresh -> pit open ~200 yr!)
# ============================================================================
$beakerOx = Comb "Beaker_Ox" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046')
$pit056   = Comb "AvenuePit056" @('OxA-20011','OxA-20350','SUERC-23205')

$resSHFresh = $eng.RunSequencePhases("TEST 2: Stonehenge FULL ZERO-CURATION (All Bones & Antlers Fresh, No TPQs)", (Make-PhaseList @(
    (Make-Phase "1a Ditch Bones Fresh" $shTerm4),
    (Make-Phase "1b Ditch Antlers Fresh" $shAnt7),
    (Make-Phase "2 Sarsens+E Fresh" @((GetRD 'UB-3821'), (GetRD 'OxA-4840'), (GetRD 'OxA-4837'), (GetRD 'OxA-4838'))),
    (Make-Phase "3 Ave+WA2448+Q-Slight" @((GetRD 'OxA-4839'), $beakerOx, (GetRD 'OxA-4884'), (GetRD 'OxA-4905'), $pit056, (GetRD 'OxA-4901'))),
    (Make-Phase "4 BS Circle+HS Fresh" @((GetRD 'OxA-4900'), (GetRD 'OxA-4878'), (GetRD 'OxA-4877'))),
    (Make-Phase "5a Z Holes Fresh" @((GetRD 'OxA-4836'))),
    (Make-Phase "5b Y Hole 30 Fresh" @((GetRD 'UB-3824'), (GetRD 'UB-3822'), (GetRD 'UB-3823')))
)), $false, 60000, 220000)
Print-Model $resSHFresh @('1a Ditch Bones Fresh Start','1a Ditch Bones Fresh End','1b Ditch Antlers Fresh Start','1b Ditch Antlers Fresh End','2 Sarsens+E Fresh Start','2 Sarsens+E Fresh End','3 Ave+WA2448+Q-Slight Start','3 Ave+WA2448+Q-Slight End','4 BS Circle+HS Fresh Start','4 BS Circle+HS Fresh End','5a Z Holes Fresh Start','5a Z Holes Fresh End','5b Y Hole 30 Fresh Start','5b Y Hole 30 Fresh End','OxA-4838','OxA-4900','OxA-4878','UB-3824','UB-3823')
Write-Host ("  => Implied Y Hole 30 Open Duration (First -> Last): " + [FreshDiff]::Span($resSHFresh.Posteriors["5b Y Hole 30 Fresh First"], $resSHFresh.Posteriors["5b Y Hole 30 Fresh Last"]))

# ============================================================================
# TEST 3: WOODHENGE DITCH FLOOR PILE -- ALL 5 ANTLERS FRESH (NO CURATION!)
# BM-677 removed from Test 3 (1 January 2027) so the fresh comparison uses the same ditch-floor antlers as the curated model.
# ============================================================================
$wdhDitchAll6 = @('GrM-21326','GrM-21325','GrM-21327','ETH-103636','ETH-103635') | ForEach-Object { GetRD $_ }
$resWDHFresh = $eng.RunSequencePhases("TEST 3: Woodhenge Ditch Pile ALL FRESH (5 Antlers on Floor, No Curation; BM-677 excluded)", (Make-PhaseList @(
    (Make-Phase "WDH Ditch Pile Fresh" $wdhDitchAll6)
)), $false, 40000, 180000)
Print-Model $resWDHFresh @('WDH Ditch Pile Fresh Start','WDH Ditch Pile Fresh First','WDH Ditch Pile Fresh Last','WDH Ditch Pile Fresh End','GrM-21326','GrM-21325','GrM-21327','ETH-103636','ETH-103635')
Write-Host ("  => Implied Woodhenge Ditch Floor Span (First->Last): " + [FreshDiff]::Span($resWDHFresh.Posteriors["WDH Ditch Pile Fresh First"], $resWDHFresh.Posteriors["WDH Ditch Pile Fresh Last"]))

# ============================================================================
# TEST 4: FUSSELL'S LODGE -- ALL BURIALS FRESH (NO CURATED ANCESTRAL FEMURS!)
# ============================================================================
$fslA2Rep = Comb "FSL_A2_Rep" @('GrA-23195','OxA-13185')
$fslDRep  = Comb "FSL_D_Rep" @('GrA-23183','OxA-12281')
$fslAllFresh = @((GetRD 'OxA-13174'), (GetRD 'GrA-28219'), (GetRD 'OxA-12278'), (GetRD 'OxA-12280'), (GetRD 'OxA-12277'), $fslA2Rep, $fslDRep, (GetRD 'GrA-28208'), (GetRD 'GrA-28174'), (GetRD 'OxA-13187'), (GetRD 'OxA-13329'), (GetRD 'OxA-14480'), (GetRD 'GrA-28290'), (GetRD 'OxA-14458'), (GetRD 'OxA-12279'), (GetRD 'GrA-28175'), (GetRD 'OxA-13186'))
$fslBarrow = @((GetRD 'OxA-13205'), (GetRD 'GrA-28199'), (GetRD 'GrA-28218'), (GetRD 'OxA-13173'), (GetRD 'OxA-13206'), (GetRD 'OxA-13326'))
$resFSLFresh = $eng.RunSequencePhases("TEST 4: Fussell's Lodge ALL FRESH (No Curated Femurs -> Barrow Build)", (Make-PhaseList @(
    (Make-Phase "FSL Mortuary Fresh" $fslAllFresh),
    (Make-Phase "FSL Barrow Build" $fslBarrow)
)), $true, 40000, 180000)
Print-Model $resFSLFresh @('FSL Mortuary Fresh Start','Transition FSL Mortuary Fresh -> FSL Barrow Build','FSL Barrow Build End','OxA-13174','GrA-28219','OxA-12278')
Write-Host ("  => Implied Mortuary Use Duration (Start -> Barrow) : " + [FreshDiff]::Span($resFSLFresh.Posteriors["FSL Mortuary Fresh Start"], $resFSLFresh.Posteriors["Transition FSL Mortuary Fresh -> FSL Barrow Build"]))
