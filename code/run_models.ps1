$ErrorActionPreference = 'Stop'
$scratch = $PSScriptRoot
Add-Type -Path "$scratch\Calibrator.cs", "$scratch\StonehengeMCMC.cs"

$eng = New-Object StonehengeEngine("$PSScriptRoot\..\inputs\intcal20.14c")
$allDates = Import-Csv "$PSScriptRoot\..\inputs\dates.csv"
$shMap = @{}
foreach ($r in ($allDates | Where-Object { $_.site_id -eq 'STONEHENGE' })) { $shMap[$r.lab_code] = $r }
$bshMap = @{}
foreach ($r in ($allDates | Where-Object { $_.site_id -eq 'BSH-BLUESTONEHENGE' })) { $bshMap[$r.lab_code] = $r }

function Get-RD([string]$code, [double]$offsetBP = 0.0) {
    $r = $shMap[$code]
    if (-not $r) { $r = $bshMap[$code] }
    return $eng.MakeDate($code, [double]$r.uncal_age_bp - $offsetBP, [double]$r.uncal_error, $false)
}

function Get-Comb([string]$name, [string[]]$codes, [double]$offsetBP = 0.0) {
    $bps = [double[]]@($codes | ForEach-Object { [double]$shMap[$_].uncal_age_bp - $offsetBP })
    $errs = [double[]]@($codes | ForEach-Object { [double]$shMap[$_].uncal_error })
    $m = 0.0; $e = 0.0; $t = 0.0
    return $eng.MakeCombined($name, $bps, $errs, [ref]$m, [ref]$e, [ref]$t)
}

function Make-Phase([string]$name, [RDate[]]$dates, [RDate[]]$tpqs = @()) {
    $ph = New-Object PhaseSpec
    $ph.Name = $name
    foreach ($d in $dates) { if ($d) { $ph.Dates.Add($d) } }
    foreach ($t in $tpqs) { if ($t) { $ph.TPQs.Add($t) } }
    return $ph
}

function Make-PhaseList([PhaseSpec[]]$arr) {
    $list = New-Object 'System.Collections.Generic.List[PhaseSpec]'
    foreach ($p in $arr) { $list.Add($p) }
    return $list
}

function Print-Model($res, [string[]]$keysToPrint = $null) {
    Write-Host "`n======================================================================"
    Write-Host "MODEL: $($res.ModelName)"
    Write-Host ("A_overall = {0:F1}% | Max 2-chain median diff = {1} yr" -f $res.AOverall, $res.MaxChainDiffYears)
    Write-Host "----------------------------------------------------------------------"
    $keys = if ($keysToPrint) { $keysToPrint } else { $res.Posteriors.Keys }
    foreach ($k in $keys) {
        if ($res.Posteriors.ContainsKey($k)) {
            $ag = if ($res.Agreement.ContainsKey($k)) { (" [A={0:F0}%]" -f $res.Agreement[$k]) } else { "" }
            Write-Host ("  {0,-34} : {1}{2}" -f $k, $eng.SummarizePosterior($res.Posteriors[$k], $true), $ag)
        }
    }
}

$combBeaker = Get-Comb "BeakerBurial_4028" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046','BM-1582')
$combBeakerOx = Get-Comb "BeakerBurial_OxOnly" @('OxA-4886','OxA-5044','OxA-5045','OxA-5046')
$combPit056 = Get-Comb "AvenuePit056" @('OxA-20011','OxA-20350','SUERC-23205')
$combBurial007 = Get-Comb "Burial007_comb" @('SUERC-30410','OxA-27086')

# ============================================================================
# 1. DITCH DIGGING & CURATED STRUCTURED DEPOSITS (IntCal20)
# ============================================================================
$ditchAll9 = New-Object 'System.Collections.Generic.List[RDate]'
@('UB-3787','UB-3788','UB-3789','UB-3790','UB-3792','UB-3793','UB-3794','BM-1583','BM-1617') | ForEach-Object { $ditchAll9.Add((Get-RD $_)) }
$ditchSound5 = New-Object 'System.Collections.Generic.List[RDate]'
@('UB-3787','UB-3788','UB-3790','UB-3792','UB-3793') | ForEach-Object { $ditchSound5.Add((Get-RD $_)) }
$ditchTAQ_2012 = New-Object 'System.Collections.Generic.List[RDate]'
@('OxA-5981','OxA-5982') | ForEach-Object { $ditchTAQ_2012.Add((Get-RD $_)) }
$ditchTAQ_2020 = New-Object 'System.Collections.Generic.List[RDate]'
@('OxA-5981','OxA-5982','SUERC-42882') | ForEach-Object { $ditchTAQ_2020.Add((Get-RD $_)) }

$resDitch2012 = $eng.RunDitchModel("Ditch Digging (Marshall 2012: 9 antlers + 2 TAQ)", $ditchAll9, $ditchTAQ_2012)
Print-Model $resDitch2012
$resDitch2020 = $eng.RunDitchModel("Ditch Digging (Parker Pearson 2020: 9 antlers + SUERC-42882)", $ditchAll9, $ditchTAQ_2020)
Print-Model $resDitch2020
$resDitchSound = $eng.RunDitchModel("Ditch Digging (Strict Sound-Only: 5 UB antlers + 3 TAQ)", $ditchSound5, $ditchTAQ_2020)
Print-Model $resDitchSound

# Structured deposits in ditch terminals (curated bones)
$structDeps = @(Get-RD 'OxA-4833'; Get-RD 'OxA-4834'; Get-RD 'OxA-4835'; Get-RD 'OxA-4842')
$resStruct = $eng.RunSequencePhases("Curated Ditch-Terminal Deposits (4 bones, IntCal20)", (Make-PhaseList @((Make-Phase "Structured" $structDeps))), $false, 30000, 150000)
Print-Model $resStruct @('Structured Start','Structured First','Structured Last','Structured End')

# Ordering probabilities: Aubrey Holes vs Ditch
$ah32 = Get-RD 'OxA-18036'
$b007_suerc = Get-RD 'SUERC-30410'
$b007_oxa = Get-RD 'OxA-27086'
Write-Host "`n--- Ordering Probabilities: Aubrey Holes vs Ditch (IntCal20) ---"
Write-Host ("  P(AH32 OxA-18036 older than Ditch [2020 9-antler])    = {0:F1}%" -f ($eng.ProbOlder($ah32.UnmodProb, $resDitch2020.Posteriors["Digging of Ditch"]) * 100))
Write-Host ("  P(AH32 OxA-18036 older than Ditch [5 Sound antlers])  = {0:F1}%" -f ($eng.ProbOlder($ah32.UnmodProb, $resDitchSound.Posteriors["Digging of Ditch"]) * 100))
Write-Host ("  P(Burial 007 SUERC-30410 only older than Ditch 2020)  = {0:F1}%" -f ($eng.ProbOlder($b007_suerc.UnmodProb, $resDitch2020.Posteriors["Digging of Ditch"]) * 100))
Write-Host ("  P(Burial 007 OxA-27086 only older than Ditch 2020)    = {0:F1}%" -f ($eng.ProbOlder($b007_oxa.UnmodProb, $resDitch2020.Posteriors["Digging of Ditch"]) * 100))
Write-Host ("  P(Burial 007 Combined older than Ditch 2020)          = {0:F1}%" -f ($eng.ProbOlder($combBurial007.UnmodProb, $resDitch2020.Posteriors["Digging of Ditch"]) * 100))
Write-Host ("  P(Burial 007 Combined older than Ditch [5 Sound])     = {0:F1}%" -f ($eng.ProbOlder($combBurial007.UnmodProb, $resDitchSound.Posteriors["Digging of Ditch"]) * 100))

# ============================================================================
# 2. CREMATION CEMETERY MODEL (Willis 2016 / PP 2020) + 40-yr Pyre-Wood Offset Sensitivity
# ============================================================================
function Build-CremDates([double]$pyreOffsetBP = 0.0) {
    return @(
        (Get-RD 'OxA-26962' $pyreOffsetBP), (Get-RD 'OxA-26963' $pyreOffsetBP), (Get-RD 'OxA-26964' $pyreOffsetBP), (Get-RD 'OxA-26965' $pyreOffsetBP),
        (Get-Comb 'S227' @('OxA-26966','SUERC-42892') $pyreOffsetBP),
        (Get-RD 'OxA-27045' $pyreOffsetBP),
        (Get-Comb 'S255' @('OxA-27046','SUERC-42893') $pyreOffsetBP),
        (Get-RD 'OxA-27047' $pyreOffsetBP), (Get-RD 'OxA-27048' $pyreOffsetBP), (Get-RD 'OxA-27049' $pyreOffsetBP),
        (Get-Comb 'S307' @('OxA-27077','SUERC-42885') $pyreOffsetBP),
        (Get-RD 'OxA-27078' $pyreOffsetBP),
        (Get-Comb 'S334' @('OxA-27079','SUERC-42883') $pyreOffsetBP),
        (Get-Comb 'S357' @('OxA-27080','SUERC-42895') $pyreOffsetBP),
        (Get-RD 'OxA-27081' $pyreOffsetBP), (Get-RD 'OxA-27082' $pyreOffsetBP),
        (Get-Comb 'S390b' @('OxA-27083','OxA-27091') $pyreOffsetBP),
        (Get-RD 'OxA-27084' $pyreOffsetBP), (Get-RD 'OxA-27085' $pyreOffsetBP),
        (Get-RD 'OxA-27089' $pyreOffsetBP), (Get-RD 'SUERC-42886' $pyreOffsetBP),
        (Get-RD 'OxA-27090' $pyreOffsetBP), (Get-RD 'OxA-27092' $pyreOffsetBP), (Get-RD 'OxA-27093' $pyreOffsetBP), (Get-RD 'OxA-30294' $pyreOffsetBP),
        (Get-Comb 'Burial007' @('SUERC-30410','OxA-27086') $pyreOffsetBP),
        (Get-RD 'OxA-18036' $pyreOffsetBP), (Get-RD 'SUERC-42882' $pyreOffsetBP), (Get-RD 'OxA-17957' $pyreOffsetBP),
        (Get-RD 'OxA-V-2232-46' 0.0), (Get-RD 'OxA-V-2232-47' 0.0) # uncremated skulls
    )
}
$cremDates = Build-CremDates 0.0
$cremWith17958 = $cremDates + @((Get-RD 'OxA-17958'))
$cremPyre40 = Build-CremDates 40.0

$resCremExcl = $eng.RunSequencePhases("Cremation Cemetery (Excl OxA-17958, PP 2020 Fig 11.10)", (Make-PhaseList @((Make-Phase "Cremations" $cremDates))), $false, 30000, 150000)
Print-Model $resCremExcl @('Cremations Start','Cremations First','Cremations Last','Cremations End')
$resCremIncl = $eng.RunSequencePhases("Cremation Cemetery (Incl OxA-17958, Willis 2016 Fig 10)", (Make-PhaseList @((Make-Phase "Cremations" $cremWith17958))), $false, 30000, 150000)
Print-Model $resCremIncl @('Cremations Start','Cremations First','Cremations Last','Cremations End','OxA-17958')
$resCremPyre = $eng.RunSequencePhases("Cremation Cemetery Sensitivity (-40 BP pyre-wood offset, Excl OxA-17958)", (Make-PhaseList @((Make-Phase "Cremations" $cremPyre40))), $false, 30000, 150000)
Print-Model $resCremPyre @('Cremations Start','Cremations First','Cremations Last','Cremations End')

# ============================================================================
# 3. STONE SETTINGS MODELS: Cleal (M1) vs Case (M2) vs Parker Pearson (M3)
# ============================================================================
$m1Phases = Make-PhaseList @(
    (Make-Phase "3ii Sarsen Circle" @((Get-RD 'UB-3821'))),
    (Make-Phase "3ii Trilithons+E" @((Get-RD 'OxA-4840'), (Get-RD 'OxA-4839'), (Get-RD 'BM-46'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'))),
    (Make-Phase "3iv Bluestone Circle" @((Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'))),
    (Make-Phase "3v Bluestone Horseshoe" @((Get-RD 'OxA-4877'))),
    (Make-Phase "3vi Z Holes" @((Get-RD 'OxA-4836'))),
    (Make-Phase "3vi Y Holes" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)
$resM1 = $eng.RunSequencePhases("Model M1: Cleal 1995 / Bayliss 1997 / Marshall M1", $m1Phases, $true, 50000, 200000)
Print-Model $resM1 @('3ii Sarsen Circle Start','UB-3821','3ii Trilithons+E First','3ii Trilithons+E Last','OxA-4840','OxA-4839','3iv Bluestone Circle First','OxA-4878','OxA-4877','OxA-4836','UB-3823')

$m2Phases = Make-PhaseList @(
    (Make-Phase "Sarsen Circle+Trilithons" @((Get-RD 'OxA-4839'), (Get-RD 'BM-46'), (Get-RD 'OxA-4838')) @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'))),
    (Make-Phase "Bluestone Circle" @((Get-RD 'OxA-4878')) @((Get-RD 'OxA-4900'))),
    (Make-Phase "Bluestone Horseshoe" @((Get-RD 'OxA-4877'))),
    (Make-Phase "Z Holes" @((Get-RD 'OxA-4836'))),
    (Make-Phase "Y Holes" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)
$resM2 = $eng.RunSequencePhases("Model M2: Case 1997 / Marshall M2 (Residuality TPQs)", $m2Phases, $true, 50000, 200000)
Print-Model $resM2 @('Sarsen Circle+Trilithons Start','OxA-4839','OxA-4838','OxA-4878','OxA-4877','OxA-4836','UB-3823')

$m3Phases = Make-PhaseList @(
    (Make-Phase "Sarsen Circle+Trilithons" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'))),
    (Make-Phase "Pit WA2448 + Stonehole E" @((Get-RD 'OxA-4839'), (Get-RD 'BM-46'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'))),
    (Make-Phase "Bluestone Circle" @((Get-RD 'OxA-4878')) @((Get-RD 'OxA-4900'), (Get-RD 'OxA-4901'))),
    (Make-Phase "Bluestone Horseshoe" @((Get-RD 'OxA-4877'))),
    (Make-Phase "Z Holes" @((Get-RD 'OxA-4836'))),
    (Make-Phase "Y Holes" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)
$resM3 = $eng.RunSequencePhases("Model M3: Marshall 2012 M3 / PP 2020 Table 11.5 (WA 2448 split)", $m3Phases, $true, 50000, 200000)
Print-Model $resM3 @('Sarsen Circle+Trilithons Start','UB-3821','OxA-4840','OxA-4839','OxA-4838','OxA-4878','OxA-4877','OxA-4836','UB-3823')

# ============================================================================
# 4. FIVE-STAGE MODELS: Darvill 2012 (M4) & Parker Pearson 2020/2022 (M5)
# ============================================================================
$ditchArr = @($ditchAll9)
$m4Phases = Make-PhaseList @(
    (Make-Phase "Stage 1" ($ditchArr + @((Get-RD 'OxA-18036'), (Get-RD 'SUERC-30410')))),
    (Make-Phase "Stage 2" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'))),
    (Make-Phase "Stage 3" @((Get-RD 'OxA-4839'), (Get-RD 'BM-46'), $combBeaker, (Get-RD 'OxA-4884'), $combPit056)),
    (Make-Phase "Stage 4" @((Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'), (Get-RD 'OxA-4877'))),
    (Make-Phase "Stage 5" @((Get-RD 'OxA-4836'), (Get-RD 'UB-3822'), (Get-RD 'UB-3823'), (Get-RD 'UB-3824')))
)
$resM4Seq = $eng.RunSequencePhases("Model M4-Seq: Darvill et al. 2012 (5 Stages, Sequential w/ Gaps)", $m4Phases, $false, 60000, 250000)
Print-Model $resM4Seq @('Stage 1 Start','Stage 1 End','Stage 2 Start','Stage 2 End','Stage 3 Start','Stage 3 End','Stage 4 Start','Stage 4 End','Stage 5 Start','Stage 5 End','UB-3789','UB-3794','OxA-4838','OxA-4900','UB-3824')

$resM4Contig = $eng.RunSequencePhases("Model M4-Contig: Darvill et al. 2012 (5 Stages, Contiguous/No Gaps)", $m4Phases, $true, 60000, 250000)
Print-Model $resM4Contig @('Stage 1 Start','Transition Stage 1 -> Stage 2','Transition Stage 2 -> Stage 3','Transition Stage 3 -> Stage 4','Transition Stage 4 -> Stage 5','Stage 5 End')

$m5PhasesCore = Make-PhaseList @(
    (Make-Phase "Stage 1" ($ditchArr + @((Get-RD 'OxA-18036'), $combBurial007, (Get-RD 'SUERC-42882')))),
    (Make-Phase "Stage 2" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'))),
    (Make-Phase "Stage 3" @((Get-RD 'OxA-4839'), (Get-RD 'BM-46'), $combBeaker, (Get-RD 'OxA-4884'), $combPit056)),
    (Make-Phase "Stage 4" @((Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'), (Get-RD 'OxA-4877'))),
    (Make-Phase "Stage 5" @((Get-RD 'OxA-4836'), (Get-RD 'UB-3822'), (Get-RD 'UB-3823'), (Get-RD 'UB-3824')))
)
$resM5Core = $eng.RunSequencePhases("Model M5a: Parker Pearson 2020/2022 (Table 11.7/2.1, Core Stage 1)", $m5PhasesCore, $false, 60000, 250000)
Print-Model $resM5Core @('Stage 1 Start','Stage 1 End','Stage 2 Start','Stage 2 End','Stage 3 Start','Stage 3 End','Stage 4 Start','Stage 4 End','Stage 5 Start','Stage 5 End')

$m5PhasesFullCrem = Make-PhaseList @(
    (Make-Phase "Stage 1" ($ditchArr + $cremDates)),
    (Make-Phase "Stage 2" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'))),
    (Make-Phase "Stage 3" @((Get-RD 'OxA-4839'), (Get-RD 'BM-46'), $combBeaker, (Get-RD 'OxA-4884'), $combPit056)),
    (Make-Phase "Stage 4" @((Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'), (Get-RD 'OxA-4877'))),
    (Make-Phase "Stage 5" @((Get-RD 'OxA-4836'), (Get-RD 'UB-3822'), (Get-RD 'UB-3823'), (Get-RD 'UB-3824')))
)
$resM5Crem = $eng.RunSequencePhases("Model M5b: Parker Pearson 2020/2022 (Full Willis 2016 Cremations in Stage 1)", $m5PhasesFullCrem, $false, 60000, 250000)
Print-Model $resM5Crem @('Stage 1 Start','Stage 1 End','Stage 2 Start','Stage 2 End','Stage 3 Start','Stage 3 End','Stage 4 Start','Stage 4 End','Stage 5 Start','Stage 5 End')

# ============================================================================
# 5. MODEL M6: STRICT TAPHONOMIC & QUALITY-AUDITED MODEL (chronology.sarsen.org)
# ============================================================================
$soundArr = @($ditchSound5)
$m6Phases = Make-PhaseList @(
    (Make-Phase "Stage 1 (Ditch Sound)" $soundArr),
    (Make-Phase "Stage 2 (Sarsens)" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840')) @((Get-RD 'OxA-V-2232-51'))),
    (Make-Phase "Stage 3 (Avenue/WA2448/E)" @((Get-RD 'OxA-4839'), (Get-RD 'OxA-4838'), $combBeakerOx, (Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056) @((Get-RD 'OxA-4837'), (Get-RD 'OxA-4901'))),
    (Make-Phase "Stage 4 (Bluestones)" @((Get-RD 'OxA-4878'), (Get-RD 'OxA-4877')) @((Get-RD 'OxA-4900'))),
    (Make-Phase "Stage 5a (Z Holes)" @((Get-RD 'OxA-4836'))),
    (Make-Phase "Stage 5b (Y Holes)" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)
$resM6 = $eng.RunSequencePhases("Model M6: Strict Taphonomic Audit (6 Stages, Curated/Residual TPQs, Sound Ditch)", $m6Phases, $false, 60000, 250000)
Print-Model $resM6 @('Stage 1 (Ditch Sound) Start','Stage 1 (Ditch Sound) End','Stage 2 (Sarsens) Start','Stage 2 (Sarsens) End','Stage 3 (Avenue/WA2448/E) Start','Stage 3 (Avenue/WA2448/E) End','Stage 4 (Bluestones) Start','Stage 4 (Bluestones) End','Stage 5a (Z Holes) Start','Stage 5a (Z Holes) End','Stage 5b (Y Holes) Start','Stage 5b (Y Holes) End')

$m6bPhases = Make-PhaseList @(
    (Make-Phase "Stage 1 (Ditch+Crem)" ($soundArr + $cremDates)),
    (Make-Phase "Stage 2-3 (Sarsen+Avenue)" @((Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4839'), (Get-RD 'OxA-4838'), $combBeakerOx, (Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056) @((Get-RD 'OxA-4837'), (Get-RD 'OxA-4901'))),
    (Make-Phase "Stage 4 (Bluestones)" @((Get-RD 'OxA-4878'), (Get-RD 'OxA-4877')) @((Get-RD 'OxA-4900'))),
    (Make-Phase "Stage 5a (Z Holes)" @((Get-RD 'OxA-4836'))),
    (Make-Phase "Stage 5b (Y Holes)" @((Get-RD 'UB-3823')) @((Get-RD 'UB-3824'), (Get-RD 'UB-3822')))
)
$resM6b = $eng.RunSequencePhases("Model M6b: Merged Sarsen-Avenue (4+1 Stages, Strict TPQs)", $m6bPhases, $false, 60000, 250000)
Print-Model $resM6b @('Stage 1 (Ditch+Crem) Start','Stage 1 (Ditch+Crem) End','Stage 2-3 (Sarsen+Avenue) Start','Stage 2-3 (Sarsen+Avenue) End','Stage 4 (Bluestones) Start','Stage 4 (Bluestones) End','Stage 5a (Z Holes) Start','Stage 5a (Z Holes) End','Stage 5b (Y Holes) Start','Stage 5b (Y Holes) End')

# ============================================================================
# 6. AVENUE & BLUESTONEHENGE COMPARISON (Allen 2016 / PP 2020)
# ============================================================================
$bshDates = @('OxA-20351','OxA-20357','OxA-21278','SUERC-23207','SUERC-26460','SUERC-27051','SUERC-32162') | ForEach-Object { Get-RD $_ }
$resBsh = $eng.RunSequencePhases("Bluestonehenge (All 7 dates, IntCal20)", (Make-PhaseList @((Make-Phase "Bluestonehenge" $bshDates))), $false, 30000, 150000)
Print-Model $resBsh @('Bluestonehenge Start','Bluestonehenge First','Bluestonehenge Last','Bluestonehenge End','SUERC-26460')

$avePhases = Make-PhaseList @(
    (Make-Phase "Avenue Construction" @((Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056)),
    (Make-Phase "Avenue Re-cut" @((Get-RD 'HAR-2013'), (Get-RD 'BM-1164')))
)
$resAve = $eng.RunSequencePhases("Stonehenge Avenue (Construction -> Re-cut, IntCal20)", $avePhases, $false, 40000, 200000)
Print-Model $resAve @('Avenue Construction Start','Avenue Construction End','Avenue Re-cut Start','Avenue Re-cut End')

# ============================================================================
# 7. DATA-DRIVEN UNCONSTRAINED SPD (Model M7): What clusters exist without priors?
# ============================================================================
$structAll = @(
    $ditchSound5[0], $ditchSound5[1], $ditchSound5[2], $ditchSound5[3], $ditchSound5[4],
    (Get-RD 'UB-3789'), (Get-RD 'UB-3794'),
    (Get-RD 'UB-3821'), (Get-RD 'OxA-4840'), (Get-RD 'OxA-4837'), (Get-RD 'OxA-4838'),
    (Get-RD 'OxA-4839'), (Get-RD 'OxA-4884'), (Get-RD 'OxA-4905'), $combPit056,
    (Get-RD 'OxA-4901'), (Get-RD 'OxA-4900'), (Get-RD 'OxA-4878'), (Get-RD 'OxA-4877'),
    (Get-RD 'HAR-2013'), (Get-RD 'BM-1164'), (Get-RD 'I-2384'),
    (Get-RD 'OxA-4836'), (Get-RD 'UB-3824'), (Get-RD 'UB-3822'), (Get-RD 'UB-3823'), (Get-RD 'I-2445')
)
$allActivity = $structAll + $cremDates + @((Get-RD 'OxA-17958'), $combBeakerOx, (Get-RD 'OxA-V-2232-51'), (Get-RD 'OxA-V-2232-50'), (Get-RD 'SUERC-32164'), (Get-RD 'SUERC-32160'))

Write-Host "`n======================================================================"
Write-Host "MODEL M7: DATA-DRIVEN UNCONSTRAINED SPD (50-year bins, 3400-1300 cal BC)"
Write-Host "  (Expected count of dated events per 50-year bin, NO phase boundaries)"
Write-Host "----------------------------------------------------------------------"
Write-Host ("{0,-12} | {1,12} | {2,14} | {3}" -f "Cal BC Bin", "Structural", "All Activity", "Activity Bar (All)")
for ($y = 3350; $y -ge 1350; $y -= 50) {
    $sSum = 0.0; $aSum = 0.0
    for ($yr = $y; $yr -gt $y - 50; $yr--) {
        $idx = $yr - $eng.LoBC
        foreach ($d in $structAll) { $sSum += $d.UnmodProb[$idx] }
        foreach ($d in $allActivity) { $aSum += $d.UnmodProb[$idx] }
    }
    $barLen = [math]::Min(45, [int][math]::Round($aSum * 4.0))
    $bar = "#" * $barLen
    Write-Host ("{0}-{1,-4} | {2,12:F2} | {3,14:F2} | {4}" -f $y, ($y-50), $sSum, $aSum, $bar)
}

Write-Host "`n--- Key Inter-Feature Ordering Probabilities (Unconstrained IntCal20) ---"
Write-Host ("  P(Sarsen Circle UB-3821 older than Trilithon OxA-4840)     = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'UB-3821').UnmodProb, (Get-RD 'OxA-4840').UnmodProb) * 100))
Write-Host ("  P(Trilithon OxA-4840 older than Pit WA2448 OxA-4839)       = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4840').UnmodProb, (Get-RD 'OxA-4839').UnmodProb) * 100))
Write-Host ("  P(Sarsen Circle UB-3821 older than Stonehole E OxA-4838)   = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'UB-3821').UnmodProb, (Get-RD 'OxA-4838').UnmodProb) * 100))
Write-Host ("  P(Stonehole E OxA-4837 older than Stonehole E OxA-4838)    = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4837').UnmodProb, (Get-RD 'OxA-4838').UnmodProb) * 100))
Write-Host ("  P(Bluestone Circle OxA-4900 older than 40c canid OxA-4878) = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4900').UnmodProb, (Get-RD 'OxA-4878').UnmodProb) * 100))
Write-Host ("  P(Bluestone Circle OxA-4878 older than Horseshoe OxA-4877) = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4878').UnmodProb, (Get-RD 'OxA-4877').UnmodProb) * 100))
Write-Host ("  P(Z Hole OxA-4836 older than Y Hole UB-3823)               = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4836').UnmodProb, (Get-RD 'UB-3823').UnmodProb) * 100))
Write-Host ("  P(Z Hole OxA-4836 older than oldest Y Hole UB-3824)        = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4836').UnmodProb, (Get-RD 'UB-3824').UnmodProb) * 100))
Write-Host ("  P(Avenue OxA-4884 older than Bluestonehenge End)           = {0:F1}%" -f ($eng.ProbOlder((Get-RD 'OxA-4884').UnmodProb, $resBsh.Posteriors["Bluestonehenge End"]) * 100))
