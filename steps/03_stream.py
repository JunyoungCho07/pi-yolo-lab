"""(보너스) 카메라 화면을 실시간으로 띄우고 찾은 물체에 상자를 그립니다.
성공하면 카메라 창이 뜨고 화면과 터미널에 FPS(초당 처리 장수)가 보입니다.

이 파일은 보너스입니다. 보드가 느리거나 창이 안 뜨면 건너뛰어도 됩니다.
뒤에 나오는 04, 05, 06 은 이 파일과 상관없이 그대로 진행됩니다.
카메라가 없는 팀(config.SOURCE 가 영상 파일인 팀)은 이 파일을 건너뜁니다."""

import time

import cv2

import config  # 카메라·YOLO 보다 먼저
import lab
from picamera2 import MappedArray, Picamera2, Preview

print("모델을 불러오는 중입니다. 처음에는 30초쯤 걸립니다. 멈춘 게 아닙니다.", flush=True)

from ultralytics import YOLO

lab.install_excepthook("echo $WAYLAND_DISPLAY $DISPLAY")

model = YOLO(str(lab.BASE / config.MODEL))

picam2 = Picamera2()
picam2.configure(
    picam2.create_preview_configuration(main={"size": config.CAM_SIZE, "format": "RGB888"})
)

found = []  # 화면에 그릴 상자 목록. 아래 반복문이 계속 갈아 끼웁니다.
fps_text = "FPS ..."


def draw(request):
    # 이 함수는 화면에 한 장 나갈 때마다 불립니다. 그리기만 하고 무거운 일은 하지 않습니다.
    with MappedArray(request, "main") as m:
        for x1, y1, x2, y2, label in found:
            cv2.rectangle(m.array, (x1, y1), (x2, y2), (0, 255, 0), 2)
            cv2.putText(m.array, label, (x1, y1 - 6), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 255, 0), 2)
        cv2.putText(m.array, fps_text, (10, 25), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 255, 255), 2)


picam2.pre_callback = draw
picam2.start_preview(Preview.QT)  # VNC 화면으로 넘어오는 방식은 이것뿐입니다
picam2.start()
time.sleep(config.WARMUP_S)

# ⚠️ 멈출 때 주의: 카메라 창이 아니라 "터미널 창"을 먼저 클릭한 다음 Ctrl+C 입니다.
#    카메라 창을 클릭한 상태로 Ctrl+C 를 누르면 아무 일도 일어나지 않고,
#    카메라를 붙잡은 채로 남아서 다음 파일(04)이 카메라를 못 엽니다.
print("멈추려면 터미널 창을 클릭한 다음 Ctrl+C 를 누르세요")
print("(카메라 창을 클릭한 채로 누르면 안 멈춥니다)")
try:
    while True:
        t0 = time.time()
        frame = picam2.capture_array(wait=config.CAPTURE_TIMEOUT_S)
        r = model(frame, imgsz=config.IMGSZ, conf=config.CONF, verbose=False)[0]

        new = []
        for box in r.boxes:
            x1, y1, x2, y2 = [int(v) for v in box.xyxy[0]]
            new.append((x1, y1, x2, y2, f"{r.names[int(box.cls)]} {float(box.conf):.2f}"))
        found = new

        fps_text = f"FPS {1.0 / (time.time() - t0):.1f}"
        print(fps_text)
except KeyboardInterrupt:
    pass
finally:
    # 어떻게 끝나든 카메라를 반드시 놓아줍니다.
    # 여기를 빠뜨리면 04 를 실행할 때 "카메라를 열 수 없습니다" 가 나고,
    # 원인이 이 파일에 있다는 걸 아무도 눈치채지 못합니다.
    picam2.stop()
    picam2.stop_preview()
    picam2.close()

print("멈췄습니다.")
