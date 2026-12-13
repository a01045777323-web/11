# AI 코드 학습 데이터

이 저장소에는 로컬 AI 코드 학습용 JSONL 데이터와 Windows 적용 스크립트를 포함합니다.

## 파일

- `data/train/code.jsonl`: 코드 작성·검토 학습 데이터 187건
- `apply_training_pack.bat`: 기존 학습 파일을 백업하고 새 데이터를 복사하는 Windows 스크립트

## 적용 방법

1. 이 저장소의 파일을 로컬 프로젝트 폴더에 내려받습니다.
2. `apply_training_pack.bat`를 실행합니다.
3. 압축 파일이 아니라 `data/train/code.jsonl`을 사용할 때는 아래 경로에 직접 복사합니다.

```text
프로젝트 폴더\data\train\code.jsonl
```

기존 `code.jsonl`은 스크립트 실행 시 타임스탬프가 포함된 백업 파일로 남깁니다.

## 재학습

AI 앱과 Ollama를 종료한 뒤 프로젝트 폴더에서 다음을 실행할 수 있습니다.

```powershell
python train_qlora.py code unsloth/Qwen2.5-Coder-14B-Instruct-bnb-4bit
```

새 모델은 기존 모델과 동일한 고정 시험 세트로 비교한 뒤 적용하세요.

## 포함되지 않은 정보

이 저장소에는 API 키, 원본 메모리 데이터베이스, 개인 작업 폴더 또는 비밀 설정을 포함하지 않습니다.
