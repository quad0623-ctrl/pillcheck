# 5) Deploy (or update) the Cloud Run service.
#    4 vCPU / 4 GiB per instance, at most 1 instance (the server queues up to 10 photos itself, MODEL_QUEUE_MAX),
#    scale to zero when idle, request-based billing (the default), 300 s request timeout.
#   powershell -ExecutionPolicy Bypass -File deploy\cloudrun\05_deploy.ps1
. "$PSScriptRoot\config.ps1"

$deploy = @(
    'run', 'deploy', $SERVICE,
    '--image', $IMAGE,
    '--region', $REGION,
    '--service-account', $RUN_SA,
    '--allow-unauthenticated',
    '--port', '8080',
    '--cpu', '4', '--memory', '4Gi',
    '--concurrency', '10', '--min-instances', '0', '--max-instances', '1',
    '--timeout', '300', '--cpu-boost', '--execution-environment', 'gen2',
    # PyTorch threads = the vCPUs Cloud Run gives us
    '--set-env-vars', 'OMP_NUM_THREADS=4,MKL_NUM_THREADS=4,PC_LLM_DISABLE=1',
    '--add-volume', "name=national,type=cloud-storage,bucket=$BUCKET,readonly=true",
    '--add-volume-mount', 'volume=national,mount-path=/mnt/national'
)
if (GOk secrets describe $SECRET) {
    $deploy += @('--set-secrets', "PC_DUR_KEY=${SECRET}:latest")
} else {
    Write-Host '!! no DUR key yet: the server starts with DUR off (run 04_set_dur_key.ps1 later)'
}
G @deploy

$url = (& gcloud run services describe $SERVICE --region $REGION --format 'value(status.url)')
Write-Host "== $url"
Write-Host '== first request after idle waits for the models to load'
curl.exe -s --max-time 300 "$url/v1/health"
Write-Host ''
