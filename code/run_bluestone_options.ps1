$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$dm = @{}
foreach ($r in $allDates) { if ($r.uncal_age_bp -match '^\d+$') { $dm[$r.lab_code] = $r } }

function GetRD([string]$c) { $r = $dm[$c]; return $eng.MakeDate($c, [double]$r.uncal_age_bp, [double]$r.uncal_error) }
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

$bshSF491 = Comb "BSH_SF491" @('OxA-20351','OxA-20357','SUERC-23207')
$beakerOx = Comb "Beaker_Ox" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046')
$pit056   = Comb "AvenuePit056" @('OxA-20011','OxA-20350','SUERC-23205')
$bshDates = @($bshSF491, (GetRD 'SUERC-32162'), (GetRD 'OxA-21278'), (GetRD 'SUERC-27051'))
$st3Core  = @((GetRD 'OxA-4839'), (GetRD 'OxA-4838'), $beakerOx, (GetRD 'OxA-4884'), (GetRD 'OxA-4905'), $pit056)

# OPTION A: Parker Pearson (2020/22) -- St 2 Sarsens (+Q/R) -> St 3 (BSH Dismantling + Avenue + WA2448 + E; Q-hole slighting TPQ) -> St 4 Bluestone Circle & Horseshoe (OxA-4900 residual TPQ) -> 5a Z -> 5b Y
$optA = $eng.RunSequencePhases("Option A: PP 2020/22 (BSH -> St 3 Central Setting; OxA-4900 TPQ)", (Make-PhaseList @(
    (Make-Phase "St 2 Sarsens" @((GetRD 'UB-3821'), (GetRD 'OxA-4840')) @((GetRD 'OxA-V-2232-51'))),
    (Make-Phase "St 3 BSH+Ave+WA2448" ($bshDates + $st3Core) @((GetRD 'SUERC-26460'), (GetRD 'OxA-4837'), (GetRD 'OxA-4901'))),
    (Make-Phase "St 4 Bluestones" @((GetRD 'OxA-4878'), (GetRD 'OxA-4877')) @((GetRD 'OxA-4900'))),
    (Make-Phase "St 5a Z Holes" @((GetRD 'OxA-4836'))),
    (Make-Phase "St 5b Y Holes" @((GetRD 'UB-3823')) @((GetRD 'UB-3824'), (GetRD 'UB-3822')))
)), $false, 50000, 200000)
Print-Model $optA @('St 2 Sarsens Start','St 2 Sarsens End','St 3 BSH+Ave+WA2448 Start','St 3 BSH+Ave+WA2448 End','St 4 Bluestones Start','St 4 Bluestones End','BSH_SF491','OxA-4878','OxA-4877')

# OPTION B1: Q & R Holes are Stage 3a (Post-Sarsen, Coeval with BSH Dismantling), explicitly followed by Q-Hole Slighting (St 3b: OxA-4901), then St 4 Bluestone Circle & Horseshoe!
$optB1 = $eng.RunSequencePhases("Option B1: Q/R in St 3a w/ BSH -> St 3b Q-Slighting (OxA-4901) -> St 4 Bluestones", (Make-PhaseList @(
    (Make-Phase "St 2 Sarsens Only" @((GetRD 'UB-3821'), (GetRD 'OxA-4840')) @((GetRD 'OxA-V-2232-51'))),
    (Make-Phase "St 3a BSH+Q/R+Ave" ($bshDates + $st3Core) @((GetRD 'SUERC-26460'), (GetRD 'OxA-4837'))),
    (Make-Phase "St 3b Q-Slighting" @((GetRD 'OxA-4901'))),
    (Make-Phase "St 4 Bluestones" @((GetRD 'OxA-4878'), (GetRD 'OxA-4877')) @((GetRD 'OxA-4900'))),
    (Make-Phase "St 5a Z Holes" @((GetRD 'OxA-4836'))),
    (Make-Phase "St 5b Y Holes" @((GetRD 'UB-3823')) @((GetRD 'UB-3824'), (GetRD 'UB-3822')))
)), $true, 50000, 200000)
Print-Model $optB1 @('St 2 Sarsens Only Start','Transition St 2 Sarsens Only -> St 3a BSH+Q/R+Ave','Transition St 3a BSH+Q/R+Ave -> St 3b Q-Slighting','OxA-4901','Transition St 3b Q-Slighting -> St 4 Bluestones','OxA-4878','OxA-4877','BSH_SF491')

# OPTION B2: Case (1997) M2 + Q/R & BSH Dismantling in ONE Unified Chalcolithic Horizon (UB-3821 & OxA-4840 TPQs) -> Q-Slighting (OxA-4901) -> Final Bluestones
$optB2 = $eng.RunSequencePhases("Option B2: Case M2 + Q/R & BSH Unified Chalcolithic -> Q-Slighting -> Bluestones", (Make-PhaseList @(
    (Make-Phase "Chalcolithic Sarsen+Q/R+BSH" ($bshDates + $st3Core) @((GetRD 'UB-3821'), (GetRD 'OxA-4840'), (GetRD 'OxA-V-2232-51'), (GetRD 'SUERC-26460'), (GetRD 'OxA-4837'))),
    (Make-Phase "Q-Slighting" @((GetRD 'OxA-4901'))),
    (Make-Phase "Final Bluestones" @((GetRD 'OxA-4878'), (GetRD 'OxA-4877')) @((GetRD 'OxA-4900'))),
    (Make-Phase "Z Holes" @((GetRD 'OxA-4836'))),
    (Make-Phase "Y Holes" @((GetRD 'UB-3823')) @((GetRD 'UB-3824'), (GetRD 'UB-3822')))
)), $true, 50000, 200000)
Print-Model $optB2 @('Chalcolithic Sarsen+Q/R+BSH Start','Transition Chalcolithic Sarsen+Q/R+BSH -> Q-Slighting','OxA-4901','Transition Q-Slighting -> Final Bluestones','OxA-4878','OxA-4877','BSH_SF491')

# OPTION C1: OxA-4900 Directly Dates Outer Bluestone Circle in Stage 3 (coeval w/ BSH dismantling; NO Q-slighting prior constraint; OxA-4878 = later disturbance/resetting in St 4 w/ Horseshoe)
$optC1 = $eng.RunSequencePhases("Option C1: OxA-4900 Dates Bluestone Circle w/ BSH (OxA-4878 = later reset)", (Make-PhaseList @(
    (Make-Phase "St 2 Sarsens" @((GetRD 'UB-3821'), (GetRD 'OxA-4840')) @((GetRD 'OxA-V-2232-51'))),
    (Make-Phase "St 3 BSH->BS Circle" ($bshDates + $st3Core + @((GetRD 'OxA-4900'))) @((GetRD 'SUERC-26460'), (GetRD 'OxA-4837'))),
    (Make-Phase "St 4 Horseshoe+Reset" @((GetRD 'OxA-4878'), (GetRD 'OxA-4877'))),
    (Make-Phase "St 5a Z Holes" @((GetRD 'OxA-4836'))),
    (Make-Phase "St 5b Y Holes" @((GetRD 'UB-3823')) @((GetRD 'UB-3824'), (GetRD 'UB-3822')))
)), $false, 50000, 200000)
Print-Model $optC1 @('St 2 Sarsens Start','St 2 Sarsens End','St 3 BSH->BS Circle Start','St 3 BSH->BS Circle End','OxA-4900','BSH_SF491','St 4 Horseshoe+Reset Start','OxA-4878','OxA-4877')

# OPTION C2 (STRATIGRAPHIC STRESS TEST!): Enforces Q-Hole Slighting (OxA-4901) STRICTLY BEFORE Outer Bluestone Circle (OxA-4900 + OxA-4878)!
$optC2 = $eng.RunSequencePhases("Option C2: Stratigraphic Stress Test (Q-Slighting OxA-4901 BEFORE BS Circle OxA-4900)", (Make-PhaseList @(
    (Make-Phase "St 2 Sarsens" @((GetRD 'UB-3821'), (GetRD 'OxA-4840')) @((GetRD 'OxA-V-2232-51'))),
    (Make-Phase "St 3a BSH+Ave+WA2448" ($bshDates + $st3Core) @((GetRD 'SUERC-26460'), (GetRD 'OxA-4837'))),
    (Make-Phase "St 3b Q-Slighting" @((GetRD 'OxA-4901'))),
    (Make-Phase "St 4 BS Circle (4900+4878)" @((GetRD 'OxA-4900'), (GetRD 'OxA-4878'), (GetRD 'OxA-4877'))),
    (Make-Phase "St 5a Z Holes" @((GetRD 'OxA-4836'))),
    (Make-Phase "St 5b Y Holes" @((GetRD 'UB-3823')) @((GetRD 'UB-3824'), (GetRD 'UB-3822')))
)), $true, 50000, 200000)
Print-Model $optC2 @('Transition St 3a BSH+Ave+WA2448 -> St 3b Q-Slighting','OxA-4901','Transition St 3b Q-Slighting -> St 4 BS Circle (4900+4878)','OxA-4900','OxA-4878','OxA-4877')
