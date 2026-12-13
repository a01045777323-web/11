# AI 코드 학습 데이터

학습 데이터와 원클릭 적용 스크립트가 들어 있습니다.

## 가장 쉬운 사용법

1. 저장소를 내려받습니다.
2. 저장소 폴더의 `apply_training_pack.bat`를 실행합니다.
3. 프로젝트 폴더를 자동으로 찾지 못하면 폴더 선택창이 열립니다.
4. JSONL 검증, 기존 파일 백업, 새 데이터 복사를 자동으로 완료합니다.

보통은 사용자 지정 항목을 입력할 필요가 없습니다.

## 포함된 파일

- `apply_training_pack.bat`: 원클릭 Windows 실행 파일
- `apply_training.py`: 자동 탐색·검증·백업·복사 도구
- `data/train/code.jsonl`: 코드 작성·검토 학습 예제 187건

## 프로젝트 폴더 지정

자동 탐색이 실패하면 폴더 선택창에서 `train_qlora.py`가 있는 폴더를 선택합니다.

명령줄로 바로 지정할 수도 있습니다.

```bat
py -3 apply_training.py --project "C:\프로젝트 경로"
```

## 재학습

스크립트가 적용을 마치면 다음 명령을 출력합니다.

```text
python train_qlora.py code unsloth/Qwen2.5-Coder-14B-Instruct-bnb-4bit
```

실행 전 AI 앱과 Ollama를 종료하세요. 새 모델은 기존 모델과 고정 시험 세트로 비교한 뒤 적용합니다.
