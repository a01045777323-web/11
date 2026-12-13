@echo off
setlocal EnableExtensions DisableDelayedExpansion
title H-Engine AI 학습 데이터 적용

where py >nul 2>&1
if not errorlevel 1 (
    py -3 "%~dp0apply_training.py"
) else (
    python "%~dp0apply_training.py"
)

if errorlevel 1 (
    echo.
    echo [실패] 적용하지 못했습니다. 위 오류를 확인해 주세요.
) else (
    echo.
    echo [완료] 학습 데이터가 적용되었습니다.
)
pause
