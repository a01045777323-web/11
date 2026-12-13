import argparse
import json
import os
import shutil
import sys
from datetime import datetime
from pathlib import Path


MIN_EXAMPLES = 100


def find_project(explicit: str | None) -> Path | None:
    if explicit:
        project = Path(explicit).expanduser().resolve()
        return project if (project / "train_qlora.py").is_file() else None

    candidates = [
        Path.cwd(),
        Path(__file__).resolve().parent,
        Path(__file__).resolve().parent.parent,
    ]
    checked = set()
    for start in candidates:
        current = start.resolve()
        while True:
            if current in checked:
                break
            checked.add(current)
            if (current / "train_qlora.py").is_file():
                return current
            if current.parent == current:
                break
            current = current.parent
    return None


def choose_project() -> Path:
    if hasattr(sys.stdin, "isatty") and sys.stdin.isatty():
        answer = input("프로젝트 폴더 경로를 입력하세요: ").strip().strip('"')
        if answer:
            project = Path(answer).expanduser().resolve()
            if (project / "train_qlora.py").is_file():
                return project

    try:
        import tkinter as tk
        from tkinter import filedialog

        root = tk.Tk()
        root.withdraw()
        root.attributes("-topmost", True)
        answer = filedialog.askdirectory(title="train_qlora.py가 있는 프로젝트 폴더 선택")
        root.destroy()
        if answer:
            project = Path(answer).resolve()
            if (project / "train_qlora.py").is_file():
                return project
    except Exception:
        pass

    raise RuntimeError("train_qlora.py가 있는 프로젝트 폴더를 찾지 못했습니다.")


def validate(source: Path) -> int:
    if not source.is_file():
        raise RuntimeError(f"학습 데이터가 없습니다: {source}")

    count = 0
    with source.open("r", encoding="utf-8") as stream:
        for line_number, line in enumerate(stream, 1):
            if not line.strip():
                continue
            try:
                row = json.loads(line)
            except json.JSONDecodeError as exc:
                raise RuntimeError(f"JSONL 오류 ({line_number}행): {exc}") from exc

            messages = row.get("messages")
            if not isinstance(messages, list) or len(messages) != 3:
                raise RuntimeError(f"{line_number}행: messages는 system/user/assistant 3개여야 합니다.")
            for message in messages:
                if not isinstance(message, dict) or not str(message.get("role", "")).strip():
                    raise RuntimeError(f"{line_number}행: 메시지 형식이 잘못되었습니다.")
                if not str(message.get("content", "")).strip():
                    raise RuntimeError(f"{line_number}행: 빈 메시지가 있습니다.")
            count += 1

    if count < MIN_EXAMPLES:
        raise RuntimeError(f"학습 예제가 {count}건입니다. 최소 {MIN_EXAMPLES}건이 필요합니다.")
    return count


def apply(source: Path, project: Path) -> tuple[Path, Path | None]:
    target_dir = project / "data" / "train"
    target_dir.mkdir(parents=True, exist_ok=True)
    target = target_dir / "code.jsonl"

    backup = None
    if target.is_file():
        stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        backup = target.with_name(f"code.jsonl.backup_{stamp}")
        shutil.copy2(target, backup)

    temp = target.with_name(target.name + ".tmp")
    shutil.copy2(source, temp)
    os.replace(temp, target)
    return target, backup


def main() -> int:
    parser = argparse.ArgumentParser(description="로컬 AI 코드 학습 데이터 적용")
    parser.add_argument("--project", help="train_qlora.py가 있는 프로젝트 폴더")
    args = parser.parse_args()

    print("=" * 58)
    print(" 로컬 AI 코드 학습 데이터 적용")
    print("=" * 58)

    source = Path(__file__).resolve().parent / "data" / "train" / "code.jsonl"
    try:
        count = validate(source)
        print(f"[검증] 학습 예제 {count}건")

        project = find_project(args.project)
        if project is None:
            project = choose_project()

        target, backup = apply(source, project)
        print("[완료] 적용 경로:", target)
        if backup:
            print("[백업]", backup)

        print()
        print("다음 단계")
        print("1. 앱과 Ollama를 종료합니다.")
        print("2. 아래 명령을 실행합니다.")
        print(f'cd /d "{project}"')
        print("python train_qlora.py code unsloth/Qwen2.5-Coder-14B-Instruct-bnb-4bit")
        return 0
    except Exception as exc:
        print(f"[오류] {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
