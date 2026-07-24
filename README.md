# pi-yolo-lab

라즈베리파이 + 카메라 + YOLO 로 **"휴대폰이 보이면 반응하는 장치"** 를 4시간 안에 직접 만드는 실습입니다.

<!--
TODO(최우선): 완성 데모 GIF 를 assets/demo.gif 로 넣고 아래 줄의 주석을 풀 것.
  경로: assets/demo.gif   (8~12초, 손에 든 휴대폰이 화면에 들어오는 순간 LED 가 켜지는 장면)
  이 GIF 가 이 레포에서 가장 값이 큰 파일이다. QR 을 찍은 학생이 "해볼까"로 넘어가는 확률을
  올리는 건 글이 아니라 움직이는 그림이다. 문서를 더 쓰는 것보다 이걸 찍는 게 항상 먼저다.
-->
<!-- ![완성 데모](assets/demo.gif) -->

> 🎬 **(데모 GIF 자리 — 아직 안 올라왔습니다)**

> 💻 **라즈베리파이가 없어도 됩니다.** 노트북에서 그대로 돌아갑니다 → [집에서 파이 없이 해보기](#집에서-파이-없이-해보기)

---

## 단계

수업 시간엔 파이의 `~/lab` 폴더에서, 집에선 이 레포의 `steps` 폴더에서 실행합니다.
명령 모양은 하루 종일 똑같습니다: **`python3 0X_이름.py`**

| # | 명령 | 됐다는 증거 (이게 안 보이면 안 된 겁니다) |
|---|---|---|
| 00 | `python3 00_hello.py` | 터미널에 `파이썬 버전: 3.11.2` 와 마지막 줄 `OK` |
| 01 | `python3 01_camera.py` | `out/shot.jpg` 사진 1장 생성 + `사진 크기 (세로, 가로, 색): (480, 640, 3)` |
| 02 | `python3 02_detect.py` | `찾은 물체:` 아래에 이름·숫자 목록 + `out/detected.jpg` (상자가 그려진 사진) |
| 03 | `python3 03_stream.py` | 카메라 창이 뜨고 터미널에 `FPS 1.8` 같은 줄이 계속 올라감 *(보너스, 건너뛰어도 됨)* |
| 04 | `python3 04_trigger_naive.py` | `cell phone 발견! 지금까지 저장한 사진: 1장` 이 계속 올라가고 `out/` 에 `hit_` 로 시작하는 사진이 쌓임 |
| 05 | `python3 05_trigger.py` | **아직 없는 파일입니다. 수업 시간에 함께 만듭니다.** 빈칸이 있는 파일은 이거 하나뿐입니다 |
| 06 | `python3 06_playground.py` | `지금 설정:` 과 `직전 실행과 비교 (왼쪽이 직전, 오른쪽이 지금):` + `out/playground.jpg` |

- 03, 04, 05 는 **`Ctrl+C`** 로 멈춥니다.
- 04 는 사진을 일부러 아주 많이 만듭니다. 그게 05 를 만드는 이유입니다.
- 숫자를 바꿔보는 곳은 `config.py` 하나뿐입니다. 바꾸고 나서 `python3 06_playground.py` 로 뭐가 달라졌는지 확인하세요. (`IMGSZ`, `CONF`, `TARGET` 3개가 주인공)

---

## 집에서 파이 없이 해보기

`config.py` 의 `SOURCE` 를 **영상 파일**로 바꾸면, 카메라 대신 동영상이 사진을 한 장씩 공급합니다.
**스크립트 코드는 한 글자도 안 고칩니다.**

```bash
pip install ultralytics opencv-python

# 모델 파일 (약 6MB) 받기
mkdir -p steps/models
curl -L -o steps/models/yolov8n.pt \
  https://github.com/ultralytics/assets/releases/download/v8.4.0/yolov8n.pt

# 아무 영상이나 넣기. 휴대폰으로 책상 위 물건 10초 찍으면 충분합니다.
mkdir -p steps/clips     # 파일 이름은 demo.mp4 로 저장
```

그다음 `steps/config.py` 에서 이 한 줄만 바꿉니다.

```python
SOURCE = "clips/demo.mp4"     # 원래는 "camera"
```

실행:

```bash
cd steps
python3 02_detect.py
```

- 노트북에서 **되는 것**: `00`, `02`, `04`, `06`
- 노트북에서 **안 되는 것**: `01`, `03` — 이 둘은 파이 전용 카메라 라이브러리(`picamera2`)를 직접 부릅니다. 노트북에선 `ModuleNotFoundError: No module named 'picamera2'` 가 나는 게 정상입니다.

---

## 안 될 때

**에러 메시지를 지우지 말고 그대로 읽으세요.** 이 실습에서 제일 오래 써먹는 기술입니다.
에러가 나면 원래 내용이 먼저 나오고, 그 아래에 `확인해 볼 명령:` 이 붙습니다. 그 명령을 그대로 쳐보면 됩니다.

증상 → 원인 → 조치 표: **[docs/TROUBLESHOOT.md](docs/TROUBLESHOOT.md)**

`05` 에서 막혔을 때는 **수업 시간에 종이로 힌트를 한 장씩 나눠 줍니다.** 레포에는 없습니다.
그래도 안 풀리면 손을 드세요 — 그 자리가 강사가 붙으라고 만들어 둔 자리입니다.

---

## 환경을 처음부터 다시 만들기

SD 카드 이미지를 다시 굽거나, 몇 달 뒤 부품 값이 달라졌을 때 쓰는 절차서입니다.
**재사용되는 진짜 자산은 SD 이미지가 아니라 이 절차서입니다.**

→ **[setup/SETUP.md](setup/SETUP.md)**

---

## 폴더 구조

```
pi-yolo-lab/
├─ steps/                  ← 이 폴더 안이 파이의 ~/lab/ 과 1:1로 똑같습니다
│  ├─ 00_hello.py … 06_playground.py
│  ├─ config.py            숫자 바꾸는 곳 (여기만 고침)
│  ├─ lab.py               번호 파일들이 같이 쓰는 도구
│  ├─ models/yolov8n.pt    모델 파일 (레포엔 없음, 직접 받아 넣기)
│  └─ out/                 만든 사진이 쌓이는 곳
├─ setup/                  SETUP.md 환경 재현 절차 · verify.sh 점검 · requirements
├─ docs/                   HANDOUT.md 유인물 · TROUBLESHOOT.md 고장 표
│                          COCO80.md 인식 가능한 80가지 · NEXT.md 다음 단계
│                          RESTORE.md 원복 · (그 밖에 강사용 문서 몇 개)
└─ assets/demo.gif         ⏳ 데모 GIF
```

`steps/` 의 내용물이 파이의 `~/lab/` 과 같기 때문에 `config.py` 가 레포 맨 위가 아니라 `steps/` 안에 있습니다 — 학생은 `~/lab` 에서 `python3 02_detect.py` 를 치고, 그때 `import config` 가 성공하려면 `config.py` 가 스크립트와 같은 폴더에 있어야 하기 때문입니다.

⏳ 표시는 아직 만들어지지 않은 것입니다. `05_trigger.py` 는 여러분이 직접 채우는 유일한 파일이고,
힌트와 데모 GIF 는 그 파일이 확정된 뒤에 만들어집니다.

---

## 다음에 뭘 해볼까

`TARGET` 을 다른 물건으로 바꾸는 것부터, 반응을 LED 말고 다른 걸로 바꾸는 것까지.
집에서 혼자 다시 켰을 때 열어 볼 문서입니다. 프로젝트 3개와 FAQ, 그리고 **파이가 없어도 되는 방법**이 들어 있습니다.

→ **[docs/NEXT.md](docs/NEXT.md)**

---

<details>
<summary><b>아직 확정 안 된 것 (강사·리허설용)</b></summary>

아래 4가지는 **실제 보드 없이는 알 수 없습니다.** 리허설 때 이 명령으로 확정하고 값을 `config.py` 에 적습니다.
문서에 미리 적어두면 수업 당일 교실에서 틀린 게 드러납니다.

| 모르는 것 | 확정하는 명령 |
|---|---|
| LED 경로 (`config.py` 의 `LED_PATH`) | `ls /sys/class/leds/` — 목록의 `default-on`, `mmc0` 은 진짜 LED 가 아닙니다 |
| LED 극성 (1이 켜짐인지 꺼짐인지) | `echo 1 \| sudo tee /sys/class/leds/ACT/brightness` 하고 **보드를 눈으로 볼 것**, 그다음 `0` 으로 반복 |
| 03 화면이 VNC 로 넘어오는지 | VNC 화면 안의 터미널에서 `python3 03_stream.py` (SSH 로는 안 됩니다) |
| `IMGSZ` 를 640 으로 둘지 320 으로 낮출지 | `python3 06_playground.py` 를 두 값으로 각각 돌려 `검출에 걸린 시간` 을 비교 |

카메라 자체가 안 잡히면: `rpicam-hello --list-cameras`
(`libcamera-hello` 가 아닙니다. 요즘 이미지엔 그 이름이 없습니다.)

</details>
