$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$dm = @{}
foreach ($r in $allDates) {
    if ($r.uncal_age_bp -match '^\d+(\.\d+)?$' -and $r.uncal_error -match '^\d+(\.\d+)?$') {
        $dm[$r.lab_code] = $r
    }
}
function GetRD([string]$c) {
    $r = $dm[$c]; if (-not $r) { throw "Missing $c" }
    return $eng.MakeDate($c, [double]$r.uncal_age_bp, [double]$r.uncal_error)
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

$diffCode = @"
using System;
public class PreseliDiffV43 {
    public static string Order(double[] pA, double[] pB) {
        int lo = 1200, n = pA.Length;
        double[] cA = new double[n], cB = new double[n];
        double sA = 0, sB = 0;
        for (int i = 0; i < n; i++) { sA += pA[i]; cA[i] = sA; sB += pB[i]; cB[i] = sB; }
        for (int i = 0; i < n; i++) { cA[i] /= sA; cB[i] /= sB; }
        var rng = new Random(2026);
        int M = 100000;
        double[] diffs = new double[M];
        int gt = 0;
        for (int k = 0; k < M; k++) {
            int iA = Array.BinarySearch(cA, rng.NextDouble()); if (iA < 0) iA = ~iA; if (iA >= n) iA = n - 1;
            int iB = Array.BinarySearch(cB, rng.NextDouble()); if (iB < 0) iB = ~iB; if (iB >= n) iB = n - 1;
            double d = (lo + iA) - (lo + iB);
            diffs[k] = d;
            if (d > 0) gt++;
        }
        Array.Sort(diffs);
        return string.Format("med={0:+0;-0;0} yr (95%: {1:+0;-0;0} to {2:+0;-0;0}) | P(A>B)={3:F1}%",
            Math.Round(diffs[M/2]), Math.Round(diffs[(int)(M*0.025)]), Math.Round(diffs[(int)(M*0.975)]), 100.0 * gt / M);
    }
}
"@
Add-Type -TypeDefinition $diffCode

$sb = New-Object System.Text.StringBuilder
function Log([string]$s) { Write-Output $s; [void]$sb.AppendLine($s) }
function DumpModel($res, [string[]]$keys = $null) {
    Log ("`nMODEL: $($res.ModelName) | A_overall = {0:F1}% | MaxDiff = {1} yr" -f $res.AOverall, $res.MaxChainDiffYears)
    $ks = if ($keys) { $keys } else { $res.Posteriors.Keys }
    foreach ($k in $ks) {
        if ($res.Posteriors.ContainsKey($k)) {
            $ag = if ($res.Agreement.ContainsKey($k)) { (" [A={0:F0}%]" -f $res.Agreement[$k]) } else { "" }
            Log ("  {0,-32} : {1}{2}" -f $k, $eng.SummarizePosterior($res.Posteriors[$k], $true), $ag)
        }
    }
}

Log "========================================================================="
Log "CHRONOLOGY.SARSEN.ORG v4.3 -- COMPLETE PRESELI BLUESTONE INTCAL20 MCMC"
Log "========================================================================="

# 1. CRAIG RHOS-Y-FELIN:
# P1a: Neolithic Hearth/Quarry (59/159) -> Hollow-way Alluvium Silting TAQ (PRE-CR-C02)
$pCrf1 = Make-Phase "CRF Quarry Hearth" @((GetRD "OxA-30502"), (GetRD "SUERC-46205"))
$pCrf2 = Make-Phase "CRF Hollow-Way Silt" @((GetRD "OxA-35412"), (GetRD "OxA-35151"), (GetRD "OxA-35152"))
$mCrfSeq = $eng.RunSequencePhases("CRF-Seq: Quarry Hearth (C01) -> Hollow-Way Silting TAQ (C02)", (Make-PhaseList @($pCrf1, $pCrf2)), $false, 40000, 180000)
DumpModel $mCrfSeq

# P1b: Combined Neolithic Craig Rhos-y-felin (all 5 Neolithic hazel/charcoal dates)
$pCrfAll = Make-Phase "CRF Neo All 5" @((GetRD "OxA-30502"), (GetRD "SUERC-46205"), (GetRD "OxA-35412"), (GetRD "OxA-35151"), (GetRD "OxA-35152"))
$mCrfAll = $eng.RunSequencePhases("CRF-All: 5 Neolithic Quarry+Hollow-Way Dates", (Make-PhaseList @($pCrfAll)), $false, 40000, 180000)
DumpModel $mCrfAll @("CRF Neo All 5 Start","CRF Neo All 5 First","CRF Neo All 5 Last","CRF Neo All 5 End","OxA-30502","OxA-35152")

# P1c: Craig Rhos-y-felin EBA Prone-Monolith Terrace (PRE-CR-C03: OxA-31779, OxA-31780 + overlying SUERC-46206)
$pCrfEba = Make-Phase "CRF EBA Terrace" @((GetRD "OxA-31779"), (GetRD "OxA-31780"), (GetRD "SUERC-46206"))
$mCrfEba = $eng.RunSequencePhases("CRF-EBA: Terrace Layer 115 + Context 40 (PRE-CR-C03)", (Make-PhaseList @($pCrfEba)), $false, 40000, 180000)
DumpModel $mCrfEba

# 2. CARN GOEDOG (Full v4.3 suite: Platform 113/145 + Middle Ditch Fill OxA-35154 hazel!)
# Note: in v4.3 OxA-31820 & 31821 are separate platform sediment 113 Pomoideae samples (let's model all 6 distinct samples cleanly!)
$pCgAll = Make-Phase "CG Quarry+Ditch" @((GetRD "OxA-31820"), (GetRD "OxA-31821"), (GetRD "OxA-31822"), (GetRD "OxA-35183"), (GetRD "OxA-35182"), (GetRD "OxA-35154"))
$mCgAll = $eng.RunSequencePhases("CG-All: 6 Core Platform + West Ditch Fill (v4.3 PRE-CG-C01)", (Make-PhaseList @($pCgAll)), $false, 40000, 180000)
DumpModel $mCgAll

# P2b: 2-Phase Carn Goedog: Peak Platform (113 + 35183) -> Closing/Ditch Fill (35182 + 35154 hazel) -> Post-Quarry Hearth (31824)
$pCgCore = Make-Phase "CG Peak Platform" @((GetRD "OxA-31820"), (GetRD "OxA-31821"), (GetRD "OxA-31822"), (GetRD "OxA-35183"))
$pCgClose = Make-Phase "CG Closing+Ditch" @((GetRD "OxA-35182"), (GetRD "OxA-35154"))
$mCgSeq = $eng.RunSequencePhases("CG-Seq: Peak Platform -> Ditch/Closing (35182+35154)", (Make-PhaseList @($pCgCore, $pCgClose)), $false, 40000, 180000)
DumpModel $mCgSeq

# 3. CARN MENYN (PRE-CM-C02: Late 3rd-millennium BC Dolerite Working & Standing Stone!)
$pCmF2 = Make-Phase "CM Socket F2" @((GetRD "UBA-23208"), (GetRD "UBA-22342")) @((GetRD "UBA-22345"))
$pCmC7 = Make-Phase "CM Dolerite C7" @((GetRD "UBA-22344"), (GetRD "UBA-21357"), (GetRD "UBA-22343"))
$mCmAll = $eng.RunSequencePhases("CM-EBA: Standing Stone Socket F2 + Dolerite Working C7 (PRE-CM-C02)", (Make-PhaseList @(
    (Make-Phase "CM Dolerite+F2" @((GetRD "UBA-23208"), (GetRD "UBA-22342"), (GetRD "UBA-22344"), (GetRD "UBA-21357"), (GetRD "UBA-22343")) @((GetRD "UBA-22345")))
)), $false, 40000, 180000)
DumpModel $mCmAll

# 4. REFERENCE STONEHENGE MODELS FOR DIRECT PAIRWISE TESTS
$pSh1 = Make-Phase "SH St1 Ditch" @((GetRD "UB-3787"), (GetRD "UB-3788"), (GetRD "UB-3790"), (GetRD "UB-3792"), (GetRD "UB-3793"))
$mSh1 = $eng.RunSequencePhases("SH St1 Ditch", (Make-PhaseList @($pSh1)), $false, 30000, 150000)

$pShB = Make-Phase "SH Fresh Bones" @((GetRD "OxA-4833"), (GetRD "OxA-4834"), (GetRD "OxA-4835"), (GetRD "OxA-4842"))
$mShB = $eng.RunSequencePhases("SH Fresh Bones", (Make-PhaseList @($pShB)), $false, 30000, 150000)

$pSh4 = Make-Phase "SH St4 Bluestones" @((GetRD "OxA-4878"), (GetRD "OxA-4877"))
$mSh4 = $eng.RunSequencePhases("SH St4 Bluestones", (Make-PhaseList @($pSh4)), $false, 30000, 150000)

$fm=0.0; $fe=0.0; $ft=0.0
$flgSF829 = $eng.MakeCombined("FLG_SF829", [double[]]@([double]$dm['ETH-95253'].uncal_age_bp, [double]$dm['GrM-17498'].uncal_age_bp), [double[]]@([double]$dm['ETH-95253'].uncal_error, [double]$dm['GrM-17498'].uncal_error), [ref]$fm, [ref]$fe, [ref]$ft)
$pFlg = Make-Phase "Flagstones Ditch" @($flgSF829, (GetRD "GrM-17499"), (GetRD "ETH-95254"), (GetRD "GrM-17500"), (GetRD "OxA-2322"))
$mFlg = $eng.RunSequencePhases("Flagstones Ditch", (Make-PhaseList @($pFlg)), $false, 30000, 150000)

# 5. WAUN MAWN NON-STONEHOLE NEOLITHIC PITS & VERDICT SUMMARY
$wmDates = $allDates | Where-Object { $_.site_id -eq "PRE-WAUN_MAWN" }
$wmSH = $wmDates | Where-Object { $_.context_description -match 'Stonehole' -and $_.context_description -notmatch 'Mound' }
Log "`n--- Waun Mawn v4.3 Audit Summary ---"
Log ("Total Waun Mawn dates: {0} | Stonehole dates: {1} | Mound/Pits: {2}" -f $wmDates.Count, $wmSH.Count, ($wmDates.Count - $wmSH.Count))
$wmMin = ($wmSH | ForEach-Object { [int]$_.uncal_age_bp } | Measure-Object -Minimum -Maximum)
Log ("Stonehole BP range: {0} BP to {1} BP (7595 cal BC to 20 cal AD -- >7,600 yr span!)" -f $wmMin.Maximum, $wmMin.Minimum)

Log "`n--- v4.3 Pairwise Ordering Tests: Preseli Quarries vs. Stonehenge ---"
Log ("  CRF Quarry First > SH Stage 1 Ditch (2969)        : " + [PreseliDiffV43]::Order($mCrfAll.Posteriors["CRF Neo All 5 First"], $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  CRF Hollow-Way Last (35152) > SH Stage 1 Ditch    : " + [PreseliDiffV43]::Order($mCrfAll.Posteriors["CRF Neo All 5 Last"], $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  CG Peak Platform First > SH Stage 1 Ditch (2969)  : " + [PreseliDiffV43]::Order($mCgSeq.Posteriors["CG Peak Platform First"], $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  CG Closing+Ditch (35154) > SH Stage 1 Ditch (2969): " + [PreseliDiffV43]::Order($mCgSeq.Posteriors["CG Closing+Ditch Last"], $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  CG Peak Platform First > SH Fresh Bones First     : " + [PreseliDiffV43]::Order($mCgSeq.Posteriors["CG Peak Platform First"], $mShB.Posteriors["SH Fresh Bones First"]))
Log ("  CG Peak Platform First > Flagstones Ditch         : " + [PreseliDiffV43]::Order($mCgSeq.Posteriors["CG Peak Platform First"], $mFlg.Posteriors["Flagstones Ditch Start"]))
Log ("  Waun Mawn SH37 (38436) > SH Stage 1 Ditch         : " + [PreseliDiffV43]::Order((GetRD "OxA-38436").UnmodProb, $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  Waun Mawn Pit 45 (39634) > SH Stage 1 Ditch       : " + [PreseliDiffV43]::Order((GetRD "OxA-39634").UnmodProb, $mSh1.Posteriors["SH St1 Ditch Start"]))
Log ("  CRF EBA Terrace (115) > SH Stage 4 Bluestones     : " + [PreseliDiffV43]::Order($mCrfEba.Posteriors["CRF EBA Terrace First"], $mSh4.Posteriors["SH St4 Bluestones First"]))
Log ("  Carn Menyn EBA F2+C7 > SH Stage 4 Bluestones      : " + [PreseliDiffV43]::Order($mCmAll.Posteriors["CM Dolerite+F2 First"], $mSh4.Posteriors["SH St4 Bluestones First"]))
Log ("  CG Pillar Recess (31681) > SH Stage 4 Bluestones  : " + [PreseliDiffV43]::Order((GetRD "OxA-31681").UnmodProb, $mSh4.Posteriors["SH St4 Bluestones First"]))

Set-Content -Path (Join-Path $scratch 'preseli_v43_results.txt') -Value $sb.ToString() -Encoding UTF8
