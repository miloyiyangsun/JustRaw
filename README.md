# JustRaw 📸

> 非Pro用户的专业 RAW 相机应用 - 绕过苹果计算摄影

[![iOS](https://img.shields.io/badge/iOS-18.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-5.0+-green.svg)](https://developer.apple.com/swiftui/)
[![Xcode](https://img.shields.io/badge/Xcode-16.0+-blue.svg)](https://developer.apple.com/xcode/)

JustRaw 是专为**非Pro iPhone用户**设计的专业相机应用，能够直接拍摄**真正的 RAW/DNG 格式照片**，完全绕过苹果的计算摄影算法（SmartHDR、Deep Fusion），为您提供未经处理的原始图像数据。让普通iPhone用户也能享受专业级RAW摄影体验。

## ✨ 核心功能

### 🎯 **纯净 RAW 拍摄**
- 原生 DNG 格式支持（每张 10-12MB）
- 绕过苹果计算摄影处理
- 最大程度保留图像质量
- 自定义 DNG 配置文件，优化相册预览效果

### 📸 **专业相机控制**
- **实时变焦控制**：iPhone 16 风格连续变焦滑块（0.5x-10x）
- **双重变焦方式**：滑块控制 + 双指手势支持
- **触摸对焦**：精确的手动对焦控制
- **全局测光**：整体画面平衡曝光
- **闪光灯控制**：开/关切换
- **镜头切换**：前/后置相机切换

### 🎨 **高级图像处理**
- **最大 JPEG 质量**：1.0 压缩比率，获得最大文件尺寸
- **实时预览**：硬件变焦实时应用到相机预览
- **元数据嵌入**：完整的 EXIF/XMP 元数据便于整理
- **线程优化**：Swift 并发处理，确保流畅性能

### 📱 **iOS 18 兼容性**
- 原生 iOS 18 手势系统支持
- 深色模式和着色模式 App 图标变体
- 现代化 SwiftUI 界面
- 针对最新 iPhone 硬件优化

### 🔧 **锁屏快速启动**
- **锁屏控件**：在锁屏左下角添加JustRaw快捷按钮（替换闪光灯位置）
- **一键拍摄**：直接从锁屏启动应用，无需解锁进入相机
- **iOS 18专属**：基于最新ControlWidget API实现

## 📱 设备兼容性

**目标用户**：非Pro iPhone用户
- 专为普通iPhone用户提供专业级RAW拍摄能力
- **当前测试设备**：iPhone 13 mini（完全兼容和优化）
- **其他设备兼容性**：可能支持其他非Pro iPhone型号，但需要进一步测试验证
- **未来规划**：将逐步适配更多非Pro iPhone机型，让更多用户享受RAW摄影

**技术说明**：虽然非Pro机型不支持Apple ProRAW，但可通过AVFoundation API拍摄传统DNG RAW文件，这正是JustRaw的核心价值。

## 🚀 即将推出的功能

### 🎯 **预览增强**
- **相册预览优化**：自定义预览配置文件，临时处理过曝和过暗区域
- **实时预览调整**：在相册查看时提供临时的色调映射

### 🔒 **对焦与曝光锁定**
- **长按对焦锁定**：长按屏幕任意位置执行对焦锁定
- **滑动曝光调整**：锁定对焦后，上下滑动手势调整曝光补偿
- **独立控制模式**：对焦和曝光可分别锁定和调整

### ⚙️ **创新设置界面**
- **九宫格设置面板**：左滑或下拉呼出九宫格设置界面
- **点触式开关**：每个功能格子点击一次开启，再次点击关闭
- **构图辅助线**：3×3 网格线等多种构图辅助工具
- **设计导向**：摒弃传统列表式设置，采用直观的网格化交互设计

## 🛠 技术架构

### 核心组件
- **AVFoundation 集成**：直接访问相机硬件
- **Swift 并发**：现代 async/await 相机操作
- **RAW 处理管道**：自定义 DNG 配置文件生成
- **线程管理**：后台处理，主线程 UI 更新
- **内存优化**：高效的 RAW 缓冲区处理

### 主要服务
```
JustRaw/
├── Services/
│   ├── CameraService.swift          # 核心相机操作
│   ├── RAWProcessorService.swift    # RAW/DNG 处理
│   ├── PhotoSaveService.swift       # 相册集成
│   └── PermissionManager.swift      # 相机权限管理
├── Views/
│   ├── CameraView.swift             # 主相机界面
│   ├── ZoomSliderControl.swift      # 连续变焦控制
│   └── CameraPreviewView.swift      # 实时相机预览
└── Utils/
    ├── Logger.swift                 # 调试日志系统
    ├── ErrorHandler.swift           # 错误管理
    └── PerformanceMonitor.swift     # 性能监控
```

## 🚀 快速开始

### 系统要求
- **iOS 18.0+**
- **非Pro iPhone机型**（当前在iPhone 13 mini上完全测试）
- **Xcode 16.0+**（开发需要）
- **Swift 5.0+**（开发需要）

### 安装步骤

1. **克隆仓库**
```bash
git clone https://github.com/miloyiyangsun/JustRaw.git
cd JustRaw
```

2. **在 Xcode 中打开**
```bash
open JustRaw.xcodeproj
```

3. **配置签名**
- 在项目设置中选择你的开发团队
- 根据需要更新 Bundle 标识符

4. **构建和运行**
```bash
# 真机构建
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'generic/platform=iOS' build

# 模拟器构建
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 16' build
```

### 所需权限
应用需要以下权限：
- **相机访问**：用于 RAW 照片拍摄
- **相册访问**：用于保存拍摄的图片

## 📐 技术规格

### 相机功能
- **RAW 格式**：传统 DNG（非 ProRAW）
- **文件大小**：每个 DNG 文件约 10-12MB
- **分辨率**：全传感器分辨率（iPhone 13 mini 上为 4032×3024）
- **变焦范围**：0.5x 至 10x（硬件 + 数字变焦）
- **对焦**：手动触摸对焦
- **曝光**：全局自动曝光测光

### 性能特性
- **实时变焦**：滑块拖动时连续变焦
- **流畅界面**：60fps 相机预览
- **后台处理**：非阻塞 RAW 处理
- **内存高效**：适当的资源清理
- **电池优化**：智能相机会话管理

## 🔧 开发

### 构建命令
```bash
# 清理构建
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw clean

# 运行测试
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 16' test

# 归档分发
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -archivePath ./build/JustRaw.xcarchive archive
```

### 代码风格
- Swift 5 配合现代并发
- SwiftUI 声明式 UI
- MVVM 架构模式
- 完善的错误处理
- 线程安全操作

## 🎯 技术特色

**为非Pro用户而生**：
- 原生 DNG RAW 支持（非 ProRAW）
- 专业级相机配置和控制
- 全传感器分辨率处理能力
- 内存高效的处理管道

**当前优化基础**：iPhone 13 mini（4032×3024 传感器分辨率）
- **扩展计划**：后续版本将适配更多非Pro iPhone机型

**技术创新**：突破Apple的限制，让非Pro机型用户通过AVFoundation API享受传统DNG RAW拍摄能力，无需购买昂贵的Pro机型。

## 📊 功能路线图

- [x] 核心 RAW 拍摄功能
- [x] 滑块实时变焦控制
- [x] 双重变焦方式（滑块 + 手势）
- [x] 全局测光系统
- [x] 最大 JPEG 质量输出
- [x] iOS 18 兼容性
- [x] 锁屏快速启动控件
- [ ] 相册预览配置文件优化
- [ ] 长按对焦锁定
- [ ] 滑动曝光调整
- [ ] 九宫格设置界面
- [ ] 构图辅助线（3×3网格）
- [ ] 手动曝光控制
- [ ] 对焦峰值可视化
- [ ] 直方图显示
- [ ] 自定义白平衡
- [ ] 连拍模式
- [ ] HEIF 格式支持
- [ ] 更多非Pro iPhone机型适配

## 🤝 贡献

1. Fork 此仓库
2. 创建功能分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add some amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 提交 Pull Request

### 开发指南
- 遵循 Swift 编码规范
- 为新功能添加完整测试
- 更新 API 变更文档
- 确保 iOS 18+ 兼容性
- 尽可能在真实 iPhone 硬件上测试

## 📄 许可证

本项目采用 MIT 许可证 - 详情请参阅 [LICENSE](LICENSE) 文件。

## 👨‍💻 开发者

**Milo Yang Sun** ([@miloyiyangsun](https://github.com/miloyiyangsun))

## 🙏 致谢

- Apple AVFoundation 框架文档
- iOS 相机和照片框架示例
- Swift 并发最佳实践
- 专业相机应用灵感来源：Halide、ProCamera 和 Adobe Lightroom Mobile

---

**说明**：本应用专为使用非Pro iPhone但需要专业RAW拍摄能力的用户设计。完全绕过苹果的计算摄影增强，提供未经处理的真实图像数据。让普通iPhone用户也能享受专业级摄影控制，无需购买昂贵的Pro机型。