$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$dm = @{}
foreach ($r in $allDates) { if ($r.uncal_age_bp -match '^\d+(\.\d+)?$' -and $r.uncal_error -match '^\d+(\.\d+)?$') { $dm[$r.lab_code] = $r } }
$pairings = Import-Csv "$PSScriptRoot\..\inputs\pairings.csv"

function GetRD([string]$c) { $r = $dm[$c]; if (-not $r) { throw "Missing $c" }; return $eng.MakeDate($c, [double]$r.uncal_age_bp, [double]$r.uncal_error) }
function GetGoodCodes([string]$cid) {
    $codes = ($pairings | Where-Object { $_.claim_id -eq $cid -and $_.final_verdict -in @('Sound','Usable with a caveat') } | Select-Object -ExpandProperty lab_code -Unique)
    return @($codes | Where-Object { $dm.ContainsKey($_) })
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

# ============================================================================
# CONUNDRUM 5: WESSEX MEGA-HENGES & PALISADES (IntCal20 Audited)
# ============================================================================
Write-Host "=== CONUNDRUM 5: WESSEX MEGA-HENGES & PALISADE ENCLOSURES ==="

# 5a. Mount Pleasant (Greaney et al. 2020 -- Sound+Caveat excluding rejected BM-645, BM-646, BM-662)
# Use the high-precision AMS antlers for Henge Ditch, Palisade, Site IV Ditch, and Site IV Layer 5 Beaker sarsen-burning!
$mtpHengeCodes = @('SUERC-73732','OxA-35737','UBA-34291','SUERC-72733','ETH-86493','OxA-35738','ETH-86492','OxA-35739','UBA-34292','ETH-86494','SUERC-72738','OxA-35703','UBA-34511','ETH-86490')
$mtpPalCodes   = @('OxA-35741','SUERC-72734','UBA-34293','UBA-34294','ETH-86489','SUERC-72739','SUERC-73256','OxA-35702','SUERC-73257','OxA-35701','ETH-86491','SUERC-73258','UBA-34510')
$mtpS4Codes    = @('OxA-35736','SUERC-72730','OxA-35735','UBA-34289','ETH-86488','UBA-34290','SUERC-72731','ETH-86487')
$mtpL5Codes    = @('ETH-92535','ETH-92536','ETH-92537')

$resMTP = $eng.RunSequencePhases("Mount Pleasant Audited (Henge -> Palisade -> Site IV -> Layer 5 Beaker)", (Make-PhaseList @(
    (Make-Phase "MTP Henge Ditch" ($mtpHengeCodes | ForEach-Object { GetRD $_ })),
    (Make-Phase "MTP Palisade" ($mtpPalCodes | ForEach-Object { GetRD $_ })),
    (Make-Phase "MTP Site IV Ditch" ($mtpS4Codes | ForEach-Object { GetRD $_ })),
    (Make-Phase "MTP Layer 5 Beaker" ($mtpL5Codes | ForEach-Object { GetRD $_ }))
)), $false, 50000, 200000)
Print-Model $resMTP @('MTP Henge Ditch Start','MTP Henge Ditch End','MTP Palisade Start','MTP Palisade End','MTP Site IV Ditch Start','MTP Site IV Ditch End','MTP Layer 5 Beaker Start','MTP Layer 5 Beaker End')

# 5b. West Kennet Palisades -- THE 1,000-YEAR BATTLE (Bayliss 2017 Oak Sapwood vs Pollard 2020 Bone/Antler!)
$wkpE1Sap = (GetGoodCodes 'WKP-C04') | ForEach-Object { GetRD $_ }
$wkpE2Sap = (GetGoodCodes 'WKP-C05') | ForEach-Object { GetRD $_ }
$wkpPollard = (GetGoodCodes 'WKP-C09') | ForEach-Object { GetRD $_ }
$wkpGrooved = (GetGoodCodes 'WKP-C07') | ForEach-Object { GetRD $_ }

$resWKP_Bayliss = $eng.RunSequencePhases("West Kennet Palisades -- Bayliss 2017 Oak Sapwood (Encl 1+2)", (Make-PhaseList @(
    (Make-Phase "WKP Sapwood E1+E2" ($wkpE1Sap + $wkpE2Sap))
)), $false, 40000, 160000)
Print-Model $resWKP_Bayliss @('WKP Sapwood E1+E2 Start','WKP Sapwood E1+E2 First','WKP Sapwood E1+E2 Last','WKP Sapwood E1+E2 End')

$resWKP_Pollard = $eng.RunSequencePhases("West Kennet Palisades -- Pollard 2020 Packing Bone/Antler (7 dates)", (Make-PhaseList @(
    (Make-Phase "WKP Packing Build" $wkpPollard)
)), $false, 40000, 160000)
Print-Model $resWKP_Pollard @('WKP Packing Build Start','WKP Packing Build First','WKP Packing Build Last','WKP Packing Build End')

$resWKP_GW = $eng.RunSequencePhases("West Kennet Grooved Ware Occupation (29 audited dates)", (Make-PhaseList @(
    (Make-Phase "WKP Grooved Ware" $wkpGrooved)
)), $false, 40000, 160000)
Print-Model $resWKP_GW @('WKP Grooved Ware Start','WKP Grooved Ware First','WKP Grooved Ware Last','WKP Grooved Ware End')

# 5c. Marden Henge & Hatfield Barrow (Marshall et al. 2024 audited)
$mrdHenge = @('OxA-27684','OxA-27686','OxA-27685','SUERC-44487','BM-557') | ForEach-Object { GetRD $_ }
$mrdHatfield = (GetGoodCodes 'MRD-C05') | ForEach-Object { GetRD $_ }
$resMRD = $eng.RunSequencePhases("Marden Henge Bank/Ditch & Hatfield Barrow (IntCal20)", (Make-PhaseList @(
    (Make-Phase "Marden Henge" $mrdHenge),
    (Make-Phase "Hatfield Barrow" $mrdHatfield)
)), $false, 40000, 160000)
Print-Model $resMRD @('Marden Henge Start','Marden Henge End','Hatfield Barrow Start','Hatfield Barrow End')

# 5d. Bulford Double Henge & Woodlands Grooved Ware Pits (Leivers 2021)
$bulGW = (GetGoodCodes 'BU-C03') | ForEach-Object { GetRD $_ }
$bulHenge = @('SUERC-78116','SUERC-78118','SUERC-78111','UBA-36925','SUERC-77444','SUERC-77446','SUERC-77452','UBA-36394') | Where-Object { $dm.ContainsKey($_) } | ForEach-Object { GetRD $_ }
$resBUL = $eng.RunSequencePhases("Bulford (Woodlands GW Pits -> Double Henge & Late Pits, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Bulford GW Pits" $bulGW),
    (Make-Phase "Bulford Henge+Late" $bulHenge)
)), $false, 40000, 160000)
Print-Model $resBUL @('Bulford GW Pits Start','Bulford GW Pits End','Bulford Henge+Late Start','Bulford Henge+Late End')

# 5e. Avebury Henge Ditch & Longstones Enclosure (Healy 2016 audited)
$aveDitch = (GetGoodCodes 'AVE-C01') | ForEach-Object { GetRD $_ }
$aveLong  = (GetGoodCodes 'AVE-C11') | ForEach-Object { GetRD $_ }
$resAVE = $eng.RunSequencePhases("Avebury Henge Ditch (7 audited dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Avebury Ditch" $aveDitch)
)), $false, 40000, 160000)
Print-Model $resAVE @('Avebury Ditch Start','Avebury Ditch First','Avebury Ditch Last','Avebury Ditch End')

$resLong = $eng.RunSequencePhases("Longstones Enclosure Ditch (8 audited dates, IntCal20)", (Make-PhaseList @(
    (Make-Phase "Longstones Ditch" $aveLong)
)), $false, 40000, 160000)
Print-Model $resLong @('Longstones Ditch Start','Longstones Ditch First','Longstones Ditch Last','Longstones Ditch End')

# ============================================================================
# CONUNDRUM 6: EARLY NEOLITHIC ENCLOSURES & LONG BARROWS (IntCal20 Audited)
# ============================================================================
Write-Host "`n=== CONUNDRUM 6: EARLY NEOLITHIC ENCLOSURES & LONG BARROWS ==="

# 6a. Fussell's Lodge Long Barrow (Wysocki et al. 2007: Unitary vs 2-Phase Mortuary -> Barrow Build)
$fslMortAll = (GetGoodCodes 'FSL-C02') | ForEach-Object { GetRD $_ }
$fslBarrowOnly = @('OxA-13205','GrA-28199','GrA-28218','OxA-13173','OxA-13206','OxA-13326') | ForEach-Object { GetRD $_ }
$resFSL = $eng.RunSequencePhases("Fussell's Lodge Audited (Mortuary House -> Barrow Construction, IntCal20)", (Make-PhaseList @(
    (Make-Phase "FSL Mortuary" $fslMortAll),
    (Make-Phase "FSL Barrow Build" $fslBarrowOnly)
)), $true, 40000, 160000)
Print-Model $resFSL @('FSL Mortuary Start','Transition FSL Mortuary -> FSL Barrow Build','FSL Barrow Build End')

# 6b. Windmill Hill Causewayed Enclosure (Audited Inner, Middle, Outer circuits -- excl 21 Not reliable!)
$wmhInner = (GetGoodCodes 'WMH-C02') | ForEach-Object { GetRD $_ }
$wmhMid   = (GetGoodCodes 'WMH-C03') | ForEach-Object { GetRD $_ }
$wmhOuter = (GetGoodCodes 'WMH-C04') | ForEach-Object { GetRD $_ }
$resWMH_All = $eng.RunSequencePhases("Windmill Hill Audited (All 3 Circuits Combined, 43 audited dates)", (Make-PhaseList @(
    (Make-Phase "WMH Primary Use" ($wmhInner + $wmhMid + $wmhOuter))
)), $false, 40000, 160000)
Print-Model $resWMH_All @('WMH Primary Use Start','WMH Primary Use First','WMH Primary Use Last','WMH Primary Use End')

$resWMH_In  = $eng.RunSequencePhases("Windmill Hill Inner Circuit (11 audited)", (Make-PhaseList @((Make-Phase "Inner" $wmhInner))), $false, 30000, 120000)
$resWMH_Mid = $eng.RunSequencePhases("Windmill Hill Middle Circuit (21 audited)", (Make-PhaseList @((Make-Phase "Middle" $wmhMid))), $false, 30000, 120000)
$resWMH_Out = $eng.RunSequencePhases("Windmill Hill Outer Circuit (11 audited)", (Make-PhaseList @((Make-Phase "Outer" $wmhOuter))), $false, 30000, 120000)
Print-Model $resWMH_In @('Inner Start','Inner End')
Print-Model $resWMH_Mid @('Middle Start','Middle End')
Print-Model $resWMH_Out @('Outer Start','Outer End')

# 6c. Hambledon Hill Causewayed Enclosure (Audited Main, South Long Barrow, Stepleton -- excl 24 Not reliable!)
$hmbMain = (GetGoodCodes 'HMB-C01') | ForEach-Object { GetRD $_ }
$hmbSLB  = (GetGoodCodes 'HMB-C02') | ForEach-Object { GetRD $_ }
$hmbStep = (GetGoodCodes 'HMB-C04') | ForEach-Object { GetRD $_ }
$resHMB_Main = $eng.RunSequencePhases("Hambledon Hill Main Enclosure (28 audited, excl 19 Not reliable)", (Make-PhaseList @((Make-Phase "HMB Main" $hmbMain))), $false, 40000, 160000)
$resHMB_SLB  = $eng.RunSequencePhases("Hambledon Hill South Long Barrow (11 audited)", (Make-PhaseList @((Make-Phase "HMB SLB" $hmbSLB))), $false, 30000, 120000)
$resHMB_Step = $eng.RunSequencePhases("Hambledon Hill Stepleton Outwork (20 audited)", (Make-PhaseList @((Make-Phase "HMB Step" $hmbStep))), $false, 30000, 120000)
Print-Model $resHMB_Main @('HMB Main Start','HMB Main End')
Print-Model $resHMB_SLB @('HMB SLB Start','HMB SLB End')
Print-Model $resHMB_Step @('HMB Step Start','HMB Step End')

# ============================================================================
# CROSS-WESSEX SYNCHRONIZATION PROBABILITIES (MEGA-HENGE BOOM!)
# ============================================================================
Write-Host "`n======================================================================"
Write-Host "CROSS-WESSEX SYNCHRONIZATION ORDERING PROBABILITIES (IntCal20)"
Write-Host "======================================================================"
$syncPairs = @(
    @("Windmill Hill Start", $resWMH_All.Posteriors["WMH Primary Use Start"], "Hambledon Hill Main Start", $resHMB_Main.Posteriors["HMB Main Start"]),
    @("Fussell's Lodge Mortuary Start", $resFSL.Posteriors["FSL Mortuary Start"], "Windmill Hill Start", $resWMH_All.Posteriors["WMH Primary Use Start"]),
    @("WKP Bayliss Sapwood Start", $resWKP_Bayliss.Posteriors["WKP Sapwood E1+E2 Start"], "WKP Pollard Packing Start", $resWKP_Pollard.Posteriors["WKP Packing Build Start"]),
    @("Mount Pleasant Henge Start", $resMTP.Posteriors["MTP Henge Ditch Start"], "Stonehenge Sarsen Circle UB-3821", (GetRD 'UB-3821').UnmodProb),
    @("Avebury Henge Ditch Start", $resAVE.Posteriors["Avebury Ditch Start"], "Stonehenge Sarsen Circle UB-3821", (GetRD 'UB-3821').UnmodProb),
    @("Marden Henge Start", $resMRD.Posteriors["Marden Henge Start"], "Stonehenge Sarsen Circle UB-3821", (GetRD 'UB-3821').UnmodProb),
    @("Mount Pleasant Henge Start", $resMTP.Posteriors["MTP Henge Ditch Start"], "Avebury Henge Ditch Start", $resAVE.Posteriors["Avebury Ditch Start"]),
    @("Mount Pleasant Palisade Start", $resMTP.Posteriors["MTP Palisade Start"], "WKP Pollard Packing Start", $resWKP_Pollard.Posteriors["WKP Packing Build Start"]),
    @("Bulford GW Pits Start", $resBUL.Posteriors["Bulford GW Pits Start"], "Stonehenge Ditch UB-3787", (GetRD 'UB-3787').UnmodProb)
)
foreach ($pr in $syncPairs) {
    $p = $eng.ProbOlder($pr[1], $pr[3]) * 100.0
    Write-Host ("  P({0,-36} > {1,-36}) = {2,5:F1}%" -f $pr[0], $pr[2], $p)
}
