# models/ — 모델 가중치 파일 두는 곳

이 폴더에는 `yolov8n.pt` (약 6 MB) 가 들어가야 한다. **이 레포에는 커밋하지 않는다.**

## 왜 커밋하지 않나

- 수업 중 QR 코드로 폰에서 레포를 열어보는 학생이 6 MB 바이너리를 받을 이유가 없다.
- git 은 바이너리 변경 이력을 압축하지 못한다. 한 번 커밋하면 영원히 따라다닌다.
- **재현 단위는 파일이 아니라 절차다.** 아래 명령이 남아 있으면 파일은 언제든 다시 만든다.

`.gitignore` 에 `models/*.pt` 가 이미 들어 있다.

## 받는 방법 (인터넷 되는 곳에서 미리)

```bash
curl -L -o models/yolov8n.pt \
  https://github.com/ultralytics/assets/releases/download/v8.4.0/yolov8n.pt
```

- `curl` : 파일을 받는 명령 / `-L` : 리다이렉트 따라가기 / `-o` : 저장할 파일명

> ⚠️ 릴리스 태그(`v8.4.0`)는 `ultralytics` 버전에 따라 달라진다. 위 주소가 404 면
> 아래 방법이 버전에 상관없이 확실하다. ultralytics 가 스스로 받게 하고 결과를 옮긴다.
>
> ```bash
> python3 -c "from ultralytics import YOLO; YOLO('yolov8n.pt')"
> mv yolov8n.pt models/yolov8n.pt
> ```

받은 뒤 크기를 확인한다. 6 MB 근처가 아니면 잘못 받은 것이다 (HTML 오류 페이지일 확률이 높다).

```bash
ls -lh models/yolov8n.pt
```

## SD 이미지에서 놓일 자리 (여기가 중요)

학생 화면의 폴더는 다음 모양이어야 한다.

```
~/lab/
├─ 00_hello.py … 06_playground.py
├─ config.py
├─ lab.py
├─ models/
│  └─ yolov8n.pt      ← 반드시 여기
└─ out/
```

`config.py` 의 `MODEL = "models/yolov8n.pt"` 는 **스크립트가 있는 폴더 기준**으로 풀린다.
즉 실제로 열리는 경로는 `/home/<사용자>/lab/models/yolov8n.pt` 이고,
학생이 어느 폴더에서 `python3` 를 실행하든 같은 파일을 찾는다.

이미지 제작 시 복사는 두 줄이다. **레포에서 `models/` 는 루트에 있고 `steps/` 밖에 있으므로
`cp steps/* ~/lab/` 한 줄만으로는 모델이 따라가지 않는다.**

```bash
cp steps/*.py  ~/lab/
mkdir -p ~/lab/models && cp models/yolov8n.pt ~/lab/models/
```

## 확인 (랜선 뽑고)

```bash
cd ~/lab && python3 02_detect.py
```

인터넷 없이 성공해야 한다. 여기서 다운로드를 시도하면 모델 경로가 틀린 것이다.
당일 20명이 동시에 모델을 받는 상황은 반드시 막아야 한다.
