# 클라우드 서버 설치 순서 (준비 완료본, 2026-10-27)

전체 계획과 판단 기준은 `docs/서버이전-실행계획-ko.md`에 있습니다. 이 문서는 실제로 누르고 실행할 순서만 담았습니다.

## 이 폴더

| 파일 | 어디서 실행 | 하는 일 |
|---|---|---|
| `00_upload.sh` | 이 PC (Claude) | 서버 접속 확인, 스크립트·압축 파일 2개 업로드, SHA256 비교 |
| `01_setup.sh` | 서버 (Claude) | 방화벽, Python 3.13, CPU PyTorch, 압축 해제, systemd, nginx(HTTP), 첫 사진 예열, 메모리 측정 |
| `02_set_dur_key.sh` | 서버 (**유시안 직접**) | DUR 키를 화면에 보이지 않게 입력 → 재시작 → DUR 확인 |
| `03_https.sh` | 서버 (**유시안 직접**) | Let's Encrypt 인증서. 이메일 입력과 약관 동의를 본인이 함 |
| `check.sh` | 서버 (Claude) | 인수인계서 §7 점검 6개 + 사진당 처리 시간 |
| `SHA256SUMS.txt` | | 압축 파일 지문(이 PC에서 계산) |

준비된 것
- SSH 키: `C:\Users\USER\.ssh\pillcheck_server`(개인 키, 공유 금지), `pillcheck_server.pub`(공개 키)
- 압축 파일: `Downloads\pillcheck_server_v0.11.11_core.zip`, `Downloads\pillcheck_national_images_v0.11.8-001.zip`
- 앱 v1.2.12 코드: 서버 주소 `https://api.sianlab.kr`, 대기 시간 150초(DUR 60초). 커밋·빌드는 서버 점검 통과 후에 함

---

## 1. Oracle 콘솔 (유시안)

가입 화면에서 홈 리전은 **Japan Central(오사카)**를 고릅니다(10/27 가입 화면에 한국 리전이 없었음. 오사카가 없으면 Japan East(도쿄)). 홈 리전은 나중에 바꿀 수 없습니다.

1. 메뉴 **Compute → Instances → Create instance**
2. **Name:** `pillcheck-server`
3. **Image:** *Change image* → **Canonical Ubuntu 24.04**
4. **Shape:** *Change shape* → **Ampere** → **VM.Standard.A1.Flex** → **OCPU 2, Memory 8 GB**
   - "Always Free-eligible" 표시가 있는지 확인
   - 메모리를 12GB가 아닌 8GB로 하는 이유는 실행계획 4장(유휴 회수 규정) 참고
5. **Networking:** 새 VCN과 공용 서브넷(기본값). **Assign a public IPv4 address**는 켬
6. **Add SSH keys:** *Paste public keys*에 아래 한 줄을 그대로 붙여 넣기
   ```
   ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILq/ANMYxDimTaAVObZ3ksYXuk6EExC/9OHlTBEacwcz pillcheck-cloud-server
   ```
7. **Boot volume:** *Specify a custom boot volume size* → **100 GB**
8. **Create**를 누르고, 상태가 **RUNNING**이 되면 **Public IP**를 Claude에게 알려 주기
   - "Out of host capacity"가 나오면 Placement에서 다른 Availability Domain을 고르거나 몇 시간 뒤 다시 시도
   - 하루 안에 안 되면 Hetzner로 갑니다(아래 6장)
9. **포트 열기:** 인스턴스 화면에서 Subnet → **Default Security List** → **Add Ingress Rules**
   - Source CIDR `0.0.0.0/0`, IP Protocol **TCP**, Destination Port Range **`80,443`**
   - 서버 안쪽 방화벽은 `01_setup.sh`가 엽니다

## 2. 업로드와 설치 (Claude)

```bash
bash deploy/cloud/00_upload.sh <서버IP>
ssh -i ~/.ssh/pillcheck_server ubuntu@<서버IP> 'bash ~/pillcheck-deploy/01_setup.sh api.sianlab.kr'
```

## 3. Cloudflare DNS (유시안)

Cloudflare → `sianlab.kr` → **DNS → Add record**

| 항목 | 값 |
|---|---|
| Type | **A** |
| Name | **api** |
| IPv4 | 서버 Public IP |
| Proxy status | **DNS only(회색 구름)** |

## 4. DUR 키와 HTTPS (유시안 직접, PowerShell 창)

```powershell
ssh -i $HOME\.ssh\pillcheck_server ubuntu@<서버IP>
```

접속한 뒤 차례로 실행합니다.

```bash
bash ~/pillcheck-deploy/02_set_dur_key.sh
bash ~/pillcheck-deploy/03_https.sh api.sianlab.kr
```

- 첫 번째는 키를 묻습니다. 입력해도 화면에 보이지 않는 것이 정상입니다.
- 두 번째는 이메일과 약관 동의를 묻습니다.
- 끝나면 `exit`로 나옵니다.

## 5. 점검과 속도 판단 (Claude)

```bash
ssh -i ~/.ssh/pillcheck_server ubuntu@<서버IP> 'bash ~/pillcheck-deploy/check.sh https://api.sianlab.kr'
```

- "ALL CHECKS PASSED"이고, 사진당 처리 시간이 **평균 45초 이하, 최대 120초 이하**면 이 서버로 확정합니다.
- 그다음 앱 v1.2.12를 빌드합니다(`scripts/build-release-aab.ps1`).
- 느리면 실행계획 6단계(다그마위의 CPU 경량 설정 → Hetzner)로 갑니다.

## 6. Hetzner로 갈 때

1. Hetzner Cloud에서 **CX43**(독일 또는 핀란드), 이미지 **Ubuntu 24.04**, SSH 키는 위 공개 키로 만듭니다.
2. 사용자 이름이 `root`이므로 업로드만 이렇게 바꿉니다.
   ```bash
   bash deploy/cloud/00_upload.sh <IP> root
   ```
3. 나머지는 1~5장과 같습니다. 서버 안쪽 방화벽은 없으므로 01이 건너뜁니다.
4. Cloudflare의 `api` 레코드 IP만 새 서버로 바꿉니다.
