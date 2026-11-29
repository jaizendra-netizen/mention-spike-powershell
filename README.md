# MentionSpikes

PowerShell module. Give it a CSV of daily mention counts that you exported from your social listening tool and it lists the days that stand out from the days before them. It reads one file you give it, looks nothing up and never sends anything.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [social listening](https://www.onegtmlab.dev/glossary/social-listening).

## Install

```
Install-Module MentionSpikes
```

## Use

The CSV has two columns, date (yyyy-mm-dd) and mentions (a non-negative whole number). Several rows for one date are summed, and days missing between the first and last date count as 0 mentions. Each day that has a full window of earlier days is compared with the mean and the population standard deviation of the previous -Window days (default 7, set by you). A day is a spike when mentions are greater than mean + Threshold x standard deviation and greater than 0; Threshold defaults to 2.0 and is set by you, it is not a rule from any tool. When the standard deviation is 0 a day is a spike only when mentions are greater than the mean. Averages and means are shown to 1 decimal. Errors (missing file, missing column, bad date or count with its data row number, fewer days than Window + 1, bad Window or Threshold) throw a clear message. The function also returns an object with DaysCovered, TotalMentions, DailyAverage, HighestDay, Spikes and Report.

```
$ pwsh -NoProfile -Command "Import-Module ./MentionSpikes; (Get-MentionSpike -Path sample.csv).Report"
Days covered: 13 (2026-03-01 to 2026-03-13)
Total mentions: 173
Daily average: 13.3
Highest day: 2026-03-13 (40)
Window: 7 days, threshold: 2.0 standard deviations (set by you)
Spikes: 2
2026-03-09  31  window mean 10.4  stddev 1.3
2026-03-13  40  window mean 12.1  stddev 8.6
```

## Test

```
pwsh -NoProfile -File tests/Test-MentionSpikes.ps1
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.
