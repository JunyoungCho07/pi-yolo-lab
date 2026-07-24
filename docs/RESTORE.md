# RESTORE.md — 학교 라즈베리파이 원상복구 절차

> 대상 독자: 강사(SD 이미지를 만든 사람) 본인. 학생용 문서가 아니다.
> 이 문서의 명령은 전부 **강사가** 친다. 학생 명령 모양(`python3 0X_이름.py`)과는 무관하다.

---

## 0. 이 문서가 존재하는 이유

이 특강의 라즈베리파이 10대는 **학교 자산이고, 특강이 끝나도 학교에 남아 다른 수업에 쓰인다.**

그런데 이 특강의 SD 이미지는 시스템 파이썬을 **의도적으로 오염시킨다.**

| 오염 | 무엇을 했나 | 다음 사용자가 겪는 일 |
|---|---|---|
| `pip install --break-system-packages` | Bookworm의 PEP 668 가드를 무력화하고 시스템 파이썬에 직접 설치 | `apt`와 `pip`가 같은 디렉터리를 두고 싸운다. 원인이 어디에도 안 적혀 있다 |
| `pip config set global.break-system-packages true` | 그 무력화를 **영구화** | 다음 사람이 무심코 친 `pip install`이 경고 없이 시스템을 덮어쓴다 |
| `numpy<2` 핀 | apt로 깔린 `python3-simplejpeg`의 C ABI를 지키려고 numpy를 1.x에 묶음 | numpy 2가 필요한 다음 수업이 조용히 깨진다. 에러 메시지는 `_ARRAY_API not found` — 검색해도 이 특강 얘기는 안 나온다 |
| LED 트리거 해제 + 권한 규칙 | 온보드 ACT LED를 프로그램이 직접 제어하게 만듦 | 부팅해도 초록 불이 안 켜진다 → **다음 선생님은 보드가 고장 났다고 판단한다** |

이 넷의 공통점: **다음 사용자가 지지 않은 빚이고, 진단할 수단도 없다.**
증상만 있고 원인 기록이 없는 오염은, 그 보드를 폐기하게 만든다.

> 이 문서는 그래서 선택 사항이 아니다. 특강 준비물 목록에 `RESTORE.md 수행`이 들어간다.

---

## 1. 🚨 지금 당장 — 굽기 **전에** 백업을 뜬다

**이 절은 특강 준비 순서상 가장 앞이다. 특강이 끝난 뒤 이 문서를 처음 여는 것이라면 이미 늦었다.**
아래 §4(제자리 청소)로 가되, 그 절이 무엇을 보장 못 하는지(§6) 먼저 읽어라.

원복의 품질은 **원래 상태를 얼마나 정확히 알고 있느냐**로 상한이 정해진다.
지운 뒤에 "원래 뭐였지?"를 알아낼 방법은 없다. 그러므로 순서가 전부다.

### 1-0. 최선의 방법: 원복하지 않는다 (권장)

**내 SD카드 10장을 새로 사고, 학교 카드는 봉투에 넣어 손도 대지 않는다.**

- 32GB microSD 10장 ≈ 10만 원 이하. 이 문서 전체를 없애는 값으로 싸다
- 특강 당일: 학교 카드를 빼서 봉투에 보관 → 내 카드 삽입 → 끝나면 되돌림
- 그러면 §4 제자리 청소가 **통째로 불필요**해지고, §6의 "보장 못 하는 것" 목록도 통째로 사라진다
- 덤: 이미지가 자산으로 남는다. 다음 학교 특강에서 그대로 재사용한다 (CLAUDE.md §14)

> **반대 의견 (이 방법이 틀릴 조건):** 카드 교체 10회 × 2번(설치/회수)은 20회의 물리 조작이고,
> 카드를 섞으면 학교 카드가 어느 보드 것인지 잃어버린다. → **카드와 보드에 같은 번호 스티커를 붙이고,
> 봉투도 번호별로 따로 쓴다.** 봉투 하나에 10장 몰아넣는 순간 이 방법의 장점이 사라진다.
> 또 하나: 학교 보드가 SD가 아니라 eMMC/USB 부팅이면 이 방법 자체가 성립하지 않는다 → §7에서 확인.

### 1-1. 학교 카드를 써야 한다면: 굽기 전에 이미지를 뜬다

**🔴 파괴적 경고: 아래 명령은 `if=`와 `of=`를 바꿔 치면 내 노트북 디스크를 날린다.**
장치 이름을 확인하는 명령을 **먼저** 치고, 눈으로 용량을 대조한 뒤에 친다.

**장치 확인 (macOS)**
```bash
diskutil list
# 32GB 짜리, external, physical 로 표시되는 디스크가 SD카드다. 예: /dev/disk4
diskutil unmountDisk /dev/disk4
#   unmountDisk : 파티션을 전부 마운트 해제 (디스크 자체는 잠기지 않음)
```

**백업 뜨기 (macOS)**
```bash
sudo dd if=/dev/rdisk4 bs=4m | gzip > ~/pi-backup/school-01.img.gz
#   if=  : input file  — 읽을 원본. rdisk(raw)가 disk보다 몇 배 빠르다
#   bs=  : block size  — 한 번에 옮길 크기. macOS(BSD dd)는 소문자 m
#   | gzip : 32GB 카드도 실사용분만 압축되어 보통 2~4GB로 줄어든다
# macOS dd 는 status=progress 를 지원하지 않을 수 있다. 진행 상황은 Ctrl+T (SIGINFO)로 본다.
```

**장치 확인 + 백업 (Linux)**
```bash
lsblk -o NAME,SIZE,MODEL,MOUNTPOINT
#   -o : 출력할 열을 직접 지정

sudo dd if=/dev/sdX of=~/pi-backup/school-01.img bs=4M status=progress conv=fsync
#   status=progress : 진행률 표시 (GNU dd 전용)
#   conv=fsync      : 종료 전에 버퍼를 디스크로 강제 flush. 이거 없으면 "끝났다"가 거짓말이 될 수 있다
```

**Windows:** Win32DiskImager의 **Read** 버튼(Write 아님) 또는 USB Image Tool.
Raspberry Pi Imager는 **쓰기 전용이라 백업을 못 뜬다.** 이걸 모르고 시간을 버리는 경우가 많다.

**백업 무결성**
```bash
shasum -a 256 ~/pi-backup/school-01.img.gz | tee -a ~/pi-backup/CHECKSUMS.txt
#   -a 256 : SHA-256 사용
#   tee -a : 화면에 보여주면서 파일에도 덧붙임(append)
```

> ⚠️ **백업은 복원해 보기 전까지 백업이 아니다.**
> 10장 중 **최소 1장**은 예비 카드에 실제로 복원해서 부팅까지 시켜 봐라.
> 여기서 실패하면 나머지 9개도 전부 실패한다. 특강 뒤에 알면 복구 불가다.

### 1-2. 굽기 전에 반드시 적어두는 "원상 기록표"

이미지 백업이 있어도 이 기록은 따로 필요하다. **보드마다 다르고, 파일이 아니라 하드웨어/설정 상태이기 때문이다.**
아래를 **보드 10대 각각에서** 한 번씩 돌리고, 나온 파일을 노트북으로 복사해 둔다.

```bash
REC=~/before-$(hostname).txt
{
  echo "== 기록 시각: $(date -Is)"
  echo "== 커널";          uname -r
  echo "== 보드 모델";     tr -d '\0' < /proc/device-tree/model; echo
  echo "== 파이썬";        python3 -V
  echo "== hostname";      hostnamectl --static
  echo "== LED 노드";      ls /sys/class/leds/
  echo "== LED 트리거";    for d in /sys/class/leds/*/; do echo "-- $d"; cat "$d/trigger"; done
  echo "== LED 권한";      ls -l /sys/class/leds/*/brightness
  echo "== VNC";           systemctl is-enabled wayvnc.service
  echo "== 부팅 대상";     systemctl get-default
  echo "== 자동로그인";    grep -i autologin /etc/lightdm/lightdm.conf
  echo "== pip 전역설정";  ls -l /etc/pip.conf; cat /etc/pip.conf
  echo "== /usr/local";    ls -1A /usr/local/lib/python3.11/dist-packages/
  echo "== /usr/local/bin"; ls -1A /usr/local/bin/
  echo "== numpy";         python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"
  echo "== apt 설치 수";   dpkg -l | grep -c '^ii'
  echo "== config.txt";    grep -n -E 'act_led|dtparam' /boot/firmware/config.txt
} > "$REC" 2>&1
cat "$REC"
```
- `tr -d '\0'` : `/proc/device-tree/model`은 문자열 끝에 NUL이 붙어 있어 그대로 `cat`하면 프롬프트가 깨진다
- `ls -1A` : 한 줄에 하나씩(`-1`), `.`과 `..`을 뺀 숨김 파일 포함(`-A`)
- `> "$REC" 2>&1` : 표준출력과 표준에러를 **둘 다** 파일로. 에러 메시지도 기록의 일부다
- `python3 -V` 결과가 `3.11.x`가 아니면 이 문서의 모든 `python3.11` 경로를 그 버전으로 바꿔 읽어라

**이 기록표에서 반드시 눈으로 확인할 3줄:**

1. `== LED 트리거`의 **대괄호 안 값** — 이게 이 보드의 공장 기본값이다. §4-5에서 그대로 되돌린다
2. `== /usr/local`이 **비어 있는가** — 비어 있어야 §4-1의 일괄 삭제가 안전하다. 뭔가 있으면 학교가 이미 쓰던 것이므로 절대 지우면 안 된다
3. `== pip 전역설정`의 `/etc/pip.conf`가 **없는가** — 없어야 나중에 파일째 지워도 된다

---

## 2. 두 경로 중 하나를 고른다

| | A경로 — 백업 이미지 복원 | B경로 — 제자리 청소 |
|---|---|---|
| 조건 | §1-1 백업이 있다 | 백업이 없다 |
| 소요 | 카드당 10~20분, 10대 병렬 가능 | 보드당 20~40분, 병렬 어려움 |
| 결과 | **비트 단위로 원래 상태** | "아마 깨끗함". 증명 불가 (§6) |
| 위험 | 백업 파일 자체가 깨졌을 위험 | 놓친 잔여물이 몇 달 뒤 터짐 |
| 권장 | ★ 이걸 써라 | 차선. 어쩔 수 없을 때만 |

---

## 3. A경로 — 백업 이미지 복원 (권장)

**🔴 파괴적: 카드의 모든 내용이 사라진다. 학생 사진(`~/lab/out/`)도 함께 사라진다.**
사진을 학생에게 주기로 했다면 §4-0을 먼저 하고 오라.

```bash
# macOS
diskutil list                       # 대상 디스크 번호 확인 (매번 바뀔 수 있다)
diskutil unmountDisk /dev/disk4
gunzip -c ~/pi-backup/school-01.img.gz | sudo dd of=/dev/rdisk4 bs=4m
#   gunzip -c : 압축을 풀어 표준출력으로 흘려보냄 (파일로 안 만든다)
#   of=       : output file — 쓸 대상. ★ 여기를 틀리면 복구 불가

# Linux
lsblk -o NAME,SIZE,MODEL,MOUNTPOINT
sudo dd if=~/pi-backup/school-01.img of=/dev/sdX bs=4M status=progress conv=fsync
sync                                # 캐시가 카드에 실제로 내려갈 때까지 대기
```

**복원 후 확인 (이걸 안 하면 복원한 게 아니다)**
1. 카드를 원래 번호의 보드에 넣고 부팅 → 데스크톱이 뜨는가
2. `hostnamectl --static` → **원래 이름**인가 (`pi-03` 같은 특강용 이름이 아니어야 한다)
3. `ls ~/lab` → `No such file or directory` 여야 한다
4. §5 검증 체크리스트를 그대로 한 번 돌린다

> A경로를 쓰더라도 **§4-5의 LED 트리거 확인은 한 번 하라.** `/boot/firmware/config.txt`의 `dtparam` 줄은
> 이미지 안에 있으므로 복원과 함께 사라지지만, 강사가 당일 손으로 `echo none > .../trigger`를 쳤다면
> 그건 재부팅으로 사라진다 — 즉 복원 후 재부팅했으면 이미 해결이다. **눈으로 초록 불을 확인하는 것으로 끝낸다.**

---

## 4. B경로 — 제자리 청소 (백업이 없을 때)

> 이 경로의 정확도 상한은 **`setup/SETUP.md`가 무엇을 바꿨는지 얼마나 정확히 적었는가**로 정해진다.
>
> ✅ **`setup/SETUP.md`는 작성되어 있고, 바꾼 것마다 되돌리는 명령이 같이 들어 있다.**
> 아래 절들을 기억이나 추측으로 하지 마라. **SETUP.md를 옆에 띄워 놓고 대조하며 진행한다.**
> 이 문서의 §4는 그 문서의 요약이지 대체재가 아니다.

| 이 문서의 절 | 정본 (`setup/SETUP.md`) | 거기에 있는 것 |
|---|---|---|
| §4-1 pip 패키지 제거 | **5장 §5.3 ~ §5.7** | 무엇을 어떤 **순서로** 깔았는지. 제거 목록의 근거 |
| §4-2 pip 전역 설정 해제 | **5장 §5.1** | `/etc/pip.conf`에 무엇을 넣었는지 |
| §4-4 LED 권한 규칙 | **8장 §8.3**(udev, 1순위) / **§8.5**(systemd, udev가 안 먹었을 때만) | 둘 중 **어느 쪽을 썼는지**와 파일 이름 |
| §4-5 LED 트리거 원복 | **8장 §8.6** ← **이 항목의 정본** | `config.txt`에서 지울 줄. §8.1에 이 보드의 **원래 트리거 값**을 받아 적어 두었다 |
| §4-6 `~/lab` + 터미널 cwd | **7장 §7.1** | 쓴 방법은 `~/.bashrc` 맨 끝의 `cd ~/lab` 한 줄이다 |
| §4-7 VNC / 자동로그인 / 절전 | **3장 §3.1 · §3.2 · §3.5** | 켠 순서와 `raspi-config` 인자의 의미 |
| §4-8 환경변수 잔여물 | **6장 §6.1** | `/etc/environment`에 덧붙인 줄 |
| 이 보드의 원래 값 전반 | **2장 §2.2 빌드 기록표** | 비어 있으면 이 이미지는 애초에 재현 불가다 |

> 🔴 **§4-5를 하기 전에 `setup/SETUP.md` 8장 §8.6을 반드시 연다.**
> LED 원복의 유일한 정본이 그 절이고, 이 문서의 §4-5는 그것의 요약이다.
> 이 한 줄을 건너뛰면 §0 표의 마지막 행("다음 선생님은 보드가 고장 났다고 판단한다")이 그대로 실현된다.

**순서가 강제된다. 이유가 있다.**

> `pip uninstall`도 PEP 668 가드를 검사한다 (Bookworm의 pip 23.0.1, `uninstall.py`의 검사는 `install`과 달리 **조건 없이** 실행된다).
> 그래서 **§4-2(전역 pip 설정 해제)를 §4-1(패키지 제거)보다 먼저 하면, 패키지를 못 지운다.**
> 반드시 **제거 → 설정 해제** 순서다.

표기: 🔴 되돌릴 수 없음 / 🟠 재부팅으로 원복됨 / 🟢 읽기만 함

### 4-0. 🔴 학생 사진 처리 (개인정보 — 가장 먼저)

`~/lab/out/`에는 `shot.jpg`, `detected.jpg`, `hit_0001.jpg`… 가 쌓여 있다.
`04_trigger_naive.py`는 **의도적으로 수백~수천 장**을 만든다(M7a). 그 사진에는 **미성년자 얼굴이 들어 있다.**

```bash
ls ~/lab/out/ | wc -l          # 몇 장인지 먼저 센다 (04번 파일이 학생에게 시킨 것과 같은 명령)
du -sh ~/lab/out/              # -s: 합계만, -h: 사람이 읽는 단위(MB/GB)
```

- 학생에게 주기로 했다면 **지금** USB로 옮긴다. 그 뒤 보드에서는 반드시 지운다
- 주지 않기로 했다면 그냥 지운다 (§4-6에서 `~/lab` 통째로 삭제)
- **어느 쪽이든 보드에는 남기지 않는다.** 학교 공용 기기에 남은 학생 얼굴 사진은 특강 종료와 함께 관리 주체가 사라진다

### 4-1. 🔴 pip으로 깔린 패키지 제거

먼저 무엇이 있는지 본다 (🟢 읽기만):
```bash
ls -1A /usr/local/lib/python3.11/dist-packages/
ls -1A ~/.local/lib/python3.11/site-packages/ 2>/dev/null
du -sh /usr/local/lib/python3.11/dist-packages/
```
- `~/.local/…`도 봐야 하는 이유: `sudo` 없이 친 `pip install`은 `/usr/local`에 쓸 권한이 없어 **조용히** 사용자 홈으로 떨어진다. 두 곳 다 확인하지 않으면 절반만 지우게 된다

**🔴 절대 하지 말 것**
```bash
sudo pip3 uninstall numpy                       # ← 치지 마라
sudo pip3 uninstall -r setup/requirements.lock.txt   # ← 더 치지 마라
```
- `pip uninstall numpy`: apt가 깐 `/usr/lib/python3/dist-packages/numpy`를 지워버릴 수 있다. apt의 numpy는 메타데이터가 `RECORD` 없는 `egg-info` **디렉터리**라, pip의 "distutils가 깐 것은 못 지운다" 보호 분기에 걸리지 않는다. 지워지고 나면 **`dpkg`는 여전히 설치돼 있다고 믿는다** — 가장 진단하기 어려운 형태의 고장이다
- `requirements.lock.txt`: `pip freeze` 출력에는 **apt가 깐 패키지도 섞여 있다.** 그걸 통째로 uninstall에 먹이면 카메라 스택을 손으로 파괴하는 셈이다

**올바른 제거**
```bash
sudo pip3 uninstall -y --break-system-packages \
  ultralytics torch torchvision opencv-python opencv-python-headless \
  polars matplotlib pandas scipy psutil py-cpuinfo ultralytics-thop \
  filelock fsspec sympy mpmath networkx jinja2 markupsafe nvidia-ml-py
```
- `-y` : 확인 질문 생략 (10대를 도는 작업이라 필요)
- `--break-system-packages` : **uninstall에도 필요하다.** 없으면 `error: externally-managed-environment`로 멈춘다
- 목록은 **`setup/requirements.lock.txt`가 확정된 뒤 그 파일 기준으로 갱신하라.** 위 목록은 조사 시점의 의존성 트리이고, 버전이 바뀌면 달라진다. **`numpy`가 목록에 없는 것은 의도적이다** (위 경고)
- pip에는 `apt autoremove` 같은 기능이 없다. `ultralytics`를 지워도 `torch`는 남는다 → 그래서 전부 나열한다

**잔여물 쓸어내기 (🔴, §1-2 기록표의 2번을 확인했을 때만)**
```bash
sudo rm -rf /usr/local/lib/python3.11/dist-packages/*
rm -rf ~/.local/lib/python3.11/site-packages
```
- 근거: Debian에서 **apt는 `/usr/local/…`에 절대 설치하지 않는다.** 여기 있는 것은 전부 pip이 넣은 것이다
- 단, §1-2에서 이 디렉터리가 비어 있었음을 **확인한 경우에만.** 학교가 이미 쓰던 패키지가 있었다면 이 명령은 그 사람의 환경을 파괴한다
- `pip uninstall`이 남기는 것: `__pycache__`, `*.dist-info` 잔해, `.pth` 파일. 위 명령이 이것들을 정리한다

**`/usr/local/bin`의 실행 파일** (`yolo`, `torchrun`, `f2py`, `tqdm`, `normalizer` 등)
```bash
ls -1A /usr/local/bin/            # §1-2 기록표와 비교해서 늘어난 것만 지운다
sudo rm -f /usr/local/bin/yolo /usr/local/bin/torchrun    # 예시. 기록표와 대조해서 확정
```
- `/usr/local/bin`은 통째로 쓸면 안 된다. 학교가 넣어둔 스크립트가 있을 수 있다 → **반드시 기록표와 diff**

**캐시 (🔴, 하지만 지워도 기능에 영향 없음 — 용량만 회수)**
```bash
rm -rf ~/.cache/pip ~/.cache/matplotlib ~/.config/Ultralytics
sudo rm -rf /root/.cache/pip
```
- `~/.config/Ultralytics/` : ultralytics가 만드는 `settings.json`과 내려받은 폰트가 여기 산다
- `/root/.cache/pip` : `sudo pip`으로 깔았으므로 root의 홈에도 캐시가 쌓여 있다. 여기가 보통 가장 크다

### 4-2. 🔴 pip 전역 설정 해제 (§4-1 다음에)

```bash
sudo pip3 config unset --global global.break-system-packages
#   config unset : 설정 키를 지움
#   --global     : /etc/pip.conf 를 대상으로 (사용자 홈이 아니라)
# 키가 원래 없으면 "ERROR: No such key" 가 뜬다. 그건 정상이다.

pip3 config list --global          # 🟢 확인. 아무것도 안 나와야 한다
cat /etc/pip.conf                  # 🟢 [global] 머리글만 남았을 수 있다
```

`/etc/pip.conf`가 §1-2 기록표에서 **원래 없었다면** 파일째 지운다:
```bash
sudo rm -f /etc/pip.conf
```
- 근거: `/etc/pip.conf`는 어떤 apt 패키지도 배포하지 않는다(`raspberrypi-sys-mods`도 안 넣는다). 즉 이 파일이 있으면 사람이 만든 것이다

사용자 수준 설정도 확인:
```bash
ls -l ~/.config/pip/pip.conf 2>/dev/null && cat ~/.config/pip/pip.conf
rm -f ~/.config/pip/pip.conf       # 🔴 특강이 만든 것이 맞을 때만
```
- 우선순위상 사용자 파일이 `/etc/pip.conf`를 **덮어쓴다.** `/etc`만 지우고 끝내면 무력화가 안 풀린 채 남는다

> ⚠️ **`/usr/lib/python3.11/EXTERNALLY-MANAGED` 파일은 건드리지 마라.**
> 이 파일이 PEP 668 가드의 실체지만, `raspberrypi-sys-mods` 패키지가 소유하고 `dpkg-divert`로 관리한다.
> 지우면 `apt upgrade`가 되돌려 놓는다. 애초에 특강은 이 파일을 지우지 않고 플래그로 우회했으므로 **원복 대상이 아니다.**

### 4-3. 🟢→🔴 apt 스택 무결성 확인 및 복구

pip이 apt의 파일을 덮어쓰거나 지웠는지 검사한다:
```bash
sudo dpkg -V python3-numpy python3-simplejpeg python3-picamera2 python3-libcamera
#   -V : verify. 설치된 파일의 체크섬을 패키지 원본과 대조한다
#   출력이 "아무것도 없음" = 정상. 한 줄이라도 나오면 그 파일이 변조/삭제된 것
```

한 줄이라도 나왔다면 (🔴 재설치 — **인터넷 필요**):
```bash
sudo apt update
sudo apt install --reinstall -y python3-numpy python3-simplejpeg python3-picamera2
#   --reinstall : 같은 버전이어도 강제로 다시 풀어서 파일을 복구
```

그리고 카메라 스택이 실제로 살아 있는지 (🟢):
```bash
python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"
python3 -c "from picamera2 import Picamera2; print('picamera2 ok')"
rpicam-hello --list-cameras
```
- `numpy.__file__`이 **`/usr/lib/python3/dist-packages/numpy/…`** 를 가리켜야 한다. `/usr/local/…`이 나오면 §4-1이 덜 끝난 것이다
- `rpicam-hello`는 파이썬을 전혀 안 쓴다. 그래서 **파이썬 환경이 완전히 망가져도 이 명령은 돈다** — 하드웨어가 살아 있는지 판정하는 최종 기준으로 쓸 수 있다
- 명령 이름 주의: Bookworm에서는 `libcamera-hello`가 아니라 **`rpicam-hello`** 다 (구 이름 심볼릭 링크는 2025-06 이후 삭제됨). `steps/01_camera.py`의 진단 힌트도 `rpicam-hello --list-cameras`로 되어 있다

### 4-4. 🟠 LED 권한 규칙 제거

이미지 제작 때 둘 중 **하나**를 넣었다. `setup/SETUP.md` **8장 §8.3(udev)이 1순위**이고,
udev가 안 먹었을 때만 **§8.5의 systemd 유닛**을 쓰게 되어 있다. 어느 쪽을 실제로 썼는지는 그 두 절에 적혀 있다.

**udev 규칙을 썼다면**
```bash
ls -l /etc/udev/rules.d/99-lab-leds.rules       # 🟢 있는지 확인
sudo rm -f /etc/udev/rules.d/99-lab-leds.rules  # 🔴
sudo udevadm control --reload-rules
#   control --reload-rules : 실행 중인 udev 데몬에게 규칙 파일을 다시 읽으라고 지시
```

**systemd 유닛을 썼다면**
```bash
systemctl status lab-led-perm.service            # 🟢
sudo systemctl disable --now lab-led-perm.service
#   disable : 부팅 시 자동 시작 해제 / --now : 지금 당장도 정지
sudo rm -f /etc/systemd/system/lab-led-perm.service
sudo systemctl daemon-reload
```

> **권한 자체는 재부팅하면 알아서 돌아온다.** `/sys`는 매 부팅 시 커널이 새로 만드는 가상 파일 시스템이라,
> 규칙 파일만 없애고 재부팅하면 `brightness`는 원래대로 `-rw-r--r-- root root`가 된다.
> 확인: `ls -l /sys/class/leds/ACT/brightness` → 그룹이 `gpio`면 아직 규칙이 살아 있는 것이다.

### 4-5. 🟠 LED 트리거 원복 — **다음 선생님이 가장 먼저 겪는 증상**

> 📄 **정본은 `setup/SETUP.md` 8장 §8.6이다. 이 절을 하기 전에 그 절을 연다.**
> 원래 트리거 값은 §8.1에서 이 보드에서 직접 받아 적어 두었다 — 아래 모델별 표보다 그 기록이 우선이다.

트리거를 꺼둔 채 돌려주면, 부팅해도 초록 불이 안 켜진다.
**Zero 2W와 Pi 5는 눈에 보이는 상태 LED가 이거 하나뿐이다.** 즉 켜져 있는 보드가 죽은 보드처럼 보인다.
이 절을 건너뛰면 §0의 표에 적은 "보드가 고장 났다고 판단한다"가 그대로 실현된다.

**권장: `config.txt`에서 지우고 재부팅 (모델별 값을 틀릴 수가 없다)**
```bash
grep -n -E 'act_led_trigger|act_led_activelow' /boot/firmware/config.txt   # 🟢 먼저 확인
sudo nano /boot/firmware/config.txt      # 🔴 해당 줄을 통째로 지운다 (주석 처리 말고 삭제)
sudo reboot
```
- 이 줄들이 사라지면 커널이 **디바이스 트리의 공장 기본값**을 그대로 적용한다. 모델별 정답을 사람이 고를 필요가 없다
- `config.txt` 편집은 신중히. 다른 줄을 건드리면 부팅이 안 될 수 있다 → 지우기 전에 `sudo cp /boot/firmware/config.txt /boot/firmware/config.txt.bak`

**재부팅 없이 되돌려야 한다면 (모델별로 값이 다르다)**

| 보드 | `ACT` 기본 트리거 | `PWR` 기본 트리거 |
|---|---|---|
| Raspberry Pi 5 | `mmc0` | `none` |
| Raspberry Pi 4 | `mmc0` | `default-on` |
| Pi Zero 2 W | `actpwr` | (PWR LED 자체가 없다) |

```bash
echo mmc0 | sudo tee /sys/class/leds/ACT/trigger      # Pi 5 / Pi 4
echo actpwr | sudo tee /sys/class/leds/ACT/trigger    # Zero 2W
```
- `tee`를 쓰는 이유: `sudo echo mmc0 > /sys/...` 는 **실패한다.** 리다이렉션(`>`)은 `sudo`가 아니라 **지금 쓰는 셸**이 처리하므로, 파일 열기가 일반 사용자 권한으로 일어난다. 이때 비밀번호 프롬프트가 **안 뜨는 것**이 그 증거다
- `| sudo tee`는 파이프로 받은 내용을 root 권한의 `tee`가 파일에 쓴다

> ⚠️ **`/sys/class/leds/`에 보이는 `default-on`과 `mmc0`은 진짜 LED가 아니다.** 커널의 `actpwr` 트리거가 만드는
> 내부용 가상 노드다(`steps/config.py`의 `LED_PATH` 주석에도 같은 경고가 있다).
> 원복할 때 `/sys/class/leds/*/trigger` 같은 와일드카드로 일괄 처리하지 마라. 되돌릴 대상은 `ACT`(와 있으면 `PWR`) 뿐이다.

> ⚠️ **`raspi-config`의 LED 메뉴로 원복하려 하지 마라.** 트리거가 `none`이면 raspi-config는
> "이 모델에서는 LED를 바꿀 수 없습니다"라고 **거짓 안내**하고, 시도하면 `config.txt`의 줄을 제 방식대로 덮어쓴다.

### 4-6. 🔴 `~/lab` 과 터미널 작업 디렉터리 고정 해제

`~/lab/`은 이 레포의 `steps/`를 그대로 복사한 것이다 — `config.py`, `lab.py`, `00_hello.py`~`06_playground.py`,
그리고 `models/yolov8n.pt`와 `out/`.

```bash
ls -la ~/lab                       # 🟢 지우기 전에 한 번 본다 (§4-0 사진 처리 확인)
rm -rf ~/lab                       # 🔴
```

터미널이 `~/lab`에서 시작하도록 고정해 둔 설정을 찾아서 되돌린다:
```bash
grep -n 'lab' ~/.bashrc ~/.profile ~/.bash_profile 2>/dev/null
ls -1A ~/.config/autostart/ 2>/dev/null
grep -rn 'lab' ~/.config/lxterminal/ ~/.config/autostart/ 2>/dev/null
#   -r : 하위 디렉터리까지 / -n : 줄 번호 표시
```
- 흔한 형태는 `~/.bashrc` 맨 끝의 `cd ~/lab` 한 줄이다. 그 줄만 지운다 (`~/.bashrc` 전체를 지우면 안 된다)
- 터미널 앱의 "시작 디렉터리" 설정을 썼다면 그 설정 파일에서 되돌린다
- **쓴 방법은 `setup/SETUP.md` 7장 §7.1이다 — `~/.bashrc` 맨 끝에 붙인 `cd ~/lab` 한 줄.**
  위 `grep`은 추측이 아니라 그 줄이 실제로 거기 있는지 **확인하는** 용도다

### 4-7. 🟠 VNC / 자동 로그인 / 화면 절전 / hostname

이 넷은 **§1-2 기록표에 적어둔 "원래 값"으로만 되돌릴 수 있다.**
기록이 없으면 되돌릴 목표를 모르는 것이므로, 여기서부터는 추측이다 (→ §6).

**VNC 끄기** (원래 꺼져 있었다면)
```bash
sudo raspi-config nonint do_vnc 1
#   nonint  : non-interactive. 대화형 메뉴 대신 인자를 받는다
#   1       : "아니오" = 끄기.  0 이 "예" = 켜기다
#   ★ 값이 뒤집혀 보이는 이유: 이 인자는 whiptail 대화상자의 "종료 상태"를 대신한다.
#     셸에서 0 = 성공/예, 1 = 실패/아니오 라는 POSIX 규약을 그대로 따른 것이다.
systemctl is-enabled wayvnc.service      # 🟢 disabled 여야 한다
```

hostname을 바꿨고 VNC는 계속 쓸 거라면, wayvnc의 인증서도 갈아준다:
```bash
sudo rm -f /etc/wayvnc/rsa_key.pem /etc/wayvnc/tls_key.pem /etc/wayvnc/tls_cert.pem
```
- 이 인증서는 **첫 부팅 때 그 시점의 hostname으로 한 번만** 만들어진다. `pi-03`으로 만들어진 인증서를 그대로 두면
  다음 사용자가 접속할 때마다 이름이 안 맞는 경고를 본다. 지우면 다음 부팅 때 다시 만들어진다

**자동 로그인 되돌리기**
```bash
sudo raspi-config nonint do_boot_behaviour B3   # 데스크톱, 로그인 필요
sudo raspi-config nonint do_boot_behaviour B4   # 데스크톱, 자동 로그인
#   B1=콘솔, B2=콘솔 자동로그인, B3=데스크톱, B4=데스크톱 자동로그인
```
- ⚠️ **원래 값이 무엇이었는지는 하드웨어 없이 알 수 없다.** 학교 이미지가 이미 자동 로그인이었을 가능성이 상당히 높다(Raspberry Pi Imager로 사용자를 설정한 이미지의 흔한 기본값)
- §1-2 기록표의 `== 자동로그인` 줄을 보고 결정한다. 기록이 없으면 **B4(자동 로그인)를 유지하는 쪽이 안전하다** — 특강이 켠 것이 아닐 확률이 높고, 껐다가 학교가 쓰던 무인 운용을 깨는 쪽이 피해가 크다

**화면 절전 되돌리기**
```bash
grep -n -A 15 'do_blanking()' /usr/bin/raspi-config    # 🟢 인자 의미를 실물에서 확인
```
- ⚠️ **`do_blanking`의 인자(0/1)가 "절전 켜기"인지 "절전 끄기"인지는 하드웨어 없이 단정할 수 없다.**
  위 `grep`으로 실제 이미지의 소스를 읽고 확정하라. 이 한 줄이 리허설에서 30초면 끝난다

**hostname 되돌리기**
```bash
sudo raspi-config nonint do_hostname raspberrypi     # ← 기록표의 원래 이름으로 바꿔 칠 것
sudo reboot
```
- 이 명령은 `/etc/hostname`뿐 아니라 **`/etc/hosts`의 `127.0.1.1` 줄도 같이 고친다.** 그래서 별도 편집이 필요 없다
- ⚠️ 기본값이 `raspberrypi`라고 **가정하지 마라.** 학교가 자체 이름을 쓰고 있었을 수 있다. 기록표가 없으면 이 값은 복구 불가다

### 4-8. 🟢 환경변수 잔여물 확인

`steps/config.py`는 `YOLO_OFFLINE`, `YOLO_AUTOINSTALL`, `LIBCAMERA_LOG_LEVELS`를
**프로세스 안에서** `os.environ.setdefault(...)`로 설정한다. 즉 `~/lab`을 지우면 같이 사라진다 — 원복할 것이 없다.

다만 이미지 제작 때 이것들을 시스템 전역에도 박아뒀다면 지워야 한다:
```bash
grep -n -E 'YOLO_OFFLINE|YOLO_AUTOINSTALL|LIBCAMERA_LOG_LEVELS|OMP_NUM_THREADS' /etc/environment
sudo nano /etc/environment          # 🔴 해당 줄만 지운다
```

### 4-9. 재부팅

```bash
sudo reboot
```
재부팅해야 확정되는 것: LED 트리거/권한, `/sys` 권한, hostname, 자동 로그인, VNC 서비스 상태.
**재부팅 전에 §5를 돌리면 절반은 거짓 통과가 나온다.**

---

## 5. 검증 체크리스트

재부팅 **후에** 순서대로. 하나라도 어긋나면 그 항목의 절로 되돌아간다.

| # | 명령 | 통과 기준 |
|---|---|---|
| 1 | `python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"` | 경로가 `/usr/lib/python3/dist-packages/numpy/…` (`/usr/local`이 아님) |
| 2 | `python3 -c "import torch"` | `ModuleNotFoundError` — **에러가 나야 통과다** |
| 3 | `python3 -c "import ultralytics"` | `ModuleNotFoundError` |
| 4 | `python3 -c "from picamera2 import Picamera2; print('ok')"` | `ok` |
| 5 | `rpicam-hello --list-cameras` | 카메라 목록 출력 (연결돼 있다면) |
| 6 | `ls -1A /usr/local/lib/python3.11/dist-packages/` | 아무것도 안 나옴 (또는 §1-2 기록표와 동일) |
| 7 | `ls -1A ~/.local/lib/python3.11/site-packages/` | 디렉터리 없음 |
| 8 | `pip3 config list --global` | 아무것도 안 나옴 |
| 9 | `sudo dpkg -V python3-numpy python3-simplejpeg python3-picamera2` | 아무것도 안 나옴 |
| 10 | `ls -l /sys/class/leds/ACT/brightness` | `-rw-r--r-- 1 root root` (그룹이 `gpio`면 실패) |
| 11 | `cat /sys/class/leds/ACT/trigger` | 대괄호 값이 §4-5 표의 모델별 기본값 |
| 12 | **보드를 눈으로 본다** | 초록 불이 평소처럼 켜지거나 깜빡인다 |
| 13 | `ls ~/lab` | `No such file or directory` |
| 14 | `grep -n 'lab' ~/.bashrc` | 아무것도 안 나옴 |
| 15 | `hostnamectl --static` | 기록표의 원래 이름 |
| 16 | `grep 127.0.1.1 /etc/hosts` | 위와 같은 이름 |
| 17 | `systemctl is-enabled wayvnc.service` | 기록표의 원래 값 |
| 18 | `ls /etc/udev/rules.d/ \| grep -i led` | 아무것도 안 나옴 |
| 19 | `grep -n act_led /boot/firmware/config.txt` | 아무것도 안 나옴 |
| 20 | `df -h /` | 사용량이 특강 전 수준으로 돌아옴 (pip 스택 약 1~3GB 회수) |

**12번이 이 표에서 가장 중요하다.** 나머지 19개가 다 통과해도 초록 불이 안 켜지면
다음 선생님에게 이 보드는 고장 난 보드다. **명령 출력이 아니라 사람 눈으로 확인한다.**

---

## 6. 제자리 청소로 **보장할 수 없는 것** (정직한 목록)

§4를 완벽히 수행해도 아래는 남거나, 알 수 없거나, 되돌릴 수 없다.
**이 목록이 §1의 백업을 먼저 뜨라는 주장의 전부다.**

1. **"원래 상태"를 모른다.** hostname, 자동 로그인 여부, VNC 활성 여부, 화면 절전, 원래 있던 pip 패키지 —
   §1-2 기록표를 안 남겼으면 되돌릴 **목표값 자체가 없다.** 추측으로 채운 값은 원복이 아니라 새로운 변경이다.
2. **`pip uninstall`은 `RECORD`에 적힌 파일만 지운다.** 설치 후 생성된 `__pycache__`, 다른 패키지가 끼워 넣은
   `.pth`, 이름이 바뀐 스크립트는 목록에 없어서 남는다. §4-1의 일괄 삭제로 상당수 잡히지만 **전부라고 증명할 수 없다.**
3. **pip이 apt 파일을 덮어썼는지 완전히는 모른다.** `dpkg -V`는 체크섬이 다른 파일을 잡아주지만,
   pip이 **추가로 넣은** 파일(원래 패키지에 없던 파일)은 잡지 못한다. `dpkg`가 모르는 파일이기 때문이다.
4. **의존성 그래프를 사람이 손으로 나열했다.** pip에는 `apt autoremove`가 없다.
   `requirements.lock.txt`가 없으면 §4-1의 목록은 **기억에 의존한 목록**이고, 기억은 틀린다.
5. **이미지 제작 중에 돌린 `apt full-upgrade`는 되돌릴 수 없다.** 커널이 올라갔다면 그대로다.
   무엇이 설치·업그레이드됐는지는 이걸로만 확인할 수 있다:
   ```bash
   zgrep -h -E 'Start-Date|Commandline|Install:|Upgrade:' /var/log/apt/history.log*
   #   zgrep : gzip으로 압축된 로그(.gz)까지 함께 검색
   ```
   이 로그를 읽는 것과 되돌리는 것은 다른 문제다. 읽을 수만 있다.
6. **SD카드 쓰기 수명은 되돌아오지 않는다.** `04_trigger_naive.py`는 의도적으로 수천 장을 쓴다(M7a).
   기능적 문제는 아니지만, 남의 카드에 일으킨 마모다.
7. **"이 기기는 이제 깨끗하다"를 증명하는 명령은 존재하지 않는다.**
   §5는 **아는 오염이 없다**는 것만 보인다. 모르는 오염은 정의상 확인할 수 없다.
   유일한 증명 수단은 **원본 이미지와의 비트 단위 대조**이고, 그건 §1에서 뜨라고 한 그 백업이다.

> 그래서 이 문서의 결론은 하나다: **§4는 §1을 안 했을 때의 사과문이지, 대체재가 아니다.**

---

## 7. 하드웨어 없이는 확정할 수 없는 값 (리허설에서 settle)

이 문서에는 조사로 확정한 사실과, **실물 보드에서만 확정되는 값**이 섞여 있다.
아래는 후자다. 리허설(T-1주) 때 한 번에 돌리고, **결과를 이 문서에 직접 적어 넣어라.**

| # | 모르는 것 | 확정하는 명령 | 영향 |
|---|---|---|---|
| 1 | 보드 모델 (B1) | `tr -d '\0' < /proc/device-tree/model; echo` | §4-5의 LED 기본 트리거가 갈린다 |
| 2 | LED 노드 이름이 `ACT`/`led0`/`led-act` 중 무엇인가 | `ls /sys/class/leds/` | 이 문서의 모든 `ACT` 경로. `steps/config.py`의 `LED_PATH`도 같은 값 |
| 3 | 이 보드의 LED 기본 트리거 실제 값 | `cat /sys/class/leds/ACT/trigger` (**특강 준비 전에**) | §4-5 표를 실측으로 대체 |
| 4 | Pi 5의 LED 극성 (1이 소등일 수 있다) | 트리거를 끄고 `echo 1`, `echo 0`을 각각 쓴 뒤 **보드를 눈으로 본다** | 검증 12번의 판정 기준 |
| 5 | 파이썬 버전 디렉터리 (`3.11`?) | `python3 -V` | 이 문서의 모든 `/usr/local/lib/python3.11/…` 경로 |
| 6 | `raspi-config`의 `do_blanking` 인자 의미 | `grep -n -A 15 'do_blanking()' /usr/bin/raspi-config` | §4-7 화면 절전 원복 |
| 7 | 자동 로그인 설정 파일의 실제 위치 | `grep -n -A 20 'do_boot_behaviour()' /usr/bin/raspi-config` | §1-2 기록표의 `grep` 대상이 맞는지 |
| 8 | 학교 보드가 SD 부팅인가 (eMMC/USB면 §1-0 불가) | `lsblk -o NAME,SIZE,TYPE,MOUNTPOINT` | 백업 전략 자체 |
| 9 | 커널 버전 (LED 이름은 커널에 따라 갈린다) | `uname -r` | 2번과 연동 |

**3번은 특별히 강조한다: "기본 트리거 값"은 특강 준비를 시작하기 전에만 관측할 수 있다.**
`echo none`을 한 번이라도 쓰고 나면 원래 값은 사라진다. 표에 적힌 모델별 값은 디바이스 트리 소스에서
읽은 것이라 신뢰도가 높지만, **실측이 소스보다 우선한다.**

---

## 8. 반대 의견 — 이 절차가 틀리거나 과잉일 조건

이 문서를 그대로 따르면 안 되는 경우도 있다. 명시해 둔다.

- **학교가 "그냥 두세요"라고 한다면** 원복이 오히려 손해일 수 있다. 학교가 이 보드를 계속 YOLO 수업에
  쓸 계획이라면 환경을 지우는 것이 자산을 버리는 짓이다. → **원복 전에 담당 선생님께 물어본다.**
  물어보는 비용은 1분, 잘못 지우는 비용은 이미지 재구축이다.
- **그 경우의 올바른 대응은 "원복 안 함"이 아니라 "인수인계"다.** 그대로 두기로 했다면
  `setup/SETUP.md`, `docs/TROUBLESHOOT.md`, 그리고 **이 문서**를 인쇄해서 보드와 함께 남긴다.
  §0의 표를 종이로 남기는 것이 핵심이다 — 오염 자체보다 **오염의 기록이 없는 것**이 다음 사용자를 죽인다.
- **§4를 반쯤 하다 마는 것이 최악이다.** 패키지만 지우고 LED를 안 되돌리면, 파이썬은 깨끗한데 보드는
  고장 나 보인다. **§4를 시작했으면 §5까지 간다.** 시간이 없으면 시작하지 않는 편이 낫다.
- **`~/lab/out/`의 사진 삭제만은 예외 없이 수행한다.** 위 어떤 판단을 하더라도 이건 남기지 않는다(§4-0).

---

## 관련 문서

- `setup/SETUP.md` — ✅ **작성 완료.** 이미지 제작 절차이자 **이 문서 §4의 정본.** 절별 대응은 §4 머리의 표를 볼 것.
  특히 **8장 §8.6(LED 원복)** 과 **§8.1(원래 트리거 값 기록)**, **2장 §2.2(빌드 기록표)** 는 여기서 되돌릴 값을 그 문서에서만 얻을 수 있다
- `setup/requirements.lock.txt` — **미작성(B4 미해결).** 파일은 있으나 안내 주석뿐이다. 실제 보드에서 `pip3 freeze`로 채워지며,
  확정되면 §4-1의 제거 목록은 이 파일 기준으로 갱신한다
- `docs/TROUBLESHOOT.md` — ✅ **작성 완료.** 당일 증상 → 원인 → 조치 표. 원복이 아니라 특강 **중** 대응용이므로 이 문서와 용도가 겹치지 않는다
- `steps/config.py` — `LED_PATH`, `USE_LED`, `MODEL`, `SOURCE` 등 이 문서가 되돌리는 대상의 정의
- `steps/04_trigger_naive.py` — `~/lab/out/`에 사진을 폭증시키는 파일(M7a). §4-0의 원인
- `steps/05_trigger.py` — **미작성(강사가 직접 작성).** `config.LED_PATH`를 실제로 쓰는 파일
- `CLAUDE.md` §14 — 이 문서를 요구한 근거: "시스템 파이썬을 오염시킨 이미지를 남기면 다음 사용자가 그 부채를 갚는다"
