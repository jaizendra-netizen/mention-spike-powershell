$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..' 'MentionSpikes' 'MentionSpikes.psd1') -Force
$script:fail = 0
function Check([string]$name, [bool]$ok) { if ($ok) { "ok   $name" } else { "FAIL $name"; $script:fail++ } }
function Throws([scriptblock]$b) { try { & $b | Out-Null; $false } catch { $true } }
function ThrowsMatch([scriptblock]$b, [string]$pattern) { try { & $b | Out-Null; $false } catch { $_.Exception.Message -match $pattern } }
$csv = Join-Path $PSScriptRoot '..' 'sample.csv'
$tmp = [System.IO.Path]::GetTempPath()
$f = Join-Path $tmp 'ms_t.csv'

# README example. 03-01..03-13 is 13 days; 03-09 has two rows (9 + 22 = 31); 03-10 is missing so it counts 0.
# total = 70 (days 1-7) + 11 + 31 + 0 + 12 + 9 + 40 = 173; 173 / 13 = 13.3
# Day 03-09: window 03-02..03-08 = 12,10,10,8,12,10,11: sum 73, mean 10.43; sum of squared deviations 11.71 / 7 = 1.67, sd 1.29;
#   limit 10.43 + 2 * 1.29 = 13.0 < 31 -> spike.
# Day 03-13: window 03-06..03-12 = 12,10,11,31,0,12,9: sum 85, mean 12.14; sum of squared deviations 518.86 / 7 = 74.12, sd 8.61;
#   limit 12.14 + 17.22 = 29.4 < 40 -> spike. Day 03-08 (11) is below 10 + 2 * 1.51 = 13.02. Day 03-10 (0) is never a spike.
$r = Get-MentionSpike -Path $csv
Check 'days covered 13' ($r.DaysCovered -eq 13 -and $r.StartDate -eq '2026-03-01' -and $r.EndDate -eq '2026-03-13')
Check 'total 173 (two rows for one date are summed)' ($r.TotalMentions -eq 173)
Check 'average 13.3' ($r.DailyAverage -eq 13.3)
Check 'highest day is 2026-03-13 with 40' ($r.HighestDay -eq '2026-03-13' -and $r.HighestMentions -eq 40)
Check 'two spikes' ($r.Spikes.Count -eq 2)
Check 'first spike 2026-03-09, 31, mean 10.4, sd 1.3' ($r.Spikes[0].Date -eq '2026-03-09' -and $r.Spikes[0].Mentions -eq 31 -and $r.Spikes[0].WindowMean -eq 10.4 -and $r.Spikes[0].WindowStdDev -eq 1.3)
Check 'second spike 2026-03-13, 40, mean 12.1, sd 8.6' ($r.Spikes[1].Date -eq '2026-03-13' -and $r.Spikes[1].Mentions -eq 40 -and $r.Spikes[1].WindowMean -eq 12.1 -and $r.Spikes[1].WindowStdDev -eq 8.6)
Check 'report has the spike line' ($r.Report -match '2026-03-09  31  window mean 10.4  stddev 1.3')

# Hand-checked small case: window 4 = 2,4,4,6 -> mean 4, population variance (4+0+0+4)/4 = 2, sd 1.414; limit 4 + 2 * 1.414 = 6.83
"date,mentions`n2026-01-01,2`n2026-01-02,4`n2026-01-03,4`n2026-01-04,6`n2026-01-05,7" | Set-Content $f
$a = Get-MentionSpike -Path $f -Window 4
Check '7 > 6.83 is a spike (mean 4.0, sd 1.4)' ($a.Spikes.Count -eq 1 -and $a.Spikes[0].WindowMean -eq 4 -and $a.Spikes[0].WindowStdDev -eq 1.4)
"date,mentions`n2026-01-01,2`n2026-01-02,4`n2026-01-03,4`n2026-01-04,6`n2026-01-05,6" | Set-Content $f
Check '6 < 6.83 is not a spike' ((Get-MentionSpike -Path $f -Window 4).Spikes.Count -eq 0)
Check 'a larger threshold hides the 7' ((Get-MentionSpike -Path $f -Window 4 -Threshold 5).Spikes.Count -eq 0)

# Standard deviation 0: spike only when mentions > mean
"date,mentions`n2026-01-01,10`n2026-01-02,10`n2026-01-03,10`n2026-01-04,11" | Set-Content $f
$b = Get-MentionSpike -Path $f -Window 3
Check 'sd 0: 11 > 10 is a spike' ($b.Spikes.Count -eq 1 -and $b.Spikes[0].WindowStdDev -eq 0)
"date,mentions`n2026-01-01,10`n2026-01-02,10`n2026-01-03,10`n2026-01-04,10" | Set-Content $f
Check 'sd 0: equal to the mean is not a spike' ((Get-MentionSpike -Path $f -Window 3).Spikes.Count -eq 0)
"date,mentions`n2026-01-01,0`n2026-01-02,0`n2026-01-03,0`n2026-01-04,0" | Set-Content $f
Check 'all zero: no spike' ((Get-MentionSpike -Path $f -Window 3).Spikes.Count -eq 0)

# Errors
"date,mentions`n2026-01-01,5`n2026-02-30,5" | Set-Content $f
Check 'bad date names the row' (ThrowsMatch { Get-MentionSpike -Path $f -Window 1 } 'row 2: bad date')
"date,mentions`n2026-01-01,5`n2026-01-02,-3" | Set-Content $f
Check 'negative count names the row' (ThrowsMatch { Get-MentionSpike -Path $f -Window 1 } 'row 2: bad mentions')
"date,mentions`n2026-01-01,5`n2026-01-02,abc" | Set-Content $f
Check 'text count rejected' (ThrowsMatch { Get-MentionSpike -Path $f -Window 1 } 'row 2: bad mentions')
"date,mentions`n2026-01-01,5`n2026-01-02,1.5" | Set-Content $f
Check 'decimal count rejected' (Throws { Get-MentionSpike -Path $f -Window 1 })
"date,count`n2026-01-01,5" | Set-Content $f
Check 'missing column named' (ThrowsMatch { Get-MentionSpike -Path $f -Window 1 } 'missing column: mentions')
"date,mentions`n2026-01-01,5`n2026-01-02,6" | Set-Content $f
Check 'fewer days than Window + 1' (ThrowsMatch { Get-MentionSpike -Path $f -Window 2 } 'need at least 3')
Check 'default window 7 needs 8 days' (Throws { Get-MentionSpike -Path $f })
Check 'Window 0 rejected' (Throws { Get-MentionSpike -Path $f -Window 0 })
Check 'negative Threshold rejected' (Throws { Get-MentionSpike -Path $f -Window 1 -Threshold -1 })
"date,mentions" | Set-Content $f
Check 'header only rejected' (Throws { Get-MentionSpike -Path $f -Window 1 })
Check 'missing file rejected' (Throws { Get-MentionSpike -Path (Join-Path $tmp 'ms_nope.csv') })
Remove-Item $f
if ($script:fail) { exit 1 }
