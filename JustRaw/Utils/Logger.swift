import Foundation
import os.log

/// JustRaw 应用日志系统
/// 实现触发式日志输出，支持不同模块和级别的日志记录
final class Logger {
    
    // MARK: - 日志级别
    enum LogLevel: String, CaseIterable {
        case debug = "DEBUG"
        case info = "INFO"
        case warning = "WARNING"
        case error = "ERROR"
        
        var osLogType: OSLogType {
            switch self {
            case .debug:
                return .debug
            case .info:
                return .info
            case .warning:
                return .default
            case .error:
                return .error
            }
        }
    }
    
    // MARK: - 应用模块
    enum Module: String, CaseIterable {
        case app = "App"
        case camera = "Camera"
        case permissions = "Permissions"
        case dng = "DNG"
        case ui = "UI"
        case performance = "Performance"
        case fileIO = "FileIO"
        
        var logger: os.Logger {
            os.Logger(subsystem: "com.justraw.app", category: self.rawValue)
        }
    }
    
    // MARK: - 单例
    static let shared = Logger()
    private init() {}
    
    // MARK: - 日志格式化
    private func formatMessage(
        module: Module,
        level: LogLevel,
        operation: String,
        details: String
    ) -> String {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        return "[\(timestamp)] [\(module.rawValue)] [\(level.rawValue)] [\(operation)] - \(details)"
    }
    
    // MARK: - 公共日志方法
    
    /// 记录调试信息
    /// - Parameters:
    ///   - module: 日志模块
    ///   - operation: 操作名称
    ///   - details: 详细信息
    func debug(module: Module, operation: String, details: String) {
        log(level: .debug, module: module, operation: operation, details: details)
    }
    
    /// 记录普通信息
    /// - Parameters:
    ///   - module: 日志模块
    ///   - operation: 操作名称
    ///   - details: 详细信息
    func info(module: Module, operation: String, details: String) {
        log(level: .info, module: module, operation: operation, details: details)
    }
    
    /// 记录警告信息
    /// - Parameters:
    ///   - module: 日志模块
    ///   - operation: 操作名称
    ///   - details: 详细信息
    func warning(module: Module, operation: String, details: String) {
        log(level: .warning, module: module, operation: operation, details: details)
    }
    
    /// 记录错误信息
    /// - Parameters:
    ///   - module: 日志模块
    ///   - operation: 操作名称
    ///   - details: 详细信息
    func error(module: Module, operation: String, details: String) {
        log(level: .error, module: module, operation: operation, details: details)
    }
    
    /// 核心日志记录方法
    /// - Parameters:
    ///   - level: 日志级别
    ///   - module: 日志模块
    ///   - operation: 操作名称
    ///   - details: 详细信息
    private func log(level: LogLevel, module: Module, operation: String, details: String) {
        let message = formatMessage(
            module: module,
            level: level,
            operation: operation,
            details: details
        )
        
        // 使用系统日志
        module.logger.log(level: level.osLogType, "\(message)")
        
        // Debug 模式下同时输出到控制台
        #if DEBUG
        print(message)
        #endif
    }
}

// MARK: - 便捷扩展方法

extension Logger {
    
    // MARK: - 相机模块日志
    
    func logCameraSessionStart() {
        info(module: .camera, operation: "SessionStart", details: "Camera session started successfully")
    }
    
    func logCameraSessionStop() {
        info(module: .camera, operation: "SessionStop", details: "Camera session stopped")
    }
    
    func logCameraSessionError(_ error: Error) {
        self.error(module: .camera, operation: "SessionError", details: "Camera session error: \(error.localizedDescription)")
    }
    
    func logFocusSet(point: CGPoint, success: Bool) {
        info(module: .camera, operation: "Focus", details: "Manual focus set to point (\(point.x), \(point.y)), success: \(success)")
    }
    
    func logZoomSet(level: Float, success: Bool) {
        info(module: .camera, operation: "Zoom", details: "Zoom level set to \(level)x, success: \(success)")
    }
    
    func logFlashToggle(enabled: Bool) {
        info(module: .camera, operation: "Flash", details: "Flash \(enabled ? "enabled" : "disabled")")
    }
    
    func logCameraSwitch(to position: String) {
        info(module: .camera, operation: "Switch", details: "Switched to \(position) camera")
    }
    
    func logPhotoCapture(mode: String, success: Bool) {
        if success {
            info(module: .camera, operation: "PhotoCapture", details: "Photo captured successfully in \(mode) mode")
        } else {
            error(module: .camera, operation: "PhotoCapture", details: "Photo capture failed in \(mode) mode")
        }
    }
    
    // MARK: - DNG 处理日志
    
    func logDNGCaptureStart() {
        info(module: .dng, operation: "CaptureStart", details: "DNG capture started")
    }
    
    func logDNGCaptureComplete(fileSize: Int64) {
        info(module: .dng, operation: "CaptureComplete", details: "DNG capture completed, file size: \(fileSize) bytes")
    }
    
    func logDNGSaveStart() {
        info(module: .dng, operation: "SaveStart", details: "DNG file save started")
    }
    
    func logDNGSaveComplete(success: Bool) {
        if success {
            info(module: .dng, operation: "SaveComplete", details: "DNG file saved successfully")
        } else {
            error(module: .dng, operation: "SaveError", details: "Failed to save DNG file")
        }
    }
    
    func logDNGProfileGeneration(success: Bool) {
        if success {
            info(module: .dng, operation: "ProfileGeneration", details: "DNG profile generated successfully")
        } else {
            error(module: .dng, operation: "ProfileError", details: "Failed to generate DNG profile")
        }
    }
    
    // MARK: - 权限日志
    
    func logPermissionRequest(type: String) {
        info(module: .permissions, operation: "Request", details: "Requesting \(type) permission")
    }
    
    func logPermissionResult(type: String, granted: Bool) {
        info(module: .permissions, operation: "Result", details: "\(type) permission \(granted ? "granted" : "denied")")
    }
    
    // MARK: - 性能日志
    
    func logPerformanceMetric(operation: String, duration: TimeInterval) {
        info(module: .performance, operation: operation, details: "Duration: \(String(format: "%.3f", duration))s")
    }
    
    func logMemoryUsage(current: UInt64, peak: UInt64) {
        info(module: .performance, operation: "Memory", details: "Current: \(current)MB, Peak: \(peak)MB")
    }
    
    // MARK: - 应用生命周期日志
    
    func logAppLaunch() {
        info(module: .app, operation: "Launch", details: "Application launched")
    }
    
    func logAppTerminate() {
        info(module: .app, operation: "Terminate", details: "Application terminated")
    }
    
    func logAppBackground() {
        info(module: .app, operation: "Background", details: "Application entered background")
    }
    
    func logAppForeground() {
        info(module: .app, operation: "Foreground", details: "Application returned to foreground")
    }
}