# JustRaw 锁屏控件设置指南

## 📱 功能说明

JustRaw 锁屏控件让你可以直接从 iPhone 锁屏左下角（替换闪光灯位置）快速启动 JustRaw 相机应用，实现一键拍摄 RAW 格式照片。

## 🛠 开发者设置说明

### 1. Xcode 项目配置

由于无法通过代码自动添加 Widget Extension Target，需要在 Xcode 中手动完成以下配置：

#### Step 1: 添加 Widget Extension Target
1. 在 Xcode 中打开 `JustRaw.xcodeproj`
2. File → New → Target...
3. 选择 "Widget Extension"
4. 产品名称：`JustRawWidgets`
5. 语言：Swift
6. 使用 SwiftUI：✅
7. 包含配置意图：❌ (不需要)

#### Step 2: 配置 Target Membership
**关键步骤**：以下文件必须同时属于主应用和 Widget Extension：

文件：`JustRaw/Intents/LaunchJustRawIntent.swift`
- ✅ JustRaw (主应用)
- ✅ JustRawWidgets (Widget 扩展)

**如何设置**：
1. 选择文件 `LaunchJustRawIntent.swift`
2. 在右侧 File Inspector 中找到 "Target Membership"
3. 确保同时勾选 `JustRaw` 和 `JustRawWidgets`

#### Step 3: 替换生成的文件
删除 Xcode 自动生成的 Widget 文件，使用项目中的文件：
- `JustRawWidgets/JustRawLauncherControl.swift`
- `JustRawWidgets/JustRawWidgetBundle.swift`  
- `JustRawWidgets/LaunchJustRawIntent.swift` (可删除，使用主应用中的版本)

### 2. 系统要求

- **iOS 版本**：18.0+（Control Widget 要求）
- **设备**：支持 iOS 18 的所有设备
- **开发环境**：Xcode 16.0+

### 3. Bundle Identifier 配置

确保 Widget Extension 的 Bundle ID 格式正确：
- 主应用：`com.yourteam.JustRaw`
- Widget 扩展：`com.yourteam.JustRaw.JustRawWidgets`

## 👤 用户使用指南

### 如何设置锁屏控件

1. **进入锁屏自定义**
   - 长按锁屏界面
   - 点击"自定义"
   - 选择"锁屏"

2. **移除闪光灯**
   - 点击左下角闪光灯图标上的"−"号
   - 确认移除

3. **添加 JustRaw 控件**
   - 点击左下角的"+"号
   - 在控件列表中找到"JustRaw 相机"
   - 点击添加

4. **完成设置**
   - 点击"完成"保存设置
   - 现在锁屏左下角显示 JustRaw 相机图标

### 使用方法

1. **从锁屏启动**
   - 在锁屏状态下点击左下角的 JustRaw 图标
   - 应用会直接启动到相机界面
   - 立即开始 RAW 格式照片拍摄

2. **权限处理**
   - 首次使用需要授予相机和相册权限
   - 在系统弹窗中选择"允许"

## 🔧 技术细节

### 实现原理
- 使用 iOS 18 的 ControlWidget API
- 基于 WidgetKit 和 AppIntents 框架
- 通过 `openAppWhenRun = true` 直接启动应用

### 文件结构
```
JustRaw/
├── JustRaw/
│   └── Intents/
│       └── LaunchJustRawIntent.swift     # App Intent (双重 Target)
└── JustRawWidgets/                       # Widget Extension
    ├── Info.plist                       # Extension 配置
    ├── JustRawLauncherControl.swift      # Control Widget
    └── JustRawWidgetBundle.swift         # Widget Bundle
```

### 设计规范
- **图标**：`camera.aperture` 系统图标
- **颜色**：`.orange` 主题色
- **标题**："JustRaw 相机"
- **描述**："快速启动RAW相机拍摄"

## 🐛 故障排除

### 控件不显示
1. 确认设备运行 iOS 18.0+
2. 检查 Target Membership 设置
3. 重新构建项目

### 点击无响应
1. 确认 `LaunchJustRawIntent.swift` 有双重 Target Membership
2. 检查 `openAppWhenRun = true` 设置
3. 验证 Bundle Identifier 配置

### 应用不启动
1. 确认主应用已正确安装
2. 检查应用权限设置
3. 重启设备后重试

## 📚 相关资源

- [Apple WidgetKit 文档](https://developer.apple.com/documentation/widgetkit)
- [iOS 18 Control Center 指南](https://developer.apple.com/documentation/widgetkit/creating-controls-to-perform-actions-across-the-system)
- [App Intents 开发指南](https://developer.apple.com/documentation/appintents)

---

**注意**：Control Widget 是 iOS 18 的新特性，确保你的开发环境和测试设备都支持此功能。