# JustRaw 📸

> Professional RAW Camera App for iPhone 13 mini - Bypass Apple's Computational Photography

[![iOS](https://img.shields.io/badge/iOS-18.0+-blue.svg)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0+-orange.svg)](https://swift.org/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-5.0+-green.svg)](https://developer.apple.com/swiftui/)
[![Xcode](https://img.shields.io/badge/Xcode-16.0+-blue.svg)](https://developer.apple.com/xcode/)

JustRaw is a professional camera application designed to capture **true RAW/DNG format photos** directly from your iPhone 13 mini, completely bypassing Apple's computational photography algorithms (SmartHDR, Deep Fusion) to give you unprocessed, authentic image data.

## ✨ Key Features

### 🎯 **Pure RAW Capture**
- Native DNG format support (10-12MB per photo)
- Bypasses Apple's computational photography
- Maximum image quality preservation
- Custom DNG profiles for optimal Photos app previews

### 📸 **Professional Camera Controls**
- **Real-time Zoom Control**: iPhone 16-style continuous zoom slider (0.5x-10x)
- **Dual Zoom Methods**: Slider control + pinch gesture support
- **Touch-to-Focus**: Precise manual focus control
- **Global Metering**: Balanced exposure across entire frame
- **Flash Control**: On/Off toggle
- **Lens Switching**: Front/rear camera toggle

### 🎨 **Advanced Image Processing**
- **Maximum JPEG Quality**: 1.0 compression ratio for largest file sizes
- **Real-time Preview**: Hardware zoom applied to camera preview
- **Metadata Embedding**: Proper EXIF/XMP metadata for organization
- **Thread Optimized**: Swift concurrency for smooth performance

### 📱 **iOS 18 Compatibility**
- Native iOS 18 gesture system support
- Dark mode and tinted app icon variants
- Modern SwiftUI interface
- Optimized for latest iPhone hardware

## 🛠 Technical Architecture

### Core Components
- **AVFoundation Integration**: Direct camera hardware access
- **Swift Concurrency**: Modern async/await camera operations
- **RAW Processing Pipeline**: Custom DNG profile generation
- **Thread Management**: Background processing, main thread UI updates
- **Memory Optimization**: Efficient RAW buffer handling

### Key Services
```
JustRaw/
├── Services/
│   ├── CameraService.swift          # Core camera operations
│   ├── RAWProcessorService.swift    # RAW/DNG processing
│   ├── PhotoSaveService.swift       # Photos library integration
│   └── PermissionManager.swift      # Camera permissions
├── Views/
│   ├── CameraView.swift             # Main camera interface
│   ├── ZoomSliderControl.swift      # Continuous zoom control
│   └── CameraPreviewView.swift      # Live camera preview
└── Utils/
    ├── Logger.swift                 # Debug logging system
    ├── ErrorHandler.swift           # Error management
    └── PerformanceMonitor.swift     # Performance tracking
```

## 🚀 Getting Started

### Prerequisites
- **iOS 18.0+**
- **iPhone 13 mini** (optimized target device)
- **Xcode 16.0+**
- **Swift 5.0+**

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/miloyiyangsun/JustRaw.git
cd JustRaw
```

2. **Open in Xcode**
```bash
open JustRaw.xcodeproj
```

3. **Configure signing**
- Select your development team in project settings
- Update bundle identifier if needed

4. **Build and run**
```bash
# For device
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'generic/platform=iOS' build

# For simulator
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 16' build
```

### Required Permissions
The app requires the following permissions:
- **Camera Access**: For RAW photo capture
- **Photos Library**: For saving captured images

## 📐 Key Specifications

### Camera Capabilities
- **RAW Format**: Traditional DNG (non-ProRAW)
- **File Size**: ~10-12MB per DNG file
- **Resolution**: Full sensor resolution (4032×3024 on iPhone 13 mini)
- **Zoom Range**: 0.5x to 10x (hardware + digital)
- **Focus**: Manual touch-to-focus
- **Exposure**: Global auto-exposure metering

### Performance Features
- **Real-time Zoom**: Continuous zoom during slider drag
- **Smooth UI**: 60fps camera preview
- **Background Processing**: Non-blocking RAW processing
- **Memory Efficient**: Proper resource cleanup
- **Battery Optimized**: Smart camera session management

## 🔧 Development

### Build Commands
```bash
# Clean build
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw clean

# Run tests
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 16' test

# Archive for distribution
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -archivePath ./build/JustRaw.xcarchive archive
```

### Code Style
- Swift 5 with modern concurrency
- SwiftUI declarative UI
- MVVM architecture pattern
- Comprehensive error handling
- Thread-safe operations

## 🎯 Target Device Optimization

**Primary Target**: iPhone 13 mini
- Native DNG RAW support (not ProRAW)
- Optimized camera configurations
- 4032×3024 sensor resolution handling
- Memory-efficient processing pipeline

**Note**: While iPhone 13 mini doesn't support Apple ProRAW natively (limited to Pro models), it can capture traditional DNG RAW files through third-party apps using AVFoundation APIs. This is the core technical challenge JustRaw addresses.

## 📊 Features Roadmap

- [x] Core RAW capture functionality
- [x] Real-time zoom control with slider
- [x] Dual zoom methods (slider + gesture)
- [x] Global metering system
- [x] Maximum JPEG quality output
- [x] iOS 18 compatibility
- [ ] Manual exposure controls
- [ ] Focus peaking visualization
- [ ] Histogram display
- [ ] Custom white balance
- [ ] Burst mode capture
- [ ] HEIF format support

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Swift coding conventions
- Add comprehensive tests for new features
- Update documentation for API changes
- Ensure iOS 18+ compatibility
- Test on real iPhone hardware when possible

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Developer

**Milo Yang Sun** ([@miloyiyangsun](https://github.com/miloyiyangsun))

## 🙏 Acknowledgments

- Apple's AVFoundation framework documentation
- iOS Camera and Photos framework examples
- Swift concurrency best practices
- Professional camera app inspiration from Halide, ProCamera, and Adobe Lightroom Mobile

---

**Note**: This app is designed for photographers who need unprocessed, authentic image data without Apple's computational photography enhancements. Perfect for users who prefer manual post-processing control over automatic optimizations.