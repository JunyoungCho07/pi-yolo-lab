"""카메라만 확인합니다. YOLO 는 아직 쓰지 않습니다.
성공하면 out/shot.jpg 사진 한 장이 생기고 그 경로가 출력됩니다."""

import time

import config  # 카메라 라이브러리보다 먼저 불러와야 로그 설정이 적용됩니다
import lab
from picamera2 import Picamera2

lab.install_excepthook("rpicam-hello --list-cameras")

picam2 = Picamera2()

# "RGB888" 이라고 적지만 실제 numpy 채널 순서는 B, G, R 입니다 (OpenCV 와 같은 순서).
picam2.configure(
    picam2.create_still_configuration(main={"size": config.CAM_SIZE, "format": "RGB888"})
)

picam2.start()
time.sleep(config.WARMUP_S)  # 밝기·색 자동 조정 대기
frame = picam2.capture_array(wait=config.CAPTURE_TIMEOUT_S)
picam2.stop()

path = lab.save(lab.OUT / "shot.jpg", frame)

print("사진을 저장했습니다:", path)
print("사진 크기 (세로, 가로, 색):", frame.shape)
