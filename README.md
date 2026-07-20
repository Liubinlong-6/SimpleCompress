# 视频批量压缩工具

一个基于 FFmpeg 的 Windows 批处理（.bat）脚本，自动批量压缩指定文件夹里的所有视频文件，并显示实时进度条。

## 功能特点

- 支持 mp4 / mov / avi / mkv 格式
- 一键批量处理整个文件夹，无需逐个操作
- 实时显示压缩进度条（当前文件、总体百分比）
- 已存在的输出文件自动跳过，避免重复压缩浪费时间
- 使用 H.264 编码（CRF 33 + fast 预设），画质与体积的常见平衡点

## 环境要求

- Windows 系统
- [FFmpeg](https://ffmpeg.org/download.html)（本仓库不包含 FFmpeg 本体，请自行下载）

## 使用方法

1. 下载 FFmpeg（Windows essentials 版即可），将其中的 `ffmpeg.exe`、
   `ffprobe.exe`、`ffplay.exe` 放进和 `compress.bat` 同级的 `ffmpeg` 文件夹里，
   目录结构如下：

   ```
   你的项目文件夹/
   ├── compress.bat
   └── ffmpeg/
       ├── ffmpeg.exe
       ├── ffprobe.exe
       └── ffplay.exe
   ```

2. 用记事本打开 `compress.bat`，修改文件开头【配置区】的两行路径：

   ```bat
   set INPUT_DIR=D:\你的视频\压缩前
   set OUTPUT_DIR=D:\你的视频\压缩后
   ```

   改成你自己电脑上，存放待压缩视频的文件夹路径，以及压缩后想保存到哪个
   文件夹。

3. 双击运行 `compress.bat`，脚本会自动扫描输入文件夹里的所有视频文件，
   依次压缩并显示进度。

## 压缩参数说明

如果想调整压缩效果，可以修改脚本里这一行的参数：

```bat
"%FFMPEG%" -i "%%f" -vcodec libx264 -crf 33 -preset fast -acodec copy -vf "scale=iw:ih" "%OUTPUT_DIR%\%%~nxf" -y -loglevel error -stats
```

- `-crf 33`：画质参数，数值越小画质越好、体积越大，常见范围 18-32，可按需调整
- `-preset fast`：压缩速度与压缩率的平衡，可选 `ultrafast` / `fast` / `medium` /
  `slow` 等，越慢压缩率越高但耗时越久
- `-acodec copy`：音频直接拷贝，不重新编码，节省时间

## 注意事项

- 本仓库不包含 FFmpeg 可执行文件，需自行下载官方版本，避免版权与体积问题。
- 请确保输入文件夹和输出文件夹不是同一个，避免文件被覆盖。
