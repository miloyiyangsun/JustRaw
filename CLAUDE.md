# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

JustRaw is an iOS camera application designed to capture RAW/DNG format photos directly, bypassing Apple's computational photography algorithms (SmartHDR, Deep Fusion). The target device is iPhone 13 mini (iOS 18.0+), developed using Swift and SwiftUI with Xcode 16.0.

**Important Technical Note**: iPhone 13 mini does not support Apple ProRAW natively (limited to Pro models), but can capture traditional DNG RAW files (10-12MB) via third-party apps using AVFoundation APIs. This limitation is the core technical challenge the app addresses.

## Build Commands

```bash
# Build for device
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'generic/platform=iOS' build

# Build for simulator
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 13 mini' build

# Clean build artifacts
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw clean

# Run tests
xcodebuild -project JustRaw.xcodeproj -scheme JustRaw -destination 'platform=iOS Simulator,name=iPhone 13 mini' test
```

## Architecture Guidelines

### Core Camera System
- **AVFoundation Integration**: Use AVCaptureSession with AVCapturePhotoOutput for RAW capture
- **Thread Management**: Camera operations on background queues, UI updates on main queue
- **Format Selection**: Configure AVCapturePhotoSettings for RAW/DNG output with custom profiles

### Key Technical Components

1. **RAW Capture Pipeline**
   - AVCaptureDevice configuration for RAW format support
   - Custom DNG profile generation for improved Photos app preview
   - Metadata embedding for proper exposure/color handling

2. **Manual Controls**
   - Touch-to-focus with global metering (AVCaptureDevice.ExposureMode.continuousAutoExposure)
   - Zoom implementation: 0.5x-5x with digital zoom indicators
   - Flash control and front/back camera switching

3. **UI Integration**
   - Photos framework integration for gallery access
   - Smooth zoom gestures with performance optimization
   - Real-time camera preview with minimal latency

4. **Logging System**
   - Comprehensive logging at all critical camera operations
   - Action-based logging (focus, capture, file save, errors)
   - Debug information for troubleshooting without constant console output

### Performance Requirements (2025 Best Practices)
- **Swift Concurrency**: Use Swift's complete concurrency model (async/await) for camera operations
- **Thread Management**: Avoid thread explosion, use appropriate queues (main for UI, background for camera/file operations)
- **Memory Optimization**: Efficient handling of RAW file buffers, prompt cleanup of camera resources
- **Battery Efficiency**: Smart camera session lifecycle management
- **Thermal Management**: Monitor device temperature during intensive operations

## Development Workflow

1. **Code Changes**: Always build and test compilation after each significant change
2. **Validation**: Verify camera functionality on actual device (iPhone 13 mini preferred)
3. **Error Handling**: Implement robust error handling for camera permissions and hardware access
4. **Testing**: Test all camera modes, zoom levels, and file operations

## Key Features Implementation

### Camera Controls
- **Manual Focus**: Touch-to-focus with visual focus indicator
- **Global Metering**: Balanced exposure metering across entire frame  
- **Zoom Control**: Gesture-based zoom with optical/digital transition indicators
- **Flash Toggle**: Flash on/off control
- **Lens Switching**: Front/rear camera toggle
- **Gallery Access**: Direct navigation to Photos app

### File Management
- **DNG Generation**: Create properly formatted DNG files with custom profiles
- **Metadata**: Embed appropriate EXIF/XMP metadata for photo organization
- **Preview Optimization**: Generate DNG profiles that reduce overexposure in Photos app

## Apple Compliance
- Follow all Apple Human Interface Guidelines for camera apps
- Implement proper camera usage permissions and privacy descriptions
- Use Apple-recommended patterns for AVFoundation camera integration
- Ensure App Store compliance for camera and photo library access

## Competitive Analysis Insights (2025)

### Leading RAW Camera Apps for Reference
- **Halide Mark II**: Professional manual controls, excellent RAW support, Process Zero mode for bypassing computational photography
- **ProCamera**: Comprehensive manual controls, VividHDR, LowLight Plus modes
- **Adobe Lightroom Mobile**: Built-in DNG RAW capture with exposure controls

### Key Design Patterns to Adopt
- Touch-to-focus with visual indicators and global metering separation
- Gesture-based zoom control with optical/digital transition indicators  
- Minimal UI footprint for camera controls
- Paired JPEG+DNG output for better Photos app compatibility

## Technical Implementation Notes

### DNG File Optimization for Photos App
- **Preview Issue**: iOS Photos app displays low-resolution embedded JPEG previews from DNG files
- **Solution**: Generate custom DNG profiles with optimized tone mapping to reduce overexposure
- **Alternative**: Consider paired JPEG+DNG output for better gallery experience

### AVFoundation RAW Capture (iPhone 13 mini)
- Use `AVCapturePhotoOutput.dngPhotoDataRepresentation` for DNG generation
- Configure `AVCapturePhotoSettings` for RAW format with custom profiles
- File sizes: ~10-12MB for traditional DNG (vs ~25MB for ProRAW on Pro models)

## Notes for Developers
- Research latest AVFoundation documentation and successful third-party RAW implementations
- Study Halide's Process Zero approach for computational photography bypass
- Test extensively on iPhone 13 mini for optimal performance and DNG quality
- Implement comprehensive error handling and user feedback systems
- Follow 2025 iOS threading guidelines to prevent performance bottlenecks
- Prioritize smooth user experience over feature complexity