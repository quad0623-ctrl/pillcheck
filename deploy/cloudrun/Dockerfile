# PillCheck server v0.11.11 for Cloud Run (CPU only).
# 03_build.ps1 puts this file next to the unpacked core zip (pillcheck/) and builds it on Cloud Build.
# Same install as HANDOVER_KO_v0.11.11 section 4: Python 3.13, CPU PyTorch 2.6, requirements-lock.txt.
FROM python:3.13-slim-bookworm

ENV PYTHONIOENCODING=utf-8 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

RUN apt-get update \
 && apt-get install -y --no-install-recommends libglib2.0-0 libgomp1 \
 && rm -rf /var/lib/apt/lists/*

RUN pip install torch==2.6.0 torchvision==0.21.0 --index-url https://download.pytorch.org/whl/cpu
COPY pillcheck/requirements-lock.txt /tmp/requirements-lock.txt
RUN pip install -r /tmp/requirements-lock.txt

COPY pillcheck/ /app/
WORKDIR /app
# data/ gets dur_cache.json, reader_log.jsonl and feedback.jsonl. On Cloud Run they live in memory and are
# lost when the instance stops (a cache and logs; nothing the answers depend on).
RUN useradd -r -m -u 10001 pillcheck && chown -R pillcheck /app/data
USER pillcheck

# The official photos come from the Cloud Storage bucket that 05_deploy.ps1 mounts at /mnt/national.
ENV PC_NATIONAL_IMAGES=/mnt/national/images \
    PC_NATIONAL_FACES=/mnt/national/faces448 \
    PC_LLM_DISABLE=1

# One worker: the models load once per process and the photo queue is per process (run_server.sh).
# Cloud Run sets PORT (8080).
CMD exec python -m uvicorn server.main:app --host 0.0.0.0 --port ${PORT:-8080} --workers 1
