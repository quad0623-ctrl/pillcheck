# 1) One-time project setup: APIs, two service accounts with only the roles they need,
#    the Docker repository and the photo bucket. Safe to run again (skips what exists).
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\01_prepare.ps1
. "$PSScriptRoot\config.ps1"

Write-Host "== project $PROJECT"
G config set project $PROJECT
G services enable run.googleapis.com artifactregistry.googleapis.com cloudbuild.googleapis.com `
    secretmanager.googleapis.com storage.googleapis.com iam.googleapis.com

Write-Host "== service accounts"
foreach ($sa in @(@('pillcheck-run', 'PillCheck server'), @('pillcheck-build', 'PillCheck image build'))) {
    if (-not (GOk iam service-accounts describe "$($sa[0])@$PROJECT.iam.gserviceaccount.com")) {
        G iam service-accounts create $sa[0] --display-name $sa[1]
    }
}
# Cloud Build: write logs, push the image, read the uploaded source and unpack the photos into the bucket
foreach ($role in 'roles/logging.logWriter', 'roles/artifactregistry.writer', 'roles/storage.objectAdmin') {
    G projects add-iam-policy-binding $PROJECT --member "serviceAccount:$BUILD_SA" --role $role --condition None --format none
}

Write-Host "== Docker repository $REPO ($REGION)"
if (-not (GOk artifacts repositories describe $REPO --location $REGION)) {
    G artifacts repositories create $REPO --repository-format docker --location $REGION `
        --description 'PillCheck server images'
}

Write-Host "== photo bucket gs://$BUCKET ($REGION, private)"
if (-not (GOk storage buckets describe "gs://$BUCKET")) {
    G storage buckets create "gs://$BUCKET" --location $REGION --default-storage-class STANDARD `
        --uniform-bucket-level-access --public-access-prevention
}
# the server only reads the photos
G storage buckets add-iam-policy-binding "gs://$BUCKET" --member "serviceAccount:$RUN_SA" `
    --role roles/storage.objectViewer --format none

Write-Host "== done"
