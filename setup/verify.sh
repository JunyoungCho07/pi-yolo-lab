#!/bin/sh
# verify.sh — 세팅 당일 10대를 5분 안에 훑어 고장난 대수를 특정하는 도구.
#
# 사용법:
#   sh verify.sh              # ~/lab 을 자동으로 찾음
#   LAB_DIR=~/lab sh verify.sh
#
# 출력 규칙: 점검 1개당 한 줄, 줄 끝은 OK 또는 FAIL.
#            전부 통과하면 그 외에는 아무것도 찍지 않는다 (10대를 눈으로 훑기 위함).
#            FAIL 인 줄 아래에만 확인용 명령 한 줄이 붙는다.
#            예외는 딱 하나 — 15번은 "미작성" 이 될 수 있다. 이유는 15번 주석에.
# 종료 코드: 실패한 점검 개수. 전부 통과하면 0. "미작성" 은 세지 않는다.
#
# 이 파일의 유일한 실패 조건: 강사가 FAIL 을 무시하기 시작하는 것.
# 그러므로 "고쳐도 달라지는 게 없는 검사" 는 이 파일에 있어서는 안 된다.
# 검사를 추가할 때는 "이게 FAIL 이면 수업에서 무엇이 깨지는가" 에 한 줄로 답할 수 있어야 한다.
#
# ⚠️ sudo 로 실행하지 말 것. 12번(LED 쓰기 권한)이 항상 통과해버려 의미가 사라진다.

set -u

# ── 라벨 정렬에 대한 유지보수 메모 ────────────────────────────────────────
# 라벨 뒤의 점(.)은 손으로 맞춘 것이다. printf 의 %-Ns 는 바이트 수로 채우는데
# 한글은 1자가 3바이트·2칸이라 세로줄이 어긋난다. 라벨 문구를 고치면
# 점 개수도 같이 고쳐야 한다 (라벨+점 = 34칸 기준).
# ────────────────────────────────────────────────────────────────────────

FAILS=0

ok()  { printf '%s OK\n' "$1"; }
bad() { printf '%s FAIL\n' "$1"; printf '     -> %s\n' "$2"; FAILS=$((FAILS + 1)); }

# 세 번째 상태. "이 카드가 고장났다" 가 아니라 "아직 아무도 안 만들었다" 를 뜻한다.
# 실패 개수에 넣지 않는다 — 카드를 교체해도 사라지지 않는 것을 카드 탓으로 세면
# 결국 강사가 FAIL 줄 전체를 안 믿게 된다.
pend() { printf '%s 미작성\n' "$1"; printf '     -> %s\n' "$2"; }

# ultralytics 는 import 시점에 DNS 를 조회한다. 교실 네트워크에서는 이 한 번이
# 수십 초 멈춤이 될 수 있어 아래 두 줄을 먼저 깐다. config.py 와 같은 값이다.
# 값은 반드시 문자열 "True". "1" 은 구버전 ultralytics 에서 조용히 무시된다.
YOLO_OFFLINE=True
YOLO_AUTOINSTALL=0
LIBCAMERA_LOG_LEVELS='*:ERROR'
export YOLO_OFFLINE YOLO_AUTOINSTALL LIBCAMERA_LOG_LEVELS

PY=python3

# ── config.py 위치 찾기 ─────────────────────────────────────────────────
# 모델 경로와 LED 경로는 config.py 에서 읽는다. 여기에 다시 적지 않는다.
# 불확실한 값이 한 곳에만 있다는 것이 config.py 의 존재 이유다.
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_STEPS=$SCRIPT_DIR/../steps
if [ -n "${LAB_DIR-}" ] && [ -f "$LAB_DIR/config.py" ]; then
    LAB=$LAB_DIR
elif [ -f "$HOME/lab/config.py" ]; then
    LAB=$HOME/lab
elif [ -f "$REPO_STEPS/config.py" ]; then
    LAB=$REPO_STEPS
else
    printf 'config.py 를 찾지 못했습니다. LAB_DIR=<경로> sh verify.sh 로 다시 실행하세요.\n' >&2
    exit 2
fi

# 경로를 한 번 정규화한다. lab.py 의 BASE 는 Path(__file__).resolve().parent 이므로
# 여기서도 같은 모양으로 만들어야 아래 메시지에 찍히는 경로가 학생 화면의 경로와 같아진다.
LAB=$(CDPATH= cd -- "$LAB" && pwd) || exit 2

# 지금 보고 있는 것이 "카드" 인가 "레포의 원본" 인가.
# 14번에서 갈린다: config.py.orig 는 이미지 빌드(SETUP.md 7장)가 만드는 파일이라
# 레포에는 없는 것이 정상이다. 구분하지 않으면 레포에서 돌릴 때마다 영원한 FAIL 이 하나 생긴다.
LAB_IS_REPO=0
if [ -d "$REPO_STEPS" ] && [ "$LAB" = "$(CDPATH= cd -- "$REPO_STEPS" && pwd)" ]; then
    LAB_IS_REPO=1
fi

# config.py 는 os 만 import 하므로 여기서 불러도 부작용이 없다.
CFG=$("$PY" - "$LAB" 2>/dev/null <<'PYEOF'
import sys
sys.path.insert(0, sys.argv[1])
import config
print(getattr(config, "MODEL", ""))
print(getattr(config, "LED_PATH", ""))
print(getattr(config, "SOURCE", ""))
PYEOF
)
MODEL_REL=$(printf '%s\n' "$CFG" | sed -n 1p)
LED_PATH=$(printf '%s\n' "$CFG" | sed -n 2p)
SOURCE_CFG=$(printf '%s\n' "$CFG" | sed -n 3p)

# config.MODEL 은 스크립트가 있는 폴더 기준 상대경로다 (02_detect.py 의 lab.BASE / config.MODEL).
case ${MODEL_REL:-} in
    /*) MODEL_ABS=$MODEL_REL ;;
    '') MODEL_ABS='' ;;
    *)  MODEL_ABS=$LAB/$MODEL_REL ;;
esac

# config.SOURCE 도 같은 규칙이다 (lab.py 의 _Video: 절대경로가 아니면 BASE 기준).
case ${SOURCE_CFG:-} in
    camera) SOURCE_ABS='' ;;
    /*)     SOURCE_ABS=$SOURCE_CFG ;;
    '')     SOURCE_ABS='' ;;
    *)      SOURCE_ABS=$LAB/$SOURCE_CFG ;;
esac

# ── 01 파이썬 버전 ───────────────────────────────────────────────────────
# Bookworm = 3.11. 3.13 이 나오면 Trixie 이미지를 구운 것이고, numpy·torch 핀이
# 전부 무효가 된다. 이 한 줄이 그 사고를 당일 아침에 잡아준다.
L='01 파이썬 3.11 ...................'
if "$PY" -c 'import sys; raise SystemExit(0 if sys.version_info[:2] == (3, 11) else 1)' 2>/dev/null; then
    ok "$L"
else
    bad "$L" 'python3 -V   (Bookworm 이미지가 맞는지 확인)'
fi

# ── 02~06 모듈 import (하나씩 따로) ─────────────────────────────────────
# 한 줄로 묶지 않는 이유: 묶으면 어느 것이 깨졌는지 알 수 없다.
# 실패 시 안내는 "고치는 법"이 아니라 "에러를 보는 명령"이다. 에러 원문이 진단이다.
L='02 picamera2 임포트 ..............'
if "$PY" -c 'import picamera2' >/dev/null 2>&1; then
    ok "$L"
else
    bad "$L" 'python3 -c "import picamera2"'
fi

L='03 cv2 임포트 ....................'
if "$PY" -c 'import cv2' >/dev/null 2>&1; then
    ok "$L"
else
    bad "$L" 'python3 -c "import cv2"'
fi

L='04 numpy 임포트 ..................'
if "$PY" -c 'import numpy' >/dev/null 2>&1; then
    ok "$L"
else
    bad "$L" 'python3 -c "import numpy"'
fi

L='05 ultralytics 임포트 ............'
if "$PY" -c 'import ultralytics' >/dev/null 2>&1; then
    ok "$L"
else
    bad "$L" 'python3 -c "import ultralytics"'
fi

# torch 는 실패해도 파이썬 traceback 이 안 나올 수 있다.
# ARMv8.0 코어(Pi 4 Cortex-A72, Zero 2W Cortex-A53)에서 특정 torch 빌드는
# import 도중 SIGILL 로 죽고 "Illegal instruction" 한 줄만 남긴다.
# 그 경우도 여기서는 그냥 FAIL 로 잡힌다. 원인은 아래 명령을 직접 쳐서 확인한다.
L='06 torch 임포트 ..................'
if "$PY" -c 'import torch' >/dev/null 2>&1; then
    ok "$L"
else
    bad "$L" 'python3 -c "import torch"   (Illegal instruction 이면 torch 버전 문제)'
fi

# ── 07 numpy 1.x 핀 ─────────────────────────────────────────────────────
# apt 로 깔린 python3-simplejpeg(picamera2 의 의존)가 numpy 1.x C ABI 로
# 빌드되어 있다. numpy 2 가 올라오면 사진 저장 경로에서 조용히 깨진다.
L='07 numpy 1.x 핀 ..................'
if "$PY" -c 'import numpy, sys; sys.exit(0 if numpy.__version__.split(".")[0] == "1" else 1)' 2>/dev/null; then
    ok "$L"
else
    bad "$L" 'python3 -c "import numpy;print(numpy.__version__,numpy.__file__)"'
fi

# ── 08 cv2 가 headless 단독인지 ─────────────────────────────────────────
# pip install ultralytics 는 opencv-python(풀 빌드)을 의존성으로 끌고 온다.
# 그러면 headless 위에 풀 빌드가 덮여 두 배포판이 같은 cv2/ 폴더를 공유한다.
# hasattr(cv2,"imshow") 로 판정하지 않는 이유: headless 빌드도 imshow 심볼을
# 노출하고 호출할 때만 실패하는 경우가 있어 판정 근거로 약하다.
# 설치된 배포판 목록이 사실이다. opencv-python-headless 하나만 있어야 한다.
L='08 cv2 headless 단독 .............'
if "$PY" - >/dev/null 2>&1 <<'PYEOF'
import importlib.metadata as md
import sys
names = sorted({(d.metadata["Name"] or "").lower() for d in md.distributions()
                if (d.metadata["Name"] or "").lower().startswith("opencv")})
sys.exit(0 if names == ["opencv-python-headless"] else 1)
PYEOF
then
    ok "$L"
else
    bad "$L" 'pip3 list | grep -i opencv   (딱 한 줄이어야 함)'
fi

# ── 09 카메라 인식 ───────────────────────────────────────────────────────
# 파이썬이 아니라 rpicam-hello 로 본다. 이 명령은 C 로 만들어져 있어
# 파이썬 환경이 완전히 망가져도 동작한다 → "카메라 하드웨어" 와 "패키지" 를 분리한다.
# libcamera-hello 는 쓰지 않는다. 최신 Bookworm(rpicam-apps 1.9.0)에서 심볼릭 링크가
# 삭제되어 command not found 가 난다. rpicam-hello 는 구·신 이미지 모두에 있다.
#
# ⚠️ 하드웨어 없이 확정 못 한 부분: 카메라가 없을 때 rpicam-hello 의 종료 코드가
#    0 인지 아닌지 확인하지 못했다. 그래서 종료 코드가 아니라 "0 :" 로 시작하는
#    카메라 목록 줄이 있는지로 판정한다. 리허설 때 아래 두 가지를 실제로 돌려
#    출력 모양을 눈으로 확인하고, 다르면 이 grep 패턴을 고칠 것:
#      rpicam-hello --list-cameras            # 카메라 연결 상태
#      (리본 케이블을 뽑고) rpicam-hello --list-cameras
L='09 카메라 인식 ...................'
if ! command -v rpicam-hello >/dev/null 2>&1; then
    bad "$L" 'command -v rpicam-hello   (rpicam-apps 설치 확인)'
elif rpicam-hello --list-cameras 2>&1 | grep -Eq '^[0-9]+[[:space:]]*:'; then
    ok "$L"
else
    bad "$L" 'rpicam-hello --list-cameras   (리본 케이블 방향 확인)'
fi

# ── 10 모델 파일 ─────────────────────────────────────────────────────────
# 경로는 config.MODEL 에서 읽는다. yolov8n.pt 는 약 6 MB.
# 크기까지 보는 이유: 다운로드가 실패하면 HTML 오류 페이지가 몇 KB 짜리
# yolov8n.pt 로 저장되는 일이 흔하고, 그건 존재 검사만으로는 통과해버린다.
# 이 검사가 잡는 대표적 실수: `cp steps/* ~/lab/` 만 해서 models/ 가 안 따라간 경우.
L='10 모델 파일 .....................'
if [ -z "$MODEL_ABS" ]; then
    bad "$L" 'config.py 의 MODEL 을 읽지 못했습니다'
elif [ ! -f "$MODEL_ABS" ]; then
    bad "$L" "ls -l $MODEL_ABS"
else
    SZ=$(wc -c < "$MODEL_ABS" 2>/dev/null | tr -d ' ')
    case ${SZ:-x} in ''|*[!0-9]*) SZ=0 ;; esac
    if [ "$SZ" -ge 5000000 ] && [ "$SZ" -le 12000000 ]; then
        ok "$L"
    else
        bad "$L" "ls -lh $MODEL_ABS   (약 6MB 여야 함)"
    fi
fi

# ── 11 폰트 자동받기 차단 ────────────────────────────────────────────────
# ⚠️ 이 검사는 방향이 뒤집혀 있다. Arial*.ttf 가 "있으면" FAIL 이다. 실수가 아니다.
#
# ultralytics 의 result.plot() 은 Annotator 를 쓰고, 그 안에서
#   self.pil = pil or non_ascii or input_is_pil
# 로 그리는 경로가 갈린다. COCO 80개 이름은 전부 ASCII("cell phone" 등)라서
# non_ascii 가 거짓이고, 그러면 cv2 경로로 그린다.
# **cv2 경로에서는 check_font() 가 아예 호출되지 않는다. 즉 폰트를 받을 일이 없다.**
# (근거와 원문 인용은 SETUP.md 6장 §6.4)
#
# 그러므로 이 카드에 Arial*.ttf 가 존재한다면, 그건 준비가 잘 됐다는 뜻이 아니라
# **어딘가에서 한글 라벨 경로(non_ascii)가 켜졌다는 증거**다. 대표적으로 누가
# model.names 를 한글로 바꾼 경우다. 그 상태의 결말은 에러가 아니라
# "라벨이 전부 네모(□□□)로 나오는데 traceback 은 없는" 출력이다 — C1/C2 계약이
# 막으려는 실패의 정확한 표본이라 조용히 지나가면 안 된다.
#
# 예전 버전은 이 파일이 "없으면" FAIL 이었다. 그러면 SETUP.md 대로 만든 카드가
# 전부 이 줄에서 FAIL 이 뜨고, 강사는 하필 출력을 믿어야 하는 그 아침에
# "FAIL 은 원래 하나쯤 뜨는 것" 을 학습한다. 아무도 안 믿는 검사는 검사가 아니다.
FONT_DIR=${YOLO_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/Ultralytics}
L='11 폰트 자동받기 차단 ............'
if [ -n "$(ls "$FONT_DIR"/Arial*.ttf 2>/dev/null)" ]; then
    bad "$L" "ls -l $FONT_DIR   (Arial*.ttf 는 없는 것이 정상. grep -n 'names\[' $LAB/*.py)"
else
    ok "$L"
fi

# ── 12 LED 쓰기 권한 ─────────────────────────────────────────────────────
# 이 줄이 이 스크립트의 존재 이유에 가장 가깝다.
# LED 노드는 root:root 0644 로 만들어지고 udev 규칙이 없으면 일반 사용자가 못 쓴다.
# 그 실패는 다른 곳에서 절대 안 드러나고 하필 클라이맥스(05번)에서만 터진다.
#
# root 로 돌리면 [ -w ] 는 무엇이든 참이라 이 검사가 무의미해진다 → 먼저 막는다.
# 경로는 config.LED_PATH 에서 읽는다. 모델·OS 버전에 따라 ACT / led0 / led-act 로
# 달라지는 값이라 여기에 다시 적지 않는다.
#
# ⚠️ 여기서 확인하지 못하는 것: 점등 극성. Pi 5 는 1 이 소등, 0 이 점등일 수 있다.
#    이건 파일 권한으로 알 수 없고 보드를 눈으로 봐야 한다. 리허설 때:
#      echo 1 | sudo tee <LED_PATH>   # 보드를 본다
#      echo 0 | sudo tee <LED_PATH>   # 다시 본다
#    결과를 config.py 에 적어 확정한다.
#    (/sys/class/leds 의 default-on, mmc0 은 진짜 LED 가 아니라 내부용 이름이다)
L='12 LED 쓰기 권한 .................'
if [ "$(id -u)" = 0 ]; then
    bad "$L" 'sudo 없이 다시 실행 (root 는 항상 쓰기 가능해서 검사가 무의미)'
elif [ -z "$LED_PATH" ]; then
    bad "$L" 'config.py 의 LED_PATH 를 읽지 못했습니다'
elif [ ! -e "$LED_PATH" ]; then
    bad "$L" "ls /sys/class/leds/   (LED_PATH 이름이 맞는지)"
elif [ ! -w "$LED_PATH" ]; then
    bad "$L" "ls -l $LED_PATH   (udev 규칙 적용 확인)"
else
    ok "$L"
fi

# ── 13 디스크 여유 ───────────────────────────────────────────────────────
# 04_trigger_naive.py 는 의도적으로 수백~수천 장을 저장한다. 카드가 차면
# 학생 화면에는 정체불명의 에러만 뜬다. 2 GB 를 하한으로 본다.
L='13 디스크 여유 ...................'
FREE_KB=$(df -Pk "$HOME" 2>/dev/null | awk 'NR==2 {print $4}')
case ${FREE_KB:-x} in ''|*[!0-9]*) FREE_KB=0 ;; esac
if [ "$FREE_KB" -ge 2097152 ]; then
    ok "$L"
else
    bad "$L" 'df -h ~   (2GB 이상 필요)'
fi

# ── 14 ~/lab 구성 ────────────────────────────────────────────────────────
# 05_trigger_edge.py 는 이 목록에 일부러 없다. 사람이 직접 쓰는 유일한 빈칸 파일이라
# 여기에 넣으면 아직 안 쓴 동안 열 장이 전부 FAIL 이 된다. 대신 15번에서 따로 본다.
# 목록에 추가해서 "고치지" 말 것.
#
# config.py.orig 는 SETUP.md 7장이 만드는 원본 사본이다. 왜 구성 검사에 들어가는가:
# M6(파괴 실습)은 학생에게 config.py 를 고치게 만드는 것이 목적이므로,
# 그 파일이 깨지는 것은 이 수업에서 학생이 일으키는 가장 확률 높은 고장이다.
# 사본이 있으면 복구가 `cp config.py.orig config.py` 한 줄이고(TROUBLESHOOT #7),
# 없으면 복구가 "GitHub 에서 다시 받기" 가 된다 — 랜선이 뽑힌 교실에서는 그게 불가능하다.
# 레포의 steps/ 를 직접 검사할 때는 빼고 본다. 레포는 원본이지 카드가 아니다.
L='14 ~/lab 구성 ....................'
MISSING=''
for f in 00_hello.py 01_camera.py 02_detect.py 03_stream.py 04_trigger_naive.py 06_playground.py config.py lab.py; do
    [ -f "$LAB/$f" ] || MISSING="$MISSING $f"
done
[ -d "$LAB/out" ] || MISSING="$MISSING out/"
if [ "$LAB_IS_REPO" = 0 ] && [ ! -f "$LAB/config.py.orig" ]; then
    MISSING="$MISSING config.py.orig"
fi
if [ -z "$MISSING" ]; then
    ok "$L"
else
    bad "$L" "ls -a $LAB   (없음:$MISSING )"
fi

# ── 15 05번 빈칸 파일 ────────────────────────────────────────────────────
# 14번이 일부러 빼놓은 파일을 여기서 따로 본다. 빼놓은 이유는 14번 주석에 있고,
# 그래도 봐야 하는 이유는 이것이다: 이 파일이 없는 카드는 하루의 클라이맥스에서
# 죽는데, 그 사실이 드러나는 시점이 하필 그 순간이다. 아침에 알면 2분이고
# 그때 알면 20분이다.
#
# 두 상태를 반드시 구별해서 보고한다. 원인도 조치도 다르기 때문이다.
#   · 레포에도 없다            → 아직 아무도 안 썼다. 카드는 멀쩡하다  → 미작성 (안 셈)
#   · 레포엔 있는데 카드에 없다 → 이 카드에 복사가 빠졌다              → FAIL
# 판정 기준을 레포로 두는 이유: 레포가 원본이고 ~/lab 은 그 사본이라, 원본에 없는 것을
# 사본에서 찾는 것은 카드에 대한 질문이 아니다.
# 그래서 오늘 이 줄은 "아직 안 썼음" 으로 읽히고, 수업 당일 같은 줄이 FAIL 로 바뀌면
# 그건 "이 카드가 덜 만들어졌다" 로 읽힌다. 같은 검사, 다른 문장.
CLIMAX=05_trigger_edge.py
L='15 05번 빈칸 파일 ................'
if [ -f "$LAB/$CLIMAX" ]; then
    ok "$L"
elif [ ! -d "$REPO_STEPS" ]; then
    pend "$L" "레포 steps/ 가 옆에 없어 판정 불가. 이 카드에 없다는 것만 확실하다."
elif [ -f "$REPO_STEPS/$CLIMAX" ]; then
    bad "$L" "ls -a $LAB   (레포엔 있는데 이 카드에 없다 = SETUP.md 7장 복사 누락)"
else
    pend "$L" "아직 레포에도 없다 = 사람이 쓸 차례. 카드 문제가 아니다."
fi

# ── 16 SOURCE 설정 ───────────────────────────────────────────────────────
# lab.open_source() 는 config.SOURCE 가 **정확히** "camera" 일 때만 카메라를 열고,
# 그 밖의 모든 값을 영상 파일 경로로 취급한다. 문자열 완전 일치 비교다.
# 그래서 "Camera" 나 뒤에 공백이 붙은 "camera " 같은 오타는 에러 없이 영상 파일
# 경로로 새고, 그 사실은 수업 중 FileNotFoundError 로 처음 드러난다.
#
# 그리고 영상 파일로 설정된 카드(B3: 카메라가 팀 수보다 적을 때)는 지금까지의
# 어떤 검사도 통과 여부를 묻지 않았다. 09번 카메라 검사는 그 카드에서 의미가 없고,
# 클립이 아예 없어도 01~14 가 전부 OK 로 나온다. 그리고 학생 앞에서 죽는다.
#
# 파일이 있다는 것만으로는 아무것도 증명되지 않는다. 코덱이 없으면 VideoCapture 는
# 열리기만 하고 프레임을 한 장도 안 준다. 그래서 isOpened() 에 더해 실제로 한 장
# read() 까지 해본다. 경로 해석은 lab.py 의 _Video 와 같다(절대경로가 아니면 lab 폴더 기준).
L='16 SOURCE 설정 ...................'
if [ -z "$SOURCE_CFG" ]; then
    bad "$L" "grep -n '^SOURCE' $LAB/config.py   (config.py 에서 SOURCE 를 읽지 못했다)"
elif [ "$SOURCE_CFG" = camera ]; then
    ok "$L"
elif [ ! -f "$SOURCE_ABS" ]; then
    bad "$L" "ls -l $SOURCE_ABS   (SOURCE 가 camera 가 아니면 이 파일이 있어야 한다)"
elif "$PY" - "$LAB" >/dev/null 2>&1 <<'PYEOF'
import sys
from pathlib import Path

sys.path.insert(0, sys.argv[1])
import config
import cv2

p = Path(config.SOURCE)
if not p.is_absolute():
    p = Path(sys.argv[1]).resolve() / p
cap = cv2.VideoCapture(str(p))
try:
    if not cap.isOpened():
        sys.exit(1)
    ok, frame = cap.read()
    sys.exit(0 if ok and frame is not None else 1)
finally:
    cap.release()
PYEOF
then
    ok "$L"
else
    bad "$L" "python3 -c \"import cv2; c=cv2.VideoCapture('$SOURCE_ABS'); print(c.isOpened(), c.read()[0])\"   (둘 다 True 여야 한다)"
fi

exit "$FAILS"

# ─────────────────────────────────────────────────────────────────────────
# 운영 규칙 — 이 파일은 강사 세팅 전용이다. 학생에게 주지 않는다.
#
# 학생의 진단은 01_camera.py(카메라만) 와 02_detect.py(모델만) 가 나뉘어 있는
# 구조로 이루어진다. 어느 쪽이 실패하는지 보고 스스로 원인을 좁히는 것,
# 그 좁히는 행위 자체가 오늘 배우는 것이다.
# 답을 한 번에 찍어주는 스크립트를 쥐여주면 그 배움만 정확히 사라진다.
# 하루 뒤 집에서 혼자 다시 켰을 때 학생 손에 남아야 하는 것은 이 스크립트가 아니라
# "에러를 읽고 원인을 좁히는 순서" 다.
#
# 이 파일이 쓰이는 자리는 딱 두 번:
#   1) SD 카드 10장을 구운 뒤 (고장난 카드 교체)
#   2) 수업 당일 아침 전원·카메라를 다 꽂은 뒤 (재확인)
# 수업이 시작되면 이 파일은 덮는다.
# ─────────────────────────────────────────────────────────────────────────
