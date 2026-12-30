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

$diffCode = @"
using System;
public class WxDiff {
    public static string Diff(double[] a, double[] b) {
        int N = a.Length;
        double[] d = new double[2*N+1];
        for (int i=0;i<N;i++) { if (a[i]<1e-12) continue; for (int j=0;j<N;j++) { if (b[j]<1e-12) continue; d[(i-j)+N] += a[i]*b[j]; } }
        double c=0, pPos=0; int q025=-N, q50=-N, q975=-N;
        for (int k=-N;k<=N;k++) {
            double p = d[k+N]; if (k>0) pPos += p; c += p;
            if(q025==-N && c>=0.025) q025=k; if(q50==-N && c>=0.5) q50=k; if(q975==-N && c>=0.975) q975=k;
        }
        return string.Format("med={0:+0;-0;0} yr (95%: {1:+0;-0;0} to {2:+0;-0;0} yr) | P(>0)={3:F1}%", q50, q025, q975, pPos*100);
    }
    // Convolve posterior p(t) with exponential curation offset C ~ Exp(1/tau) so digging time D = t - C (younger = smaller BC!)
    public static double[] ApplyCurationExp(double[] p, double tau) {
        int N = p.Length;
        double[] outP = new double[N];
        double norm = 0;
        for (int c = 0; c < 1500; c++) norm += Math.Exp(-c / tau);
        for (int i = 0; i < N; i++) {
            if (p[i] < 1e-12) continue;
            for (int c = 0; c <= i && c < 1500; c++) {
                outP[i - c] += p[i] * Math.Exp(-c / tau) / norm;
            }
        }
        double s = 0; for (int i=0;i<N;i++) s += outP[i];
        if (s > 0) for (int i=0;i<N;i++) outP[i] /= s;
        return outP;
    }
}
"@
Add-Type -TypeDefinition $diffCode

# ============================================================================
# CONUNDRUM 1: FLAGSTONES vs STONEHENGE STAGE 1 (IntCal20)
# ============================================================================
Write-Host "=== CONUNDRUM 1: FLAGSTONES vs STONEHENGE STAGE 1 ==="
$flgSF829 = Comb "FLG_SF829_Antler" @('ETH-95253','GrM-17498')
$flgCrem259 = Comb "FLG_Crem259" @('ETH-102658.1.1','ETH-102658.1.2','GrM-19836')
$flgSkel6 = Comb "FLG_Skel6" @('ETH-95258','GrM-17502')

# Flagstones Pre-enclosure Pit 00221 -> Enclosure Ditch Antlers (4 Sound unique + OxA-2322; excl HAR-8578) -> Funerary (excl OxA-2321, GrM-17311, conflicting ETH-95257)
$flgAntlers = @($flgSF829, (GetRD 'GrM-17499'), (GetRD 'ETH-95254'), (GetRD 'GrM-17500'), (GetRD 'OxA-2322'))
$flgFunerary = @((GetRD 'ETH-95255'), (GetRD 'HAR-9158'), (GetRD 'GrM-17312'), (GetRD 'ETH-95256'), $flgCrem259, $flgSkel6)

$resFLG = $eng.RunSequencePhases("Flagstones Audited (Pre-Pit -> Enclosure Ditch -> Funerary, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Pre-Pit 00221" @((GetRD 'OxA-25084'), (GetRD 'SUERC-35950')) @((GetRD 'HAR-9161'))),
    (Make-Phase "FLG Ditch Build" $flgAntlers),
    (Make-Phase "FLG Funerary" $flgFunerary)
)), $false, 40000, 180000)
Print-Model $resFLG @('Pre-Pit 00221 Start','Pre-Pit 00221 End','FLG Ditch Build Start','FLG Ditch Build End','FLG Funerary Start','FLG Funerary End','GrM-17500','ETH-95255','FLG_Skel6')

# Also unitary Flagstones ditch build (ditch antlers bounded by infant burial ETH-95255 TAQ)
$flgAntList = New-Object 'System.Collections.Generic.List[RDate]'
foreach ($a in $flgAntlers) { $flgAntList.Add($a) }
$flgTaqList = New-Object 'System.Collections.Generic.List[RDate]'
$flgTaqList.Add((GetRD 'ETH-95255'))
$resFLGBuild = $eng.RunDitchModel("Flagstones Ditch Unitary Build (5 antlers + ETH-95255 TAQ)", $flgAntList, $flgTaqList)
Print-Model $resFLGBuild @('Start Antlers','Digging of Ditch','GrM-17500')

# Compare to Stonehenge Ditch (5 Sound UB) & Curated Ditch-Terminal Bones
$shDitch5 = New-Object 'System.Collections.Generic.List[RDate]'
@('UB-3787','UB-3788','UB-3790','UB-3792','UB-3793') | ForEach-Object { $shDitch5.Add((GetRD $_)) }
$shTaq = New-Object 'System.Collections.Generic.List[RDate]'
@('OxA-5981','OxA-5982','SUERC-42882') | ForEach-Object { $shTaq.Add((GetRD $_)) }
$resSHDitch = $eng.RunDitchModel("Stonehenge Ditch (5 Sound UB)", $shDitch5, $shTaq)
$resSHStruct = $eng.RunSequencePhases("Stonehenge Curated Bones", (Make-PhaseList @((Make-Phase "Curated" @((GetRD 'OxA-4833'),(GetRD 'OxA-4834'),(GetRD 'OxA-4835'),(GetRD 'OxA-4842'))))), $false, 25000, 100000)

Write-Host "`n--- Flagstones vs Stonehenge Stage 1 Gaps (IntCal20) ---"
Write-Host ("  Flagstones Build minus Stonehenge Ditch      : " + [WxDiff]::Diff($resFLGBuild.Posteriors["Digging of Ditch"], $resSHDitch.Posteriors["Digging of Ditch"]))
Write-Host ("  Flagstones Funerary End minus SH Ditch       : " + [WxDiff]::Diff($resFLG.Posteriors["FLG Funerary End"], $resSHDitch.Posteriors["Digging of Ditch"]))
Write-Host ("  Flagstones Build minus SH Curated Bones First: " + [WxDiff]::Diff($resFLGBuild.Posteriors["Digging of Ditch"], $resSHStruct.Posteriors["Curated First"]))
Write-Host ("  Flagstones Build minus SH Oldest Crem (27045): " + [WxDiff]::Diff($resFLGBuild.Posteriors["Digging of Ditch"], (GetRD 'OxA-27045').UnmodProb))

# ============================================================================
# CONUNDRUM 2: STONEHENGE Z & Y HOLES ANTLER CURATION TEST
# ============================================================================
Write-Host "`n=== CONUNDRUM 2: STONEHENGE Z & Y HOLES ANTLER CURATION SENSITIVITY ==="
$zAnt = (GetRD 'OxA-4836').UnmodProb
$yYoung = (GetRD 'UB-3823').UnmodProb
$yOld = (GetRD 'UB-3824').UnmodProb
Write-Host ("  Observed Y Hole 30 curation span (UB-3824 - UB-3823) : " + [WxDiff]::Diff($yOld, $yYoung))
Write-Host ("  Observed Woodhenge ditch curation (GrM-21326 - ETH-103635): " + [WxDiff]::Diff((GetRD 'GrM-21326').UnmodProb, (GetRD 'ETH-103635').UnmodProb))
foreach ($tau in @(0, 50, 100, 150, 200)) {
    $zDig = if ($tau -eq 0) { $zAnt } else { [WxDiff]::ApplyCurationExp($zAnt, [double]$tau) }
    # Compute probability |Z_dig - Y_dig| <= 50 yr and P(Z_dig > Y_dig)
    $diffStr = [WxDiff]::Diff($zDig, $yYoung)
    # Also compute exact P(|Z - Y| <= 50 yr)
    $N = $zDig.Length; $pNear = 0.0
    for ($i=0; $i -lt $N; $i++) {
        if ($zDig[$i] -lt 1e-12) { continue }
        $jLo = [math]::Max(0, $i - 50); $jHi = [math]::Min($N - 1, $i + 50)
        for ($j=$jLo; $j -le $jHi; $j++) { $pNear += $zDig[$i] * $yYoung[$j] }
    }
    Write-Host ("  Curation mean tau={0,3} yr -> Z Dig: {1} | Z-Y: {2} | P(|Z-Y|<=50yr)={3:F1}%" -f $tau, $eng.SummarizePosterior($zDig, $true), $diffStr, ($pNear*100))
}

# ============================================================================
# CONUNDRUM 3: WESSEX BELL BEAKER ARRIVAL vs STONEHENGE STAGES 2-3
# ============================================================================
Write-Host "`n=== CONUNDRUM 3: WESSEX BELL BEAKER ARRIVAL & FISSION HORIZON ==="
$aaComb = Comb "AmesburyArcher_3dates" @('OxA-13541','OxA-13540','OxA-13623')
$shBeaker = Comb "StonehengeArcher_Ox4" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046')

# Early Wessex Beaker Burials (individual dated people: Amesbury Archer, Companion, Boscombe Bowmen primary 5, Stonehenge Archer, Chilbolton early OxA-V-2271-35, Stockbridge Down, Boscombe Barrow NZA-32788, Netheravon 2, Roundway G8)
$beakerEarly = @(
    $aaComb, (GetRD 'OxA-13562'),
    (GetRD 'OxA-13542'), (GetRD 'OxA-13598'), (GetRD 'OxA-13624'), (GetRD 'OxA-13681'), (GetRD 'OxA-13543'),
    $shBeaker, (GetRD 'OxA-V-2271-35'), (GetRD 'SUERC-26185'), (GetRD 'NZA-32788'),
    (GetRD 'OxA-V-2228-43'), (GetRD 'OxA-V-2228-44'), (GetRD 'OxA-V-2228-40'), (GetRD 'OxA-1073'), (GetRD 'OxA-1072')
)
$resBeaker = $eng.RunSequencePhases("Wessex Bell Beaker Burials (16 individuals, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Wessex Beakers" $beakerEarly)
)), $false, 40000, 180000)
Print-Model $resBeaker @('Wessex Beakers Start','Wessex Beakers First','Wessex Beakers Last','Wessex Beakers End','AmesburyArcher_3dates','OxA-13562','OxA-13542','StonehengeArcher_Ox4')

# Boscombe Bowmen internal primary vs later EBA
$resBB = $eng.RunSequencePhases("Boscombe Bowmen Grave 25000 (Primary Beaker -> Later EBA)", (Make-PhaseList @(
    (Make-Phase "BB Primary" @((GetRD 'OxA-13542'), (GetRD 'OxA-13598'), (GetRD 'OxA-13624'), (GetRD 'OxA-13681'), (GetRD 'OxA-13543'))),
    (Make-Phase "BB Later EBA" @((GetRD 'OxA-13599'), (GetRD 'OxA-13972')))
)), $false, 30000, 140000)
Print-Model $resBB @('BB Primary Start','BB Primary End','OxA-13542','OxA-13598','OxA-13624','BB Later EBA Start','BB Later EBA End')

Write-Host "`n--- Wessex Beaker Arrival vs Stonehenge & Landscape (IntCal20) ---"
Write-Host ("  Stonehenge Sarsen Circle (UB-3821) minus Beaker Start : " + [WxDiff]::Diff((GetRD 'UB-3821').UnmodProb, $resBeaker.Posteriors["Wessex Beakers Start"]))
Write-Host ("  Stonehenge Trilithon (OxA-4840) minus Beaker Start    : " + [WxDiff]::Diff((GetRD 'OxA-4840').UnmodProb, $resBeaker.Posteriors["Wessex Beakers Start"]))
Write-Host ("  Beaker Start minus Amesbury Archer (comb)             : " + [WxDiff]::Diff($resBeaker.Posteriors["Wessex Beakers Start"], $aaComb.UnmodProb))
Write-Host ("  Beaker Start minus Bluestonehenge SF491               : " + [WxDiff]::Diff($resBeaker.Posteriors["Wessex Beakers Start"], (Comb "BSH_SF491" @('OxA-20351','OxA-20357','SUERC-23207')).UnmodProb))
Write-Host ("  Amesbury Archer (comb) minus Stonehenge Archer (Ox4)  : " + [WxDiff]::Diff($aaComb.UnmodProb, $shBeaker.UnmodProb))
Write-Host ("  Amesbury Archer (comb) minus Companion (OxA-13562)    : " + [WxDiff]::Diff($aaComb.UnmodProb, (GetRD 'OxA-13562').UnmodProb))

# ============================================================================
# CONUNDRUM 4: SILBURY HILL MODEL BATTLE (Marshall 2013 Model B vs Model A)
# ============================================================================
Write-Host "`n=== CONUNDRUM 4: SILBURY HILL MODELS (IntCal20) ==="
$silAnt4904 = Comb "SIL_4904_Antler" @('OxA-20806','SUERC-24086')
$silSample2 = Comb "SIL_Sample2_Chalk" @('OxA-11970','GrA-27335')
$silSample1 = Comb "SIL_Sample1_Wall" @('OxA-13210','GrA-27336')

$silOLS = @((GetRD 'SUERC-24089'), (GetRD 'OxA-20808'))
$silLower = @((GetRD 'OxA-22082'), (GetRD 'SUERC-24090'), (GetRD 'OxA-X-2352-53'), (GetRD 'SUERC-24088'), (GetRD 'SUERC-27239'))
$silUpper = @((GetRD 'OxA-22083'), (GetRD 'SUERC-27238'), (GetRD 'OxA-X-2352-55'), (GetRD 'SUERC-24829'))
$silBanks = @((GetRD 'OxA-17470'), (GetRD 'OxA-17471'), (GetRD 'OxA-17472'), (GetRD 'OxA-17473'), (GetRD 'OxA-17474'))
$silSummitB = @((GetRD 'OxA-20805'), $silAnt4904, (GetRD 'OxA-22150'), (GetRD 'SUERC-24081'), (GetRD 'SUERC-24082'), (GetRD 'SUERC-27241'), (GetRD 'BM-842'))
$silSummitA = $silSummitB + @($silSample2, (GetRD 'GrA-27331'), (GetRD 'BM-841'))

# Model B (Preferred Marshall et al. 2013: contiguous stratified mound build!)
$resSilB = $eng.RunSequencePhases("Silbury Hill Model B (Preferred Marshall 2013, IntCal20)", (Make-PhaseList @(
    (Make-Phase "OLS Hearth" $silOLS),
    (Make-Phase "Lower Organic" $silLower),
    (Make-Phase "Upper Organic" $silUpper),
    (Make-Phase "Surrounding Banks" $silBanks),
    (Make-Phase "Final Chalk Mound B" $silSummitB)
)), $true, 50000, 220000)
Print-Model $resSilB @('Transition OLS Hearth -> Lower Organic','Transition Lower Organic -> Upper Organic','Transition Upper Organic -> Surrounding Banks','Transition Surrounding Banks -> Final Chalk Mound B','Final Chalk Mound B End')

# Model A (Retaining late antlers Sample 2 + GrA-27331 + BM-841)
$resSilA = $eng.RunSequencePhases("Silbury Hill Model A (Retaining Sample 2 & GrA-27331, IntCal20)", (Make-PhaseList @(
    (Make-Phase "OLS Hearth" $silOLS),
    (Make-Phase "Lower Organic" $silLower),
    (Make-Phase "Upper Organic" $silUpper),
    (Make-Phase "Surrounding Banks" $silBanks),
    (Make-Phase "Final Chalk Mound A" $silSummitA)
)), $true, 50000, 220000)
Print-Model $resSilA @('Transition OLS Hearth -> Lower Organic','Transition Surrounding Banks -> Final Chalk Mound A','Final Chalk Mound A End','SIL_Sample2_Chalk','GrA-27331')

Write-Host "`n--- Silbury Hill Duration & Comparison to Stonehenge / Beakers ---"
Write-Host ("  Silbury Model B Build Duration (Start -> End) : " + [WxDiff]::Diff($resSilB.Posteriors["Transition OLS Hearth -> Lower Organic"], $resSilB.Posteriors["Final Chalk Mound B End"]))
Write-Host ("  Silbury Model A Build Duration (Start -> End) : " + [WxDiff]::Diff($resSilA.Posteriors["Transition OLS Hearth -> Lower Organic"], $resSilA.Posteriors["Final Chalk Mound A End"]))
Write-Host ("  Stonehenge Sarsen Circle minus Silbury B Start: " + [WxDiff]::Diff((GetRD 'UB-3821').UnmodProb, $resSilB.Posteriors["Transition OLS Hearth -> Lower Organic"]))
Write-Host ("  Beaker Start minus Silbury B Start            : " + [WxDiff]::Diff($resBeaker.Posteriors["Wessex Beakers Start"], $resSilB.Posteriors["Transition OLS Hearth -> Lower Organic"]))
Write-Host ("  Silbury B End minus Bluestonehenge SF491      : " + [WxDiff]::Diff($resSilB.Posteriors["Final Chalk Mound B End"], (Comb "BSH_SF491_2" @('OxA-20351','OxA-20357','SUERC-23207')).UnmodProb))
