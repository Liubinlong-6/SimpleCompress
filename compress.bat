@echo off
setlocal enabledelayedexpansion

:: ============================================================
:: 【配置区】只需要改这两行路径
:: ============================================================
set INPUT_DIR=D:\你的视频\压缩前
set OUTPUT_DIR=D:\你的视频\压缩后
:: ============================================================

set FFMPEG=%~dp0ffmpeg\ffmpeg.exe
set FFPROBE=%~dp0ffmpeg\ffprobe.exe

:: 检查 ffmpeg 是否存在
if not exist "%FFMPEG%" (
    echo [ERROR] ffmpeg.exe not found.
    pause
    exit /b
)

:: 检查输入文件夹是否存在
if not exist "%INPUT_DIR%" (
    echo [ERROR] Input folder not found: %INPUT_DIR%
    pause
    exit /b
)

:: 输出文件夹不存在则自动创建
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

echo.
echo ========================================
echo   Video Batch Compress Tool
echo   Input : %INPUT_DIR%
echo   Output: %OUTPUT_DIR%
echo ========================================
echo.

:: 先统计总文件数
set total=0
for %%f in ("%INPUT_DIR%\*.mp4" "%INPUT_DIR%\*.mov" "%INPUT_DIR%\*.avi" "%INPUT_DIR%\*.mkv") do (
    if exist "%%f" set /a total+=1
)

if %total%==0 (
    echo   No video files found. Check INPUT_DIR path.
    pause
    exit /b
)

echo   Found %total% video file(s). Starting...
echo.

set current=0
set success=0
set skip=0

:: 遍历所有视频文件逐个压缩
for %%f in ("%INPUT_DIR%\*.mp4" "%INPUT_DIR%\*.mov" "%INPUT_DIR%\*.avi" "%INPUT_DIR%\*.mkv") do (
    if exist "%%f" (
        set /a current+=1

        :: 计算整体进度百分比
        set /a pct=current*100/total

        :: 计算进度条填充数量（总长度20格）
        set /a filled=current*20/total
        set /a empty=20-filled

        :: 拼接进度条字符串
        set BAR=
        for /l %%i in (1,1,!filled!) do set BAR=!BAR!=
        for /l %%i in (1,1,!empty!) do set BAR=!BAR! 

        echo ----------------------------------------
        echo  File  : %%~nxf
        echo  Total : [!BAR!] !pct!%% (!current!/%total%)
        echo ----------------------------------------

        if exist "%OUTPUT_DIR%\%%~nxf" (
            :: 已存在则跳过
            echo  [SKIP] Output file already exists
            set /a skip+=1
        ) else (
            :: 执行压缩，-stats 显示实时编码进度
            "%FFMPEG%" -i "%%f" -vcodec libx264 -crf 33 -preset fast -acodec copy -vf "scale=iw:ih" "%OUTPUT_DIR%\%%~nxf" -y -loglevel error -stats 2>&1
            if !errorlevel!==0 (
                echo  [DONE] Saved successfully
                set /a success+=1
            ) else (
                echo  [FAIL] Compress failed
            )
        )
        echo.
    )
)

:: 完成后显示满进度条
echo ========================================
echo  Total : [====================] 100%%
echo  Done! Total: %total%  Success: %success%  Skipped: %skip%
echo ========================================
echo.
pause
