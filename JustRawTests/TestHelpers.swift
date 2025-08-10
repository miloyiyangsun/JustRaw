import XCTest
import Foundation
@testable import JustRaw

/// 测试辅助工具和扩展
/// 提供测试中常用的工具方法和断言

// MARK: - 测试基类

/// 基础测试类，提供通用的测试设置和清理
class BaseJustRawTest: XCTestCase {
    
    override func setUp() {
        super.setUp()
        TestEnvironment.setup()
    }
    
    override func tearDown() {
        TestEnvironment.cleanup()
        super.tearDown()
    }
}

// MARK: - 测试环境管理

enum TestEnvironment {
    
    /// 设置测试环境
    static func setup() {
        // 清理用户默认值
        if let bundleId = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleId)
        }
        
        // 重置所有单例状态
        resetSingletons()
        
        // 设置测试数据目录
        createTestDirectories()
    }
    
    /// 清理测试环境
    static func cleanup() {
        // 重置单例状态
        resetSingletons()
        
        // 清理测试文件
        cleanupTestFiles()
    }
    
    /// 重置单例状态
    private static func resetSingletons() {
        PerformanceMonitor.shared.resetMetrics()
        ErrorHandler.shared.clearAllErrors()
        AppStateManager.shared.resetUserSettings()
        AppStateManager.shared.clearError()
    }
    
    /// 创建测试目录
    private static func createTestDirectories() {
        let testDir = getTestDirectory()
        try? FileManager.default.createDirectory(at: testDir, withIntermediateDirectories: true)
    }
    
    /// 清理测试文件
    private static func cleanupTestFiles() {
        let testDir = getTestDirectory()
        try? FileManager.default.removeItem(at: testDir)
    }
    
    /// 获取测试目录
    static func getTestDirectory() -> URL {
        return FileManager.default.temporaryDirectory
            .appendingPathComponent("JustRawTests")
            .appendingPathComponent(UUID().uuidString)
    }
}

// MARK: - 测试数据生成器

enum TestDataGenerator {
    
    /// 生成测试性能指标
    static func generatePerformanceMetric(
        type: PerformanceMonitor.MetricType = .appLaunch,
        duration: TimeInterval = 1.0,
        value: Double = 100.0
    ) -> PerformanceMonitor.PerformanceMetric {
        return PerformanceMonitor.PerformanceMetric(
            type: type,
            timestamp: Date(),
            duration: duration,
            value: value,
            metadata: ["test": "true", "generated": "true"]
        )
    }
    
    /// 生成测试错误
    static func generateTestError(
        domain: String = "TestDomain",
        code: Int = 1001,
        description: String = "测试错误"
    ) -> NSError {
        return NSError(
            domain: domain,
            code: code,
            userInfo: [NSLocalizedDescriptionKey: description]
        )
    }
    
    /// 生成随机用户设置
    static func generateRandomUserSettings() -> AppStateManager.UserSettings {
        var settings = AppStateManager.UserSettings()
        settings.preferredFlashMode = Bool.random()
        settings.preferredCameraPosition = Bool.random() ? .front : .back
        settings.preferredZoomLevel = Float.random(in: 1.0...5.0)
        settings.showGrid = Bool.random()
        settings.showLevelIndicator = Bool.random()
        settings.autoHideControls = Bool.random()
        settings.highPerformanceMode = Bool.random()
        settings.batteryOptimization = Bool.random()
        return settings
    }
}

// MARK: - 自定义断言

extension XCTestCase {
    
    /// 断言异步操作完成
    func assertAsyncOperation<T>(
        timeout: TimeInterval = 5.0,
        description: String = "异步操作完成",
        operation: @escaping () async throws -> T
    ) async throws -> T {
        
        return try await withCheckedThrowingContinuation { continuation in
            Task {
                do {
                    let result = try await operation()
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    /// 断言性能指标在合理范围内
    func assertPerformanceMetric(
        _ metric: PerformanceMonitor.PerformanceMetric,
        durationRange: ClosedRange<TimeInterval>,
        valueRange: ClosedRange<Double>,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(
            durationRange.contains(metric.duration),
            "持续时间 \(metric.duration) 不在预期范围 \(durationRange) 内",
            file: file,
            line: line
        )
        
        XCTAssertTrue(
            valueRange.contains(metric.value),
            "数值 \(metric.value) 不在预期范围 \(valueRange) 内",
            file: file,
            line: line
        )
    }
    
    /// 断言错误属于特定类型
    func assertError<T: Error>(
        _ error: Error?,
        isType expectedType: T.Type,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard let error = error else {
            XCTFail("期望错误类型 \(expectedType)，但错误为 nil", file: file, line: line)
            return
        }
        
        XCTAssertTrue(
            error is T,
            "期望错误类型 \(expectedType)，实际为 \(type(of: error))",
            file: file,
            line: line
        )
    }
    
    /// 断言应用状态符合预期
    func assertAppState(
        lifecycle expectedLifecycle: AppStateManager.AppLifecycleState,
        camera expectedCamera: AppStateManager.CameraState? = nil,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let appState = AppStateManager.shared
        
        XCTAssertEqual(
            appState.lifecycleState,
            expectedLifecycle,
            "应用生命周期状态不符合预期",
            file: file,
            line: line
        )
        
        if let expectedCamera = expectedCamera {
            switch (appState.cameraState, expectedCamera) {
            case (.notInitialized, .notInitialized),
                 (.initializing, .initializing),
                 (.ready, .ready),
                 (.active, .active),
                 (.unavailable, .unavailable):
                break // 匹配
            case (.error, .error):
                break // 错误状态匹配（忽略具体错误内容）
            default:
                XCTFail(
                    "相机状态不匹配。期望: \(expectedCamera)，实际: \(appState.cameraState)",
                    file: file,
                    line: line
                )
            }
        }
    }
}

// MARK: - 模拟对象

/// 模拟权限管理器，用于测试
class MockPermissionManager: PermissionManager {
    
    var mockCameraPermissionStatus: PermissionStatus = .notDetermined
    var mockPhotoLibraryPermissionStatus: PermissionStatus = .notDetermined
    
    override var cameraPermissionStatus: PermissionStatus {
        return mockCameraPermissionStatus
    }
    
    override var photoLibraryPermissionStatus: PermissionStatus {
        return mockPhotoLibraryPermissionStatus
    }
    
    override var isCameraPermissionGranted: Bool {
        return mockCameraPermissionStatus == .granted
    }
    
    override var isPhotoLibraryPermissionGranted: Bool {
        return mockPhotoLibraryPermissionStatus == .granted
    }
    
    /// 模拟授权相机权限
    func grantCameraPermission() {
        mockCameraPermissionStatus = .granted
        objectWillChange.send()
    }
    
    /// 模拟拒绝相机权限
    func denyCameraPermission() {
        mockCameraPermissionStatus = .denied
        objectWillChange.send()
    }
    
    /// 模拟授权相册权限
    func grantPhotoLibraryPermission() {
        mockPhotoLibraryPermissionStatus = .granted
        objectWillChange.send()
    }
    
    /// 模拟拒绝相册权限
    func denyPhotoLibraryPermission() {
        mockPhotoLibraryPermissionStatus = .denied
        objectWillChange.send()
    }
}

/// 模拟性能监控器，用于测试
class MockPerformanceMonitor: PerformanceMonitor {
    
    var mockMetrics: [PerformanceMetric] = []
    var recordedOperations: [String] = []
    
    override func recordMetric(type: MetricType, duration: TimeInterval, value: Double, metadata: [String: String]) {
        let metric = PerformanceMetric(
            type: type,
            timestamp: Date(),
            duration: duration,
            value: value,
            metadata: metadata
        )
        mockMetrics.append(metric)
    }
    
    override func startOperation(_ operationName: String, type: MetricType, metadata: [String: String]) {
        recordedOperations.append("start_\(operationName)")
    }
    
    override func endOperation(_ operationName: String, value: Double, additionalMetadata: [String: String]) {
        recordedOperations.append("end_\(operationName)")
    }
    
    /// 清理模拟数据
    func clearMockData() {
        mockMetrics.removeAll()
        recordedOperations.removeAll()
    }
}

// MARK: - 测试配置

enum TestConfiguration {
    static let defaultTimeout: TimeInterval = 10.0
    static let longTimeout: TimeInterval = 30.0
    static let shortTimeout: TimeInterval = 2.0
    
    static let performanceThresholds = PerformanceThresholds(
        appLaunchTime: 3.0,
        cameraInitTime: 2.0,
        dngCaptureTime: 5.0,
        fileIOTime: 1.0,
        memoryLimit: 200.0
    )
}

struct PerformanceThresholds {
    let appLaunchTime: TimeInterval
    let cameraInitTime: TimeInterval
    let dngCaptureTime: TimeInterval
    let fileIOTime: TimeInterval
    let memoryLimit: Double // MB
}

// MARK: - 测试扩展

extension PerformanceMonitor.MetricType {
    /// 用于测试的所有指标类型
    static var testCases: [PerformanceMonitor.MetricType] {
        return [
            .appLaunch,
            .cameraInit,
            .dngCapture,
            .dngProcessing,
            .fileIO,
            .uiRender,
            .memoryUsage,
            .batteryUsage
        ]
    }
}

extension ErrorHandler.ErrorSeverity {
    /// 用于测试的所有严重性级别
    static var testCases: [ErrorHandler.ErrorSeverity] {
        return [.low, .medium, .high, .critical]
    }
}

extension ErrorHandler.ErrorCategory {
    /// 用于测试的所有错误分类
    static var testCases: [ErrorHandler.ErrorCategory] {
        return [
            .camera,
            .permissions,
            .fileSystem,
            .dng,
            .network,
            .ui,
            .system,
            .unknown
        ]
    }
}