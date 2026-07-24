# SETUP.md — 백지 SD카드에서 검증된 수업용 이미지까지

> **이 레포에서 가장 오래 살아남는 파일이다.**
>
> 재사용 단위는 SD 이미지가 아니라 **이 절차**다. `numpy<2` 핀은 미래에 갚아야 할 부채이고,
> 몇 달 뒤 `ultralytics` 가 numpy 2 를 요구하기 시작하면 이미지는 그날로 죽는다.
> 그때 살아남는 것은 이 문서다. 그러니 **이 문서를 고칠 때는 이미지를 고칠 때보다 더 신중하게** 고친다.
>
> 명령 한 줄마다 "무엇을 하는가" 와 **"왜 하필 이 순서인가"** 를 붙였다.
> 독자는 6개월 뒤의 나 자신, 그리고 패키징을 전혀 모르는 선생님이다.

---

## ⚠️ 시작 전에 — 이 경고를 읽지 않고 아래로 내려가지 말 것

```
╔══════════════════════════════════════════════════════════════════════════╗
║                                                                          ║
║   --break-system-packages 는 "일회용 단일목적 이미지" 에서만 쓴다.       ║
║                                                                          ║
║   이 플래그는 OS 가 관리하는 시스템 파이썬에 pip 이 직접 손대게 허용한다. ║
║   apt 가 깐 패키지를 pip 이 조용히 덮어쓰고, dpkg 는 그 사실을 모른다.    ║
║   그래서 망가져도 `apt` 는 "정상" 이라고 보고한다. 진단이 불가능해진다.   ║
║                                                                          ║
║   이 SD 이미지에서 허용되는 이유는 단 하나 —                             ║
║     · 카드 10장은 dd 복제본이라 비트 단위로 동일하고                     ║
║     · 용도가 하나뿐이며 (이 수업)                                        ║
║     · 망가지면 5분에 다시 굽는다.                                        ║
║   즉 SD 이미지 자체가 이미 컨테이너다. 지킬 시스템이 애초에 없다.        ║
║                                                                          ║
║   ✋ 연구용 Pi, 개인 Pi, 다른 사람이 쓰는 Pi 에는 절대 반사적으로 치지    ║
║      말 것. 그 순간 그 기계의 파이썬 환경은 조용히 오염되고,             ║
║      증상은 몇 주 뒤 엉뚱한 프로젝트에서 터진다.                         ║
║      그런 기계에서는 venv 를 써라. 여기서 안 쓰는 이유는                 ║
║      "venv 가 나쁘다" 가 아니라 "지켜야 할 시스템이 0" 이기 때문이다.    ║
║                                                                          ║
╚══════════════════════════════════════════════════════════════════════════╝
```

---

## 0장. 이 문서를 쓰는 법

### 소요 시간 (실측 아님 — 리허설에서 채울 것)

| 단계 | 예상 |
|---|---|
| 1~4장 (OS·기본설정·apt) | 40분 (대부분 다운로드·재부팅 대기) |
| 5장 (pip 설치) | **미측정.** 다운로드 약 300 MB + 파일 14,000개 압축해제. SD카드 I/O 가 지배한다 |
| 6~9장 (오프라인 자산·LED·배치) | 20분 |
| 10장 (오프라인 검증) | 15분 |
| 11~12장 (동결 + **lock 만으로 재구축**) | 5장 전체를 한 번 더 = 다시 1시간 이상 |
| 13~14장 (복제 10장 + 카드별 설정) | 카드당 10분 |
| 16장 (수업 당일 사전 접속) | **45분 (성인 4~5명) / 60분 (2명)** — 수업 시간 밖이고, 이 시간이 없으면 시간표가 무효다 |

> 5장의 실측값은 리허설에서 `time` 을 붙여 재고 이 표에 적는다.
> 지금 숫자를 지어내지 않는 이유는, 지어낸 숫자를 보고 일정을 짜면 그 일정이 틀리기 때문이다.

### 준비물

- Raspberry Pi 본체 1대 (마스터 카드 제작용) + 파이카메라 1대 + 리본케이블
- **HDMI 모니터 + USB 키보드** — 10장(오프라인 검증)에서 반드시 필요하다. 랜선을 뽑으면 VNC 도 같이 죽기 때문에, 화면을 볼 수단이 물리적으로 하나 더 있어야 한다
- SD카드 (마스터 1장 + 배포용 10장 + **예비 2장**), 32 GB 권장 (16 GB 도 되지만 여유가 없다)
- 카드 리더기, `dd` 를 돌릴 노트북 (macOS/Linux)
- 인터넷 (이미지 제작 시점에만. 수업 당일에는 필요 없다 — 그게 이 문서의 목적이다)

### 아직 확정되지 않은 것 — 리허설에서 눈으로 봐야 하는 항목

**이 표에 있는 것은 하드웨어 없이는 답할 수 없다. 추측해서 적는 것보다 모른다고 적는 게 낫다.**
추측이 틀린 것은 교실에서 20명 앞에서 발견되지만, 모른다고 적힌 것은 리허설에서 발견된다.

| # | 미확정 항목 | 막고 있는 것 | 확정 명령 | 본문 위치 |
|---|---|---|---|---|
| B1 | 보드 모델 (Pi 5 / 4 / Zero 2W) | `IMGSZ`, `03_stream.py` 포함 여부 | `cat /proc/device-tree/model` | 5장 §5.7, 17장 |
| L1 | LED 노드 이름 (`ACT` / `led0` / `led-act`) | `config.py` 의 `LED_PATH` | `ls /sys/class/leds/` | 8장 |
| L2 | LED 극성 (1=점등인가 소등인가) | 05번 파일의 동작 방향 | 8장 §8.4 (눈으로 본다) | 8장 |
| D1 | `do_blanking` 이 labwc 에서 실제로 먹는가 | 수업 중 화면 꺼짐 | 20분 방치 후 관찰 | 3장 §3.5 |
| D2 | `Preview.QT` 가 wayvnc 세션에서 뜨는가 / `QT_QPA_PLATFORM` 값 | `03_stream.py` 생존 | 9장 §9.3 | 9장 |
| D3 | headless 해상도 자동 리사이즈 동작 여부 | VNC 화면 크기 | `wlr-randr` | 3장 §3.4 |
| P1 | `ultralytics 8.4.104` 가 `torch 2.9.1` 에서 실제로 도는가 | pip 핀 전체 | 5장 §5.7 | 5장 |
| P2 | Zero 2W 512 MB 로 `import torch` 가 사는가 | Zero 2W 채택 가능 여부 | 5장 §5.8 | 5장 |
| N1 | 교내망에서 DNS 지연이 몇 초인가 | `YOLO_OFFLINE` 이 필수인지 옵션인지 | 10장 Pass B | 10장 |
| O1 | OS 이미지 파일명·체크섬이 아직 유효한가 | 1장 전체 | 1장 §1.2 | 1장 |
| **S1** | **학교 데스크톱의 화면보호기·자동 로그아웃·공용 계정·복원 정책** | **채택된 시간표 전체(사전접속형)** | 16장 §16.1 의 7개 항목 — **말이 아니라 한 대를 실제로 그렇게 두고 확인** | 16장 |

> **S1 은 이 표에서 유일하게 라즈베리파이와 무관한 항목인데, 실패했을 때 잃는 것이 가장 크다.**
> 다른 항목이 틀리면 파일 하나·모듈 하나가 깨지지만, S1 이 틀리면 **하루 전체의 배치가 무효가 된다.**
> 그래서 이미지 제작보다 먼저 학교 방문에서 닫아야 하는 유일한 항목이다.

---

## 1장. OS 이미지 — 버전을 못 박는다

### §1.1 왜 최신을 쓰지 않는가

**받아야 하는 것: Raspberry Pi OS (64-bit) *Desktop*, Debian 12 "Bookworm", 2025-05-13 빌드.**

세 가지 이유로 최신 다운로드를 쓰면 안 된다.

1. **raspberrypi.com 의 기본 다운로드는 이제 Bookworm 이 아니라 Trixie 다.** (2025-10-01 이후)
   Trixie 는 Python 3.13 이고, 이 문서의 모든 `python3.11` 경로가 전부 틀리게 된다.
   또 Trixie 에서는 `raspberrypi-ui-mods` 패키지 자체가 없어졌다 (`rpd-metas` 로 대체).
   즉 3장의 VNC·해상도 근거가 통째로 무효가 된다.
2. **2024-10-22 이전 Bookworm 은 보드마다 데스크톱이 다르다.** Pi 4/5 는 Wayland, 그 이전 모델은 X11.
   그러면 VNC 서버가 보드에 따라 wayvnc 가 되기도 하고 RealVNC 가 되기도 한다. B1 이 미확정인 상태에서
   이 분기를 남겨두면 안 된다.
3. **2025-05-13 은 마지막 Bookworm 계열 이미지**이고, 이 문서의 모든 검증(패키지 버전, 커널, LED 노드 이름)이
   그 이미지 기준으로 쓰였다. 다른 날짜를 쓰면 검증이 검증이 아니게 된다.

### §1.2 받기

```bash
# 이미지 다운로드. -L 은 리다이렉트 따라가기, -O 는 원래 파일명 그대로 저장.
curl -LO https://downloads.raspberrypi.com/raspios_arm64/images/raspios_arm64-2025-05-13/2025-05-13-raspios-bookworm-arm64.img.xz
```

```bash
# ⚠️ O1 미확정: 위 URL 이 아직 살아 있는지 먼저 확인한다.
# -I 는 헤더만 받기(본문 안 받음), -L 은 리다이렉트 따라가기. 200 이 나와야 한다.
curl -sIL -o /dev/null -w '%{http_code}\n' https://downloads.raspberrypi.com/raspios_arm64/images/raspios_arm64-2025-05-13/
```

- 404 가 나오면 <https://downloads.raspberrypi.com/raspios_arm64/images/> 목록을 눈으로 열어
  `raspios_arm64-2025-05-**` 중 가장 최신을 고르고, **고른 날짜를 이 문서에 다시 적는다.**
- `raspios_arm64` = Desktop 판이다. `raspios_lite_arm64`(데스크톱 없음)를 받으면 VNC·labwc·PyQt5 가 전부 없어서
  3장·9장이 통째로 무너진다. `raspios_full_arm64`(권장 소프트웨어 포함)는 불필요하게 크다.

### §1.3 굽기

Raspberry Pi Imager 를 쓴다. "OS 커스터마이즈" 화면에서 **미리** 넣어두면 좋은 것:

| 항목 | 값 | 이유 |
|---|---|---|
| 사용자 이름 | `pi` (또는 팀에서 합의한 하나) | **10장 모두 같아야 한다.** `~/lab` 경로와 `gpio` 그룹 소속이 사용자에 묶여 있다 |
| 비밀번호 | 팀에서 합의한 하나 | 학생이 VNC 로그인에 쓴다 (3장 §3.3 참조) |
| SSH 활성화 | 켬 (비밀번호 인증) | 2장부터 SSH 로 작업하면 훨씬 빠르다 |
| Wi-Fi | 필요하면 | 유선을 쓸 거면 안 넣어도 된다 |
| 로케일 | `Asia/Seoul`, 키보드 `us` 또는 `kr` | |

> ⚠️ **여기서 만든 사용자가 "첫 사용자" 다.** Raspberry Pi OS 는 첫 사용자만 `gpio` 그룹에 자동으로 넣는다.
> 나중에 손으로 계정을 하나 더 만들면 그 계정은 `gpio` 에 없고, 8장의 LED 권한이 그 계정에서만 조용히 실패한다.
> **계정은 하나만 만든다.**

---

## 2장. 첫 부팅과 기본 위생

카드를 꽂고 부팅한 뒤, SSH 로 붙는다.

```bash
# 노트북에서. <카드에서 정한 사용자>@raspberrypi.local 로 접속.
ssh pi@raspberrypi.local
```

### §2.1 지금이 유일하게 apt 를 통째로 올리는 시점

```bash
# 패키지 목록 갱신. 설치는 아직 안 한다.
sudo apt update
# 커널 포함 전체 업그레이드. full-upgrade 는 의존성이 바뀌면 패키지 제거까지 허용한다(upgrade 는 안 함).
sudo apt full-upgrade -y
sudo reboot
```

**왜 여기서 하는가:** 커널 버전이 LED 노드 이름을 바꾼다. 커널 6.1 대의 Pi 4 는
`/sys/class/leds/led-act` 로 보일 가능성이 있고, 6.6 이상이면 깔끔하게 `ACT` 로 보인다.
8장에서 LED 경로를 확정하기 **전에** 커널을 고정해야 그 확정이 의미가 있다.
반대로, 5장(pip)에서 이미 핀을 박은 뒤에 apt 를 올리면 애써 맞춘 조합이 흔들린다.
**apt 대공사는 pip 이전에 딱 한 번.**

```bash
# 재부팅 후. 이 두 줄의 출력을 이 문서 아래 §2.2 표에 받아 적는다.
uname -r
cat /etc/os-release | head -2
```

### §2.2 빌드 기록 (여기에 실제 값을 적어 넣을 것)

| 항목 | 값 |
|---|---|
| 이미지 파일명 | `(적을 것)` |
| `uname -r` | `(적을 것)` |
| 빌드 날짜 | `(적을 것)` |
| 보드 모델 (`cat /proc/device-tree/model`) | `(적을 것 — B1)` |
| 카메라 모듈 (v2/v3) | `(적을 것)` |

이 표가 비어 있으면 이 이미지는 재현 불가능하다. **lock 파일보다 이 표가 먼저다.**

### §2.3 자동 업데이트/알림 끄기

```bash
# apt 가 백그라운드에서 멋대로 갱신·업그레이드하는 타이머 2개를 끈다.
# disable = 부팅 시 자동시작 해제, --now = 지금 즉시 정지도 같이.
sudo systemctl disable --now apt-daily.timer apt-daily-upgrade.timer
# mask = 다른 무언가가 의존성으로 깨워도 시작 자체를 금지 (disable 보다 강함).
sudo systemctl mask apt-daily.service apt-daily-upgrade.service
```

**왜 여기서:** 수업 중에 apt 가 깨어나면 (a) 네트워크를 쓰고 (b) SD카드 I/O 를 잡아먹고
(c) 최악의 경우 5장에서 못 박은 핀을 흔든다. 세 가지 다 4시간 예산을 직접 공격한다.

```bash
# Raspberry Pi Connect(원격 접속 서비스)가 깔려 있으면 끈다. 없으면 "not loaded" 가 나오고 그걸로 끝.
systemctl --user disable --now rpi-connect 2>/dev/null || echo "rpi-connect 없음 - 넘어감"
```

---

## 3장. 원격 접속 — 자동로그인 → VNC 순서를 반드시 지킨다

> **이 장의 순서가 이 문서 전체에서 가장 자주 틀리는 곳이다.**
> `do_vnc` 는 "지금 어떤 컴포지터 프로세스가 돌고 있는가" 를 `pgrep` 으로 실시간 검사해서 분기한다.
> 설정 파일을 보는 게 아니다. 그래서 데스크톱이 안 떠 있는 상태에서 실행하면
> **조용히 X11/RealVNC 쪽 가지로 빠져서 인터넷에서 RealVNC 서버를 apt 로 받으려고 한다.**
> 자동로그인을 먼저 켜야 → 재부팅 시 labwc 가 뜨고 → 그제서야 `do_vnc` 가 옳은 가지를 탄다.

### §3.1 자동로그인 (VNC 보다 먼저)

```bash
# 부팅 후 자동으로 데스크톱에 로그인. B4 = Desktop Autologin.
# (B1=콘솔, B2=콘솔 자동로그인, B3=데스크톱 수동로그인, B4=데스크톱 자동로그인)
sudo raspi-config nonint do_boot_behaviour B4
sudo reboot
```

- `nonint` = 비대화형(non-interactive). 메뉴 창을 띄우지 않고 바로 함수를 부른다.

**자동로그인이 편의 기능이 아니라 필수인 이유 (BLOCKS_CLASS_DAY):**
wayvnc 의 인증은 `/etc/pam.d/wayvnc` 를 타는데, 거기에 `pam_allow_desktopuser.so` 가 들어 있다.
이 모듈은 logind 에게 "이 사용자가 지금 **활성 Wayland 세션을 소유하고 있는가**" 를 묻고, 아니면 거절한다.
즉 **로그인 화면(greeter)에서 멈춰 있는 Pi 는, 학생이 아이디·비밀번호를 정확히 쳐도 VNC 접속을 거절한다.**
게다가 그 거절은 학생 쪽 뷰어 대화상자로만 나타나고 Pi 에는 아무 traceback 도 남지 않는다.
즉 우리 수업의 C2/C3 계약(원인을 좁히는 실패, 읽을 수 있는 에러)이 통하지 않는 유일한 구간이다.
**그래서 자동로그인은 켜는 게 아니라 반드시 켜져 있어야 한다.**

```bash
# 재부팅 후 확인. graphical.target 이 나와야 하고, labwc 프로세스가 살아 있어야 한다.
systemctl get-default
pgrep -x labwc && echo "labwc 실행 중 — do_vnc 를 실행해도 되는 상태"
```

### §3.2 VNC 켜기

```bash
# labwc 가 실제로 돌고 있을 때만 실행되도록 가드를 건다.
pgrep -x labwc >/dev/null || { echo "중단: labwc 가 안 돌고 있다. §3.1 자동로그인부터 다시."; exit 1; }

# VNC 활성화. 0 = 켜기.
sudo raspi-config nonint do_vnc 0
```

- **`0` 이 "켜기" 인 이유:** `nonint` 모드는 whiptail 대화상자의 *종료 상태*를 인자로 대신 받는다.
  쉘에서 종료 상태 0 은 성공/예(Yes) 다. 그래서 `0`=예=활성화, `1`=아니오=비활성화다.
  C 언어식 `1=참` 의 반대다. **`do_vnc 1` 이라고 쓰면 VNC 가 꺼진다.** 이 규칙은 `do_ssh`, `do_camera` 등
  모든 `do_*` 토글에 똑같이 적용된다.

```bash
# 확인 3종.
systemctl is-enabled wayvnc.service      # enabled 여야 한다
systemctl is-active  wayvnc.service      # active 여야 한다
ss -ltnp | grep 5900                     # [::]:5900 이 보여야 한다
dpkg -l realvnc-vnc-server 2>/dev/null | grep '^ii' && echo "⚠️ 경고: RealVNC 가 깔렸다 = 잘못된 가지를 탔다"
```

- `ss` = 소켓 상태 보기, `-l` 듣는 중(listening), `-t` TCP, `-n` 숫자로, `-p` 프로세스 이름.
- **`0.0.0.0:5900` 이 아니라 `[::]:5900` 이 정상이다.** 라즈베리파이가 배포하는 `/etc/wayvnc/config` 는
  `address=::` (IPv6 와일드카드) 로 되어 있고, 리눅스 기본값 덕분에 IPv4 클라이언트도 그대로 붙는다.

> ⚠️ **`/boot/firmware/cmdline.txt` 에 `ipv6.disable=1` 을 절대 넣지 말 것.**
> 인터넷에 흔한 "라즈베리파이 속도 개선" 팁이지만, 그 순간 wayvnc 가 소켓 바인딩에 실패해
> 서비스가 죽고 **10대 전부 VNC 가 사라진다.** 클라이언트 쪽에는 그냥 "연결 실패" 로만 보인다.

### §3.3 학생이 쓸 클라이언트

**TigerVNC Viewer 로 표준화한다.** 학교 데스크톱에 **수업 전에 미리** 깔아 달라고 요청하고,
오프라인 설치 파일을 USB 에 담아 간다.

- 접속 주소: `pi-03.local:5900` (호스트명은 14장에서 카드별로 정한다)
- 로그인: **Pi 의 사용자 이름 + 비밀번호** (PAM 인증). 별도의 "VNC 비밀번호" 같은 것은 없다.
- RealVNC Viewer 는 "지원하지 않음" 으로 취급한다. 붙긴 하지만 인증 방식을 `User (RSA-AES)` 로
  바꿔야 하고, 그 조합은 검증되지 않았다. IT 가 RealVNC 만 깔아준다면 **리허설에서 반드시 실물로 확인**한다.

### §3.4 헤드리스 해상도 (D3 미확정)

**기본적으로 아무것도 하지 않는다.** 현재 Bookworm 은 모니터가 없어도
`/etc/xdg/labwc/environment` 의 `LABWC_FALLBACK_OUTPUT=NOOP-1` 덕분에
1920x1080 가상 출력을 스스로 만든다. 그리고 wayvnc 0.9.1 은 클라이언트 창 크기에 맞춰
그 출력을 자동으로 리사이즈한다 (매뉴얼에 `-R, --disable-resizing` 이라는 *끄는* 옵션이 있다는 것이
켜져 있다는 증거다).

```bash
# ⚠️ D3 확정 명령 — 반드시 HDMI 를 물리적으로 뽑은 상태에서, SSH 로 실행한다.
# WAYLAND_DISPLAY / XDG_RUNTIME_DIR 은 SSH 세션에 없으므로 손으로 넣어준다.
WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/run/user/1000 wlr-randr
```

- `NOOP-1` 이 1920x1080 로 보이면 정상이다.
- 그 뒤 TigerVNC 창 크기를 바꾸고 위 명령을 다시 쳐서 모드가 따라오는지 본다. 따라오면 끝.

> ❌ **`raspi-config` 의 Display Options → VNC Resolution 을 쓰지 말 것.**
> `do_vnc_resolution()` 에는 wayfire 분기와 X11 분기만 있고 **labwc 분기가 아예 없다.**
> labwc 에서는 X11 전용 autostart 파일을 하나 써놓고 조용히 아무 일도 하지 않는다.
> "설정했는데 안 바뀌네" 로 리허설 30분을 태우는 대표적 함정이다.

따라오지 않을 때만 (그리고 그때만) 아래 한 줄:

```bash
# 학생 사용자로 실행. labwc 가 세션 시작 시 실행하는 사용자 autostart 에 해상도를 고정한다.
mkdir -p ~/.config/labwc
echo 'wlr-randr --output NOOP-1 --custom-mode 1280x720@60Hz &' >> ~/.config/labwc/autostart
```

`cmdline.txt` 에 `video=HDMI-A-1:...` 를 넣는 방법도 있지만 **마지막 수단이다.**
그것을 넣으면 labwc 가 "진짜 모니터가 있다" 고 믿어 `NOOP-1` 을 안 만들고,
그 결과 클라이언트 리사이즈 기능까지 같이 잃는다.

### §3.5 화면 절전(블랭킹) 끄기 — D1 미확정

```bash
# 화면 절전 비활성화. 여기서 1 은 "아니오/끄기" 다 (§3.2 의 종료상태 규약과 동일).
sudo raspi-config nonint do_blanking 1
```

> ⚠️ **이 한 줄은 이 문서에서 유일하게 근거로 검증하지 못한 raspi-config 호출이다.**
> `do_vnc_resolution` 이 labwc 에서 조용한 no-op 이라는 것을 확인한 이상,
> `do_blanking` 도 X11 전용 경로일 가능성을 배제할 수 없다. **명령을 쳤다는 것은 증거가 아니다.**
>
> 확정 방법은 하나뿐이다 — **리허설에서 VNC 를 붙여놓고 20분 이상 아무것도 만지지 않는다.**
> 화면이 꺼지면 아래로 원인을 좁힌다.
> ```bash
> pgrep -a swayidle    # 유휴 감시 데몬이 도는지
> pgrep -a wlopm       # 출력 전원 관리 도구가 도는지
> ```
> 여기서 잡히는 프로세스를 끄는 것이 실제 해법이며, **찾은 해법을 이 문서 이 자리에 적어 넣는다.**

---

## 4장. apt 패키지 — pip 보다 먼저

**순서 이유:** `picamera2` 는 pip 으로도 깔리지만, 그 아래 `libcamera` 파이썬 바인딩이
pybind11 로 빌드된 네이티브 확장이고 **apt 로만 배포된다.** pip 판을 먼저 깔면 import 에서 죽는다.
그리고 apt 를 나중에 깔면 apt 가 자기 numpy 를 다시 끌어와 5장에서 맞춘 조합을 흔든다.
**apt 먼저, pip 나중. 예외 없다.**

```bash
# 카메라 스택. Desktop 이미지에는 보통 이미 깔려 있지만, 멱등(여러 번 실행해도 같은 결과)이라 그냥 실행한다.
sudo apt install -y python3-picamera2
```

```bash
# Qt 프리뷰용. 03_stream.py 의 Preview.QT 가 이걸 쓴다.
sudo apt install -y python3-pyqt5
```

> ❌ **`--no-install-recommends` 를 붙이지 말 것.**
> `python3-pyqt5` 는 `python3-picamera2` 의 Depends 가 아니라 **Recommends** 다.
> 이미지 다이어트를 한다고 recommends 를 끄면 `Preview.QT` 가 통째로 사라지고,
> 그 사실은 수업 당일 `03_stream.py` 에서 ImportError 로 처음 드러난다.

```bash
# (선택) 한글 폰트. 지금 코드는 한글을 이미지 위에 그리지 않으므로 필수가 아니다.
# 나중에 PIL 로 한글 오버레이를 그리기로 하면 그때 필요해진다. 6장 §6.4 참조.
sudo apt install -y fonts-nanum
```

```bash
# 확인: picamera2 가 numpy C-ABI 를 실제로 건드리는 지점까지 살아 있는가.
python3 -c "import picamera2, simplejpeg, libcamera; print('apt 카메라 스택 OK')"
dpkg -s python3-pyqt5 2>/dev/null | grep '^Status'
```

> **왜 `simplejpeg` 를 같이 import 하나 (중요한 정정):**
> "numpy 를 1.x 에 묶어야 하는 이유는 picamera2 / libcamera 가 numpy C-ABI 로 컴파일되어서" 라는
> 설명이 널리 퍼져 있는데 **틀렸다.**
> - `python3-picamera2` 는 `Architecture: all` — 순수 파이썬이다. 컴파일된 부분이 없다.
> - `python3-libcamera` 의 Depends 에는 numpy 가 아예 없다. pybind11 바인딩은 numpy C-API 를 안 쓴다.
>
> 진짜 ABI 인질은 **`python3-simplejpeg`** 다. 그 패키지의 Depends 에
> `python3-numpy-abi9` 라는 데비안 전용 가상 패키지가 박혀 있고, 이것이 곧 "numpy 1.x C-ABI" 를 뜻한다.
> `picamera2/request.py` 가 모듈 최상단에서 `import simplejpeg` 를 하므로,
> `from picamera2 import Picamera2` 한 줄이 numpy C-ABI 경계를 넘는다.
> **틀린 이유를 문서에 적어두면, 6개월 뒤의 내가 그 틀린 이유를 확인하고 "근거가 없네" 하며 핀을 풀어버린다.**

---

## 5장. pip — 순서가 곧 정답이다

> ```
> ┌────────────────────────────────────────────────────────────────────────┐
> │ 다시 한 번: --break-system-packages 는 일회용 이미지 전용이다.        │
> │ 연구용 Pi 에 이 장을 복사해 붙이지 마라.                              │
> └────────────────────────────────────────────────────────────────────────┘
> ```

### §5.1 pip 설정을 이미지에 못 박는다

```bash
# PEP 668 가드를 전역으로 해제한다. --global 을 빼면 안 된다(아래 설명).
sudo pip3 config set --global global.break-system-packages true
```

- `config set` = pip 설정 파일에 키=값 기록 / `global.break-system-packages` = 모든 서브커맨드에 적용되는 키.
- **`--global` 이 없으면 `/root/.config/pip/pip.conf` 에 들어간다.** 그건 root 홈에만 유효해서
  이미지 전체 설정이 되지 못한다. `--global` 을 붙여야 `/etc/pip.conf` 에 들어가고, 사용자와 무관해진다.

```bash
# 확인: /etc/pip.conf 가 생겼고 값이 들어갔는지.
cat /etc/pip.conf
pip3 config debug | head -30
```

**PEP 668 이 무엇인가:** Bookworm 부터 `/usr/lib/python3.11/EXTERNALLY-MANAGED` 라는 표식 파일이 있으면
pip 이 시스템 파이썬 설치를 거부한다 (`error: externally-managed-environment`).
라즈베리파이 OS 는 이 파일을 `raspberrypi-sys-mods` 패키지로 **덮어써서** 자기 문구로 배포한다.
그래서 `sudo rm` 으로 지우면 안 된다 — `apt upgrade` 한 번에 되살아나고, 이미지가 조용히 원복된다.
**설정 파일로 우회하는 것이 유일하게 안정적인 방법이다.**

> 아래 모든 pip 명령에 `--break-system-packages` 를 **또** 붙인다. `/etc/pip.conf` 가 이미 있으니 중복이다.
> 일부러 중복시키는 이유: 이 문서에서 한 줄만 잘라다 다른 곳에 붙여넣어도 그 한 줄이 독립적으로 옳도록.
> 반쪽만 플래그가 붙은 명령 목록이 가장 위험하다.

### §5.2 설치 계획을 먼저 본다 (실제로 깔기 전에)

```bash
# --dry-run: 실제로 설치하지 않고 계획만. --report -: 계획을 JSON 으로 표준출력에.
# -q(quiet) 가 반드시 필요하다. 없으면 "Collecting..." 로그가 JSON 과 섞여 파싱이 깨진다.
# (--dry-run --report 조합은 PEP 668 검사를 건너뛰므로 여기엔 플래그가 필요 없다)
sudo pip3 install -q --dry-run --report - \
  "numpy==1.26.4" "torch==2.9.1" "torchvision==0.24.1" "ultralytics==8.4.104" \
  | python3 -c "import json,sys; d=json.load(sys.stdin); print('\n'.join(sorted(i['metadata']['name']+'=='+i['metadata']['version'] for i in d['install'])))"
```

**이 출력에서 확인할 것 (하나라도 어긋나면 설치하지 말 것):**

| 확인 항목 | 통과 조건 |
|---|---|
| `nvidia-*`, `cuda-*`, `triton` | **한 줄도 없어야 한다** |
| `numpy` | `1.26.4` |
| `torch` | `2.9.1` |
| `opencv-python` | 나온다 (정상이다. §5.5 에서 걷어낸다) |
| 전체 줄 수 | 40줄 안쪽 |

### §5.3 numpy 먼저

```bash
sudo pip3 install --break-system-packages "numpy==1.26.4"
```

**왜 첫 번째인가:** 뒤에 오는 모든 패키지가 numpy 버전에 따라 다른 것을 고른다.
numpy 를 먼저 확정해두면 pip 이 뒤로 되짚어 가며(backtrack) 큰 wheel 을 받았다 버리는 낭비가 사라진다.

**왜 `<2` 가 아니라 정확히 `1.26.4` 인가 — 위아래 양쪽에 벽이 있다.**

- **천장:** numpy 2.x 는 C-ABI 파괴적 변경이었다. apt 로 깔린 `python3-simplejpeg`(4장 참조)가 죽는다.
  증상: `AttributeError: _ARRAY_API not found` 또는 `ImportError: numpy.core.multiarray failed to import`.
- **바닥:** `ultralytics/nn/tasks.py` 는 `.pt` 를 언피클할 때 `numpy._core` 모듈 경로를 만나면
  `requires numpy>=1.26.1` 라는 에러를 낸다. numpy 2.x 로 피클된 체크포인트가 그렇다.
  우리가 받을 `yolov8n.pt` 가 어느 numpy 로 피클됐는지 알 수 없으므로 **바닥도 진짜 벽이다.**
- 그래서 후보는 `1.26.1 ≤ x < 2` 이고, 그 중 마지막인 **1.26.4** 를 쓴다.
- 덤: `matplotlib` 최신판이 `numpy>=1.25` 를 요구한다. apt 와 같은 `1.24.2` 로 맞추면
  matplotlib 이 되짚어 내려가느라 wheel 을 몇 개씩 받았다 버린다. 1.26.4 는 그 문제도 같이 없앤다.

```bash
# 확인: 버전과 "어느 경로의 numpy 가 이겼는가".
python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"
```

`/usr/local/lib/python3.11/dist-packages/numpy/...` 가 나와야 한다.
데비안의 `sys.path` 는 `/usr/local/...`(pip) 이 `/usr/lib/python3/dist-packages`(apt) 보다 **앞선다.**
그래서 pip 의 1.26.4 가 apt 의 1.24.2 를 가린다(shadow). 이 가림이 정상 동작이고, 우리가 기대는 메커니즘이다.

### §5.4 torch / torchvision — 버전을 반드시 고정한다

```bash
sudo pip3 install --break-system-packages "torch==2.9.1" "torchvision==0.24.1"
```

**여기가 이 문서 전체에서 가장 조사 비용이 컸던 한 줄이다. 세 가지가 동시에 걸려 있다.**

1. **CUDA 지옥 (2.11.0 이상).** torch 2.11.0 부터 의존성 마커에서 `platform_machine == "x86_64"` 가
   사라졌다. 그래서 라즈베리파이(=Linux)에도 `nvidia-cudnn`, `nvidia-nccl`, `triton` 등이 조건에 걸려
   **약 2.9 GB 의 NVIDIA wheel 을, GPU 가 없는 보드에 내려받는다.** 압축 해제하면 수 GB 다.
2. **SIGILL 지뢰 (정확히 2.10.0).** torch 2.10.0 의 `libc10.so` 안에 있는 mimalloc 할당자가
   ARMv8.1 LSE 원자연산으로 컴파일되어 있다. **Cortex-A72(Pi 4), Cortex-A53(Pi 3 / Zero 2W)에는 그 명령이 없다.**
   결과는 `import torch` 한 줄에서 `Illegal instruction (core dumped)`.
   Pi 5(Cortex-A76)만 무사하다. B1 이 미확정인 상황에서 2.10.0 은 절대 못 쓴다.
   **더 나쁜 점:** SIGILL 은 네이티브 코드에서 프로세스를 즉사시키므로 `sys.excepthook` 이 아예 안 돈다.
   즉 우리 수업이 설계한 C3 계약(traceback 뒤에 진단 명령 붙이기)이 **유일하게 통하지 않는 실패**다.
3. **위 둘의 교집합.** 조건 1을 만족하려면 `≤ 2.10.0`, 조건 2를 만족하려면 `≠ 2.10.0`.
   PyPI 에서 둘 다 만족하는 마지막 버전이 **2.9.1** 이다. wheel 크기 약 104 MB.
   `torchvision 0.24.1` 은 `torch==2.9.1` 을 정확히(`==`) 핀하므로 짝으로 같이 고정해야 한다.

**대안 (더 최신 torch 가 필요해지면):** PyPI 대신 CPU 전용 인덱스를 쓴다. `+cpu` 빌드에는 NVIDIA 의존성이 아예 없다.

```bash
# 지금은 쓰지 않는다. 위 조합이 리허설에서 실패했을 때만.
# --index-url: 기본 PyPI 대신 이 주소에서 패키지를 찾는다.
# sudo pip3 install --break-system-packages --index-url https://download.pytorch.org/whl/cpu \
#   "torch==2.13.0+cpu" "torchvision==0.28.0+cpu"
```

```bash
# 확인 1: NVIDIA 가 한 톨도 없어야 한다. 아무 출력이 없어야 정상이다.
pip3 list 2>/dev/null | grep -iE 'nvidia|cuda|triton' && echo "⚠️ CUDA 스택이 들어왔다 — 5장 처음부터 다시" || echo "CUDA 없음 OK"
```

```bash
# 확인 2 (SIGILL 검사). 이 한 줄이 살아남으면 2번 지뢰는 피한 것이다.
python3 -c "import torch; print('torch', torch.__version__, 'import OK')"
```

### §5.5 ultralytics, 그리고 opencv 를 되돌리는 두 줄

```bash
sudo pip3 install --break-system-packages "ultralytics==8.4.104"
```

```bash
# ⚠️ 순서 절대 중요 — 반드시 "삭제 후 설치". 반대로 하면 cv2 가 통째로 사라진다.
sudo pip3 uninstall -y --break-system-packages opencv-python
sudo pip3 install --break-system-packages "opencv-python-headless==4.11.0.86"
```

**왜 깔았다가 지우는 이상한 짓을 하는가:**

`ultralytics` 의 의존성은 `opencv-python`(GUI 포함 풀 빌드)이다. `opencv-python-headless` 가 아니다.
그리고 pip 은 이 둘을 **완전히 다른 배포판**으로 취급해서, 둘 다 설치하는 계획을 세우고도 **에러를 내지 않는다.**
그런데 두 wheel 은 `cv2/__init__.py`, `cv2/cv2.abi3.so` 를 포함한 128개 경로를 공유한다.
즉 **나중에 풀린 쪽이 이긴다.** 어느 쪽이 이길지는 보장되지 않는다.
opencv 공식 README 도 "네 종류 중 하나만 골라라, 같은 환경에 여러 개 깔지 마라" 라고 못 박고 있다.

그래서 우리는 (a) ultralytics 가 끌고 온 풀 빌드를 명시적으로 걷어내고 (b) headless 를 다시 깐다.

**순서를 뒤집으면 왜 죽는가:** headless 를 먼저 깔고 나중에 `opencv-python` 을 지우면,
pip 은 `opencv-python` 의 RECORD 에 적힌 128개 경로를 **누가 마지막에 썼든 상관없이 전부 지운다.**
그래서 headless 가 써놓은 `cv2.abi3.so` 까지 같이 날아가고,
`pip3 list` 에는 opencv-python-headless 가 멀쩡히 보이는데 `import cv2` 는 `ModuleNotFoundError` 가 난다.
초보자는커녕 숙련자도 못 푸는 상태가 된다.

**`--break-system-packages` 가 uninstall 에도 필요한 이유:**
Bookworm 의 pip 23.0.1 은 `uninstall.py` 에서 PEP 668 검사를 **무조건** 한다
(install 쪽은 조건부인데 uninstall 쪽은 조건이 없다). 플래그를 빼면
"설치는 됐는데 삭제 줄에서만 externally-managed-environment 로 멈추는" 상태가 되고,
하필 그 줄이 순서상 가장 중요한 줄이다.

**왜 `4.11.0.86` 인가:** opencv 4.12.0.88 부터 메타데이터가 `numpy>=2` 로 바뀌었다.
numpy 1.26.4 와 공존 가능한 마지막 버전이 4.11.0.86 이다.

> ⚠️ **`4.13.0.90` 으로는 절대 올리지 말 것.**
> 그 버전은 OpenSSL 3.0.x 환경에서 `import cv2` 자체가 FIPS 자체검사 실패로 **abort(종료코드 134)** 한다.
> Bookworm 은 Debian 12 = OpenSSL 3.0.x 이므로 정확히 그 조건이다.
> 파이썬 예외가 아니라 프로세스 즉사라서 traceback 이 없다 — SIGILL 과 같은 부류의,
> 우리 C3 계약이 통하지 않는 실패다. (참고로 `ultralytics` 자신도 `!=4.13.0.90` 으로 배제하고 있다)

### §5.6 opencv 가 정확히 한 벌인지 확인

```bash
# 이 줄의 출력은 정확히 1줄, 그리고 그 1줄은 opencv-python-headless 여야 한다.
pip3 list 2>/dev/null | grep -i opencv
```

```bash
# GUI 백엔드가 실제로 빠졌는지 빌드 정보로 확인한다. GTK/QT 항목이 NO 여야 한다.
python3 -c "import cv2; print(cv2.__version__, cv2.__file__)"
python3 -c "import cv2; print(cv2.getBuildInformation())" | grep -iE '^\s*(GUI|GTK|QT)' 
```

> `hasattr(cv2, 'imshow')` 로 판정하지 않는다. headless 빌드도 버전에 따라 심볼 자체는 노출하고
> 호출 시점에 에러를 내는 경우가 있어서, 이 검사는 결론을 못 낸다. **배포판 개수 + 빌드 정보가 판정 기준이다.**

> **📌 브리프와 실제가 다른 지점 — 기록해 둔다.**
> 프로젝트 전제에는 "cv2.imshow 는 headless 라서 *존재하지 않는다*" 라고 되어 있었다.
> 실제로는 위 절차를 밟아야 headless 가 되고, 절차를 밟지 않으면 풀 빌드가 이긴다.
> 그러므로 step 파일이 `cv2.imshow` 를 안 쓰는 이유는 **"API 가 없어서" 가 아니라
> "세션에 디스플레이가 있다고 가정할 수 없어서"** 다. 이유를 정확히 적어야 나중에 누가
> "어? imshow 있는데?" 하며 코드에 집어넣는 일을 막을 수 있다.

**그리고 headless 가 필요한 진짜 이유는 하나 더 있다 (이쪽이 더 급하다):**
`03_stream.py` 는 `Preview.QT` 를 쓴다. 풀 빌드 `opencv-python` 은 **자체 Qt 플러그인을 번들**해서
`cv2/qt/plugins/` 에 넣는다. picamera2 의 Qt 프리뷰가 시스템 Qt 대신 그쪽 플러그인을 집으면
`Could not load the Qt platform plugin "xcb"` 로 죽는다 (picamera2 이슈 #251/#789/#860).
프리뷰를 안 쓰는 프로젝트라면 무시해도 되는 축이지만, **우리는 프리뷰를 쓴다.** 그래서 이 충돌은 살아 있다.

### §5.7 설치 후 통합 확인 (P1 확정)

```bash
# 전부 한 프로세스에서 import 된다는 것이 유일하게 의미 있는 검사다.
python3 - <<'EOF'
import numpy, torch, torchvision, cv2, ultralytics
from picamera2 import Picamera2
print("numpy       ", numpy.__version__, numpy.__file__)
print("torch       ", torch.__version__)
print("torchvision ", torchvision.__version__)
print("cv2         ", cv2.__version__, cv2.__file__)
print("ultralytics ", ultralytics.__version__, ultralytics.__file__)
print("IMPORT OK")
EOF
```

```bash
# P1 확정: ultralytics 8.4.104 가 torch 2.9.1 에서 실제로 추론까지 도는가.
# (메타데이터상 torch>=1.8.0 이면 되지만, 메타데이터는 "돌아간다" 의 증거가 아니다)
python3 -c "
from ultralytics import YOLO
import numpy as np
m = YOLO('$HOME/lab/models/yolov8n.pt')
r = m(np.zeros((480,640,3),'uint8'), imgsz=320, verbose=False)[0]
print('추론 OK, 검출 수:', len(r.boxes))
"
```

> ⚠️ 이 명령은 7장에서 모델 파일을 배치한 **뒤에** 돌아간다. 여기서는 실패해도 정상이니
> 7장을 마친 뒤 다시 온다. (그래도 이 자리에 적어두는 이유는, 이것이 **pip 조합의 최종 판정**이기 때문이다)
> 실패하면 **torch 를 올리지 말고 ultralytics 를 내린다.** torch 쪽은 지뢰밭이고 ultralytics 쪽은 평지다.

```bash
# 설치 위치 확인: 전부 /usr/local/... 이어야 하고, /home/... 이 하나도 없어야 한다.
python3 -c "import ultralytics, cv2, torch; print(ultralytics.__file__); print(cv2.__file__); print(torch.__file__)"
ls /home/*/.local/lib/python3.11/site-packages 2>/dev/null && echo "⚠️ 사용자 홈에 설치됐다 — sudo 없이 pip 을 쳤다는 뜻" || echo "사용자 홈 설치 없음 OK"
```

`sudo` 없이 `pip3 install` 을 치면 pip 이 `/usr/local` 에 쓸 권한이 없다고 판단해
**조용히 `~/.local` 로 설치를 돌린다.** 그러면 그 카드는 그 사용자에게만 동작하고,
다른 사용자로 로그인하면 통째로 사라진다. 그래서 **모든 설치는 `sudo pip3`** 다.

```bash
# 디스크 사용량. 약 1.1 GB 근처면 정상. 2 GB 를 넘으면 CUDA 스택이 들어온 것이다.
du -sh /usr/local/lib/python3.11/dist-packages
```

### §5.8 Zero 2W 인 경우에만 (P2 확정)

B1 이 Zero 2W 로 확정되면 **이 이미지 설계 자체가 성립하는지**부터 측정한다. RAM 이 512 MB 다.

```bash
# -v: 상세 통계. Maximum resident set size 가 실제 최대 메모리 사용량이다.
/usr/bin/time -v python3 -c "
from ultralytics import YOLO; import numpy as np
m = YOLO('$HOME/lab/models/yolov8n.pt')
m(np.zeros((320,320,3),'uint8'), imgsz=320, verbose=False)
" 2>&1 | grep -E 'Maximum resident|Elapsed'
free -h
```

- `Maximum resident set size` 가 400 MB 에 근접하거나 OOM 으로 죽으면 **Zero 2W 는 탈락이다.**
  `config.py` 의 어떤 값으로도 구제되지 않는다.
- 스왑으로 버티는 것도 답이 아니다. SD카드 스왑으로 넘어가면 16살 학생 눈에는 "멈춘 것" 과 구별되지 않는다.

---

## 6장. 런타임 네트워크를 전부 제거한다

**설계 목표: 수업 당일 `python3 0X_이름.py` 가 네트워크를 단 한 바이트도 쓰지 않는다.**
이 장을 건너뛰면 10팀 × 8회 실행 × 수 초의 지연이 누적되어 4시간 예산을 직접 갉아먹는다.

### §6.1 import 시점 DNS 조회 차단 (가장 중요한 한 줄)

`import ultralytics` 는 모듈 최상단에서 `ONLINE = is_online()` 을 실행한다.
`is_online()` 은 `one.one.one.one` 과 `dns.google` 에 대해 `socket.getaddrinfo` 를 부른다.
**타임아웃이 명시되어 있지 않아서 `/etc/resolv.conf` 설정에 좌우된다.**
최악은 "LAN 은 살아 있는데 DNS 서버가 응답을 안 하는" 학교망이다 — 호스트당 5초 × 2회 × 2호스트 ≈ 20초.
매 실행마다다.

```bash
# 로그인 세션 전체에 적용되는 환경변수 파일에 못 박는다.
# tee -a: 표준입력을 파일 끝에 덧붙이며 화면에도 출력. sudo 와 함께 쓰려면 > 대신 tee 여야 한다(§8.3 참조).
echo 'YOLO_OFFLINE=True' | sudo tee -a /etc/environment
```

> ⚠️ **값은 반드시 문자열 `True` 다. `1` 은 안 된다.**
> ultralytics 8.4.50 이하는 `str(os.getenv("YOLO_OFFLINE","")).lower() == "true"` 로 검사한다.
> `1` 을 넣으면 **에러 없이 조용히 무시된다.** 8.4.104 부터는 `1` 도 먹지만,
> `True` 는 모든 8.x 버전에서 옳은 유일한 값이다. 누가 "정규화" 한다고 `1` 로 바꾸지 못하게 이 문장을 남긴다.

`steps/config.py` 도 같은 값을 `os.environ.setdefault("YOLO_OFFLINE", "True")` 로 넣는다.
**두 곳에 있는 게 정상이다** — `/etc/environment` 는 로그인 셸에서 실행할 때, `config.py` 는
어떤 경로로 실행되든 확실하게. `setdefault` 라서 서로 충돌하지 않는다.

### §6.2 런타임 자동 설치 차단

`config.py` 에 `os.environ.setdefault("YOLO_AUTOINSTALL", "0")` 이 이미 들어 있다.
ultralytics 는 기본값이 켜짐(True)이라, 어떤 조건에서 `pip install` 서브프로세스를 띄운다.
오프라인이면 그게 몇 분간 멈춘다. `0` 을 넣으면 멈춤이 **즉시 traceback** 으로 바뀐다 —
그게 C3 계약이 원하는 형태다. (추가로 `/etc/environment` 에 넣고 싶으면 넣어도 되지만,
`config.py` 한 곳이면 충분하다.)

### §6.3 모델 가중치 사전 배치

```bash
# 레포를 Pi 위로 가져온다. (경로는 8장/9장에서 계속 쓴다)
mkdir -p ~/src && cd ~/src
git clone https://github.com/<본인-계정>/pi-yolo-lab.git
cd ~/src/pi-yolo-lab
```

```bash
# 가중치 다운로드. -L 리다이렉트 따라가기, -o 저장할 파일명.
curl -L -o models/yolov8n.pt \
  https://github.com/ultralytics/assets/releases/download/v8.4.0/yolov8n.pt
# 6 MB 근처여야 한다. 몇 KB 면 HTML 오류 페이지를 받은 것이다.
ls -lh models/yolov8n.pt
```

위 URL 이 404 면(릴리스 태그는 ultralytics 버전에 따라 바뀐다) 버전 무관한 방법:

```bash
cd /tmp && python3 -c "from ultralytics import YOLO; YOLO('yolov8n.pt')"
mv /tmp/yolov8n.pt ~/src/pi-yolo-lab/models/yolov8n.pt
```

**왜 이 파일이 그렇게 중요한가:** `attempt_download_asset()` 은 `file.exists()` 가 참이면 즉시 반환하고,
거짓이면 GitHub 릴리스 URL 을 조립해 내려받는다. 그리고 그 `exists()` 는 **현재 작업 디렉터리 기준**으로 풀린다.
그래서 코드가 `YOLO("yolov8n.pt")` 처럼 맨 문자열을 쓰면 실행 폴더가 조금만 달라도 조용히 다운로드로 바뀐다.
`02_detect.py` 가 `YOLO(str(lab.BASE / config.MODEL))` 로 **절대경로**를 만드는 이유가 바로 이것이다.
(`lab.BASE` 는 `Path(__file__).resolve().parent`.)

### §6.4 폰트 — 지금은 필요 없다. 왜 필요 없는지가 중요하다

`r.plot()` 은 `Annotator` 를 쓰는데, `self.pil = pil or non_ascii or input_is_pil` 이다.
COCO 클래스 이름은 전부 ASCII(`cell phone` 등)라서 `non_ascii` 가 거짓이고, 그러면 cv2 경로로 그린다.
**cv2 경로에서는 `check_font()` 가 아예 호출되지 않는다. 즉 폰트를 받지 않는다.**

> ❗ **절대 하면 안 되는 것: `model.names` 에 한글을 넣는 것.**
> 예를 들어 `model.names[67] = "휴대폰"` 으로 바꾸는 순간 `non_ascii` 가 참이 되고,
> ultralytics 는 `Arial.Unicode.ttf` 를 인터넷에서 받으려 한다. 오프라인이면 예외가 나는 게 아니라
> `except Exception: self.font = ImageFont.load_default()` 로 **조용히 기본 비트맵 폰트로 떨어진다.**
> 그 폰트에는 한글 글리프가 없어서 라벨이 전부 두부(□□□)로 나온다.
> **에러도 없고 traceback 도 없는 잘못된 출력** — 우리 C1/C2 계약이 막으려는 실패의 정확한 표본이다.
> 그림 위의 라벨은 영어 COCO 이름 그대로 두고, **한글은 `print()` 출력에만 쓴다.** 지금 코드가 그렇게 되어 있다.
> (덤: `check_font()` 는 시스템 폰트를 훑을 때 matplotlib 폰트 캐시를 만드는데, Pi 에서 이게 수 초 걸린다)

```bash
# 확인: 폰트가 없는 것이 정상이라는 것을 눈으로 본다. 만드는 명령이 아니라 확인하는 명령이다.
# Arial.ttf / Arial.Unicode.ttf 가 한 개도 없어야 한다. (settings.json 은 있어도 된다 — §6.5)
ls -la ~/.config/Ultralytics/ 2>/dev/null || echo "폴더 자체가 없음 - 그것도 정상"
```

> ### ⛔ 폰트를 "보험" 으로 미리 받아두지 않는다 — 이 결정은 되돌리지 말 것
>
> 예전 초안에는 여기에 `Arial.Unicode.ttf` 를 미리 받아두는 (선택) 줄이 있었다. **지웠다.**
> 그 줄은 세 가지를 동시에 망가뜨린다.
>
> 1. **위 문단이 방금 증명한 것과 모순된다.** cv2 경로에서는 `check_font()` 가 호출되지 않는다.
>    받은 파일은 영원히 열리지 않는다. 쓰이지 않는 파일을 이미지에 넣는 것은 용량 문제가 아니라
>    **다음 사람이 "이게 왜 여기 있지" 를 조사하는 시간의 문제**다.
> 2. **진단 신호를 죽인다.** `~/.config/Ultralytics/` 에 `Arial*.ttf` 가 생겼다는 것은
>    "누군가 한글 라벨 경로(`non_ascii`)를 켰다" 는 **유일한 물리적 증거**다.
>    미리 받아두면 그 증거가 처음부터 있어서 아무것도 알려주지 못한다.
>    10장 §10.2 의 마지막 확인과 `verify.sh` **11번** 이 정확히 이 증거를 본다.
> 3. **오프라인 이미지를 만드는 장에서 굳이 네트워크를 한 번 더 탄다.** 그 curl 이 조용히 실패해도
>    `|| echo` 때문에 빌드는 계속되고, 실패했다는 사실은 아무 데도 안 남는다.
>
> **그래서 이 이미지에서 옳은 상태는 "폰트 파일 없음" 이다.** `verify.sh` 11번은 그 방향으로 검사한다 —
> 파일이 **있으면** FAIL 이다. 검사 방향이 뒤집혀 보이면 이 문단을 먼저 읽을 것.

> **📌 브리프와 실제가 다른 지점 — 기록해 둔다.**
> `CLAUDE.md` 의 SD 이미지 체크리스트에는 "`models/yolov8n.pt` **+ 폰트 캐시** 사전 배치" 라고 적혀 있고,
> 함정 3b 에도 "모델·폰트 캐시를 미리 채우고" 라고 되어 있다. **폰트 쪽은 틀렸다.**
> 모델 가중치는 실제로 런타임에 다운로드되므로 §6.3 이 반드시 필요하지만,
> 폰트는 위에서 본 대로 **호출 경로 자체가 없다.** 두 가지가 "런타임 다운로드" 라는 한 문장으로 묶여
> 있었을 뿐이다. `verify.sh` 의 옛 11번(폰트 파일이 없으면 FAIL)은 그 문장을 그대로 검사로 옮긴 것이었고,
> 그 결과 **SETUP.md 대로 만든 카드가 100% 실패하는 검사**가 되어 있었다.
> 고칠 곳은 카드가 아니라 검사였다. 근거는 `Annotator` 의 `self.pil` 한 줄이다.

### §6.5 텔레메트리 끄기

```bash
# ⚠️ sudo 없이, 학생이 쓸 사용자로 실행한다.
# sudo 로 실행하면 설정이 /root/.config/Ultralytics 에 생기고 학생 계정에는 아무 효과가 없다.
python3 -c "from ultralytics import settings; settings.update({'sync': False}); print('sync =', settings['sync'], '/ version =', settings['settings_version'])"
ls -l ~/.config/Ultralytics/
```

`ultralytics/utils/events.py` 는 import 시점에 Google Analytics 로 POST 하는 객체를 만든다.
다만 데몬 스레드 + 5초 타임아웃 + 예외 무시라서 우리 스크립트를 멈추지는 못한다.
그리고 `YOLO_OFFLINE=True` 가 `ONLINE=False` 를 만들면 그 게이트에서 이미 꺼진다.
**그러니 이 명령은 필수가 아니라 "학교 네트워크 정책 대화용" 이다.** 켜져 있다고 수업이 깨지지는 않는다.

> `settings.json` 은 영구 대책이 아니다. `SettingsManager._validate_settings()` 가
> `settings_version` 이 다르거나 키 하나가 없으면 **파일 전체를 기본값으로 되돌리면서**
> `LOGGER.warning("Ultralytics settings reset to default values...")` 를 찍는다.
> 그 경고가 수업 당일 학생 터미널에 뜨면 16살에게는 그냥 에러로 보인다.
> **진짜 통제 수단은 환경변수(`YOLO_OFFLINE`)이고, settings.json 은 부수적이다.**

---

## 7장. `~/lab` 배치 — 학생 화면 만들기

레포의 `steps/` 는 학생 홈의 `~/lab/` 과 **1:1 거울**이다.
`config.py` 와 `lab.py` 가 레포 루트가 아니라 `steps/` 안에 있는 이유가 이것이다.
(레포 루트에 두면, 레포에서 `python3 steps/02_detect.py` 를 실행했을 때 `sys.path[0]` 가 `steps/` 가 되어
`import config` 가 실패한다.)

```bash
cd ~/src/pi-yolo-lab

# 번호 파일 + config.py + lab.py 를 평평하게 홈의 lab 으로.
mkdir -p ~/lab
cp steps/*.py ~/lab/

# ⚠️ 모델은 steps/ 밖(레포 루트 models/)에 있으므로 따로 복사해야 한다. 이 줄을 빼먹는 것이 1순위 실수다.
mkdir -p ~/lab/models
cp models/yolov8n.pt ~/lab/models/

# 산출물 폴더. lab.py 가 없으면 알아서 만들지만, 권한 문제를 미리 없애려고 여기서 만든다.
mkdir -p ~/lab/out
```

```bash
# ★ 원본 사본. 위 복사가 끝난 직후에 뜬다. 이 한 줄이 빠지면 두 가지가 동시에 깨진다(아래 §7.1).
cp ~/lab/config.py ~/lab/config.py.orig
```

```bash
# 확인 — 사본이 있고, 원본과 한 글자도 다르지 않아야 한다. diff 가 아무것도 안 찍으면 통과다.
ls -l ~/lab/config.py.orig
diff ~/lab/config.py ~/lab/config.py.orig && echo "config.py.orig OK (원본과 동일)"
```

```bash
# 소유자 확인: 전부 학생 사용자 소유여야 한다. root 소유 파일이 섞이면 수업 중에 권한 에러가 난다.
ls -la ~/lab/ ~/lab/models/
```

> `setup/verify.sh` 는 **복사하지 않는다.** 강사 전용 도구이고, 레포 위치에서 실행하면
> `~/lab/config.py` 를 알아서 찾는다. 이유는 15장에 있다.

> **📌 브리프와 실제가 다른 지점 — 기록해 둔다.**
> 전제에는 "SD 이미지 빌드는 문자 그대로 `cp steps/* ~/lab/`" 라고 되어 있었다. **실제로는 안 된다.**
> (a) `config.py` 의 `MODEL = "models/yolov8n.pt"` 는 `lab.BASE`(스크립트 폴더) 기준으로 풀리므로
>     실제 경로는 `~/lab/models/yolov8n.pt` 인데, `models/` 는 레포에서 `steps/` 밖에 있다.
> (b) `steps/out/` 은 디렉터리라서 `cp` 가 `-r` 없이는 건너뛰며 경고만 낸다.
> 그래서 **복사는 세 줄**이다. 이 사실은 `models/README.md` 에도 이미 적혀 있다.
> (그 뒤에 붙는 `config.py.orig` 한 줄은 **복사가 아니라 복구본**이라 이 셋에 넣어 세지 않는다. §7.1)

### §7.1 `config.py.orig` — 이 한 줄이 왜 절차에 들어가 있는가

**이유 1 — 수업 중 학생이 일으키는 가장 확률 높은 고장의 유일한 복구 수단이다.**
M6(파괴 실습)은 학생에게 `config.py` 를 **고치게 만드는 것이 목적인** 모듈이다.
따옴표 한쪽만 지우거나 한글 따옴표 `“ ”` 가 섞이는 일은 10팀이면 반드시 일어난다.
사본이 있으면 복구가 `cp -f ~/lab/config.py.orig ~/lab/config.py` **한 줄**이고
(`docs/TROUBLESHOOT.md` #7), 없으면 복구가 "GitHub 에서 다시 받기" 가 된다 —
6장에서 런타임 네트워크를 전부 걷어낸 교실에서 그건 **복구 경로가 아니라 복구 경로의 부재**다.

**이유 2 — 이 줄이 없으면 `verify.sh` 14번이 카드 10장 전부에서 FAIL 한다.**
`verify.sh` 14번은 카드에 `config.py.orig` 가 있는지 본다(레포에서 돌릴 때는 뺀다).
절차에 백업이 없으면 문서대로 만든 카드가 **100% 그 줄에서 FAIL** 하고,
강사는 하필 출력을 믿어야 하는 그 아침에 **"FAIL 은 원래 하나쯤 뜨는 것"** 을 학습한다.
그건 `verify.sh` 가 자기 파일 안에 적어둔 **유일한 실패 조건**이다.
6장 §6.4 의 폰트 검사에서 이미 한 번 겪은 사고이고, **그때도 고칠 곳은 카드가 아니라 문서였다.**

**왜 확장자가 `.orig` 인가 (이름에도 이유가 있다):**
`.py` 가 아니므로 (a) `python3 0X_이름.py` 의 대상이 되지 않고 (b) `import` 대상이 되지 않으며
(c) 레포의 `cp steps/*.py ~/lab/` 에 딸려 들어가지 않는다.
즉 **레포에는 없고 카드에만 있는 파일**이고, `verify.sh` 14번이 "레포의 원본" 과 "배포 카드" 를
구분하는 근거가 정확히 이것이다.

> ⚠️ **갱신 규칙 — `config.py` 를 고칠 때마다 위 `cp` 를 다시 친다.**
> 이 문서에서 `config.py` 가 바뀌는 지점은 셋이다:
> **8장 §8.1/§8.4**(`LED_PATH` 와 극성 확정), **B1 확정 후의 `IMGSZ`**, **§7.3 의 영상 카드(`SOURCE`)**.
> 사본이 낡으면 복구가 "원래 상태로 되돌리기" 가 아니라 **"학생이 건드리지도 않은 값까지 조용히 되돌리기"**
> 가 된다. 그 되돌림은 에러를 내지 않으므로 아무도 눈치채지 못한다.
> 그래서 15장의 카드별 체크리스트에 `diff` 한 줄이 들어가 있다.

### §7.2 터미널 기본 작업 디렉터리를 `~/lab` 으로 고정

```bash
# 대화형 셸이 열릴 때마다 ~/lab 으로 이동. 학생은 하루 종일 cd 를 한 번도 치지 않는다.
echo 'cd ~/lab' >> ~/.bashrc
```

**안전한 이유:** 데비안 기본 `~/.bashrc` 는 맨 위에서
`case $- in *i*) ;; *) return;; esac` 로 **비대화형 셸이면 즉시 빠져나간다.**
그래서 `scp`, `rsync`, `ssh <명령>` 같은 것은 영향을 받지 않는다.

**왜 이게 교육적으로 중요한가:** 하루 종일 명령의 모양이 `python3 0X_이름.py` **하나로 고정**되어야 한다.
`cd` 를 한 번이라도 시키면 그 순간 명령이 2개가 되고, 초보자에게는 "지금 내가 어느 폴더에 있는가" 라는
완전히 새로운 개념이 하나 늘어난다. 4시간 예산에서 그 개념은 살 여유가 없다.

### §7.3 (조건부) 카메라 부족 시 대체 영상 — **현재 미발동**

카메라가 팀 수보다 적으면(B3), `config.py` 의 `SOURCE` 를 영상 파일 경로로 바꿔서
**코드는 한 글자도 안 고치고** 같은 스크립트를 돌릴 수 있다.

> **⛔ 지금은 영상 파일을 만들지 않고 카드에도 넣지 않는다.**
> 코드 통로(`config.SOURCE` + `lab.py` 의 `_Video`)만 남아 있고, 런타임 비용은 0이다.
> 발동 조건과 녹화 규격은 `clips/README.md` 에 있다. **거기에 미발동 배너가 붙어 있는 동안
> 이 절은 실행하지 않는다.** 즉 기본 상태는 10장 전부 `SOURCE = "camera"` 다.
> 카메라 고장의 복구 수단은 **예비 카메라 교체 하나뿐**이므로, 학교 방문 때 여유 카메라 개수를
> 반드시 세어 둔다(0개면 복구 경로가 0이다).

발동 조건이 성립해서 실제로 영상 카드를 만들게 되면:

```bash
# 영상을 쓸 팀용. 파일명은 config.py 의 SOURCE 값과 정확히 맞춰야 한다.
mkdir -p ~/lab/clips
# (여기에 clips/README.md 규격대로 녹화한 demo.mp4 를 넣는다)
# 그 팀의 config.py 에서:  SOURCE = "clips/demo.mp4"

# ⚠️ config.py 를 고쳤으므로 그 카드의 복구본을 다시 뜬다 (§7.1 갱신 규칙).
cp ~/lab/config.py ~/lab/config.py.orig
diff ~/lab/config.py ~/lab/config.py.orig && echo "config.py.orig 갱신 OK"
```

이 카드는 `verify.sh` **16번**(SOURCE 설정)이 파일 존재만이 아니라 실제 프레임 한 장까지 읽어서 판정한다.

---

## 8장. LED sysfs 권한

`config.py` 의 `USE_LED`, `LED_PATH` 가 이걸 쓴다. (05번 파일에서 사용 — **아직 작성되지 않았다.**
그 파일은 사람(강사)이 직접 쓴다.)

### §8.1 먼저 노드 이름을 확정한다 (L1)

```bash
# ⚠️ 이 출력을 눈으로 보고 config.py 의 LED_PATH 를 확정한다.
ls /sys/class/leds/
cat /proc/device-tree/model; echo
uname -r
```

**출력을 읽는 법 — 여기에 함정이 있다:**

- 기대하는 이름은 `ACT` 다 (커널 6.6 이상). 6.1 대 Pi 4 라면 `led-act` 로 보일 수 있다.
  2023년 이전 인터넷 문서는 전부 `led0` 라고 쓰여 있다. **셋 다 같은 LED 다.**
- **`default-on` 과 `mmc0` 은 진짜 LED 가 아니다.** `actpwr` 트리거 드라이버가 등록하는 가짜 LED 클래스 장치이고,
  모든 모델에 항상 보인다. 이름이 트리거 이름과 똑같아서 헷갈리기 딱 좋다. **절대 고르지 말 것.**
- Pi 4 / Pi 5 는 `PWR` 도 있고, Zero 2W 는 없다. **`PWR` 은 어떤 코드에서도 건드리지 않는다.**
  Zero 2W 에서 `FileNotFoundError` 가 하필 수업의 클라이맥스에서 터진다.

```bash
# 지금 활성화된 트리거를 확인한다. [대괄호] 안에 있는 것이 현재 값이다.
# ⚠️ 복구를 위해 이 출력을 지금 받아 적어둔다. (아래 §8.5)
cat /sys/class/leds/ACT/trigger
```

### §8.2 기본 트리거를 이미지 빌드 시점에 꺼둔다

```bash
# config.txt 끝에 덧붙인다. 여기서 '<<EOF' 대신 "<<'EOF'" 를 쓰는 이유:
# 따옴표가 있으면 셸이 내용 안의 $ 나 백틱을 해석하지 않고 글자 그대로 넣는다.
sudo tee -a /boot/firmware/config.txt > /dev/null <<'EOF'

# pi-yolo-lab 수업용: ACT LED 를 학생 프로그램이 직접 제어하려고 기본 트리거를 껐습니다.
# 원상복구하려면 바로 아래 dtparam 줄을 지우고 재부팅하세요.
# ⚠️ raspi-config 의 LED 메뉴로는 되돌리지 마세요 (아래 SETUP.md 8.5 참조).
dtparam=act_led_trigger=none
EOF
sudo reboot
```

**왜 런타임이 아니라 config.txt 인가 (학생 코드를 단순하게 만드는 결정):**

- 학생 스크립트가 `trigger` 파일에 쓰지 않아도 되게 만든다. `brightness` 하나만 열면 되므로 권한 표면이 절반이 된다.
- 그리고 커널의 숨은 동작 하나를 통째로 회피한다: `brightness` 에 **`0` 을 쓰면 커널이
  활성 트리거를 조용히 제거한다** (`if (state == LED_OFF) led_trigger_remove(...)`).
  즉 "1회차는 되는데 2회차는 시작 상태가 다르다" 는 재현 안 되는 버그가 생긴다.
  **Pi 5 에서는 이게 더 고약하다** — Pi 5 는 극성이 뒤집혀 있어서 `0` 이 *점등*이다.
  즉 학생이 처음 "LED 켜기" 를 하는 바로 그 순간에 트리거가 떨어져 나간다. 직관과 정반대다.
  config.txt 로 미리 꺼두면 이 상호작용이 모든 모델에서 사라진다.
- 복구도 쉽다. 줄 하나 지우고 재부팅하면 장치트리 기본값이 그대로 돌아온다.

### §8.3 udev 규칙으로 쓰기 권한 부여

`/sys/class/leds/*/brightness` 는 `root:root 0644` 다. 일반 사용자가 열면 `PermissionError` 가 난다.

```bash
# 규칙 파일 한 줄. sudo 와 리다이렉션(>)은 같이 못 쓰므로 tee 를 쓴다 (이유는 아래).
sudo tee /etc/udev/rules.d/99-lab-leds.rules > /dev/null <<'EOF'
SUBSYSTEM=="leds", ACTION=="add", PROGRAM="/bin/sh -c 'chgrp -R gpio /sys%p && chmod -R g=u /sys%p'"
EOF

# 규칙 다시 읽기 + 이미 등록된 LED 장치들에 소급 적용.
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=leds --action=add
```

- `SUBSYSTEM=="leds"` : leds 서브시스템 장치에만 / `ACTION=="add"` : 장치가 등록될 때
- `PROGRAM=` : 외부 명령 실행. `%p` 는 DEVPATH 로 치환되므로 `/sys%p` 가 실제 디렉터리다
  (심볼릭 링크인 `/sys/class/leds/ACT` 를 우회한다)
- `chgrp -R gpio` : 그룹을 gpio 로 / `chmod -R g=u` : 그룹 권한을 소유자 권한과 같게 (= 쓰기 허용)

> ❌ **`GROUP="gpio", MODE="0660"` 으로 "간단하게" 바꾸지 말 것.**
> udev 의 `OWNER`/`GROUP`/`MODE` 키는 **`/dev` 아래의 장치 노드**에만 적용된다.
> LED 클래스는 `/dev` 노드를 아예 만들지 않으므로, 그 규칙은 문법 오류 없이 파싱되고 **아무 일도 하지 않는다.**
> 라즈베리파이 OS 자신의 `99-com.rules` 도 gpio 서브시스템에는 똑같이 `PROGRAM=` 형태를 쓴다.

**`sudo tee` 를 쓰는 이유 (선생님께 설명할 때 유용):**
`sudo echo x > /etc/...` 는 실패한다. 리다이렉션(`>`)은 **sudo 가 아니라 지금 쓰고 있는 셸**이 처리하기 때문이다.
셸이 일반 사용자 권한으로 파일을 열려다 실패하고, **sudo 는 아예 실행되지도 않는다.**
그래서 비밀번호도 안 물어보고 `Permission denied` 만 뜬다. 비밀번호를 안 물어본 것이 진단의 단서다.

### §8.4 확인 (L1·L2 확정 — 눈으로 본다)

```bash
# 권한 확인. -rw-rw-r-- 1 root gpio 가 나와야 한다.
ls -l /sys/class/leds/ACT/brightness
# 사용자가 gpio 그룹인지. 출력에 gpio 가 나와야 한다.
id -nG | tr ' ' '\n' | grep -x gpio || echo "⚠️ gpio 그룹이 아니다: sudo usermod -aG gpio $USER 후 재로그인"
# 파이썬이 실제로 쓸 수 있는지 (스크립트가 하는 것과 같은 검사).
python3 -c "import os; p='/sys/class/leds/ACT/brightness'; print(p, '쓰기가능=', os.access(p, os.W_OK))"
```

```bash
# ⚠️ L2 확정 — 보드를 눈으로 보면서 실행한다. 이 두 줄의 결과를 config.py 주석에 적는다.
echo 1 | sudo tee /sys/class/leds/ACT/brightness   # 지금 LED 를 본다: 켜졌나 꺼졌나?
echo 0 | sudo tee /sys/class/leds/ACT/brightness   # 다시 본다.
```

- **Pi 4 / Zero 2W**: `1` = 점등이 정상.
- **Pi 5**: `1` = **소등**, `0` = 점등이다. 장치트리가 일부러 `GPIO_ACTIVE_LOW` 로 "거짓말" 을 해서
  기본 상태(solid green)를 만들기 때문이고, 라즈베리파이 엔지니어가 "의도된 동작" 이라고 확인한 사항이다.

> ❌ **Pi 5 에서 `dtparam=act_led_activelow=off` 로 극성을 "고치지" 말 것.**
> Pi 5 의 ACT(초록)와 PWR(빨강)은 **같은 패키지 안의 두 다이**이고 둘 다 기본이 off 다.
> 극성을 바로잡으면서 트리거까지 꺼두면 **부팅부터 학생 코드가 돌 때까지 보드에 불이 하나도 안 들어온다.**
> 강사가 10장 중 어느 카드가 부팅됐는지 눈으로 확인할 유일한 수단이 사라진다.
> Pi 5 에서는 극성을 그대로 두고, "평소엔 초록, 검출 시 잠깐 어두워짐" 으로 **의미를 뒤집는다.**
> 그 뒤집기는 `config.py` 한 곳에서 처리한다 — step 파일에 `if 모델 == 5:` 를 넣지 않는다.

### §8.5 udev 가 안 먹을 때만 (대체 수단)

udev 규칙은 `ACTION=="add"` 에만 걸린다. 부팅 시 소급 적용은 `systemd-udev-trigger.service` 가 해주는데,
그게 마스킹되어 있거나 규칙 파일에 오타가 있으면 **아무 로그 없이 조용히 실패한다.**
그래서 §8.4 의 `os.access` 검사가 진짜 판정이다. 실패했다면:

```bash
sudo tee /etc/systemd/system/lab-led-perm.service > /dev/null <<'EOF'
[Unit]
Description=Grant gpio group write access to onboard LEDs (pi-yolo-lab)
After=sysinit.target
Before=multi-user.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'for d in /sys/class/leds/*/; do chgrp -R gpio "$d" 2>/dev/null; chmod -R g=u "$d" 2>/dev/null; done; exit 0'

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl enable --now lab-led-perm.service
```

- 글로브(`*/`)로 모든 이름을 덮으므로 `ACT`/`led0`/`led-act` 어느 쪽이든 통한다
  (가짜 LED 인 `default-on`, `mmc0` 에도 걸리지만 아무 해가 없다).
- **약점:** 부팅 때 딱 한 번만 돌아서, LED 장치가 이 유닛보다 늦게 등록되면 조용히 놓친다.
  그리고 `exit 0` 때문에 `systemctl status` 는 그래도 성공이라고 보고한다. **그래서 udev 가 1순위다.**

### §8.6 원상복구 (학교 Pi 를 빌려 쓰는 경우 반드시)

`ACT` 트리거를 끈 채로 두면 **하드웨어가 상하지는 않는다** (sysfs 로는 0/1 만 넣을 수 있고,
전류 제한은 기판 저항이 한다. mmc0 트리거가 하루 수천 번 하는 일과 동일하다).
문제는 사람이다. Zero 2W 와 Pi 5 는 ACT 가 **유일한 상태 표시등**이라서,
돌고 있는데 불이 꺼진 보드는 다음 사용자에게 **고장난 보드로 보인다.**

```bash
# 원상복구(권장): config.txt 에서 우리가 넣은 dtparam 줄과 udev 규칙을 지우고 재부팅.
sudo sed -i '/dtparam=act_led_trigger=none/d' /boot/firmware/config.txt
sudo rm -f /etc/udev/rules.d/99-lab-leds.rules /etc/systemd/system/lab-led-perm.service
sudo reboot
```

> ❌ **`raspi-config` 로 되돌리려 하지 말 것.** 트리거가 `none` 이면 raspi-config 의 `get_leds()` 가
> -1 을 반환해서 "이 모델에서는 LED 동작을 바꿀 수 없습니다" 라는 **거짓말**을 띄운다.
> 게다가 그 메뉴는 config.txt 의 기존 `act_led_trigger=` 줄을 sed 로 덮어쓴다.
>
> 재부팅 없이 런타임으로 되돌려야 한다면 값이 모델마다 다르다:
> Pi 4 → `mmc0` / Pi 5 → `mmc0` / **Zero 2W → `actpwr`**.
> Zero 2W 에 `mmc0` 를 쓰면 평소에 불이 꺼져 있어서 원래와 눈에 띄게 다르다.
> §8.1 에서 받아 적어둔 원래 값이 정답이다.

---

## 9장. 당일 진단 도구가 살아 있는지 확인

**이 장을 빼먹으면, 수업 중에 문제가 생겼을 때 문제를 볼 수단이 없다.**
numpy/opencv 를 갈아끼우는 5장이 이것들을 죽일 수 있으므로, 반드시 **5장 이후에** 확인한다.

### §9.1 카메라 진단 명령

```bash
# 둘 중 어느 이름이 존재하는지 확인한다.
command -v rpicam-hello libcamera-hello
```

```bash
# 실제로 도는지. 카메라 목록이 나와야 한다.
rpicam-hello --list-cameras
```

> **📌 `libcamera-hello` 가 아니라 `rpicam-hello` 다.**
> Bookworm 부터 이름이 `rpicam-*` 로 바뀌었고, 2025-06 커밋에서 **하위호환 심볼릭 링크가 삭제**되었다.
> 현재 아카이브의 `rpicam-apps-core 1.9.0` 에는 `libcamera-*` 가 하나도 없다
> (`libcamera-apps` 는 파일 0개짜리 전환용 빈 패키지다).
> 오래된 이미지에는 둘 다 있을 수 있지만, **`rpicam-hello` 는 양쪽 시대에 모두 존재하는 유일한 철자**다.
>
> 이게 왜 결정적인가: `steps/01_camera.py` 의 excepthook 이 실패 뒤에 붙이는 진단 명령이 바로
> `rpicam-hello --list-cameras` 다. 만약 그 명령이 20명 앞에서 `command not found` 를 뱉으면,
> 학생은 "선생님이 알려준 도구가 거짓말이다" 를 배운다. **C3 계약이 그 자리에서 무너진다.**
> (프로젝트 전제 문서에는 `libcamera-hello` 라고 적혀 있었다 — **코드가 옳고 전제가 틀렸다.**)

```bash
# 카메라가 아예 안 잡힐 때 쓰는 더 깊은 진단(강사용). 5초간 로그·설정을 모아 파일로 만든다.
# 학생에게 주지 않는다 — 원인을 스스로 좁히는 훈련을 대체해버린다.
camera-bug-report -t 5
```

### §9.2 raspi-config 생존 확인

```bash
# 아무 값이나 하나 읽어본다. 호스트명이 출력되면 살아 있다.
sudo raspi-config nonint get_hostname
```

**살아 있는 게 당연한 이유(그래도 확인하는 이유):** `raspi-config` 는 whiptail/parted/lua 로 되어 있고
파이썬 의존성이 **하나도 없다.** `rpicam-apps-core` 는 `python3:any` 에는 의존하지만 파이썬 *모듈*에는
의존하지 않으며, numpy 는 특히 아니다. 즉 파이썬 환경을 완전히 박살내도 이 둘은 산다.
**그래서 이 둘이 당일의 최종 진단 수단(ground truth)이다.** 그 사실을 확인해두는 것 자체가 자산이다.

### §9.3 Preview.QT 확인 (D2 확정)

```bash
# ⚠️ VNC 데스크톱 안의 터미널에서 실행한다. SSH 로는 안 된다.
# SSH 세션에는 WAYLAND_DISPLAY / XDG_RUNTIME_DIR 이 없어서 Qt 창을 띄울 곳이 없다.
python3 -c "
from picamera2 import Picamera2, Preview
import time
p = Picamera2(); p.start_preview(Preview.QT); p.start(); time.sleep(5); p.stop()
print('Preview.QT OK')
"
```

- `Could not load the Qt platform plugin "xcb"` 가 나오면:
  1. 먼저 `QT_QPA_PLATFORM=wayland` 로 시도한다.
     (`raspberrypi-ui-mods` 가 `qtwayland5` 를 **Depends** 로 걸고 있고, labwc 환경 파일에도
     wayland QPA 전용 변수인 `QT_WAYLAND_DISABLE_WINDOWDECORATION=1` 이 들어 있다. 즉 기본은 wayland 쪽이다.)
  2. 그래도 안 되면 `QT_QPA_PLATFORM=xcb`.
  3. **어느 쪽이 이겼든, 그 값을 `config.py` 에 상수로 넣고 `lab.py` 에서 한 번만 적용한다.**
     step 파일 여러 곳에 흩뿌리지 않는다 (불확실성 격리 원칙).
- **`Preview.QTGL` 과 `Preview.DRM` 은 쓰지 않는다.** QTGL 은 Pi 에 모니터가 직결되어 있지 않으면
  "매우 나쁘게" 동작하고(공식 매뉴얼 표현), DRM 은 프레임버퍼에 직접 그려서 VNC 로 아예 넘어오지 않는다.
- Pi 3 계열(Zero 2W 포함)에서 "Glamor 가속을 켜야 한다" 는 매뉴얼 문구가 있는데 **무시한다.**
  그건 X11 시절 얘기이고, `raspi-config` 의 `do_glamor` 는 Xorg 전용 파일만 건드려서 labwc 에서는 no-op 이다.
  **리허설 시간을 여기에 쓰지 말 것.**

### §9.4 `02` → `03` 연속 실행 (Qt/cv2 충돌 최종 검사)

```bash
cd ~/lab
python3 02_detect.py && python3 03_stream.py
```

이 둘을 **연속으로** 돌리는 것이 핵심이다. `02` 는 cv2 를 타고 `03` 은 picamera2 의 Qt 를 탄다.
5장 §5.6 에서 opencv 를 headless 로 되돌린 것이 효과가 있었는지를 실제로 판정하는 유일한 검사다.
(`03_stream.py` 는 `Ctrl+C` 로 멈춘다.)

---

## 10장. ★ 오프라인 검증 — 이 장을 건너뛰면 앞의 9개 장은 전부 무효다

> ```
> ╔══════════════════════════════════════════════════════════════════════╗
> ║  인터넷이 연결된 상태에서 통과한 이미지는 "검증된" 이미지가 아니다.  ║
> ║                                                                      ║
> ║  네트워크가 있으면 모든 자동 다운로드가 성공한다. 그래서 성공한다.   ║
> ║  당일 20명이 동시에 같은 다운로드를 시도하는 상황은,                 ║
> ║  당신의 검증에서 절대 재현되지 않는다.                               ║
> ║  랜선을 물리적으로 뽑아라. 그 전까지 이 이미지는 검증되지 않았다.    ║
> ╚══════════════════════════════════════════════════════════════════════╝
> ```

검증은 **두 번** 한다. 조건이 다르고, 잡는 결함도 다르다.

### §10.1 Pass A — 네트워크 완전 제거 (엄격 조건)

**HDMI 모니터와 USB 키보드를 물리적으로 연결한다.** 랜선을 뽑으면 VNC 도 같이 죽기 때문에,
화면을 볼 다른 수단이 반드시 필요하다. 이 준비물이 없으면 Pass A 를 할 수 없다.

```bash
# 1) 랜선을 손으로 뽑는다. (명령이 아니다)
# 2) Wi-Fi 도 끈다. rfkill = 무선 장치 소프트웨어 차단.
sudo rfkill block wifi
# 3) 정말 끊겼는지 확인. 실패해야 정상이다.
ip -4 addr show | grep -v '127.0.0.1' | grep inet && echo "⚠️ 아직 IP 가 있다" || echo "네트워크 없음 확인"
```

```bash
cd ~/lab
python3 00_hello.py     # 파이썬 자체 확인 → 파이썬 버전과 OK
python3 01_camera.py    # 카메라만 확인 (YOLO 없음) → out/shot.jpg 생성
python3 02_detect.py    # 모델만 확인 → 찾은 물체 목록 + out/detected.jpg
```

**통과 기준 — 출력이 이 계약을 만족해야 한다:**

| 파일 | 통과했다는 증거 (계약 C1: 눈에 보이는 산출물 1개) |
|---|---|
| `00_hello.py` | `파이썬 버전: 3.11.x` / `이 파일이 있는 폴더: /home/<사용자>/lab` / `OK` |
| `01_camera.py` | `사진을 저장했습니다: /home/<사용자>/lab/out/shot.jpg` + `사진 크기 (세로, 가로, 색): (480, 640, 3)` |
| `02_detect.py` | `찾은 물체:` 목록 + `사진을 저장했습니다: /home/<사용자>/lab/out/detected.jpg` |

```bash
# 저장된 사진을 실제로 열어서 눈으로 본다. 파일이 생겼다는 것과 사진이 제대로 나왔다는 것은 다르다.
# 특히 색을 본다 — 얼굴이 파랗게 나오면 RGB/BGR 순서가 뒤집힌 것이다.
xdg-open ~/lab/out/shot.jpg
```

**실패 시 원인 좁히기 (파일이 분리되어 있는 이유가 이것이다 — 계약 C2):**

| 어디서 죽었나 | 좁혀진 원인 |
|---|---|
| `00` 에서 죽음 | 파이썬 자체 / `~/lab` 배치 문제. 카메라·모델과 무관 |
| `00` 통과, `01` 에서 `IndexError` | **카메라를 못 찾음.** 리본 케이블이 1순위 (10장 중 몇 장은 반드시 이렇게 된다) |
| `01` 에서 `_ARRAY_API not found` / `dtype size changed` | **numpy ABI 붕괴.** 5장 §5.3 으로 돌아간다 |
| `01` 통과, `02` 에서 다운로드 시도/멈춤 | **모델 경로 오류.** 7장의 `~/lab/models/` 복사를 빠뜨렸다 |
| `02` 에서 `Illegal instruction` | **torch SIGILL.** 5장 §5.4 로 돌아간다 (traceback 이 안 나온다는 게 단서다) |

`01` 의 `IndexError` 는 이 수업에서 가장 흔한 실패이고, traceback 은 2프레임짜리로 짧고 읽기 쉽다.
문제는 `IndexError: list index out of range` 라는 문구가 16살에게 "리본 케이블" 을 전혀 시사하지 않는다는 것이다.
그 간극을 메우는 것이 excepthook 이 붙여주는 `rpicam-hello --list-cameras` 다.
**답이 아니라 도구를 준다** — 답을 주면 학생이 traceback 읽기를 그만둔다.

> 참고: traceback 의 줄 번호(`picamera2.py`, line ~341)는 `apt upgrade` 때마다 바뀐다.
> 슬라이드나 문서에 줄 번호를 박아두지 말 것. 매칭이 필요하면 함수명(`__init__`)이나
> `global_camera_info` 같은 안정적인 문자열을 쓴다.

```bash
# 검증 끝. 원복.
sudo rfkill unblock wifi
```

### §10.2 Pass B — LAN 은 살아 있고 인터넷만 없음 (수업 당일과 동일 조건)

**이쪽이 실전 조건이고, Pass A 가 못 잡는 결함을 잡는다.**

이유: `getaddrinfo` 는 `AI_ADDRCONFIG` 때문에 **설정된 IP 가 하나도 없으면 즉시 실패한다.**
즉 Pass A(완전 단절)는 사실 *쉬운* 경우다.
반대로 "LAN 은 있는데 DNS 서버가 응답하지 않는" 상태가 최악이고, 그게 바로 수업 당일 학교 환경일 수 있다.

**준비:** 공유기의 **WAN 포트만** 뽑는다. LAN 은 살려둔다. 그러면 VNC 는 되고 인터넷만 없다.

```bash
cd ~/lab
# N1 확정 — 이 숫자가 이 문서에서 가장 중요한 실측값 중 하나다.
time python3 -c "import ultralytics"
```

- 0.5초 안쪽이면 `YOLO_OFFLINE` 이 잘 먹고 있다.
- 몇 초 이상이면 6장 §6.1 이 적용되지 않은 것이다. **10팀 × 8회 실행 × 20초 ≈ 27분**이 통째로 증발한다.

```bash
# 비교군: 환경변수를 일부러 끄고 재봐서 차이를 확인한다.
time env -u YOLO_OFFLINE python3 -c "import os; os.environ.pop('YOLO_OFFLINE',None); import ultralytics"
```

```bash
# 그리고 00~02 를 다시 한 번. 이번엔 VNC 로 접속한 상태에서.
python3 00_hello.py && python3 01_camera.py && python3 02_detect.py
```

```bash
# 폰트를 몰래 받으려 하지 않는지 확인 (6장 §6.4 의 주장에 대한 실증).
ls -la ~/.config/Ultralytics/
```

`Arial*.ttf` 가 **없어야** 정상이다. 있으면 어딘가에서 한글 라벨 경로(`non_ascii`)가 켜진 것이다.

---

## 11장. 동결 — `pip freeze`

여기까지 **두 검증을 모두 통과했을 때만** 진행한다. 통과하지 않은 상태를 동결하면
"고장난 상태를 재현 가능하게 만든" 것이 된다.

```bash
# 현재 설치된 pip 패키지 전체를 정확한 버전과 함께 파일로 출력.
pip3 freeze > ~/src/pi-yolo-lab/setup/requirements.lock.txt
wc -l ~/src/pi-yolo-lab/setup/requirements.lock.txt   # 30~40줄 정도가 정상
```

```bash
# apt 쪽도 같이 남긴다. pip lock 은 apt 를 덮지 않는다 — 그리고 진짜 지뢰는 apt 쪽에 있었다.
dpkg -l | awk '/^ii/ {print $2"="$3}' > ~/src/pi-yolo-lab/setup/apt-packages.lock.txt
uname -r >> ~/src/pi-yolo-lab/setup/apt-packages.lock.txt
```

그리고 **§2.2 의 빌드 기록 표를 채운다.** lock 파일만 있고 커널 버전과 이미지 날짜가 없으면
그 lock 은 재현 불가능하다.

---

## 12장. ★ lock 만으로 재구축 — 거의 모두가 건너뛰는 단계

> ```
> ╔══════════════════════════════════════════════════════════════════════╗
> ║  재구축 없이 동결한 lock 은 "한 번 우연히 작동한 상태의 사진" 일     ║
> ║  뿐이다. 재현 절차가 아니다.                                         ║
> ║                                                                      ║
> ║  이 단계는 다음을 증명한다:                                          ║
> ║   · 문서에 적은 순서가 실제로 그 순서로 동작하는가                   ║
> ║   · 손으로 친 어떤 명령이 문서에 빠지지 않았는가                     ║
> ║   · lock 에 적힌 조합이 백지에서 실제로 설치 가능한가                ║
> ║                                                                      ║
> ║  이 세 가지는 재구축 말고는 확인할 방법이 없다.                      ║
> ╚══════════════════════════════════════════════════════════════════════╝
> ```

**절차: 새 SD카드에 1장부터 다시 굽는다.** 단, 5장의 pip 부분만 lock 으로 바꾼다.

```bash
# 1~4장을 이 문서 그대로 다시 수행한다. (기억이 아니라 문서를 보고 한다 — 그게 이 단계의 요점이다)
# 그 다음, 5장 §5.3~§5.5 대신 아래 세 줄만:

# -r: 파일에 적힌 목록대로 설치. lock 에는 정확한 버전이 박혀 있으므로 pip 이 고민할 여지가 없다.
sudo pip3 install --break-system-packages -r ~/src/pi-yolo-lab/setup/requirements.lock.txt

# ⚠️ lock 에는 opencv-python(풀)이 들어 있을 수 있다. 5장 §5.5 의 순서 규칙은 여전히 유효하다.
sudo pip3 uninstall -y --break-system-packages opencv-python 2>/dev/null || true
sudo pip3 install --break-system-packages "opencv-python-headless==4.11.0.86"
```

```bash
# 그리고 10장 전체(Pass A + Pass B)를 처음부터 다시 한다. 예외 없다.
```

**여기서 무언가 실패했다면, 실패한 것은 카드가 아니라 이 문서다.**
그 자리에서 이 문서를 고치고, 다시 재구축한다. 문서가 통과할 때까지 반복한다.
**통과한 그 문서가 이 프로젝트의 결과물이다. 이미지는 부산물이다.**

---

## 13장. 이미지 복제

```bash
# 복제 직전: 카드 고유 신원 파일을 지운다.
# 지우지 않으면 10장 전부가 마스터의 호스트명으로 만들어진 인증서/키를 공유한다.
sudo rm -f /etc/wayvnc/rsa_key.pem /etc/wayvnc/tls_key.pem /etc/wayvnc/tls_cert.pem
sudo rm -f /etc/ssh/ssh_host_*

# 셸 히스토리와 임시 파일도 정리.
rm -f ~/.bash_history
sudo apt clean

sudo shutdown -h now
```

노트북에서:

```bash
# 카드 → 이미지 파일. if=입력장치, of=출력파일, bs=한 번에 읽는 크기, status=progress 진행률 표시.
# ⚠️ /dev/diskN 을 반드시 확인하고 칠 것. 틀리면 노트북 디스크를 덮어쓴다.
sudo dd if=/dev/rdiskN of=~/pi-yolo-lab-master.img bs=4m status=progress
```

```bash
# 이미지 파일 → 새 카드. 10번 반복.
sudo dd if=~/pi-yolo-lab-master.img of=/dev/rdiskN bs=4m status=progress
```

---

## 14장. 카드별 설정 (10장 × 약 3분)

각 카드를 부팅하고 SSH 또는 직결 키보드로:

```bash
# 호스트명 설정. 03 자리에 01~10 을 넣는다.
# do_hostname 은 /etc/hostname 과 /etc/hosts 의 127.0.1.1 줄을 함께 고쳐준다. 손으로 /etc/hosts 를 만질 필요 없다.
sudo raspi-config nonint do_hostname pi-03

# 호스트명이 정해진 뒤에 키를 재생성해야 인증서 CN 이 맞는다. 순서가 중요하다.
sudo rm -f /etc/wayvnc/rsa_key.pem /etc/wayvnc/tls_key.pem /etc/wayvnc/tls_cert.pem
sudo rm -f /etc/ssh/ssh_host_*
sudo ssh-keygen -A          # -A: 없는 종류의 호스트키를 전부 생성

sudo reboot
```

**왜 이 순서인가:** `wayvnc-generate-keys` 는 `HOSTNAME=$(cat /etc/hostname)` 을 읽어
`-subj /CN=$HOSTNAME -addext subjectAltName=DNS:localhost,DNS:$HOSTNAME,DNS:$HOSTNAME.local`
로 인증서를 만들고, **파일이 없을 때만** 만든다. 호스트명보다 먼저 생성되면 영영 마스터 이름이 박혀 있고,
학생 화면에는 인증서 불일치 경고 대화상자가 뜬다. 20명 앞에서 10대가 동시에.

**인증서에는 IP 가 들어가지 않는다 (DNS 이름 3개뿐).** 그러므로:
**학생에게 가르치는 주소는 `pi-03.local` 이 정본이고, IP 는 비상용 대체수단이다.**

재부팅 후 확인:

```bash
hostnamectl --static                 # pi-03
grep 127.0.1.1 /etc/hosts            # pi-03
systemctl is-active wayvnc.service   # active
ls -l /etc/wayvnc/                   # 키 3개가 새로 생겼는지 (타임스탬프 확인)
```

### §14.1 이름 해석이 막힐 때를 대비한 보험

mDNS(`.local`)는 링크 로컬 멀티캐스트(224.0.0.251, UDP 5353)이고 인터넷도 DNS 서버도 필요 없다.
Pi 쪽은 `avahi-daemon` + `libnss-mdns` 가 기본 설치라 문제없다.
윈도우는 Windows 10 1703 이후 기본 지원이지만, **학교 방화벽 프로필이 "공용" 이면 죽는 경우가 흔하다.**

```bash
# 각 Pi 에 고정 IP 를 부여한다. <연결이름>은 `nmcli con show` 로 확인.
sudo nmcli con mod "<연결이름>" ipv4.addresses 192.168.50.13/24 ipv4.method manual
```

**그리고 Pi 본체에 스티커를 붙인다: `pi-03 / 192.168.50.13`.**
이름 해석이 4시간 수업의 단일 실패점이 되게 두지 않는다. 스티커는 방화벽을 타지 않는다.

### §14.2 예비 카드 2장도 **여기서** 끝내 둔다

예비 2장을 "구워만 두고" 넘어가면, 그 카드가 실제로 쓰이는 순간(16장 §16.3 의 4분 규칙)에
호스트명 설정 + 키 재생성 + 재부팅 **두 번**이 붙는다. 4분 안에 복구하려던 절차가 12분이 된다.

- [ ] 예비 카드 2장을 각각 `pi-11`, `pi-12` 로 이 장의 절차를 **끝까지** 수행한다
- [ ] 두 장 모두 15장의 카드별 최종 확인을 통과시킨다 (예비도 카드다)
- [ ] 카드 본체에 `pi-11`, `pi-12` 라벨을 붙이고, 배포용 10장과 **다른 색**으로 구분한다
- [ ] 당일 예비 카드를 꽂은 자리는 번호가 안 맞는다 — **보드가 아니라 팀 배치표를 고쳐서** 맞춘다

---

## 15장. 카드 1장당 최종 확인 (1분, 10장 전부)

`setup/verify.sh` 를 쓴다. 점검 1개당 한 줄, 줄 끝이 `OK` 또는 `FAIL` 이고,
**종료 코드가 곧 실패한 점검 개수**라서 10대를 눈으로 훑기에 맞춰져 있다.

```bash
# ⚠️ sudo 로 실행하지 말 것. LED 쓰기 권한 점검이 항상 통과해버려 의미가 사라진다.
#    (학생 계정이 정말로 쓸 수 있는가를 묻는 검사이기 때문이다)
sh ~/src/pi-yolo-lab/setup/verify.sh; echo "실패한 점검 수: $?"
```

- `~/lab/config.py` 를 알아서 찾고, 모델 경로와 LED 경로를 **`config.py` 에서 읽는다.**
  스크립트 안에 경로를 다시 적어두지 않기 때문에, `LED_PATH` 를 고치면 검사도 같이 따라온다.
- 실패한 줄 아래에는 "고치는 법" 이 아니라 **"에러를 보는 명령"** 이 붙는다. 원문 에러가 진단이다.

> ❌ **`verify.sh` 를 `~/lab/` 로 복사하지 말 것 — 강사 세팅 전용이다.**
> 학생의 진단은 `01_camera.py`(카메라만)와 `02_detect.py`(모델만)가 **분리되어 있는 구조**로 이루어진다.
> 어느 쪽에서 죽는지 보고 스스로 원인을 좁히는 그 행위가 오늘 배우는 것 자체다.
> 한 번에 답을 찍어주는 스크립트를 쥐여주면 **그 배움만 정확히 사라진다.**
> 이 파일이 쓰이는 자리는 딱 두 번 — (1) 카드 10장을 구운 뒤, (2) 수업 당일 아침 전원·카메라를 다 꽂은 뒤.
> 수업이 시작되면 덮는다.
>
> (참고: `CLAUDE.md` 의 학생 화면 구조도에는 `~/lab/verify.sh` 가 들어 있다. **그 그림이 낡았다.**
> `verify.sh` 파일 자신의 운영 규칙 주석이 최신이고, 그쪽이 옳다.)

수동으로 확인하고 싶을 때의 최소 조합:

```bash
cd ~/lab && \
python3 00_hello.py && \
python3 01_camera.py && \
python3 02_detect.py && \
rpicam-hello --list-cameras >/dev/null && \
python3 -c "import os; print('LED 쓰기가능=', os.access('/sys/class/leds/ACT/brightness', os.W_OK))" && \
diff ~/lab/config.py ~/lab/config.py.orig && \
echo "===== 이 카드 통과 ====="
```

**추가로 눈으로 확인 (카드 1장마다 전부 체크한다):**
- [ ] 다른 컴퓨터에서 TigerVNC 로 `pi-XX.local:5900` 접속 성공
- [ ] VNC 데스크톱에서 터미널을 새로 열면 프롬프트가 `~/lab` 에서 시작
- [ ] `out/shot.jpg` 를 열어 색이 정상 (얼굴이 파랗지 않음)
- [ ] **`ls -l ~/lab/config.py.orig` 가 파일을 보여준다** (7장 §7.1 의 복구본. `verify.sh` 14번이 이것을 본다)
- [ ] **`diff ~/lab/config.py ~/lab/config.py.orig` 가 아무것도 출력하지 않는다**
      (있기만 한 게 아니라 **최신**이어야 한다. 8장에서 `LED_PATH` 를 고친 뒤 사본을 다시 안 뜬 카드가 여기서 걸린다)
- [ ] 스티커 부착 (`pi-XX / IP`)

> `verify.sh` 는 `config.py.orig` 의 **존재**만 본다. **최신인지**는 위 `diff` 가 본다.
> 검사를 스크립트에 넣지 않은 이유: §7.3 의 영상 카드처럼 `config.py` 를 일부러 다르게 만든 카드가
> 생길 수 있고, 그러면 고장이 아닌 FAIL 이 하나 생긴다. **고쳐도 달라지는 게 없는 FAIL 을 만들지 않는 것**이
> `verify.sh` 의 설계 규칙이다. 사람이 눈으로 보는 체크리스트에는 그 예외를 사람이 판단해 넣을 수 있다.

---

## 16장. 수업 당일 T-45 사전 접속 (PRE-FLIGHT)

> 이 장만 **이미지 제작 절차가 아니라 수업 당일 아침 절차**다. 여기에 두는 이유는,
> 이 절차가 요구하는 것(예비 카드 2장, 호스트명, 스티커, `verify.sh`)이 전부 13~15장의 산출물이기 때문이다.

채택된 시간표는 **사전접속형**이다 (`CLAUDE.md` 5장 배치안).
전제는 한 문장이다 — **학생은 이미 접속에 성공한 화면 앞에 앉아서 시작한다.**
하루 중 실패율이 가장 높고 동시성이 가장 높은 구간(10팀 동시 VNC 접속, 15~25분)을
수업 시간에서 물리적으로 제거하는 것이 목적이고, 그 제거를 실제로 수행하는 장소가 이 장 하나뿐이다.
**이 장이 실행되지 않으면 시간표 전체가 무효다.** 그래서 아래는 주의사항이 아니라 체크리스트다.

**최소 인원과 시작 시각:**

| 성인 수 | 시작 시각 | 근거 |
|---|---|---|
| 4~5명 (강사 + 선생님 + TA 3) | T-45 | 뷰어 10개를 2~3명이 나눠 연다 |
| **2명 (TA 미확보)** | **T-60** | 뷰어 1대당 약 90초 × 10대 = 15분. 둘이 나눠도 8분이고, 여기에 §16.3 의 4분 규칙이 최대 두 번 발동할 수 있다 |

TA 3명은 **확정이 아니다.** 확정되기 전까지는 **T-60 을 기본값으로 잡는다.**
사람이 부족해서 T-45 가 T-20 이 되는 것이, 이 시간표가 실패하는 가장 흔한 방식이다.

### §16.1 먼저 닫아야 하는 것 — 학교 데스크톱 정책 (방문 때 확인. 당일 아침이 아니다)

사전 접속은 **"열어둔 세션이 학생이 앉을 때까지 살아 있다"** 에 전부 걸려 있다.
이 가정이 틀리면 10팀 동시 접속이라는 최악의 구간이 **대비 없이** 그대로 돌아온다 — 원래보다 나쁘다.
이건 라즈베리파이 문제가 아니라 **학교 데스크톱 정책 문제**이고, 당일 아침에 발견하면 이미 늦다.

아래는 전부 **예/아니오로 답이 나오는 질문**이다. **"모름" 은 실패로 친다.**
그리고 답의 근거는 사람의 말이 아니라 **실제로 한 대를 그렇게 두고 본 결과**여야 한다.

- [ ] **S1-1 화면보호기·화면 잠금** — 45분 무입력 뒤 화면이 꺼지거나 잠기는가?
      확인: 방문 때 데스크톱 1대를 실제로 45분 방치하고 돌아와 본다.
      실패 시: 전원 옵션의 화면 끄기를 "안 함" 으로, 화면 보호기의 "다시 시작할 때 로그온 화면 표시" 를 해제.
      권한이 없으면 → 공용 계정 비밀번호를 강사·TA 가 반드시 알고 있어야 하고, §16.5 의 T-5 훑기가 필수가 된다.
- [ ] **S1-2 유휴 자동 로그오프** — N분 유휴 시 강제 로그오프하는 정책(그룹 정책/교실관리 SW)이 걸려 있는가?
      확인: IT 담당에게 이 문장 그대로 묻고, **말로 끝내지 말고** 1대를 방치해 확인한다.
      실패 시: **회피 불가.** 로그오프는 세션 자체를 죽이므로 열어둔 창이 사라진다.
- [ ] **S1-3 계정 동일성** — T-45 에 우리가 로그인할 계정과 학생이 앉아서 쓸 계정이 **같은 계정**인가?
      실패 시: 학생이 자기 계정으로 새로 로그인해야 한다면 우리가 연 세션은 **다른 세션**이다.
- [ ] **S1-4 학생 로그인이 세션을 파괴하는가** — 학생이 개인 계정·학번·카드로 로그인하는 절차가 있는가?
      확인: 방문 때 **실제로 해 본다.** 한 대에 TigerVNC 창을 열어둔 채, 학생이 하는 그대로 로그인/사용자 전환을
      시켜 보고 창이 살아 있는지 본다. 이 항목만은 추측이 통하지 않는다.
- [ ] **S1-5 복원 소프트웨어** — Deep Freeze / 하드디스크 보호 / 재부팅 시 초기화가 걸려 있는가?
      실패 시: 미리 깔아 달라고 부탁한 TigerVNC 가 재부팅 한 번에 사라진다. 그러면 T-45 가 T-75 가 된다.
      대응: **설치가 필요 없는 포터블 TigerVNC 를 USB 에 담아 간다.** (3장 §3.3 의 오프라인 설치 파일과 함께)
- [ ] **S1-6 절전·최대 절전** — 데스크톱이 대기 모드로 들어가면 네트워크가 끊겨 VNC 세션이 죽는가?
      전원 관리에서 절전을 "안 함" 으로 둔다.
- [ ] **S1-7 교실관리 SW의 "화면 잠금 / 전체 종료" 버튼** — 선생님이 수업 시작 때 습관적으로 누르는 버튼이
      학생 화면을 잠그거나 앱을 닫는가? 이건 기술이 아니라 **합의로 닫는다.** 당일 그 버튼을 쓰지 말아 달라고
      명시적으로 부탁하고, 부탁했다는 사실을 여기 체크한다.

> **판정 규칙:** **S1-2 · S1-3 · S1-4 중 하나라도 실패면 사전접속형 시간표는 성립하지 않는다.**
> 그 경우 접속을 다시 수업 안의 모듈로 되돌리고, 그만큼(15~25분)을 어디서 뺄지 다시 정해야 한다
> (`CLAUDE.md` 5장 — 절단 순서상 파괴 실습이 먼저 잘린다).
> **그 판단은 학교 방문 때 내린다.** 당일 아침에 내리면 선택지가 하나뿐이다.

### §16.2 T-45 — 전원 넣는 순서

순서에 이유가 있다. 뒤집으면 각각 다른 것이 깨진다.

1. **공유기 / 스위치 먼저.** 링크 LED 가 뜬 뒤에 Pi 를 켠다.
   Pi 가 먼저 뜨면 부팅 시점에 링크가 없어 DHCP 임대와 mDNS 등록이 늦거나 실패한다.
   그 실패는 "보드가 안 켜졌다" 와 화면상 구별되지 않는다.
2. **카메라 리본은 전원 넣기 전에 이미 꽂혀 있어야 한다.** 살아 있는 보드에 리본을 꽂지 않는다.
3. **Pi 를 01 → 10 순서로, 2~3초 간격으로** 꽂는다. 멀티탭 하나에 10대의 순간 전류(inrush)가 동시에 걸리는 것을
   피하고, 무엇보다 **어느 자리를 몇 번째로 켰는지가 순서대로 남아** 안 올라온 자리를 세기 쉬워진다.
4. **데스크톱은 마지막에 켠다** — §16.4 직전에. 먼저 켜면 화면보호기·유휴 타이머가 그만큼 먼저 돌기 시작한다(§16.1).

### §16.3 T-40 ~ T-25 — 10대가 전부 올라왔는지 확인 (뷰어를 하나도 열기 전에)

> **규칙: 10대가 전부 READY 가 되기 전에는 TigerVNC 창을 하나도 열지 않는다.**
> 창 10개를 띄워놓고 죽은 1대를 고치는 것은, 죽은 1대를 먼저 고치고 창 10개를 여는 것보다 **항상 느리다.**
> 그리고 아직 뜨지 않은 wayvnc 에 뷰어가 먼저 붙으면 연결 실패·인증서 대화상자가 화면에 남아,
> 그걸 치우는 일이 하나 더 생긴다.

```bash
# 강사 노트북에서. 5900 이 열렸다는 것은 세 가지가 동시에 참이라는 뜻이다:
#   ① 부팅 완료  ② 자동로그인 성공(3장 §3.1)  ③ wayvnc 기동
# ping 은 이 셋 중 ①만 증명한다. 그래서 ping 으로 판정하지 않는다.
# -z: 연결만 하고 데이터는 보내지 않음 / -w 1: 1초 안에 안 되면 포기.
for i in 01 02 03 04 05 06 07 08 09 10; do
  if nc -z -w 1 pi-$i.local 5900 2>/dev/null; then printf 'pi-%s READY\n' "$i"
  else printf 'pi-%s ----\n' "$i"; fi
done
```

- `.local` 이 안 풀리는 것은 **이름 문제이지 보드 문제가 아니다.** 스티커의 고정 IP(§14.1)로 같은 줄을 다시 돌린다.
  **두 방식 모두 실패해야** 그 보드가 실패한 것이다.
- 전부 READY 가 될 때까지 이 한 줄만 반복한다. 그 사이에 다른 것을 만지지 않는다.

```bash
# 기다리는 동안 같이 돌린다. 카드 1장당 약 20~30초.
# ⚠️ sudo 를 붙이지 않는다. 붙이면 LED 쓰기 권한 점검이 항상 통과해 의미가 사라진다.
for i in 01 02 03 04 05 06 07 08 09 10; do
  printf '== pi-%s ==\n' "$i"
  ssh -o ConnectTimeout=5 pi@pi-$i.local 'sh ~/src/pi-yolo-lab/setup/verify.sh; echo "실패 $?"'
done
```

- **`15 05번 빈칸 파일` 줄만 세 상태를 구별해서 읽는다.**
  `미작성` = 아직 아무도 그 파일을 쓰지 않았다는 뜻이고 **카드 문제가 아니다**(실패 개수에도 안 들어간다).
  `FAIL` = 레포에는 있는데 이 카드에만 없다 = **이 카드의 복사가 빠졌다**(7장). 그건 카드 문제다.
  나머지 줄의 FAIL 은 전부 그 카드의 문제다.
- `14 ~/lab 구성` 이 `config.py.orig` 없음으로 FAIL 하면 7장 §7.1 을 건너뛴 카드다.
  당일 아침의 조치는 `cp ~/lab/config.py ~/lab/config.py.orig` 한 줄이고, **지금 쳐두면 M6 의 복구 경로가 생긴다.**

#### 4분 규칙 — 이 장에서 가장 중요한 한 줄

**전원을 넣고 4분 안에 READY 가 되지 않은 보드는 고치지 않는다.**

- 원인 축이 넷(카드 / 리본·카메라 / 전원 / 네트워크)이고, **4분 안에 좁혀지지 않는다.**
  좁히는 데 쓴 시간은 그 1대가 아니라 **10대 전부의 준비 시간에서** 빠져나간다.
- 조치는 하나다: **전원을 빼고 예비 카드(13~14장에서 미리 구워 둔 2장)로 갈아끼운 뒤 다시 4분을 잰다.**
- 예비 카드는 **미리 `pi-11`, `pi-12` 로 만들고 스티커까지 붙여 둔다.** 당일 아침에 호스트명을 바꾸는 것은
  14장을 통째로 다시 하는 것이고 재부팅이 두 번 더 붙는다. 번호가 안 맞는 것은 **배치표를 고쳐서** 맞춘다.
- **두 번째 4분도 실패하면 그 자리는 포기한다.** 카드가 아니라 보드·전원·리본이라는 뜻이고, 아침에 못 고친다.
- **T-20 이 최종 기한이다.** T-20 까지 READY 가 아닌 자리는 그 자리에서 **3인 1팀 합치기를 확정하고 배치표를 고친다.**
  이 판단을 학생이 들어온 뒤로 미루지 않는다 — 미루면 스무 명이 보는 앞에서 자리를 옮기게 되고,
  그 팀은 시작부터 "우리는 고장난 조" 가 된다.

### §16.4 T-25 ~ T-10 — 데스크톱에 세션을 열어 둔다

1. 데스크톱을 켜고 **공용 계정으로 로그인한다** (S1-3 에서 같은 계정임을 확인한 그 계정).
2. TigerVNC 로 `pi-XX.local:5900` 에 접속한다. **자리 번호와 보드 번호를 맞춘다** (3조 자리 = `pi-03`).
3. 접속되면 그 세션의 터미널에서 **딱 한 줄만** 치고(`hostname`) 출력을 화면에 남겨둔다.
   학생이 앉아서 처음 보는 화면이 **자기 보드의 이름**이 된다. 그리고 이 한 줄이 2번의 자리 매칭을 증명한다 —
   책상 스티커와 화면의 이름이 같은지 **두 사람이 교차 확인**한다.
4. 창을 최대화하고 **그대로 둔다.** 로그아웃하지 않고, 창을 닫지 않고, 데스크톱을 재부팅하지 않는다.
5. 10대를 다 열었으면 배치표와 대조해 한 번 더 훑는다.

> ❗ 자리 매칭이 어긋났을 때의 조치는 "창을 다시 열기" 가 아니라 **"배치표를 고치기"** 다.
> 종이를 고치는 쪽이 빠르고, 실패하지 않는다.

### §16.5 T-10 ~ T-0 — 마지막 훑기

- [ ] 10대 전부 VNC 창이 살아 있고 화면이 꺼지지 않았다
- [ ] 각 화면의 `hostname` 출력과 책상 스티커가 일치한다
- [ ] 각 보드에 카메라 리본이 꽂혀 있고, 케이블이 통로로 늘어져 있지 않다 (발에 걸리면 그 팀은 그날 끝이다)
- [ ] **T-5: 한 사람이 데스크톱 10대의 마우스를 한 번씩 흔든다** — 유휴 타이머 리셋.
      S1-1 이 완전히 닫히지 않았을 때의 보험이고, 30초면 끝난다
- [ ] 예비 카드 2장 · 예비 카메라 · 예비 전원 어댑터가 손 닿는 곳에 있다
- [ ] 진도판과 팀 배치표가 붙어 있고, 4분 규칙으로 바뀐 자리가 반영되어 있다

> **끝났으면 아무것도 더 만지지 않는다.** T-5 이후의 "한 번만 더 확인해 보자" 가 세션을 죽이는 대표적 원인이다.
> 특히 데스크톱을 재부팅하거나 로그아웃하지 않는다. `verify.sh` 도 여기서 멈춘다 — 수업이 시작되면 덮는다(15장).

---

## 17장. 남은 부채와 다음 사람에게 남기는 말

### §17.1 이 이미지가 죽는 시점

`numpy<2` 핀은 **부채다.** 언젠가 `ultralytics` 가 numpy 2 를 요구하기 시작하고,
그때 이 이미지는 재생산 불가능해진다. 그 순간 필요한 것은 이미지가 아니라 이 문서다.
그때 고쳐야 할 곳은 정확히 세 군데다:

1. 5장 §5.3 — numpy 핀 (그리고 apt `python3-simplejpeg` 의 `numpy-abi9` 가 그때도 1.x 인지 확인)
2. 5장 §5.5 — opencv 핀 (headless 가 numpy 2 를 요구하게 되면 오히려 정렬이 쉬워진다)
3. 11~12장 — 새 lock 을 만들고 **반드시 재구축까지** 한다

### §17.2 코드와 문서가 어긋난 곳 (발견 즉시 여기에 적을 것)

- **`config.py` 에 카메라 해상도·워밍업 시간 상수가 없다.**
  `(640, 480)` 과 `time.sleep(2.0)` 이 `01_camera.py` 와 `lab.py` **두 곳에** 하드코딩되어 있다.
  B1(보드 모델)이 확정되어 해상도를 바꿔야 할 때 고칠 곳이 두 군데라는 뜻이고,
  이는 "불확실성은 `config.py` 한 곳에 모은다" 는 설계 원칙 위반이다.
  → 리허설 후 `CAM_SIZE`, `WARMUP_S` 를 `config.py` 로 올릴 것을 권고한다. (이 문서는 코드를 고치지 않는다)
- **`config.py` 에 LED 극성 상수가 없다.** Pi 5 의 반전(§8.4)이 주석으로만 적혀 있다.
  05번 파일을 쓸 때 `LED_ON`/`LED_OFF`(또는 `LED_IDLE`/`LED_ALERT`)를 `config.py` 에 만들고,
  step 파일에는 리터럴 `"1"` 을 쓰지 않는 것을 권고한다.
- **`03_stream.py` 는 B1 종속 보너스다.** 벤치마크(FP32, imgsz 640): Pi 5 508 ms/장, Pi 4 1068 ms/장.
  Pi 4 에서 640 이면 약 0.9 FPS 다 — 16살 눈에는 "슬라이드쇼" 이고 곧 "고장" 이다.
  imgsz 320 이 3~4배 빠르다는 것은 **면적 계산에서 나온 추정이고 실측이 아니다.** 리허설에서 잰다:

```bash
python3 -c "
from ultralytics import YOLO; import numpy as np, time, os
m = YOLO(os.path.expanduser('~/lab/models/yolov8n.pt')); f = np.zeros((480,640,3),dtype=np.uint8)
for s in (320, 640):
    m(f, imgsz=s, verbose=False)                                  # 워밍업 1회
    t = time.time(); [m(f, imgsz=s, verbose=False) for _ in range(10)]
    print(s, '->', round((time.time()-t)*100), 'ms/장')
"
# 콜드 스타트(학생이 실제로 체감하는 시간)는 따로 잰다. import torch 가 크다.
time python3 ~/lab/02_detect.py
```

### §17.3 성능 조절 손잡이 (필요할 때만)

```bash
# torch 는 기본적으로 물리 코어 수만큼 스레드를 쓴다(4코어면 4개).
# 추론이 카메라나 VNC 를 굶긴다면 /etc/environment 에 한 줄 더 넣어 줄인다.
# step 파일에 torch.set_num_threads() 를 넣지 않는다 — 초보자에게 설명 불가능한 줄이 하나 늘 뿐이다.
# echo 'OMP_NUM_THREADS=3' | sudo tee -a /etc/environment
```

```bash
# 현재 스레드 수 확인. 환경변수가 설정돼 있으면 그 값이 나오므로 함께 본다.
python3 -c "import torch; print('threads =', torch.get_num_threads())"
env | grep -E 'OMP|MKL' || echo "(스레드 환경변수 없음 = 하드웨어 기본값)"
```

### §17.4 학교 Pi 를 빌려 쓴 경우 반드시

시스템 파이썬을 오염시킨 이미지를 그대로 남기면 다음 사용자가 그 부채를 갚는다.

- 8장 §8.6 의 LED 원복을 수행한다
- `/etc/pip.conf`, `/etc/environment` 에 우리가 넣은 줄을 지운다
- **가장 확실한 방법: 수업 전에 원본 SD 이미지를 백업해두고, 끝나면 그것으로 다시 굽는다.**
  이 절차 전체를 원복하는 것보다 재굽기가 빠르고 확실하다.
- 자세한 절차는 `docs/RESTORE.md` (별도 문서)

---

## 부록 A. 이 문서에서 쓴 명령·플래그 사전

| 표기 | 뜻 |
|---|---|
| `sudo` | 관리자 권한으로 실행 |
| `-y` | 확인 질문에 전부 "예" (비대화형 설치) |
| `nonint` | raspi-config 비대화형 모드. 메뉴 없이 함수 직접 호출 |
| `do_* 0` / `do_* 1` | **0 = 켜기, 1 = 끄기.** 쉘 종료상태 규약(0=성공/예)에서 온 것 |
| `--break-system-packages` | PEP 668 가드 무시. **일회용 이미지 전용** |
| `-q` | quiet. 로그를 억제 (JSON 출력과 섞이지 않게) |
| `--dry-run` | 실제로 하지 않고 계획만 |
| `-r 파일` | 파일에 적힌 패키지 목록대로 설치 |
| `tee -a` | 표준입력을 파일 끝에 덧붙이며 화면에도 출력. `sudo` + 리다이렉션 문제 회피용 |
| `<<'EOF' ... EOF` | 여러 줄 입력. 따옴표가 있으면 `$` 등을 해석하지 않고 글자 그대로 |
| `ss -ltnp` | 듣는 중(l)인 TCP(t) 소켓을 숫자(n)와 프로세스(p)로 표시 |
| `rfkill block wifi` | 무선을 소프트웨어적으로 차단 |
| `udevadm control --reload-rules` | udev 규칙 파일을 다시 읽기 |
| `udevadm trigger --action=add` | 이미 등록된 장치에 규칙을 소급 적용 |
| `%p` (udev) | DEVPATH 로 치환. `/sys%p` 가 실제 디렉터리 경로 |
| `dd if= of= bs=` | 블록 단위 복사. if=입력, of=출력, bs=블록 크기 |

## 부록 B. 검증 명령 한눈에 (붙여넣기용)

```bash
# ── 패키지 상태 ──────────────────────────────────────────────
python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"      # 1.26.4, /usr/local/...
pip3 list 2>/dev/null | grep -i opencv                                    # 정확히 1줄, headless
pip3 list 2>/dev/null | grep -iE 'nvidia|cuda|triton'                     # 아무 출력 없어야 함
du -sh /usr/local/lib/python3.11/dist-packages                            # 약 1.1 GB
ls /home/*/.local/lib/python3.11/site-packages 2>/dev/null                # 아무것도 없어야 함

# ── import 통합 ──────────────────────────────────────────────
python3 -c "import numpy, torch, torchvision, cv2, ultralytics, simplejpeg; from picamera2 import Picamera2; print('OK')"

# ── 진단 도구 생존 ───────────────────────────────────────────
command -v rpicam-hello; rpicam-hello --list-cameras; sudo raspi-config nonint get_hostname

# ── 화면/원격 ────────────────────────────────────────────────
systemctl is-enabled wayvnc.service; systemctl is-active wayvnc.service; ss -ltnp | grep 5900
systemctl get-default; pgrep -x labwc

# ── LED ──────────────────────────────────────────────────────
ls /sys/class/leds/; ls -l /sys/class/leds/ACT/brightness; id -nG | tr ' ' '\n' | grep -x gpio

# ── 오프라인 (랜선 뽑고) ─────────────────────────────────────
cd ~/lab && time python3 -c "import ultralytics"
python3 00_hello.py && python3 01_camera.py && python3 02_detect.py
ls -la ~/.config/Ultralytics/          # Arial*.ttf 가 없어야 함

# ── 카드 1장 전체 (강사 전용, sudo 없이) ─────────────────────
sh ~/src/pi-yolo-lab/setup/verify.sh; echo "실패한 점검 수: $?"

# ── config.py 복구본 (7장 §7.1) ──────────────────────────────
ls -l ~/lab/config.py.orig                      # 있어야 함
diff ~/lab/config.py ~/lab/config.py.orig       # 아무것도 안 나와야 함 (= 사본이 최신)
cp ~/lab/config.py ~/lab/config.py.orig         # config.py 를 고친 뒤에는 이 줄을 다시 친다

# ── 수업 당일 T-45 (강사 노트북에서, 16장) ───────────────────
for i in 01 02 03 04 05 06 07 08 09 10; do
  if nc -z -w 1 pi-$i.local 5900 2>/dev/null; then printf 'pi-%s READY\n' "$i"
  else printf 'pi-%s ----\n' "$i"; fi
done                                            # 10대 전부 READY 전에는 뷰어를 열지 않는다
```
