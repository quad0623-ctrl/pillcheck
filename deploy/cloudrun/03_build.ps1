# 3) Server image: check the core zip, unpack it next to the Dockerfile, build on Cloud Build, push to Artifact Registry.
#    The unpacked folder stays in %LOCALAPPDATA%\pillcheck-cloudrun\build (check.sh uses its eval/ folder).
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\03_build.ps1
. "$PSScriptRoot\config.ps1"

Write-Host "== SHA256 of the core zip"
$sha = (Get-FileHash $CORE_ZIP -Algorithm SHA256).Hash.ToLower()
if ($sha -ne $CORE_SHA) { throw "SHA256 mismatch: $sha (expected $CORE_SHA)" }

Write-Host "== unpack to $BUILD_DIR"
if (Test-Path $BUILD_DIR) { Remove-Item $BUILD_DIR -Recurse -Force }
New-Item -ItemType Directory -Force $BUILD_DIR | Out-Null
Expand-Archive $CORE_ZIP -DestinationPath $BUILD_DIR
Copy-Item "$PSScriptRoot\Dockerfile" $BUILD_DIR
# the image does not need the test photos and old results
Set-Content "$BUILD_DIR\.gcloudignore" "pillcheck/eval/`npillcheck/docs/" -Encoding ascii

Write-Host "== build $IMAGE (about 10 min)"
G builds submit $BUILD_DIR --config "$PSScriptRoot\cloudbuild-image.yaml" `
    --service-account "projects/$PROJECT/serviceAccounts/$BUILD_SA" `
    --substitutions "_IMAGE=$IMAGE"
