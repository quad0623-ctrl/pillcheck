# Cloud Run 배포 순서 (2026-10-30)

Oracle 가입이 막히고, Google Cloud 결제 계정은 이미 유료 계정이라 $300 체험 크레딧이 없습니다. 그래서 VM 대신 **Cloud Run 무료 한도**에 올립니다. 전체 배경은 `docs/서버이전-실행계획-ko.md` 맨 위에 있습니다.

## 구성

| 항목 | 값 |
|---|---|
| 프로젝트 | `cool-reality-501906-n2` (My Project 52785) |
| 리전 | `us-central1` (사진 저장소 무료 한도 5 GB와 도메인 연결이 되는 리전) |
| 서버 | Cloud Run 서비스 `pillcheck`, 4 vCPU·4 GiB, 최대 1대, 요청이 없으면 0대 |
| 서버 이미지 | Artifact Registry `pillcheck/server:v0.11.11` (Cloud Build로 클라우드에서 빌드. 이 PC에 Docker 필요 없음) |
| 식약처 사진 | Cloud Storage 버킷 `cool-reality-501906-n2-national`, 서버에 읽기 전용으로 연결(`/mnt/national`) |
| DUR 키 | Secret Manager `pillcheck-dur-key` (화면·파일에 남지 않음) |
| 주소 | `https://api.sianlab.kr` (Cloud Run 도메인 매핑, HTTPS 자동) |

설정값은 모두 `config.ps1` 한 곳에 있습니다.

## 순서

| 순서 | 파일 | 누가 | 하는 일 | 시간 |
|---|---|---|---|---|
| 0 | | **유시안** | Google Cloud CLI 설치 → `gcloud init`으로 로그인, 프로젝트 `cool-reality-501906-n2` 선택 | 15분 |
| 1 | `01_prepare.ps1` | Claude | API 켜기, 서비스 계정 2개(서버용·빌드용, 필요한 권한만), Docker 저장소, 사진 버킷 | 3분 |
| 2 | `02_upload_images.ps1` | Claude | 사진 압축 파일(3.9 GB) 한 번 업로드 → 클라우드 안에서 압축 풀기 → 압축 파일 삭제 | 업로드 속도에 따라 30분~1시간 + 20분 |
| 3 | `03_build.ps1` | Claude | 코어 압축 파일 SHA256 확인 → 서버 이미지 빌드 | 10분 |
| 4 | `04_set_dur_key.ps1` | **유시안** | DUR 키 붙여넣기(화면에 안 보임) | 1분 |
| 5 | `05_deploy.ps1` | Claude | Cloud Run 배포, 첫 응답 확인 | 5분 |
| 6 | `check.sh` | Claude | 인수인계서 §7 점검 6개 + 사진당 처리 시간 | 5분 |
| 7 | `06_domain.ps1` | Claude + **유시안** | `sianlab.kr` 소유 확인(유시안: TXT 레코드 추가) → `api.sianlab.kr` 연결(유시안: DNS 레코드 추가) | 30분~1시간(인증서 발급 대기) |
| 8 | | Claude → 유시안 | 앱 v1.2.12 빌드 → Play Console 업로드 | |

2번과 3번은 동시에 돌려도 됩니다. 4번은 5번 전에 해 두면 처음부터 DUR이 켜지고, 나중에 해도 서버가 자동으로 다시 시작합니다.

실행 방법(PowerShell, 저장소 폴더에서):

```powershell
powershell -ExecutionPolicy Bypass -File deploy\cloudrun\01_prepare.ps1
```

점검(Git Bash):

```bash
PC_APP="$LOCALAPPDATA/pillcheck-cloudrun/build/pillcheck" PC_PY=python bash deploy/cloud/check.sh <서버 주소>
```

## 유시안이 직접 할 일

1. **CLI 설치·로그인:** [cloud.google.com/sdk/docs/install](https://cloud.google.com/sdk/docs/install) → Windows 설치 파일 → 마지막에 `gcloud init` → 브라우저 로그인 → 프로젝트 `cool-reality-501906-n2`
2. **DUR 키:** `powershell -ExecutionPolicy Bypass -File deploy\cloudrun\04_set_dur_key.ps1` 실행 → 키 붙여넣기 → Enter
3. **도메인 소유 확인:** `06_domain.ps1`을 처음 돌리면 Search Console이 열립니다. 거기 나온 **TXT 레코드**를 `sianlab.kr` DNS에 추가하고 **확인**을 누릅니다.
4. **DNS 레코드:** `06_domain.ps1`이 알려 주는 레코드(보통 `api` → `ghs.googlehosted.com.` CNAME)를 추가합니다. **Cloudflare를 쓰면 프록시를 끄고(회색 구름, DNS only)** 추가해야 합니다. 켜 두면 인증서 발급이 안 되고 100초가 넘는 요청이 끊깁니다.

## 비용 (추정, 서버 실측 후 다시 계산)

- 무료 한도(결제 계정당, 매달): vCPU 18만 초, 메모리 36만 GiB초, 요청 200만 건. 같은 결제 계정의 Firebase 프로젝트와 함께 씁니다(이번 달 Firebase 사용액 ₩1 수준이라 영향 없음).
- 사진 1장에 4 vCPU로 30초라고 가정하면 1장에 120 vCPU초 → **월 약 1,500장까지 0원**. 넘으면 1장에 약 5원.
- 사진 버킷 4.2 GB: 무료 한도 5 GB 안. 처음 올릴 때 파일 6만 8천 개를 쓰는 작업 비용이 한 번 약 500원.
- 서버 이미지: 무료 0.5 GB를 조금 넘어 월 수십 원.
- 안전장치: 결제 → Budgets & caps에서 이 프로젝트만 월 ₩5,000 예산과 알림(상한이 있으면 상한도).

## 알아 둘 점

- **첫 요청 지연:** 요청이 한동안 없으면 서버가 0대로 꺼집니다. 다음 요청은 모델을 불러오는 시간(수십 초)을 더 기다립니다. 앱 대기 시간 150초 안에 들어오는지 `check.sh`로 확인합니다.
- **사라지는 파일:** `data/` 안의 `dur_cache.json`, `reader_log.jsonl`, `feedback.jsonl`은 서버가 꺼질 때 지워집니다. 캐시와 기록일 뿐 판정에는 영향이 없습니다. 피드백을 계속 모으려면 나중에 버킷에 쓰도록 바꿉니다.
- **요청 제한:** VM의 nginx 대신 "최대 1대, 동시 10건"이 한도입니다. 서버가 사진 대기열이 10건을 넘으면 503을 돌려줍니다.
- **도메인 매핑은 Google의 미리보기(preview) 기능**입니다. 지금 규모에서는 문제없고, 문제가 생기면 Oracle·VM으로 옮기면 됩니다.

## 끄기·옮기기

- 서버 끄기: `gcloud run services delete pillcheck --region us-central1`
- Oracle이나 VM으로 옮길 때: `deploy/cloud/`의 VM 스크립트로 새 서버를 만들고, `check.sh` 통과 후 `api.sianlab.kr` DNS를 새 서버 IP로 바꾼 뒤, 하루 지나 Cloud Run 서비스·버킷·이미지를 지웁니다.
