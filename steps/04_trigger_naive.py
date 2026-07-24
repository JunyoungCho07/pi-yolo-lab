"""찾는 물체가 화면에 보이면 사진을 저장합니다.
성공하면 저장한 장수가 터미널에 계속 올라가고 out 폴더에 사진이 쌓입니다."""

import time

import config  # YOLO 보다 먼저
import lab

print("모델을 불러오는 중입니다. 처음에는 30초쯤 걸립니다. 멈춘 게 아닙니다.", flush=True)

from ultralytics import YOLO

lab.install_excepthook("python3 02_detect.py")

model = YOLO(str(lab.BASE / config.MODEL))
src = lab.open_source()

# 이번 실행을 구분하는 시각(시분초). 사진 이름 앞에 붙어서 지난 실행을 덮어쓰지 않습니다.
RUN = time.strftime("%H%M%S")

count = 0

print("찾는 물체:", config.TARGET)
print("멈추려면 Ctrl+C 를 누르세요")

try:
    while True:
        frame = src.read()
        r = model(frame, imgsz=config.IMGSZ, conf=config.CONF, verbose=False)[0]
        names = [r.names[int(c)] for c in r.boxes.cls]

        if config.TARGET in names:
            count = count + 1
            lab.save(lab.OUT / f"hit_{RUN}_{count:04d}.jpg", r.plot())
            print(f"{config.TARGET} 발견! 지금까지 저장한 사진: {count}장")
        elif names:
            print("보는 중... 지금 보이는 것:", ", ".join(names))
        else:
            print("보는 중... 아무것도 안 보입니다")
except KeyboardInterrupt:
    pass
finally:
    # Ctrl+C 를 두 번 눌러도 아래 안내는 반드시 나오게 합니다.
    try:
        src.close()
    except KeyboardInterrupt:
        pass

    print()
    print(f"총 {count}장을 저장했습니다.")
    print("out 폴더를 직접 열어서 몇 장인지 세어 보세요:")
    print("   cd out")
    print("   ls | wc -l")
    print("다 봤으면 원래 폴더로 돌아옵니다:")
    print("   cd ~/lab")
    print("사진을 다 확인했으면 hit_ 로 시작하는 사진만 지웁니다:")
    print("   rm -f ~/lab/out/hit_*.jpg")
