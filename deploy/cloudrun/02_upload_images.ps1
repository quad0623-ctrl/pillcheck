# 2) Official photos: upload the 3.9 GB zip once, unpack it inside Google Cloud, delete the zip from the bucket.
#    The upload time depends on the PC's upload speed (10 Mbps: about 1 hour).
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\02_upload_images.ps1
. "$PSScriptRoot\config.ps1"
$zipName = Split-Path $IMG_ZIP -Leaf

Write-Host "== SHA256 of $zipName"
$sha = (Get-FileHash $IMG_ZIP -Algorithm SHA256).Hash.ToLower()
if ($sha -ne $IMG_SHA) { throw "SHA256 mismatch: $sha (expected $IMG_SHA)" }

Write-Host "== upload to gs://$BUCKET/incoming/"
G storage cp $IMG_ZIP "gs://$BUCKET/incoming/$zipName"

Write-Host "== unpack in Cloud Build (about 10-20 min)"
G builds submit --no-source --config "$PSScriptRoot\cloudbuild-unzip.yaml" `
    --service-account "projects/$PROJECT/serviceAccounts/$BUILD_SA" `
    --substitutions "_BUCKET=$BUCKET,_ZIP=$zipName,_SHA=$IMG_SHA"

Write-Host "== remove the zip from the bucket (keeps storage under the 5 GB free tier)"
G storage rm "gs://$BUCKET/incoming/$zipName"
G storage du --summarize --readable-sizes "gs://$BUCKET"
