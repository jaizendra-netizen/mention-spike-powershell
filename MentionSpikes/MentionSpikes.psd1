@{
RootModule = 'MentionSpikes.psm1'
ModuleVersion = '1.0.0'
GUID = '1b227116-79db-47ea-b48a-aa006a636baf'
Author = 'OneGTMLab'
CompanyName = 'OneGTMLab'
Copyright = '(c) 2026 OneGTMLab. MIT licensed.'
Description = 'Find spike days in a daily mentions CSV exported from your social listening tool: each day is compared with the mean and standard deviation of the previous days. Offline.'
PowerShellVersion = '5.1'
FunctionsToExport = 'Get-MentionSpike'
CmdletsToExport = @()
VariablesToExport = @()
AliasesToExport = @()
PrivateData = @{
    PSData = @{
        Tags = 'social-listening', 'mentions', 'spike', 'anomaly', 'csv', 'gtm', 'onegtmlab'
        LicenseUri = 'https://github.com/jaizendra-netizen/mention-spike-powershell/blob/main/LICENSE'
        ProjectUri = 'https://www.onegtmlab.dev/glossary/social-listening'
        ReleaseNotes = 'First release.'
    }
}
}
