# 이 프로그램이 아는 물건 — 전부 80가지

```
팀 이름 __________________   보드 번호 __________
```

> **STEP 08 의 관찰 기록란을 다 채우기 전에는 이 종이를 보지 마세요.**
> 이 종이는 엎어 놓은 채로 두었다가, 칸을 다 쓴 뒤에 뒤집는 종이입니다.
> 먼저 보고 나서 쓰면, 오늘 제일 중요한 순간이 그냥 사라집니다.

---

여기 적힌 이름은 **`config.py` 의 `TARGET` 에 넣을 수 있는 이름 전부**입니다.
이 80개 안에 없는 이름을 넣으면, 그 물건은 **영원히 「아니오」** 입니다.
`CONF` 를 아무리 낮춰도, 카메라에 아무리 가까이 대도 바뀌지 않습니다.

**넣을 때는 왼쪽의 영어 이름을 그대로 씁니다.** 전부 소문자, 띄어쓰기도 한 칸 그대로입니다.

```python
TARGET = "cell phone"      ← 맞음
TARGET = "Cell Phone"      ← 틀림 (대문자)
TARGET = "cellphone"       ← 틀림 (띄어쓰기 없음)
TARGET = "휴대폰"           ← 틀림 (한글 이름은 없습니다)
```

---

| 1 ~ 20 | 21 ~ 40 | 41 ~ 60 | 61 ~ 80 |
|---|---|---|---|
| **person** 사람 | **elephant** 코끼리 | **wine glass** 와인잔 | **dining table** 식탁 |
| **bicycle** 자전거 | **bear** 곰 | **cup** 컵 | **toilet** 변기 |
| **car** 자동차 | **zebra** 얼룩말 | **fork** 포크 | **tv** 텔레비전 |
| **motorcycle** 오토바이 | **giraffe** 기린 | **knife** 칼 | **laptop** 노트북 |
| **airplane** 비행기 | **backpack** 배낭 | **spoon** 숟가락 | **mouse** 마우스(컴퓨터) |
| **bus** 버스 | **umbrella** 우산 | **bowl** 그릇 | **remote** 리모컨 |
| **train** 기차 | **handbag** 손가방 | **banana** 바나나 | **keyboard** 키보드 |
| **truck** 트럭 | **tie** 넥타이 | **apple** 사과 | **cell phone** 휴대폰 |
| **boat** 배 | **suitcase** 여행가방 | **sandwich** 샌드위치 | **microwave** 전자레인지 |
| **traffic light** 신호등 | **frisbee** 원반 | **orange** 오렌지 | **oven** 오븐 |
| **fire hydrant** 소화전 | **skis** 스키 | **broccoli** 브로콜리 | **toaster** 토스터 |
| **stop sign** 정지 표지판 | **snowboard** 스노보드 | **carrot** 당근 | **sink** 싱크대 |
| **parking meter** 주차 요금기 | **sports ball** 공 | **hot dog** 핫도그 | **refrigerator** 냉장고 |
| **bench** 벤치 | **kite** 연 | **pizza** 피자 | **book** 책 |
| **bird** 새 | **baseball bat** 야구 배트 | **donut** 도넛 | **clock** 시계 |
| **cat** 고양이 | **baseball glove** 야구 글러브 | **cake** 케이크 | **vase** 꽃병 |
| **dog** 개 | **skateboard** 스케이트보드 | **chair** 의자 | **scissors** 가위 |
| **horse** 말 | **surfboard** 서프보드 | **couch** 소파 | **teddy bear** 곰인형 |
| **sheep** 양 | **tennis racket** 테니스 라켓 | **potted plant** 화분 | **hair drier** 헤어드라이어 |
| **cow** 소 | **bottle** 병 | **bed** 침대 | **toothbrush** 칫솔 |

**여기까지가 전부입니다. 81번째는 없습니다.**

---

## 교실에서 바로 해볼 수 있는 것 (표에 있는 것들)

지금 책상 위에 있는데 목록에 **들어 있는** 것들입니다. `TARGET` 을 바꿔서 바로 확인해 보세요.

```
bottle (물병)    book (책)    cup (컵)    chair (의자)    backpack (가방)
laptop (노트북)   keyboard (키보드)    mouse (마우스)    clock (시계)    scissors (가위)
```

## 교실에 있는데 목록에 **없는** 것들

```
필통      실내화     학생증     이어폰 케이스    지우개     샤프     자
교복      명찰       칠판       사물함           우유갑     텀블러 뚜껑
```

이 물건들은 카메라에 아무리 잘 보여도 이름이 불리지 않습니다.
대신 **목록에 있는 이름 중 하나로 잘못 불릴 수는 있습니다.** (필통 → `book`, 텀블러 → `bottle` 처럼)

```
  왜 이 80개만 알고 있을까? 누가 정했을까?

  _________________________________________________________

  내 필통을 알아보게 하려면 무엇이 더 있어야 할까?

  _________________________________________________________
```

---

## 강사용 메모 (학생 배포본에서는 이 줄 아래를 잘라내도 됩니다)

- 이 80개는 **COCO 데이터셋**의 클래스 목록이고, `yolov8n.pt` 가 학습된 그대로다.
  순서(위 표는 세로로 0~19 / 20~39 / 40~59 / 60~79)는 모델의 클래스 번호 순서와 같다.
- **검증 상태:** `ultralytics` 가 배포하는 `cfg/datasets/coco.yaml` 두 벌(서로 다른 릴리스)을 대조해
  80개 전부 철자·순서까지 일치하는 것을 확인했다.
  **다만 수업에 실제로 쓸 `models/yolov8n.pt` 가 보고하는 이름과는 대조하지 못했다** —
  작업 기계에 `ultralytics` 와 가중치 파일이 없었기 때문이다. 인쇄 전에 보드에서 한 줄로 확인한다:

  ```bash
  python3 -c "import config, lab; from ultralytics import YOLO; \
  n = YOLO(str(lab.BASE/config.MODEL)).names; print(len(n)); print(list(n.values()))"
  ```

  `80` 과 위 표의 세로 순서가 그대로 나와야 한다. (`HANDOUT.md` 부록 A22)
- **배포 방식:** 팀당 1장, **엎어서** 책상에 둔다. STEP 08 의 관찰 기록란을 채우기 **전에** 뒤집으면
  M8 의 개념(학습에 없는 것은 못 본다)이 「관찰」이 아니라 「설명」이 되어 버린다.
- `TARGET` 오타는 `TROUBLESHOOT` **#8** 로 간다. 되돌리기는
  `sed -i 's/^TARGET = .*/TARGET = "cell phone"/' ~/lab/config.py`.
- 한글 이름은 **화면 출력과 이 종이에만** 쓴다. `model.names` 를 한글로 바꾸면 검출 상자 라벨이
  두부(□□□)로 나온다 (`TROUBLESHOOT` **#28**).
