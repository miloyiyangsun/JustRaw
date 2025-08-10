import XCTest
@testable import JustRaw

/// JustRaw 应用测试套件
/// 提供全面的单元测试、集成测试和性能测试基础框架
final class JustRawTests: XCTestCase {
    
    // MARK: - 测试生命周期
    
    override func setUpWithError() throws {
        // 在每个测试方法之前执行的设置
        super.setUp()
        
        // 重置所有单例状态
        resetTestEnvironment()
    }

    override func tearDownWithError() throws {
        // 在每个测试方法之后执行的清理
        super.tearDown()
        
        // 清理测试数据
        cleanupTestEnvironment()
    }
    
    // MARK: - 基础应用测试
    
    /// 测试应用基本启动流程
    func testApplicationLaunch() throws {
        // 测试应用状态管理器初始化
        let appStateManager = AppStateManager.shared
        XCTAssertNotNil(appStateManager, "应用状态管理器应该成功初始化")
        
        // 测试生命周期状态
        XCTAssertEqual(appStateManager.lifecycleState, .launching, "应用初始状态应为启动中")
        
        // 模拟应用变为活跃状态
        appStateManager.applicationDidBecomeActive()
        XCTAssertEqual(appStateManager.lifecycleState, .active, "应用状态应变为活跃")
    }
    
    /// 测试日志系统
    func testLoggingSystem() throws {
        let logger = Logger.shared
        
        // 测试基本日志功能
        XCTAssertNoThrow(logger.info(module: .app, operation: "Test", details: "测试日志"))
        XCTAssertNoThrow(logger.debug(module: .app, operation: "Test", details: "调试日志"))
        XCTAssertNoThrow(logger.warning(module: .app, operation: "Test", details: "警告日志"))
        XCTAssertNoThrow(logger.error(module: .app, operation: "Test", details: "错误日志"))
        
        // 测试便捷日志方法
        XCTAssertNoThrow(logger.logAppLaunch())
        XCTAssertNoThrow(logger.logAppBackground())
        XCTAssertNoThrow(logger.logAppForeground())
    }
    
    // MARK: - 辅助方法
    
    /// 重置测试环境
    private func resetTestEnvironment() {
        // 重置用户默认值
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier!)
        
        // 重置性能监控器
        PerformanceMonitor.shared.resetMetrics()
        
        // 重置错误处理器
        ErrorHandler.shared.clearAllErrors()
    }
    
    /// 清理测试环境
    private func cleanupTestEnvironment() {
        // 清理临时文件
        let tempDirectory = FileManager.default.temporaryDirectory
        try? FileManager.default.removeItem(at: tempDirectory.appendingPathComponent("JustRawTests"))
    }
}

// MARK: - 权限管理器测试

class PermissionManagerTests: XCTestCase {
    
    var permissionManager: PermissionManager!
    
    override func setUp() {
        super.setUp()
        permissionManager = PermissionManager.shared
    }
    
    override func tearDown() {
        permissionManager = nil
        super.tearDown()
    }
    
    /// 测试权限管理器初始化
    func testPermissionManagerInitialization() {
        XCTAssertNotNil(permissionManager, "权限管理器应该成功初始化")
        
        // 测试初始权限状态
        XCTAssertNotNil(permissionManager.cameraPermissionStatus, "相机权限状态应该有值")
        XCTAssertNotNil(permissionManager.photoLibraryPermissionStatus, "相册权限状态应该有值")
    }
    
    /// 测试权限状态转换
    func testPermissionStatusConversion() {
        // 测试权限状态描述
        let cameraStatus = permissionManager.cameraPermissionStatus
        XCTAssertFalse(cameraStatus.description.isEmpty, "权限状态应该有描述")
        
        let photoStatus = permissionManager.photoLibraryPermissionStatus
        XCTAssertFalse(photoStatus.description.isEmpty, "权限状态应该有描述")
    }
    
    /// 测试权限检查便捷方法
    func testPermissionConvenienceMethods() {
        // 这些方法应该不会崩溃
        XCTAssertNoThrow(permissionManager.isCameraPermissionGranted)
        XCTAssertNoThrow(permissionManager.isPhotoLibraryPermissionGranted)
        XCTAssertNoThrow(permissionManager.areAllPermissionsGranted)
        XCTAssertNoThrow(permissionManager.hasAnyPermissionDenied)
    }
}

// MARK: - 错误处理器测试

class ErrorHandlerTests: XCTestCase {
    
    var errorHandler: ErrorHandler!
    
    override func setUp() {
        super.setUp()
        errorHandler = ErrorHandler.shared
        errorHandler.clearAllErrors()
    }
    
    override func tearDown() {
        errorHandler.clearAllErrors()
        errorHandler = nil
        super.tearDown()
    }
    
    /// 测试错误处理器基本功能
    func testBasicErrorHandling() {
        XCTAssertFalse(errorHandler.hasErrors, "初始状态应该没有错误")
        
        // 创建测试错误
        let testError = NSError(domain: "TestDomain", code: 1001, userInfo: [NSLocalizedDescriptionKey: "测试错误"])
        
        // 处理错误
        errorHandler.handleError(testError, category: .system, severity: .medium)
        
        // 验证错误已被记录
        XCTAssertTrue(errorHandler.hasErrors, "应该有错误被记录")
        XCTAssertEqual(errorHandler.currentErrors.count, 1, "应该有1个错误")
    }
    
    /// 测试错误严重性处理
    func testErrorSeverityHandling() {
        // 测试低严重性错误
        errorHandler.handleError(message: "低严重性错误", severity: .low)
        XCTAssertFalse(errorHandler.showingErrorAlert, "低严重性错误不应显示弹窗")
        
        // 测试中等严重性错误
        errorHandler.handleError(message: "中等严重性错误", severity: .medium)
        XCTAssertTrue(errorHandler.showingErrorAlert, "中等严重性错误应显示弹窗")
        
        // 清理并测试高严重性错误
        errorHandler.clearAllErrors()
        errorHandler.handleError(message: "高严重性错误", severity: .high)
        XCTAssertTrue(errorHandler.showingErrorAlert, "高严重性错误应显示弹窗")
    }
    
    /// 测试错误清理功能
    func testErrorClearing() {
        // 添加多个错误
        errorHandler.handleError(message: "错误1", severity: .medium)
        errorHandler.handleError(message: "错误2", severity: .low)
        errorHandler.handleError(message: "错误3", severity: .high)
        
        XCTAssertEqual(errorHandler.currentErrors.count, 3, "应该有3个错误")
        
        // 清理所有错误
        errorHandler.clearAllErrors()
        XCTAssertFalse(errorHandler.hasErrors, "清理后应该没有错误")
        XCTAssertFalse(errorHandler.showingErrorAlert, "清理后不应显示弹窗")
    }
}

// MARK: - 性能监控器测试

class PerformanceMonitorTests: XCTestCase {
    
    var performanceMonitor: PerformanceMonitor!
    
    override func setUp() {
        super.setUp()
        performanceMonitor = PerformanceMonitor.shared
        performanceMonitor.resetMetrics()
    }
    
    override func tearDown() {
        performanceMonitor.resetMetrics()
        performanceMonitor = nil
        super.tearDown()
    }
    
    /// 测试性能监控器初始化
    func testPerformanceMonitorInitialization() {
        XCTAssertNotNil(performanceMonitor, "性能监控器应该成功初始化")
        XCTAssertEqual(performanceMonitor.currentMetrics.count, 0, "初始应该没有指标")
    }
    
    /// 测试性能指标记录
    func testMetricRecording() {
        // 记录测试指标
        performanceMonitor.recordMetric(
            type: .appLaunch,
            duration: 1.5,
            value: 100.0,
            metadata: ["test": "true"]
        )
        
        XCTAssertEqual(performanceMonitor.currentMetrics.count, 1, "应该有1个指标")
        
        let metric = performanceMonitor.currentMetrics.first!
        XCTAssertEqual(metric.type, .appLaunch, "指标类型应该匹配")
        XCTAssertEqual(metric.duration, 1.5, accuracy: 0.001, "持续时间应该匹配")
        XCTAssertEqual(metric.value, 100.0, accuracy: 0.001, "数值应该匹配")
    }
    
    /// 测试操作时间测量
    func testOperationTiming() {
        let operationName = "testOperation"
        
        // 开始操作
        performanceMonitor.startOperation(operationName, type: .fileIO)
        
        // 模拟一些工作
        Thread.sleep(forTimeInterval: 0.1)
        
        // 结束操作
        performanceMonitor.endOperation(operationName, value: 50.0)
        
        // 验证指标已记录
        XCTAssertEqual(performanceMonitor.currentMetrics.count, 1, "应该有1个指标")
        
        let metric = performanceMonitor.currentMetrics.first!
        XCTAssertEqual(metric.type, .fileIO, "指标类型应该匹配")
        XCTAssertGreaterThan(metric.duration, 0.05, "持续时间应该大于0.05秒")
        XCTAssertEqual(metric.value, 50.0, accuracy: 0.001, "数值应该匹配")
    }
    
    /// 测试性能问题检测
    func testPerformanceIssueDetection() {
        // 记录高内存使用指标
        performanceMonitor.recordMetric(
            type: .memoryUsage,
            duration: 0,
            value: 250.0,  // 超过200MB阈值
            metadata: [:]
        )
        
        let issues = performanceMonitor.checkPerformanceIssues()
        XCTAssertTrue(issues.contains { $0.contains("内存使用过高") }, "应该检测到内存使用问题")
    }
    
    /// 测试测量便捷方法
    func testMeasureConvenienceMethods() {
        // 测试同步测量
        let result = performanceMonitor.measure("testSyncOperation", type: .uiRender) {
            Thread.sleep(forTimeInterval: 0.05)
            return "测试结果"
        }
        
        XCTAssertEqual(result, "测试结果", "应该返回正确的结果")
        XCTAssertEqual(performanceMonitor.currentMetrics.count, 1, "应该记录1个指标")
    }
}

// MARK: - 应用状态管理器测试

class AppStateManagerTests: XCTestCase {
    
    var appStateManager: AppStateManager!
    
    override func setUp() {
        super.setUp()
        appStateManager = AppStateManager.shared
        appStateManager.resetUserSettings()
    }
    
    override func tearDown() {
        appStateManager.resetUserSettings()
        appStateManager = nil
        super.tearDown()
    }
    
    /// 测试应用状态管理器初始化
    func testAppStateManagerInitialization() {
        XCTAssertNotNil(appStateManager, "应用状态管理器应该成功初始化")
        XCTAssertEqual(appStateManager.lifecycleState, .launching, "初始状态应为启动中")
        XCTAssertEqual(appStateManager.cameraState, .notInitialized, "相机初始状态应为未初始化")
    }
    
    /// 测试生命周期状态变化
    func testLifecycleStateChanges() {
        // 测试变为活跃状态
        appStateManager.applicationDidBecomeActive()
        XCTAssertEqual(appStateManager.lifecycleState, .active, "应该变为活跃状态")
        XCTAssertTrue(appStateManager.isAppActive, "应用应该处于活跃状态")
        
        // 测试进入后台
        appStateManager.applicationDidEnterBackground()
        XCTAssertEqual(appStateManager.lifecycleState, .background, "应该变为后台状态")
        XCTAssertTrue(appStateManager.isAppInBackground, "应用应该处于后台状态")
        
        // 测试变为非活跃状态
        appStateManager.applicationWillResignActive()
        XCTAssertEqual(appStateManager.lifecycleState, .inactive, "应该变为非活跃状态")
    }
    
    /// 测试相机状态管理
    func testCameraStateManagement() {
        // 测试相机状态更新
        appStateManager.updateCameraState(.ready)
        XCTAssertEqual(appStateManager.cameraState, .ready, "相机状态应为准备就绪")
        XCTAssertTrue(appStateManager.isCameraReady, "相机应该准备就绪")
        
        appStateManager.updateCameraState(.active)
        XCTAssertEqual(appStateManager.cameraState, .active, "相机状态应为活跃")
        XCTAssertTrue(appStateManager.isCameraReady, "相机应该准备就绪")
        
        appStateManager.updateCameraState(.unavailable)
        XCTAssertEqual(appStateManager.cameraState, .unavailable, "相机状态应为不可用")
        XCTAssertFalse(appStateManager.isCameraReady, "相机应该不可用")
    }
    
    /// 测试用户设置管理
    func testUserSettingsManagement() {
        // 测试默认设置
        let defaultSettings = appStateManager.userSettings
        XCTAssertFalse(defaultSettings.preferredFlashMode, "默认闪光灯应关闭")
        XCTAssertEqual(defaultSettings.preferredCameraPosition, .back, "默认应为后置摄像头")
        XCTAssertEqual(defaultSettings.preferredZoomLevel, 1.0, "默认缩放级别应为1.0")
        
        // 测试设置更新
        appStateManager.updateFlashPreference(true)
        XCTAssertTrue(appStateManager.userSettings.preferredFlashMode, "闪光灯设置应已更新")
        
        appStateManager.updateCameraPositionPreference(.front)
        XCTAssertEqual(appStateManager.userSettings.preferredCameraPosition, .front, "摄像头位置应已更新")
        
        appStateManager.updateZoomLevelPreference(2.0)
        XCTAssertEqual(appStateManager.userSettings.preferredZoomLevel, 2.0, "缩放级别应已更新")
    }
    
    /// 测试错误处理
    func testErrorHandling() {
        // 创建测试错误
        let testError = NSError(domain: "TestDomain", code: 1001, userInfo: [NSLocalizedDescriptionKey: "测试错误"])
        
        // 测试相机错误状态
        appStateManager.updateCameraState(.error(testError))
        XCTAssertTrue(appStateManager.hasError, "应该有错误状态")
        XCTAssertNotNil(appStateManager.currentError, "应该有当前错误")
    }
}

// MARK: - 性能测试

class PerformanceTests: XCTestCase {
    
    /// 测试应用启动性能
    func testApplicationLaunchPerformance() {
        measure {
            // 模拟应用启动过程
            let appStateManager = AppStateManager.shared
            appStateManager.applicationDidBecomeActive()
            
            let permissionManager = PermissionManager.shared
            _ = permissionManager.isCameraPermissionGranted
            
            let performanceMonitor = PerformanceMonitor.shared
            performanceMonitor.recordMetric(type: .appLaunch, duration: 0.1, value: 1.0)
        }
    }
    
    /// 测试大量性能指标记录性能
    func testBulkMetricRecordingPerformance() {
        let performanceMonitor = PerformanceMonitor.shared
        performanceMonitor.resetMetrics()
        
        measure {
            for i in 0..<1000 {
                performanceMonitor.recordMetric(
                    type: .uiRender,
                    duration: Double(i) * 0.001,
                    value: Double(i),
                    metadata: ["iteration": String(i)]
                )
            }
        }
    }
    
    /// 测试错误处理性能
    func testErrorHandlingPerformance() {
        let errorHandler = ErrorHandler.shared
        errorHandler.clearAllErrors()
        
        measure {
            for i in 0..<100 {
                errorHandler.handleError(
                    message: "性能测试错误 \(i)",
                    code: "PERF_TEST_\(i)",
                    severity: .low
                )
            }
        }
    }
}