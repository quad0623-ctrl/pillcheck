# 4) DUR key (run by the key owner, not by Claude): typed with the input hidden, stored in Secret Manager,
#    never written to the repo or shown on screen. If the server already runs, it restarts with DUR on.
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\04_set_dur_key.ps1
. "$PSScriptRoot\config.ps1"

$secure = Read-Host 'Paste the DUR service key (data.go.kr) and press Enter. Nothing will show' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try { $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim() }
finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
if (-not $key) { throw 'empty key' }

$tmp = [IO.Path]::GetTempFileName()
try {
    [IO.File]::WriteAllText($tmp, $key)      # no newline at the end
    if (GOk secrets describe $SECRET) {
        G secrets versions add $SECRET --data-file $tmp --format none
    } else {
        G secrets create $SECRET --replication-policy automatic --data-file $tmp --format none
    }
} finally {
    Remove-Item $tmp -Force
    $key = $null
}
G secrets add-iam-policy-binding $SECRET --member "serviceAccount:$RUN_SA" `
    --role roles/secretmanager.secretAccessor --format none
Write-Host "== key saved (secret $SECRET)"

if (GOk run services describe $SERVICE --region $REGION) {
    Write-Host '== server restarts with DUR on'
    G run services update $SERVICE --region $REGION --update-secrets "PC_DUR_KEY=${SECRET}:latest"
}
