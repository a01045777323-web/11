@echo off
setlocal EnableExtensions DisableDelayedExpansion
title H-Engine AI 학습 데이터 적용

echo ============================================
echo  학습 데이터 적용 도구
echo ============================================
echo.

set "DEFAULT_SOURCE=%~dp0memory-curated-with-code-examples.zip"
set "SOURCE_ZIP="
set /p "SOURCE_ZIP=압축 파일 경로 [%DEFAULT_SOURCE%]: "
if not defined SOURCE_ZIP set "SOURCE_ZIP=%DEFAULT_SOURCE%"

if not exist "%SOURCE_ZIP%" (
    echo.
    echo [오류] 압축 파일을 찾을 수 없습니다: %SOURCE_ZIP%
    pause
    exit /b 1
)

set "PROJECT_ROOT="
set /p "PROJECT_ROOT=프로젝트 폴더 전체 경로 (예: C:\H-Engine\): "
if not defined PROJECT_ROOT (
    echo.
    echo [오류] 프로젝트 폴더를 입력하지 않았습니다.
    pause
    exit /b 1
)

if not exist "%PROJECT_ROOT%\train_qlora.py" (
    echo.
    echo [오류] 프로젝트 폴더에 train_qlora.py가 없습니다: %PROJECT_ROOT%
    pause
    exit /b 1
)

if not exist "%PROJECT_ROOT%\data" mkdir "%PROJECT_ROOT%\data"
if not exist "%PROJECT_ROOT%\data\train" mkdir "%PROJECT_ROOT%\data\train"

set "WORK_DIR=%TEMP%\mungchi_training_%RANDOM%"
mkdir "%WORK_DIR%" || exit /b 1

echo.
echo [1/4] 압축 파일 확인 중...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$zip='%SOURCE_ZIP%'; $dest='%WORK_DIR%'; " ^
  "Add-Type -AssemblyName System.IO.Compression.FileSystem; " ^
  "[System.IO.Compression.ZipFile]::ExtractToDirectory($zip,$dest)"
if errorlevel 1 (
    echo [오류] 압축 파일을 풀지 못했습니다.
    rd /s /q "%WORK_DIR%" >nul 2>&1
    pause
    exit /b 1
)

set "CODE_JSON=%WORK_DIR%\ready_to_review\code.jsonl"
if not exist "%CODE_JSON%" (
    echo [오류] 압축 안에 ready_to_review\code.jsonl이 없습니다.
    rd /s /q "%WORK_DIR%" >nul 2>&1
    pause
    exit /b 1
)

echo [2/4] JSONL 형식과 3개 메시지 구조 검사 중...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$p='%CODE_JSON%'; $n=0; " ^
  "foreach($line in [System.IO.File]::ReadLines($p,[System.Text.UTF8Encoding]::new($false))){" ^
  "if([string]::IsNullOrWhiteSpace($line)){continue}; " ^
  "$r=$line|ConvertFrom-Json; " ^
  "if($r.messages.Count-ne 3){throw '메시지 수가 3개가 아닙니다.'}; " ^
  "if(-not $r.messages[0].content -or -not $r.messages[1].content -or -not $r.messages[2].content){throw '빈 메시지가 있습니다.'}; " ^
  "$n++}; " ^
  "if($n-lt 100){throw '학습 예제가 100건 미만입니다.'}; " ^
  "Write-Output $n"
if errorlevel 1 (
    echo [오류] JSONL 검사를 통과하지 못했습니다.
    rd /s /q "%WORK_DIR%" >nul 2>&1
    pause
    exit /b 1
)

set "TARGET=%PROJECT_ROOT%\data\train\code.jsonl"
set "STAMP=%DATE:~-4%%DATE:~3,2%%DATE:~0,2%_%TIME:~0,2%%TIME:~3,2%%TIME:~6,2%"
set "STAMP=%STAMP: =0%"

echo [3/4] 기존 파일 백업 및 새 파일 복사 중...
if exist "%TARGET%" (
    copy /y "%TARGET%" "%PROJECT_ROOT%\data\train\code.jsonl.backup_%STAMP%" >nul
    if errorlevel 1 (
        echo [오류] 기존 파일을 백업하지 못했습니다.
        rd /s /q "%WORK_DIR%" >nul 2>&1
        pause
        exit /b 1
    )
)

copy /y "%CODE_JSON%" "%TARGET%" >nul
if errorlevel 1 (
    echo [오류] 학습 파일을 복사하지 못했습니다.
    rd /s /q "%WORK_DIR%" >nul 2>&1
    pause
    exit /b 1
)

echo [4/4] 임시 파일 정리 중...
rd /s /q "%WORK_DIR%" >nul 2>&1

echo.
echo ============================================
echo 적용 완료
echo 대상 파일: %TARGET%
echo.
echo 다음 단계는 AI 앱과 Ollama를 모두 종료한 뒤 실행:
echo cd /d "%PROJECT_ROOT%"
echo python train_qlora.py code unsloth/Qwen2.5-Coder-14B-Instruct-bnb-4bit
echo ============================================
pause
endlocal
