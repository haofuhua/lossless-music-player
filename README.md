# 无损音乐播放器 - 构建说明

## 功能特性

| 功能 | 说明 |
|------|------|
| **支持格式** | MP3、FLAC、WAV、AAC、OGG、OPUS、M4A、APE、WV、AIFF 等所有主流音频格式 |
| **高保真音质** | 基于 `just_audio` 引擎，支持原码率无损播放 |
| **本地音乐扫描** | 自动扫描设备所有音频文件 |
| **播放控制** | 播放/暂停、上一曲/下一曲、进度拖拽 |
| **播放模式** | 顺序播放、单曲循环、列表循环 |
| **随机播放** | 一键随机打乱播放顺序 |
| **收藏功能** | 收藏喜欢的歌曲，持久化保存 |
| **搜索功能** | 按歌名/艺术家/专辑搜索 |
| **音量控制** | 应用内独立音量调节 |
| **播放速度** | 0.5x ~ 2.0x 速度调节 |
| **迷你播放器** | 底部常驻迷你播放条 |
| **专辑封面** | 自动读取音频内嵌封面 |
| **暗色主题** | 深色简洁 UI，紫色主题色 |

---

## 构建 APK 步骤

### 前置要求

1. **安装 Flutter SDK**（推荐 3.x）
   - 下载地址：https://docs.flutter.dev/get-started/install/windows
   - 解压后将 `flutter/bin` 加入系统 PATH

2. **安装 Android Studio**
   - 下载地址：https://developer.android.com/studio
   - 安装时勾选 Android SDK（API 34）、Android SDK Build-Tools

3. **配置环境变量**
   ```
   ANDROID_HOME = C:\Users\你的用户名\AppData\Local\Android\Sdk
   PATH += %ANDROID_HOME%\tools\bin
   PATH += %ANDROID_HOME%\platform-tools
   ```

4. **验证环境**
   ```powershell
   flutter doctor
   ```
   确保 Android toolchain 显示 ✓

---

### 构建命令

```powershell
# 进入项目目录
cd c:\Users\qibf\CodeBuddy\20260424193512\lossless_music_player

# 获取依赖
flutter pub get

# 构建 Release APK（推荐）
flutter build apk --release

# 构建完成后 APK 位置：
# build\app\outputs\flutter-apk\app-release.apk

# 也可构建 Debug APK（用于测试）
flutter build apk --debug
# 输出：build\app\outputs\flutter-apk\app-debug.apk
```

---

### 直接安装到设备（可选）

```powershell
# 连接 Android 手机（开启开发者模式+USB调试）
flutter install
```

---

## 项目结构

```
lossless_music_player/
├── lib/
│   ├── main.dart                    # 入口
│   ├── models/
│   │   └── song.dart                # 歌曲数据模型
│   ├── providers/
│   │   └── music_provider.dart      # 音乐播放状态管理
│   ├── screens/
│   │   ├── home_screen.dart         # 主界面（底部导航）
│   │   ├── songs_screen.dart        # 歌曲列表页
│   │   ├── favorites_screen.dart    # 收藏页
│   │   ├── player_screen.dart       # 播放器全屏页
│   │   └── settings_screen.dart     # 设置页
│   └── widgets/
│       ├── song_tile.dart           # 歌曲列表项
│       └── mini_player.dart         # 底部迷你播放器
├── android/
│   └── app/
│       ├── src/main/AndroidManifest.xml
│       └── build.gradle
└── pubspec.yaml                     # 依赖配置
```

---

## 常见问题

**Q: flutter doctor 显示 Android SDK 不存在**
A: 打开 Android Studio → SDK Manager，安装 Android SDK 34

**Q: 构建报错 Gradle 下载超时**
A: 配置 Gradle 镜像，在 `android/build.gradle` 的 repositories 中改用阿里云：
```groovy
maven { url 'https://maven.aliyun.com/repository/google' }
maven { url 'https://maven.aliyun.com/repository/central' }
```

**Q: 安装后无法扫描到音乐**
A: 在系统设置 → 应用权限中手动授予存储/媒体权限

**Q: APK 安装提示"未知来源"**
A: 在手机设置 → 安全 中开启"允许安装未知来源应用"
