# Shared settings for the Cloud Run scripts (dot-sourced by every script in this folder).
# us-central1: Cloud Storage free tier (US regions only) and Cloud Run domain mapping are both available there.

$PROJECT = 'cool-reality-501906-n2'          # Google Cloud project "My Project 52785"
$REGION  = 'us-central1'
$SERVICE = 'pillcheck'
$DOMAIN  = 'api.sianlab.kr'
$VERSION = 'v0.11.11'

$REPO    = 'pillcheck'                                            # Artifact Registry (Docker)
$IMAGE   = "$REGION-docker.pkg.dev/$PROJECT/$REPO/server:$VERSION"
$BUCKET  = "$PROJECT-national"                                    # official photos, mounted read-only at /mnt/national
$SECRET  = 'pillcheck-dur-key'
$RUN_SA   = "pillcheck-run@$PROJECT.iam.gserviceaccount.com"      # identity of the server
$BUILD_SA = "pillcheck-build@$PROJECT.iam.gserviceaccount.com"    # identity of Cloud Build

$DOWNLOADS = Join-Path $env:USERPROFILE 'Downloads'
$CORE_ZIP  = Join-Path $DOWNLOADS 'pillcheck_server_v0.11.11_core.zip'
$IMG_ZIP   = Join-Path $DOWNLOADS 'pillcheck_national_images_v0.11.8-001.zip'
$CORE_SHA  = '76c696d452c23ee79ba0d45b387686452d93b266eea35f03dbc8f347ed224a5f'
$IMG_SHA   = '951ec68a921c2d644235b047a92115b112ac8d1790439956f028e4b0345a4794'
$BUILD_DIR = Join-Path $env:LOCALAPPDATA 'pillcheck-cloudrun\build'   # unpacked core zip (also used by check.sh)

$env:CLOUDSDK_CORE_DISABLE_PROMPTS = '1'   # scripts never wait for a y/N answer

# Run gcloud; stop the script when it fails.
function G {
    & gcloud @args
    if ($LASTEXITCODE -ne 0) { throw "gcloud $($args -join ' ') failed (exit $LASTEXITCODE)" }
}

# True when the gcloud command succeeds (used for "does it exist already?").
function GOk {
    & gcloud @args 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}
