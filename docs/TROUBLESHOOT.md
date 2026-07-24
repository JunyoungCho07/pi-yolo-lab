# TROUBLESHOOT — 증상 → 원인 → 조치

> **이 문서는 인쇄해서 쓴다.** 강사·교사·TA가 각자 1부씩 손에 든다.
> 네트워크가 죽으면 GitHub도 못 연다. 그때 이 종이가 유일한 문서다.

**전제 3줄**

- 터미널은 항상 `~/lab` 에서 열린다. 하루 종일 명령 모양은 `python3 0X_이름.py` 하나다.
- 이 문서의 모든 명령은 **학생 계정으로, `~/lab` 에서** 친다. `$USER`, `$HOME`, `~` 는 그대로 쳐도 된다.
- 표의 순서 = **발생확률 × 수업 피해**. 위쪽 3개는 한 번 터지면 10팀이 동시에 멈춘다.

---

## T 번호 → 이 문서의 표 번호 (유인물을 들고 온 사람은 여기부터)

> ⚠️ **`T` 번호와 `#` 번호는 서로 다른 체계다.**
> 학생 유인물(`HANDOUT.md`)은 `T0`~`T9` 로 부르고, 이 문서의 표는 `#1`~`#29` 다.
> **`T2` 를 찾겠다고 표의 `#2` 로 내려가면 안 된다.** `#2` 는 네트워크 이름(mDNS) 줄이라
> 카메라가 고장 난 상황에서도 그럴듯하게 읽히고, 그대로 20분을 태운다.
> 유인물의 `→ 안 되면:` 을 들고 온 사람은 **예외 없이 이 표를 거쳐서 간다.**

| T | 유인물에 적힌 문구 | 유인물 위치 | **여기부터 본다** | 안 맞으면 그다음 |
|---|---|---|---|---|
| **T0** | VNC 화면 자체가 안 뜸 | 준비 1(접속) · 준비 2(터미널) | **#1** 연결 거부 | #2 이름(`.local`)이 안 풀림 · #3 인증 거부 · #15 화면이 작다/검다 · #29 터미널은 열렸는데 `pwd` 가 `~/lab` 이 아님 |
| **T1** | `python3` 를 못 찾음 / 파이썬이 안 돌아감 | STEP 00 | **#29** 지금 폴더가 `~/lab` 이 아니다 | #26 PEP 668 · #22 `Illegal instruction` · 그래도 안 되면 부록 D(카드 교체) |
| **T2** | 카메라를 못 찾음 (`IndexError`) | STEP 01 | **#4** 카메라가 0대 / 리본 | #10 다른 프로그램이 카메라를 잡고 있음 · #24 `picamera2` 가 없음 |
| **T3** | `import` 하다가 `_ARRAY_API` / `dtype size changed` | STEP 01, 02 | **#23** numpy ABI 충돌 | #24 apt/pip 충돌 · #25 opencv 두 개 · #27 `libGL.so.1` |
| **T4** | 모델 파일을 못 찾음 / 인터넷에서 받으려고 함 | STEP 02 | **#5** | #21 `settings reset` (에러가 아니다) |
| **T5** | 실시간 창이 안 뜸 | STEP 03 | **#16** Qt `xcb` | #15 VNC 해상도 · #25 opencv 두 개 |
| **T6** | 너무 느림 | STEP 03, 06 | **#11** 고장이 아니다 | #5 첫 실행은 원래 느리다 |
| **T7** | 검출이 0개 / 값을 고쳐도 결과가 안 바뀜 | STEP 06, 07, 08 | **#6** 0개 · **#8** `TARGET` 이름이 틀림 | #7 고치다/쓰다 문법이 깨짐(`config.py`·`05_trigger.py`) · #17 사진이 파랗다 |
| **T8** | `Ctrl+C` 를 눌러도 안 멈춤 | STEP 04 | **#18** 의도된 결함(M7a) | #10 프로세스가 남아 있음 · #19 SD 카드가 찼다 |
| **T9** | LED 가 안 켜짐 / 권한 에러 | STEP 05 | **#12** 권한 | #13 써도 안 켜짐(트리거·극성) · #14 경로 이름이 다름 · **#7** 05 가 LED 이전에 아예 안 돌아감(`SyntaxError`/`IndentationError`) |

- 아래 표의 `#` 칸에 그 줄이 받는 `T` 를 같이 찍어 뒀다. **가운데부터 읽어도** 대응이 보인다.
- 유인물 **부록 B** 의 T 표와 위 표는 같은 내용이어야 한다. **인쇄 전에 두 장을 나란히 놓고 대조한다.**
- `#9` · `#20` · `#28` 에는 T 가 없다. 유인물이 가리키지 않는 줄이라는 뜻이지, 안 쓰는 줄이 아니다.
- ⚠️ **STEP 05 에 유인물이 붙여 둔 T 는 `T9`(LED) 하나뿐이다.** 그런데 05 는 **학생이 파이썬을 직접 타이핑하는
  유일한 파일**이라, 실제로 가장 많이 나는 사고는 LED가 아니라 **파일이 아예 안 돌아가는 것**이다.
  화면에 `SyntaxError` / `IndentationError` 가 있으면 LED 줄(#12~#14)로 가지 말고 **#7** 로 간다.
  LED는 파일이 끝까지 돌아간 다음의 문제다.

---

## 첫 60초 — 손대기 전에 묻는 3가지

### 손대기 전 금지 3가지

1. **학생 키보드를 뺏지 않는다.** 명령은 학생이 친다. 강사가 치면 학생은 다음에도 강사를 부른다.
2. **수업 중 `pip install` / `apt install` 은 정답이 아니다.** 설치가 필요한 상황이면 그 카드는 이미 깨진 것이다.
   고치지 말고 **예비 카드로 교체**한다(2분). 설치 시도는 4시간을 먹는다. → 부록 D
3. **`sudo python3` 는 절대 치지 않는다.** step 파일은 `sudo` 면 첫 줄에서 스스로 거부하지만,
   `sudo` 로 만든 파일이 `out/` 에 하나라도 남으면 그 팀은 이후 사진 저장이 전부 막힌다(#9).

### 질문 1 — 화면 맨 아래에 `확인해 볼 명령:` 이 있는가?

```
==================================================
확인해 볼 명령:
   rpicam-hello --list-cameras
```

**있으면 그 아래 한 줄을 그대로 친다.** step 파일이 자기 진단 명령을 이미 붙여 놓았다.
이 줄은 답이 아니라 **도구**다. 학생이 직접 치고 그 출력을 읽게 한다.

- `01_camera.py` → `rpicam-hello --list-cameras`
- `02_detect.py` → `ls -l /home/<사용자>/lab/models`
- `03_stream.py` → `echo $WAYLAND_DISPLAY $DISPLAY`
- `04_trigger_naive.py`, `06_playground.py` → `python3 02_detect.py`

### 질문 2 — 빨간 글씨(Traceback)의 **맨 마지막 줄**이 무엇으로 시작하는가?

| 마지막 줄 | 범인 | 표 번호 |
|---|---|---|
| `IndexError: list index out of range` | 카메라·리본 | **#4** |
| `TimeoutError` / `RuntimeError: Camera __init__ ...` | 카메라를 다른 프로그램이 잡고 있음 | **#10** |
| `OSError: 사진을 저장하지 못했습니다: ...` | 사진 저장 실패. 디스크가 찼거나 `out/` 권한 | **#19, #9** |
| `PermissionError: [Errno 13]` | 권한(LED 또는 `out/.last_run.json`) | **#12, #9** |
| `FileNotFoundError: [Errno 2]` | 경로(모델 파일 또는 LED 노드) | **#5, #14** |
| `ModuleNotFoundError: No module named ...` | 파이썬 환경 붕괴 → **카드 교체** | **#24, #25** |
| `SyntaxError` / `IndentationError` | 학생이 방금 **고친** `config.py`, 또는 방금 **직접 쓴** `05_trigger.py` | **#7** |
| Traceback이 **아예 없고** `Illegal instruction (core dumped)` | torch 빌드(보드 CPU 문제) | **#22** |
| Traceback이 **아예 없고** `python3: can't open file ...` | 파이썬이 아니라 **폴더**. 지금 `~/lab` 이 아니다 | **#29** |
| Traceback이 없고 **커서만 깜빡임** | 네트워크 대기 또는 모델 다운로드 시도 | **#5** |

### 질문 3 — `config.py` 의 `SOURCE` 가 무엇인가?

```
grep -n "^SOURCE" ~/lab/config.py
```

- `SOURCE = "camera"` → 카메라 팀. 이등분은 `00 → 01 → 02`.
- `SOURCE = "clips/..."` → **영상 파일 팀. `01_camera.py` 와 `03_stream.py` 를 애초에 돌리지 않는다.**
  이 두 파일이 실패하는 건 정상이고 원인이 아니다. 이등분은 `00 → 02` 로 한다.

### 이등분 절차 — `01` 과 `02` 가 나뉘어 있는 이유

`01_camera.py` 는 **카메라만** 쓴다(YOLO 없음). `02_detect.py` 는 **모델만** 쓴다(카메라는 `lab.open_source()` 뒤에 숨음).
그래서 두 파일을 순서대로 돌리면 범인이 반으로 잘린다. **추측하지 말고 이 3줄을 순서대로 치게 한다.**

```
python3 00_hello.py
python3 01_camera.py
python3 02_detect.py
```

| 00 | 01 | 02 | 범인 | 가는 곳 |
|:--:|:--:|:--:|---|---|
| ✗ | — | — | 파이썬 환경 자체 | **카드 교체** (부록 D), 원인은 #22~#27 |
| ✗ | — | — | …단, 화면에 `can't open file` 이면 파이썬이 아니라 **폴더**다 | #29. **카드를 바꾸지 마라** |
| ✓ | ✗ | — | **카메라·리본** (YOLO는 무죄) | #4, #10 |
| ✓ | ✓ | ✗ | **모델 파일·ultralytics** (카메라는 무죄) | #5 |
| ✓ | ✓ | ✓ | 여기까지 오면 하드웨어는 정상 | 결과가 이상 → #6, #11, #17 |

- `03_stream.py` 만 실패 → **화면/VNC 문제. 03은 보너스다. 건너뛰고 04로 간다**(#16). 04·05·06은 03과 무관하다.
- **`04`·`05`·`06` 에서 난 에러는 그 파일에서 고치지 않는다.** 먼저 `python3 02_detect.py` 로 내려간다.
  (04·06의 `확인해 볼 명령:` 이 이미 그렇게 안내한다.)

---

## A. 수업 당일 표 (#1 ~ #21, 그리고 맨 아래 #29)

> `#` 아래에 붙은 `T0`~`T9` 는 학생 유인물이 그 줄을 부르는 이름이다.
> **#29 는 나중에 추가된 줄이라 번호만 뒤에 있고, 발생 빈도는 #4~#5 급이다.**
> 번호를 당겨 붙이지 않는 이유는 다른 문서가 이미 이 번호들을 가리키고 있기 때문이다.

| # | 증상 — 화면에 그대로 보이는 글자 | 원인 | 조치 — 그대로 타이핑 |
|---|---|---|---|
| **1**<br>`T0` | 뷰어(윈도우)에 `unable to connect to socket: Connection refused` / `연결이 거부되었습니다` | wayvnc가 안 떠 있음, 또는 Pi가 안 켜짐 | Pi 화면/SSH에서:<br>`systemctl is-active wayvnc.service`<br>`ss -ltn \| grep 5900`  ← `[::]:5900` 이 보여야 정상(`0.0.0.0` 아님)<br>`sudo systemctl restart wayvnc.service`<br>포트는 열렸는데 안 되면 AP 클라이언트 격리 → 부록 D |
| **2**<br>`T0` | 윈도우 cmd에서 `Ping request could not find host pi-03.local.` / `요청을 찾을 수 없습니다` | mDNS(`.local`)가 학교망에서 차단됨. 이름은 안 되지만 IP는 된다 | 학생 PC:<br>`ping -4 pi-03.local`<br>실패하면 Pi에서 IP를 보고 그 IP로 접속:<br>`hostname -I`<br>`ping 192.168.50.13`<br>뷰어 주소창에 `192.168.50.13:5900`<br>※ 인증서는 `pi-03.local` 이름으로 만들어져 있어 IP 접속 시 경고가 뜬다. **그대로 계속(Continue) 눌러도 된다** |
| **3**<br>`T0` | 뷰어에 `Authentication failed` — **비밀번호가 맞는데** 계속 거부 | wayvnc의 PAM(`pam_allow_desktopuser`)은 **Pi에 이미 활성 Wayland 세션이 있는 계정만** 통과시킨다. 이미지가 데스크톱 자동로그인이 아니면 전원이 켜져 있어도 거부된다 ⚠미확인 | Pi에서:<br>`loginctl list-sessions`  ← Type=wayland, State=active 세션이 있어야 한다<br>없으면:<br>`sudo raspi-config nonint do_boot_behaviour B4`<br>`sudo reboot`<br>(`B4` = 데스크톱 자동로그인) |
| **4**<br>`T2` | `IndexError: list index out of range`<br>바로 위에 `camera_num = self.global_camera_info()[camera_num]['Num']` | 카메라가 **한 대도 안 잡힘**. 리본이 덜 꽂혔거나 반쯤 빠짐. 10장 카드 × 10번 리본 재체결 = 당일 1순위 사고 | `rpicam-hello --list-cameras`<br>목록이 비면 전원부터 끈다:<br>`sudo shutdown -h now`<br>전원 뽑고 → 리본을 완전히 빼서 **원래 꽂혀 있던 방향 그대로** 끝까지 밀어 넣고 걸쇠를 누른다 → 전원 → 다시 위 명령<br>그래도 안 되면:<br>`camera-bug-report -t 5`<br>※ `picamera2.py` 뒤의 줄 번호(예: 341)는 버전마다 다르다. `global_camera_info` 라는 글자로 알아본다 |
| **5**<br>`T4` `T6` | 명령을 쳤는데 **에러도 없고 커서만 깜빡임**(20초+)<br>또는 화면에 `Downloading ... yolov8n.pt` 가 지나감 | (a) `config.py` 맨 위 3줄이 지워져 ultralytics가 인터넷을 확인하느라 멈춤 (b) `~/lab/models/yolov8n.pt` 가 없어서 GitHub에서 받으려 함 (c) 첫 실행은 원래 느리다(torch 로딩) | `grep -n YOLO_OFFLINE ~/lab/config.py`  ← 이 줄이 있어야 한다:<br>`os.environ.setdefault("YOLO_OFFLINE", "True")`<br>※ 값은 반드시 문자열 `"True"`. `"1"` 은 안 통한다<br>`ls -lh ~/lab/models/yolov8n.pt`  ← 6 MB 근처여야 한다<br>없으면 예비 USB/다른 카드에서:<br>`mkdir -p ~/lab/models`<br>`cp /media/$USER/<USB이름>/yolov8n.pt ~/lab/models/`<br>import 순서도 본다(`config` 가 `ultralytics` 보다 먼저여야 한다):<br>`head -12 ~/lab/02_detect.py` |
| **6**<br>`T7` | `찾은 물체:` 아래에 `   (없음)`<br>또는 `찾은 물체 0개: (없음)` | 순서대로 의심: ① 물체가 너무 가깝다(v2 IMX219는 **고정 초점**, v3 IMX708은 기본이 약 1 m 수동 초점 — 25 cm는 흐리다) ② `CONF` 가 높다 ③ 어둡거나 역광 ④ 프레임 자체가 이상 | 먼저 사진을 눈으로 본다:<br>`python3 01_camera.py`<br>`xdg-open ~/lab/out`<br>흐리면 물체를 **30~60 cm** 로 떼고 다시. 형광등 아래 정면, 역광 금지<br>그 다음 기준을 낮춰 본다:<br>`sed -i 's/^CONF = .*/CONF = 0.10/' ~/lab/config.py`<br>`python3 06_playground.py`<br>확인 후 되돌린다:<br>`sed -i 's/^CONF = .*/CONF = 0.25/' ~/lab/config.py`<br>카메라 종류 확인:<br>`python3 -c "from picamera2 import Picamera2; p=Picamera2(); print(p.camera_properties['Model'], 'AfMode' in p.camera_controls)"`<br>`imx219 False` → 고정 초점. 거리로만 해결된다 |
| **7**<br>`T7` `T9` | `SyntaxError: invalid syntax` 또는 `IndentationError: unexpected indent`<br>그리고 바로 위에 `File "/home/<사용자>/lab/config.py", line 52`<br>또는 `File "/home/<사용자>/lab/05_trigger.py", line 12`<br>(**뒤의 숫자는 매번 다르다.** 학생이 깨뜨린 줄이 찍힐 뿐이다) | 방금 손댄 파일의 문법이 깨졌다. 둘 중 하나다: ① M6에서 **고친** `config.py` ② M7b에서 **직접 쓴** `05_trigger.py`. 따옴표 한쪽만, 한글 따옴표 `“ ”`, 콤마 빠짐, 콜론 `:` 빠짐, 들여쓰기에 탭과 스페이스가 섞임이 대부분 | **화면이 말한 파일 이름과 줄 번호를 그대로 쓴다. 다른 데를 뒤지지 않는다.**<br>`sed -n '52p' ~/lab/config.py`  ← `52` 자리에 **화면에 뜬 숫자**를 넣는다<br>05 면 파일 이름만 바꾼다:<br>`sed -n '12p' ~/lab/05_trigger.py`<br>깨졌는지 한 줄로 확인(**아무것도 안 나오면 정상**). 고친 파일 쪽만 친다:<br>`python3 -c "import ast; ast.parse(open('$HOME/lab/config.py').read())"`<br>`python3 -c "import ast; ast.parse(open('$HOME/lab/05_trigger.py').read())"`<br>`config.py` 에서 학생이 바꾸는 값 3개가 지금 몇 행인지(줄 번호를 외우지 않는다):<br>`grep -nE '^(IMGSZ\|CONF\|TARGET) *=' ~/lab/config.py`<br>**`config.py` 는 백업에서 되돌릴 수 있다. 먼저 백업이 있는지부터 본다:**<br>`ls -l ~/lab/config.py.orig`<br>`cp -f ~/lab/config.py.orig ~/lab/config.py`<br>`python3 06_playground.py`<br>※ `config.py.orig` 는 **이미지 제작 때 `cp ~/lab/config.py ~/lab/config.py.orig` 를 실행한 카드에만 있다**(`setup/SETUP.md` / 부록 D-2). 위 `ls` 가 `No such file or directory` 면 그 카드엔 백업이 없다 → 화면이 가리킨 줄을 손으로 고치거나 예비 카드로 교체(부록 D-1)<br>⚠️ **`05_trigger.py` 에는 이 되돌리기가 없다.** 학생이 직접 쓴 파일이라 `.orig` 백업이 존재하지 않고, **예비 카드로 바꾸면 오히려 학생이 쓴 것이 통째로 사라진다**(부록 D-1을 쓰지 마라). 지우고 처음부터 다시 쓰게 하지도 마라 — 되돌리는 길은 둘뿐이다: **편집기의 되돌리기(`Ctrl+Z`)**, 그리고 **화면이 가리킨 그 한 줄만 고치기.** 저장 전에 `Ctrl+Z` 를 여러 번 눌러 마지막으로 돌아가던 상태까지 되감을 수 있다 |
| **8**<br>`T7` | `찾는 물체: phone` 이 출력되는데 폰을 아무리 들이대도 `발견!` 이 안 뜸 | `TARGET` 이 COCO 80개 이름에 없는 글자. 정확히 `cell phone`(소문자, 가운데 공백 1칸)이어야 한다. `phone`, `cellphone`, `휴대폰` 은 전부 없는 이름 | `python3 -c "import config, lab; from ultralytics import YOLO; m=YOLO(str(lab.BASE/config.MODEL)); print(config.TARGET in m.names.values())"`<br>`False` 면 이름 목록을 직접 본다:<br>`python3 -c "import config, lab; from ultralytics import YOLO; print(sorted(YOLO(str(lab.BASE/config.MODEL)).names.values()))"`<br>되돌리기:<br>`sed -i 's/^TARGET = .*/TARGET = "cell phone"/' ~/lab/config.py` |
| **9** | `OSError: 사진을 저장하지 못했습니다: /home/<사용자>/lab/out/detected.jpg`<br>또는 `PermissionError: [Errno 13] Permission denied: '/home/<사용자>/lab/out/.last_run.json'` | `out/` 또는 그 안의 파일이 root 소유라 일반 실행이 덮어쓰지 못한다. 예전에 `sudo` 로 만들어진 파일이 남아 있는 경우다(step 파일 자체는 이제 `sudo` 면 첫 줄에서 스스로 거부한다) | **`OSError: 사진을 저장하지 못했습니다:` 는 권한과 디스크 양쪽에서 똑같이 나온다. 먼저 가른다:**<br>`df -h /`  ← `Use%` 가 100% 면 권한이 아니라 디스크다 → **#19**<br>`ls -ld ~/lab/out`  ← 소유자가 `root` 면 이 줄이 맞다<br>`sudo chown -R $USER:$USER ~/lab`<br>`python3 02_detect.py`<br>**다시는 `sudo python3` 를 치지 않는다.** 06의 비교 파일 `out/.last_run.json` 도 같은 이유로 막힌다 |
| **10**<br>`T2` `T8` | `TimeoutError` (10초쯤 뒤)<br>또는 `RuntimeError: Camera __init__ sequence did not complete.` ⚠문구는 상황따라 다름 | 카메라는 있는데 프레임이 안 온다. **다른 터미널에서 `03_stream.py` 나 `04_trigger_naive.py` 가 아직 돌고 있는 경우가 가장 흔하다** (Ctrl+C를 안 눌렀다) | `pgrep -af python3`<br>남아 있으면 정리:<br>`pkill -f 03_stream.py`<br>`pkill -f 04_trigger_naive.py`<br>`rpicam-hello --list-cameras`<br>`python3 01_camera.py` |
| **11**<br>`T6` | `FPS 0.9` 가 계속 찍힘 / `검출에 걸린 시간: 1.07초` / `발견!` 이 몇 초에 한 번 | **고장이 아니다.** yolov8n PyTorch CPU 공식 측정값: Pi 5 약 508 ms/장, Pi 4 약 1068 ms/장 (imgsz 640, FP32). 실시간처럼 보이지 않는 게 정상 | 그대로 M6 실습으로 바꾼다:<br>`sed -i 's/^IMGSZ = .*/IMGSZ = 320/' ~/lab/config.py`<br>`python3 06_playground.py`<br>06이 직전 실행과 비교해서 몇 초 줄었는지 스스로 보여준다.<br>느린 보드에서 `03_stream.py` 는 **건너뛴다**(보너스) |
| **12**<br>`T9` | `PermissionError: [Errno 13] Permission denied: '/sys/class/leds/ACT/brightness'` | LED sysfs 파일은 `root:root 0644`. 라즈베리파이 OS는 leds 서브시스템에 udev 권한 규칙을 넣어주지 않는다 | **수업 중 가장 빠른 조치는 LED를 끄는 것이다**(사진·화면 표시는 그대로 남는다):<br>`sed -i 's/^USE_LED = True/USE_LED = False/' ~/lab/config.py`<br>고치려면(재부팅 전까지 유효):<br>`ls -l /sys/class/leds/ACT/brightness`<br>`sudo chgrp -R gpio /sys/class/leds/ACT`<br>`sudo chmod -R g=u /sys/class/leds/ACT`<br>`id -nG \| tr ' ' '\n' \| grep -x gpio`  ← 아무것도 안 나오면 그 계정은 gpio 그룹이 아니다<br>영구 조치는 부록 B |
| **13**<br>`T9` | 에러는 없다. LED에 쓰기는 성공하는데 **아무것도 안 켜진다** / 또는 이미 켜져 있던 초록불이 그대로다 | ① 기본 트리거(`mmc0`/`actpwr`)가 살아 있어 쓴 값을 곧바로 덮어쓴다 ② **Pi 5는 극성이 반대일 수 있다(1=소등, 0=점등)**. 게다가 Pi 5의 ACT는 평소 초록으로 켜져 있는 일체형 렌즈라 "켜기"가 변화로 안 보인다 ⚠보드로 확인 필요 | **보드를 눈으로 보면서** 순서대로 친다:<br>`cat /sys/class/leds/ACT/trigger`  ← 대괄호 `[ ]` 안이 현재 값<br>`echo none \| sudo tee /sys/class/leds/ACT/trigger`<br>`echo 1 \| sudo tee /sys/class/leds/ACT/brightness`  ← 보드를 본다<br>`echo 0 \| sudo tee /sys/class/leds/ACT/brightness`  ← 다시 본다<br>불이 들어온 쪽이 이 보드의 "켜기" 값이다. 05번 파일이 쓸 값이므로 `config.py` 의 **`LED_PATH` 바로 위 주석 블록**(`⚠️⚠️ 주의:` 로 시작하는 칸)에 적어 둔다. **줄 번호로 찾지 말고 이렇게 찾는다:**<br>`grep -n LED_PATH ~/lab/config.py`  ← 나온 줄의 **바로 위** 주석 덩어리가 그 블록이다<br>※ `config.py` 는 수업 중에도 학생이 고치는 파일이라 줄 번호가 계속 밀린다. 이 문서 어디에서도 `config.py` 를 줄 번호로 가리키지 않는 이유다<br>※ `sudo echo 1 > ...` 는 **암호도 안 묻고** `Permission denied` 가 뜬다. 리다이렉션(`>`)은 sudo가 아니라 지금 셸이 처리하기 때문. 반드시 `\| sudo tee` |
| **14**<br>`T9` | `FileNotFoundError: [Errno 2] No such file or directory: '/sys/class/leds/ACT/brightness'` | 보드/커널에 따라 노드 이름이 `ACT`, `led0`, `led-act` 로 다르다 | `ls /sys/class/leds/`<br>목록의 **`default-on` 과 `mmc0` 은 진짜 LED가 아니다**(내부용 가짜 노드). 무시한다<br>실제 이름을 넣는다:<br>`sed -i 's\|^LED_PATH = .*\|LED_PATH = "/sys/class/leds/led0/brightness"\|' ~/lab/config.py` |
| **15**<br>`T0` `T5` | VNC 화면이 아주 작다(예: 720×400) / 검은 화면 / 뷰어 창을 키워도 그대로 | HDMI가 안 꽂혀 있어 가상 출력(`NOOP-1`)으로 뜬 상태. **`raspi-config` 의 Display Options → VNC Resolution 은 labwc에서 아무 일도 하지 않는다**(코드에 labwc 분기가 없음). 거기서 시간 낭비 금지 | VNC 데스크톱 안의 터미널에서:<br>`wlr-randr`<br>`wlr-randr --output NOOP-1 --custom-mode 1280x720@60Hz`<br>SSH로 할 때는 환경변수를 얹는다:<br>`ls /run/user/$(id -u)/wayland-*`<br>`WAYLAND_DISPLAY=wayland-0 XDG_RUNTIME_DIR=/run/user/$(id -u) wlr-randr` |
| **16**<br>`T5` | `qt.qpa.plugin: Could not load the Qt platform plugin "xcb"`<br>`This application failed to start because no Qt platform plugin could be initialized` | `03_stream.py` 의 Qt 프리뷰가 화면을 못 잡음. 원인은 보통 pip의 **전체 opencv가 자기 Qt 플러그인을 끼워 넣은 것**(#25) | **수업 중 정답: 03은 보너스다. 건너뛰고 04로 간다.** 04·05·06은 03과 무관하다<br>그래도 살릴 때(⚠어느 쪽이 맞는지는 보드에서 확인):<br>`echo $WAYLAND_DISPLAY $DISPLAY`<br>`QT_QPA_PLATFORM=wayland python3 03_stream.py`<br>`QT_QPA_PLATFORM=xcb python3 03_stream.py`<br>※ SSH가 아니라 **VNC 데스크톱 안의 터미널**에서 실행해야 한다 |
| **17**<br>`T7` | 에러 없음. `out/shot.jpg` 의 얼굴·살색이 **파랗고** 하늘이 주황색 | 카메라 포맷이 `BGR888` 로 바뀌었거나 누군가 `cv2.cvtColor` 를 넣었다. picamera2의 `"RGB888"` 은 이름과 반대로 실제 numpy 순서가 B,G,R 이라 OpenCV와 그대로 맞는다 | 주석은 빼고 **코드만** 본다:<br>`grep -nE '^[^#]*(BGR888\|cvtColor)' ~/lab/*.py \|\| echo "코드에는 없음 = 정상"`<br>**정상이면 `코드에는 없음 = 정상` 딱 한 줄만 뜬다.** 파일 이름과 줄 번호가 한 줄이라도 뜨면 그 줄이 범인이다<br>범인 줄은 `"RGB888"` 로 되돌리고 `cvtColor` 는 지운다:<br>`python3 01_camera.py`<br>※ `^[^#]*` = `#` 앞부분에서만 찾으라는 뜻. `lab.py` 주석에 "여기를 `BGR888` 로 바꾸면 파랗게 나온다"는 **경고문**이 들어 있어서, 이 부분을 빼고 grep하면 멀쩡한 카드에서도 매번 걸린다 |
| **18**<br>`T8` | `cell phone 발견! 지금까지 저장한 사진: 137장` 이 초당 여러 번 올라감 | **의도된 결함이다(M7a). 고장이 아니다.**<br>학생에게 이 두 줄을 그대로 읽어 준다:<br>**「이건 여러분 잘못이 아닙니다.」**<br>**「이 문제를 고치는 것이 오늘의 클라이맥스입니다.」**<br>⚠️ 강사·교사·TA: **왜 이렇게 되는지는 설명하지 않는다.** 설명하는 순간 STEP 05 가 사라진다 | **고치지 않는다.** Ctrl+C를 **한 번만** 누르고 2~3초 기다린다(추론 한 장이 끝나야 멈춘다)<br>학생에게 직접 세게 한다:<br>`ls ~/lab/out \| wc -l`<br>그리고 05로 넘어간다 |
| **19**<br>`T8` | `OSError: 사진을 저장하지 못했습니다: /home/<사용자>/lab/out/hit_0137.jpg`<br>또는 `OSError: [Errno 28] No space left on device` | #18의 사진 폭증으로 SD 카드가 찼다. 사진 저장 실패는 조용히 넘어가지 않고 위 문장으로 멈춘다. `[Errno 28]` 쪽은 사진이 아니라 `out/.last_run.json` 같은 다른 쓰기가 먼저 걸렸을 때 나온다 | `df -h /`  ← `Use%` 가 100% 면 이 줄이 맞다. 여유가 있으면 권한이다 → **#9**<br>`rm -f ~/lab/out/hit_*.jpg`<br>`ls ~/lab/out \| wc -l`<br>`df -h /`  ← 다시 확인. 줄어들어야 한다 |
| **20** | `사진을 저장했습니다: /home/<사용자>/lab/out/detected.jpg` 는 떴는데 **학생이 사진을 못 찾는다** | 저장은 됐고 열지를 않았다. 성공 산출물은 눈으로 봐야 성공이다 | `xdg-open ~/lab/out`<br>파일 관리자가 안 뜨면:<br>`ls -lt ~/lab/out \| head` |
| **21**<br>`T4` | `Ultralytics settings reset to default values` 경고 한 줄 | 에러가 아니다. ultralytics 설정 파일 버전이 달라 초기화됐다는 안내 | **무시하고 계속 진행한다.** 검출 결과에 영향 없다 |
| **29**<br>`T1` `T0` | `python3: can't open file '/home/<사용자>/lab/out/00_hello.py': [Errno 2] No such file or directory`<br>**빨간 `Traceback` 이 한 줄도 없다** | 지금 서 있는 폴더가 `~/lab` 이 아니다. 둘 중 하나다: ① STEP 04 에서 `cd out` 으로 들어간 뒤 `cd ..` 로 돌아오지 않았다 ② 터미널이 `~/lab` 이 아닌 곳에서 열렸다. **파일이 거기 없는 것이지 파이썬이 깨진 게 아니다** | `cd ~/lab`<br>`pwd`  ← `/home/<사용자>/lab` 이 나와야 한다<br>`ls`  ← `00_hello.py` 가 보여야 한다<br>그다음 원래 치려던 명령을 그대로 다시 친다<br>※ 따옴표 안 경로에서 **파일 이름 바로 앞 칸**을 읽는다. `.../lab/out/` 이면 STEP 04 에서 안 돌아온 것이다<br>**카드를 교체하지 마라.** 파이썬 환경은 멀쩡하다 |

---

## B. 이미지 제작 · 리허설에서 잡는 것 (#22 ~ #28)

> 아래는 **수업 전에 끝나 있어야 하는 것**들이다. 10장 카드가 같은 이미지에서 복제되므로
> 하나라도 남으면 10팀이 동시에 죽는다.
> **수업 당일 여기 표까지 내려왔다면 그 카드는 고치는 게 아니라 교체하는 것이다**(부록 D).

| # | 증상 — 화면에 그대로 보이는 글자 | 원인 | 조치 — 그대로 타이핑 |
|---|---|---|---|
| **22**<br>`T1` | `Illegal instruction (core dumped)`<br>**Traceback이 전혀 없다.** `import torch` 만 해도 죽는다 | torch 2.10.0 의 aarch64 휠에 들어 있는 `libc10.so` 가 ARMv8.1 LSE 원자연산을 메모리 할당기 초기화 코드에 인라인해 놓았다. **Cortex-A72(Pi 4) / A53(Zero 2W)에서 즉사**한다. Pi 5(A76)는 무사<br>**파이썬이 아니라 프로세스가 죽으므로 excepthook 힌트도 안 나온다 — C3 계약이 유일하게 닿지 않는 실패다** | `python3 -c "import torch; print(torch.__version__)"`<br>`grep -o atomics /proc/cpuinfo \| head -1`  ← 아무것도 안 나오면 ARMv8.0 보드(위험)<br>CPU 전용 인덱스로 다시 깐다:<br>`sudo pip3 install --break-system-packages --index-url https://download.pytorch.org/whl/cpu "torch==2.13.0+cpu" "torchvision==0.28.0+cpu"`<br>`python3 -c "import torch; print(torch.__version__)"`<br>※ **torch 2.10.0 은 절대 쓰지 않는다.** PyPI만 쓸 거면 `torch==2.9.1` + `torchvision==0.24.1` |
| **23**<br>`T3` | `A module that was compiled using NumPy 1.x cannot be run in NumPy 2.0.0 as it may crash.`<br>`AttributeError: _ARRAY_API not found`<br>`ImportError: numpy.core.multiarray failed to import`<br>— 또는 반대 방향 —<br>`ValueError: numpy.dtype size changed, may indicate binary incompatibility. Expected 96 from C header, got 88 from PyObject`<br>— 또는 —<br>`requires numpy>=1.26.1, however numpy==1.24.2 is installed` | pip numpy가 apt numpy를 가린다(`/usr/local/lib/python3.11/dist-packages` 가 `sys.path` 에서 먼저다). 부러지는 쪽은 **picamera2가 아니라 `python3-simplejpeg`** — 이 패키지가 numpy 1.x C-ABI(`python3-numpy-abi9`)로 빌드돼 있고 `picamera2/request.py` 가 모듈 최상단에서 import 한다 | `python3 -c "import numpy; print(numpy.__version__, numpy.__file__)"`<br>`sudo pip3 install --break-system-packages "numpy==1.26.4"`<br>**진짜 확인은 simplejpeg 까지 봐야 한다**(picamera2만 import하면 통과해 버린다):<br>`python3 -c "import numpy, simplejpeg; print(numpy.__version__)"`<br>`python3 01_camera.py`  ← .jpg 저장까지 가야 진짜 통과<br>※ `1.26.4` 인 이유: `1.24.x` 는 ultralytics의 가중치 언피클 하한(1.26.1)에 걸리고, `2.x` 는 simplejpeg를 깨뜨린다 |
| **24**<br>`T2` `T3` | `ModuleNotFoundError: No module named 'picamera2'`<br>또는 `ModuleNotFoundError: No module named 'libcamera'` | apt 패키지가 없다. **`pip install picamera2` 는 오답이다** — picamera2가 필요로 하는 `libcamera` 파이썬 바인딩은 pybind11 네이티브 확장이고 **apt로만 배포된다**. pip 사본을 깔면 import는 되고 `libcamera` 에서 터지거나, 더 나쁘게 apt 사본을 가린다 | `sudo apt install -y python3-picamera2`<br>`python3 -c "import libcamera, picamera2; print(picamera2.__file__)"`<br>`/usr/lib/python3/dist-packages/picamera2/__init__.py` 가 나와야 정상.<br>`/usr/local/...` 이 나오면 pip 사본이 가린 것이다:<br>`sudo pip3 uninstall -y --break-system-packages picamera2` |
| **25**<br>`T3` `T5` | `ModuleNotFoundError: No module named 'cv2'` 인데 `pip3 list` 에는 opencv가 보임<br>또는 #16의 Qt `xcb` 오류<br>또는 `ImportError: libxcb.so.1: cannot open shared object file` | ultralytics가 **전체 `opencv-python` 을 강제 의존**하므로 headless와 동시에 깔리고, 둘이 같은 `cv2/` 디렉터리를 덮어쓴다. 한쪽만 지우면 공용 파일이 사라져 `cv2` 자체가 없어진다 | `pip3 list 2>/dev/null \| grep -i opencv`  ← **한 줄만** 나와야 정상<br>두 줄이면 → **부록 A** (순서가 전부다)<br>※ `4.13.0.90` 으로는 절대 올리지 않는다. Bookworm(OpenSSL 3.0)에서 `import cv2` 가 FIPS selftest로 **abort(exit 134)** 한다 — 파이썬 에러조차 안 남는다 |
| **26**<br>`T1` | `error: externally-managed-environment`<br>`× This environment is externally managed` | PEP 668. Bookworm은 시스템 파이썬에 pip 설치를 막는다 | **수업 중이라면 설치가 정답인 상황이 없다.** 카드 교체로 간다<br>이미지 제작 시:<br>`sudo pip3 install --break-system-packages <패키지>`<br>**`uninstall` 에도 같은 플래그가 필요하다**(빠뜨리기 쉬운 함정):<br>`sudo pip3 uninstall -y --break-system-packages <패키지>`<br>한 번에 끄려면:<br>`sudo pip config set --global global.break-system-packages true`<br>`cat /etc/pip.conf`<br>※ `sudo rm /usr/lib/python3.11/EXTERNALLY-MANAGED` 는 **금지**. 패키지 소유 파일이라 `apt upgrade` 때 되살아나 이미지가 조용히 원복된다 |
| **27**<br>`T3` | `ImportError: libGL.so.1: cannot open shared object file: No such file or directory` | 전체 `opencv-python` 이 깔린 상태에서 시스템 GL 라이브러리가 없다(Lite 이미지에서 발생) | `sudo apt install -y libgl1`<br>`python3 -c "import cv2; print(cv2.__version__)"` |
| **28** | 검출 상자의 글자가 **네모(두부)** 로 나옴, 또는 인터넷을 받으려다 멈춤 | 누군가 `model.names` 를 한글로 바꿨다. ultralytics는 non-ASCII 라벨을 만나면 `Arial.Unicode.ttf` 를 **다운로드**하려 하고, 실패하면 조용히 기본 비트맵 폰트로 떨어진다(한글 글리프 없음) | `grep -n 'names\[' ~/lab/*.py`<br>**검출 상자 라벨은 영어 그대로 둔다.** 한글은 `print()` 출력에만 쓴다.<br>굳이 한글 오버레이가 필요하면 PIL + 나눔폰트로 직접 그린다:<br>`sudo apt install -y fonts-nanum`<br>`ls /usr/share/fonts/truetype/nanum/` |

---

## 부록 A — opencv 두 개가 겹쳤을 때 (순서가 전부다)

두 배포판이 같은 `cv2/` 파일들을 공유한다. **한쪽만 지우면 나머지 한쪽도 같이 죽는다.**
반드시 **둘 다 지우고 → 하나만 다시 깐다.**

```
pip3 list 2>/dev/null | grep -i opencv
sudo pip3 uninstall -y --break-system-packages opencv-python opencv-python-headless
sudo pip3 install --break-system-packages "opencv-python-headless==4.11.0.86"
python3 -c "import cv2; print(cv2.__version__, cv2.__file__, hasattr(cv2,'imshow'))"
pip3 list 2>/dev/null | grep -i opencv
```

- 마지막 줄이 **한 줄만** 나와야 한다.
- `4.11.0.86` 인 이유: `4.12` 부터 opencv가 `numpy>=2` 를 요구해 #23과 정면충돌한다.
- 이후 `pip3 check` 는 "ultralytics requires opencv-python" 이라고 계속 불평한다. **정상이다. 고치지 마라.**

## 부록 B — LED sysfs 쓰기 권한 (영구, 이미지 제작 시)

`GROUP=`/`MODE=` 는 `/dev` 노드에만 적용된다. sysfs 속성 파일에는 **안 먹는다.** 아래 형태여야 한다.

```
sudo tee /etc/udev/rules.d/99-lab-leds.rules <<'EOF'
SUBSYSTEM=="leds", ACTION=="add", PROGRAM="/bin/sh -c 'chgrp -R gpio /sys%p && chmod -R g=u /sys%p'"
EOF
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=leds --action=add
ls -l /sys/class/leds/ACT/brightness
```

- 마지막 줄이 `-rw-rw-r-- 1 root gpio` 여야 한다.
- 규칙에 오타가 있어도 **udev는 조용히 실패한다.** 위 `ls -l` 로 반드시 눈으로 확인한다.
- 기본 트리거도 이미지에서 미리 꺼두면 학생 스크립트가 `trigger` 를 건드릴 필요가 없어진다:

```
echo 'dtparam=act_led_trigger=none' | sudo tee -a /boot/firmware/config.txt
```

- **원복은 이 줄을 지우고 재부팅**한다. `raspi-config` 의 LED 메뉴로는 되돌릴 수 없다(이 설정이면 "이 모델은 변경 불가"라고 뜬다).

## 부록 C — 하드웨어 없이 확정 불가 (⚠ 리허설에서 반드시 잰다)

문서가 조용히 추측하면 그 추측은 교실에서 20명 앞에서 발각된다. 아래는 **모른다고 적어 둔 것**들이다.

| 무엇 | 지금 상태 | 리허설에서 이걸 친다 |
|---|---|---|
| Pi 모델(B1) — `IMGSZ`, 03 포함 여부, LED 이름·극성이 전부 여기 종속 | 미확정 | `cat /proc/device-tree/model; uname -r; ls /sys/class/leds/` |
| LED 켜기 값이 `1` 인가 `0` 인가 (Pi 5는 반대일 수 있음) | 미확정 | 표 **#13** 의 4줄을 **보드를 보면서** 친다 |
| `imgsz=320` 이 정말 3배 빠른가 (공개 측정값 없음. 320은 **추정**이다) | 미측정 | `python3 -c "`<br>`from ultralytics import YOLO; import numpy as np, time`<br>`m=YOLO('$HOME/lab/models/yolov8n.pt'); f=np.zeros((480,640,3),dtype=np.uint8)`<br>`for s in (320,640):`<br>`    m(f,imgsz=s,verbose=False)`<br>`    t=time.time(); [m(f,imgsz=s,verbose=False) for _ in range(10)]`<br>`    print(s,'->',round((time.time()-t)*100),'ms/장')"` |
| VNC 인증이 자동로그인 없이 되는가 (#3) | 미확인 | `loginctl list-sessions` 후 뷰어로 실제 접속 |
| Qt 프리뷰가 VNC로 넘어오는가 / `QT_QPA_PLATFORM` 값 (#16) | 미확인 | `dpkg -s python3-pyqt5 \| grep Status`<br>`echo $XDG_SESSION_TYPE`  (`wayland` 예상)<br>VNC 안 터미널에서 `python3 03_stream.py` |
| HDMI를 **물리적으로 뽑고** 부팅했을 때 VNC 해상도 (#15) | 미확인 | 모니터를 뽑은 채 부팅 후 `wlr-randr` |
| `.local` 이 학교 PC(윈도우)에서 풀리는가 (#2) | 미확인 | 실제 학교 PC에서 `ping -4 pi-03.local` |
| `01_camera.py`·`lab.py` 의 `time.sleep(2.0)` 이 정말 필요한가 (첫 프레임이 어둡다는 건 근거 없는 통설이다. 10팀 × 여러 번이면 이 2초가 분 단위로 쌓인다) | 미측정 | `python3 -c "import time,numpy as np;from picamera2 import Picamera2;p=Picamera2();p.configure(p.create_still_configuration(main={'size':(640,480),'format':'RGB888'}));p.start();[print(i, p.capture_array().mean().round(1)) for i in range(10)];p.stop()"` |

## 부록 D — 최후의 수단

**1. 카드 교체 (파이썬 환경이 깨졌을 때. 2분)**

```
sudo shutdown -h now
```
전원을 뽑고 SD 카드를 예비 카드로 바꾼다 → 전원 → VNC 재접속.
학생의 `out/` 사진은 사라진다. 필요하면 교체 **전에** USB로 뺀다.
깨진 카드는 그 자리에서 고치지 않는다. **쉬는 시간에 고친다.**

**2. 이미지 제작 시 미리 해 두면 복구가 한 줄이 되는 것**

```
cp ~/lab/config.py ~/lab/config.py.orig
ls -l ~/lab/config.py.orig
```
그러면 #7의 복구가 `cp -f ~/lab/config.py.orig ~/lab/config.py` 한 줄로 끝난다.

- 이 두 줄은 **이미지 제작 절차(`setup/SETUP.md`)에 들어 있어야 한다.** 여기 적혀 있다고 카드에 있는 게 아니다.
- **이 단계를 거치지 않은 카드에는 `config.py.orig` 가 없다.** #7에서 `ls` 가 `No such file or directory` 면 그 카드가 그렇다.
  그때 `cp` 는 아무 일도 못 하고, 남은 길은 화면이 가리킨 줄을 손으로 고치거나 위 1번(카드 교체)뿐이다.
- 확인은 복제가 끝난 뒤 **10장 전부에서** 한다. 한 장만 보고 넘어가면 나머지 9장은 확인한 적이 없는 것이다.

**3. 네트워크가 통째로 죽었을 때**

VNC는 인터넷이 아니라 **같은 LAN의 유니캐스트**만 있으면 된다. 학교 SSID가 클라이언트 격리를 걸면
`ping` 부터 막힌다. 이 경우 코드로 고칠 수 없다 — **가져간 여행용 공유기(WAN 선 안 꽂음, 클라이언트 격리 OFF)** 로 옮긴다.
그것도 안 되면 Pi에 모니터·키보드를 직접 꽂는다. 수업은 그대로 진행된다(명령 모양이 같기 때문이다).

**4. 그래도 안 될 때**

`03_stream.py`(실시간 화면)와 LED는 **둘 다 보너스다.** 둘을 버려도
`01 → 02 → 04 → 05 → 06` 은 그대로 성립한다. 수업을 살리는 순서는 항상
**사진 저장 > 화면 표시 > LED** 다.
