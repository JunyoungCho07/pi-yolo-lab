"""번호 파일들이 함께 쓰는 최소한의 도구. 재미있는 코드는 번호 파일 안에 있습니다."""

import os
import sys
import time
import traceback
from pathlib import Path

import config

# sudo 로 실행하면 여기서 멈춥니다. 아래 코드는 한 줄도 실행되지 않습니다.
#
# 이유: sudo 로 한 번 실행하면 out 폴더 안에 생기는 파일이 전부 root 소유가 되고,
#       그 다음부터는 sudo 없이 실행할 때 사진 저장이 조용히 실패합니다.
#       "권한 없음" 을 보고 sudo 를 붙이는 것은 자연스러운 반응이라서,
#       파일이 하나라도 만들어지기 전에 여기서 막습니다.
if hasattr(os, "geteuid") and os.geteuid() == 0:
    raise PermissionError(
        "sudo 를 붙이지 말고 다시 실행하세요. "
        "sudo 로 실행하면 out 폴더가 root 소유가 되어 이후 실행이 전부 막힙니다. "
        "LED 권한 때문이라면 config.py 의 USE_LED 를 False 로 바꾸세요."
    )

# 이 파일이 있는 폴더. 어느 폴더에서 python3 를 실행하든 값이 같습니다.
BASE = Path(__file__).resolve().parent

# 사진이 저장되는 폴더. 없으면 만듭니다.
OUT = BASE / "out"
OUT.mkdir(exist_ok=True)

# 지금 에러가 나면 보여줄 확인용 명령. 실행 중에 바뀝니다.
_hint = [""]


def install_excepthook(hint_cmd):
    """에러가 났을 때 원래 에러 내용을 그대로 먼저 보여주고, 그 뒤에 확인용 명령을 덧붙입니다."""
    _hint[0] = hint_cmd

    def hook(exc_type, exc, tb):
        traceback.print_exception(exc_type, exc, tb)
        print("=" * 50, file=sys.stderr)
        print("확인해 볼 명령:", file=sys.stderr)
        print("   " + _hint[0], file=sys.stderr)

    sys.excepthook = hook


def save(path, img):
    """사진을 저장합니다. 저장에 실패하면 조용히 넘어가지 않고 에러를 냅니다.

    cv2.imwrite 는 실패해도 에러를 내지 않고 False 만 돌려줍니다.
    그대로 두면 "저장했습니다" 라고 출력해 놓고 파일은 없는 상태가 되는데,
    초보자에게 그것은 찾을 수 없는 고장입니다.
    """
    import cv2

    if not cv2.imwrite(str(path), img):
        raise OSError(f"사진을 저장하지 못했습니다: {path}")
    return path


class _Camera:
    def __init__(self):
        from picamera2 import Picamera2

        self.picam2 = Picamera2()
        # 연속 촬영용 설정.
        # "RGB888" 이라고 적지만 실제 numpy 채널 순서는 B, G, R 입니다. 이름과 반대입니다.
        # OpenCV 와 같은 순서라서 색 변환이 필요 없습니다.
        # 여기를 "BGR888" 로 바꾸면 저장되는 사진이 전부 파랗게 나오고,
        # 검출 성능도 조용히 나빠집니다. 건드리지 마세요.
        self.picam2.configure(
            self.picam2.create_preview_configuration(
                main={"size": config.CAM_SIZE, "format": "RGB888"}
            )
        )
        self.picam2.start()
        time.sleep(config.WARMUP_S)  # 밝기·색 자동 조정 대기

    def read(self):
        # wait : 이 시간 안에 사진이 안 오면 에러를 냅니다. (영원히 멈추는 것보다 낫습니다)
        return self.picam2.capture_array(wait=config.CAPTURE_TIMEOUT_S)

    def close(self):
        self.picam2.stop()


class _Video:
    def __init__(self, path):
        import cv2

        self.cv2 = cv2
        p = Path(path)
        if not p.is_absolute():
            p = BASE / p
        self.cap = cv2.VideoCapture(str(p))
        if not self.cap.isOpened():
            raise FileNotFoundError(f"영상 파일을 열 수 없습니다: {p}")

    def read(self):
        ok, frame = self.cap.read()
        if not ok:
            # 영상이 끝났으면 처음으로 되감아 계속 재생합니다.
            self.cap.set(self.cv2.CAP_PROP_POS_FRAMES, 0)
            ok, frame = self.cap.read()
        if not ok:
            raise RuntimeError("영상에서 프레임을 읽지 못했습니다")
        return frame  # cv2 가 읽어주는 배열은 이미 B, G, R 순서입니다.

    def close(self):
        self.cap.release()


def open_source():
    """사진을 한 장씩 주는 물건을 돌려줍니다. .read() 로 한 장, .close() 로 끝냅니다.

    카메라든 영상 파일이든 결과는 항상 같은 모양입니다: uint8, B G R 순서.

    여는 동안에만 확인용 명령을 카메라(또는 영상 파일)쪽으로 바꿔 둡니다.
    여기서 실패했는데 화면에는 모델을 확인하라고 나오면, 원인을 좁히는 게 아니라 넓히는 것입니다.
    """
    before = _hint[0]
    if config.SOURCE == "camera":
        _hint[0] = "rpicam-hello --list-cameras"
        src = _Camera()
    else:
        _hint[0] = "ls -l " + str((BASE / config.SOURCE).parent)
        src = _Video(config.SOURCE)
    _hint[0] = before  # 열렸으면 원래 명령으로 되돌립니다
    return src
