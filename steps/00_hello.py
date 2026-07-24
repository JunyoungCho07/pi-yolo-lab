"""파이썬이 살아 있는지만 확인합니다.
성공하면 파이썬 버전과 OK 가 보입니다."""

import sys
from pathlib import Path

print("파이썬 버전:", sys.version.split()[0])
print("이 파일이 있는 폴더:", Path(__file__).resolve().parent)
print("OK")
