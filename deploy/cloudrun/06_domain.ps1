# 6) api.sianlab.kr -> the Cloud Run service (Cloud Run domain mapping, free; preview feature).
#    First run: if sianlab.kr is not verified yet, Search Console opens in the browser (with Cloudflare DNS it can
#    add the TXT record itself). Then run this script again and add the CNAME it prints (Cloudflare: DNS only).
#    Uses the Cloud Run API directly: `gcloud beta run domain-mappings` needs the beta component, and installing it
#    under Program Files needs an administrator shell.
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\06_domain.ps1
. "$PSScriptRoot\config.ps1"
$base = ($DOMAIN -split '\.', 2)[1]          # sianlab.kr

$verified = & gcloud domains list-user-verified --format 'value(id)'
if (-not ($verified -contains $base)) {
    Write-Host "== $base is not verified yet: opening Search Console"
    & gcloud domains verify $base
    Write-Host 'After the domain is verified, run this script again.'
    exit 1
}

$tok = (& gcloud auth print-access-token).Trim()
$h = @{ Authorization = "Bearer $tok" }
$api = "https://$REGION-run.googleapis.com/apis/domains.cloudrun.com/v1/namespaces/$PROJECT/domainmappings"
try { $m = Invoke-RestMethod -Uri "$api/$DOMAIN" -Headers $h }
catch {
    $body = @{ apiVersion = 'domains.cloudrun.com/v1'; kind = 'DomainMapping'
               metadata = @{ name = $DOMAIN; namespace = $PROJECT }
               spec = @{ routeName = $SERVICE; certificateMode = 'AUTOMATIC' } } | ConvertTo-Json -Depth 5
    Invoke-RestMethod -Method Post -Uri $api -Headers $h -ContentType 'application/json' -Body $body | Out-Null
    Start-Sleep -Seconds 5
    $m = Invoke-RestMethod -Uri "$api/$DOMAIN" -Headers $h
}
Write-Host "== DNS record(s) to add at the registrar for $DOMAIN (Cloudflare: Proxy status = DNS only)"
$m.status.resourceRecords | Format-Table type, name, rrdata -AutoSize
Write-Host '== status'
$m.status.conditions | Format-Table type, status, message -AutoSize
Write-Host 'The HTTPS certificate is issued automatically 15-60 min after the DNS record works. Run again to see the status.'
