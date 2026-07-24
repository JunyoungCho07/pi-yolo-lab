"""사진 한 장을 YOLO 에 넣어 무엇이 있는지 찾습니다.
성공하면 찾은 물체 목록이 출력되고 out/detected.jpg 가 생깁니다."""

import config  # YOLO 보다 먼저 불러와야 인터넷 확인을 끄는 설정이 적용됩니다
import lab

print("모델을 불러오는 중입니다. 처음에는 30초쯤 걸립니다. 멈춘 게 아닙니다.", flush=True)

from ultralytics import YOLO

lab.install_excepthook("ls -l " + str(lab.BASE / "models"))

src = lab.open_source()
frame = src.read()
src.close()

model = YOLO(str(lab.BASE / config.MODEL))

# frame 은 B, G, R 순서입니다. YOLO 도 같은 순서를 기대하므로 색 변환을 넣지 마세요.
r = model(frame, imgsz=config.IMGSZ, conf=config.CONF, verbose=False)[0]

print("찾은 물체:")
for box in r.boxes:
    print("  ", r.names[int(box.cls)], round(float(box.conf), 2))
if len(r.boxes) == 0:
    print("   (없음)")

path = lab.save(lab.OUT / "detected.jpg", r.plot())
print("사진을 저장했습니다:", path)
