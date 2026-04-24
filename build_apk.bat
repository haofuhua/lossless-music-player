@echo off
chcp 65001
echo ================================================
echo   无损音乐播放器 - 一键构建 APK
echo ================================================

cd /d "%~dp0"

echo.
echo [1/3] 检查 Flutter 环境...
flutter --version
if errorlevel 1 (
    echo 错误：未找到 Flutter，请先安装 Flutter SDK
    echo 下载地址：https://docs.flutter.dev/get-started/install/windows
    pause
    exit /b 1
)

echo.
echo [2/3] 获取依赖包...
flutter pub get
if errorlevel 1 (
    echo 错误：依赖获取失败
    pause
    exit /b 1
)

echo.
echo [3/3] 构建 Release APK...
flutter build apk --release
if errorlevel 1 (
    echo 错误：APK 构建失败
    pause
    exit /b 1
)

echo.
echo ================================================
echo   构建成功！
echo   APK 文件位置：
echo   build\app\outputs\flutter-apk\app-release.apk
echo ================================================
echo.

set APK_PATH=%~dp0build\app\outputs\flutter-apk\app-release.apk
if exist "%APK_PATH%" (
    echo APK 大小：
    for %%A in ("%APK_PATH%") do echo %%~zA 字节
    echo.
    echo 是否用资源管理器打开 APK 所在目录？(Y/N)
    set /p OPEN=
    if /i "%OPEN%"=="Y" (
        explorer "%~dp0build\app\outputs\flutter-apk\"
    )
)

pause
