$tokens = $null
$errors = $null
[System.Management.Automation.Language.Parser]::ParseFile('SBS-DUBLIN/api-dublin-leads.ps1',[ref]$tokens,[ref]$errors) | Out-Null
if ($errors) {
    $errors | ForEach-Object {
        Write-Host "Message: $($_.Message)" -ForegroundColor Yellow
        Write-Host "StartLine: $($_.Extent.StartLineNumber), StartColumn: $($_.Extent.StartColumnNumber)" -ForegroundColor Yellow
        Write-Host "EndLine: $($_.Extent.EndLineNumber), EndColumn: $($_.Extent.EndColumnNumber)" -ForegroundColor Yellow
        Write-Host "Extent: $($_.Extent.Text)" -ForegroundColor Gray
        Write-Host "" 
    }
} else {
    Write-Host 'No parse errors.'
}
