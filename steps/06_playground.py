"""config.py 를 고친 결과를 눈으로 확인하는 파일입니다.
지금 설정으로 한 번 검출하고, 직전 실행과 무엇이 달라졌는지 비교해서 보여줍니다.

config.py 의 IMGSZ, CONF, TARGET 을 바꾸고 이 파일을 다시 실행해 보세요."""

import json
import time

import config  # YOLO 보다 먼저
import lab

print("모델을 불러오는 중입니다. 처음에는 30초쯤 걸립니다. 멈춘 게 아닙니다.", flush=True)

from ultralytics import YOLO

lab.install_excepthook("python3 02_detect.py")

print("지금 설정:")
print("   IMGSZ  =", config.IMGSZ)
print("   CONF   =", config.CONF)
print("   TARGET =", config.TARGET)
print("   SOURCE =", config.SOURCE)

# 사진을 먼저 찍고 모델은 그 다음에 불러옵니다. (02번 파일과 같은 순서 = 셔터가 바로 눌립니다)
print()
if config.SOURCE == "camera":
    print("2~3초 뒤에 사진을 한 장 찍습니다. 확인할 물건을 지금 카메라 앞에 들어 주세요.", flush=True)

src = lab.open_source()
frame = src.read()
src.close()
print("사진을 찍었습니다. 이제 결과를 계산합니다.", flush=True)

model = YOLO(str(lab.BASE / config.MODEL))

t0 = time.time()
r = model(frame, imgsz=config.IMGSZ, conf=config.CONF, verbose=False)[0]
sec = time.time() - t0

names = [r.names[int(c)] for c in r.boxes.cls]

print()
print(f"찾은 물체 {len(names)}개:", ", ".join(names) if names else "(없음)")
print(f"{config.TARGET} 있음?", "예" if config.TARGET in names else "아니오")
print(f"검출에 걸린 시간: {sec:.2f}초")

now = {
    "IMGSZ": config.IMGSZ,
    "CONF": config.CONF,
    "TARGET": config.TARGET,
    "found": len(names),
    "sec": round(sec, 2),
}

state = lab.OUT / ".last_run.json"
print()
if state.exists():
    before = json.loads(state.read_text())
    print("직전 실행과 비교 (왼쪽이 직전, 오른쪽이 지금):")
    changed = 0
    for key in now:
        if before.get(key) != now[key]:
            print(f"   {key}: {before.get(key)} -> {now[key]}")
            changed = changed + 1
    if changed == 0:
        print("   달라진 것이 없습니다")
else:
    print("처음 실행이라 비교할 직전 결과가 없습니다.")
    print("config.py 를 고치고 다시 실행하면 여기에 비교가 나옵니다.")

path = lab.save(lab.OUT / "playground.jpg", r.plot())
print()
print("사진을 저장했습니다:", path)

# 비교 기록은 사진 저장이 성공한 뒤에 씁니다.
# 사진을 못 남긴 실행을 "직전 실행" 으로 기억해 버리면 다음 비교가 어긋납니다.
state.write_text(json.dumps(now, ensure_ascii=False))
