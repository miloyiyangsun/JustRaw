import XCTest
import AVFoundation
@testable import JustRaw

/// 相机服务测试
/// 测试相机会话管理、设备控制和RAW数据捕获功能
final class CameraServiceTests: BaseJustRawTest {
    
    var cameraService: CameraService!
    
    override func setUp() {
        super.setUp()
        cameraService = CameraService.shared
    }
    
    override func tearDown() {
        // 停止相机会话
        if cameraService.sessionState == .running {
            cameraService.stopSession()
        }
        cameraService = nil
        super.tearDown()
    }
    
    // MARK: - 初始化测试
    
    /// 测试相机服务初始化
    func testCameraServiceInitialization() {
        XCTAssertNotNil(cameraService, "相机服务应该成功初始化")
        XCTAssertEqual(cameraService.sessionState, .notConfigured, "初始状态应为未配置")
        XCTAssertEqual(cameraService.currentMode, .rawPhoto, "默认模式应为RAW照片")
        XCTAssertFalse(cameraService.isConfiguring, "初始状态不应该在配置中")
    }
    
    /// 测试相机会话状态枚举
    func testSessionStateEnumeration() {
        // 测试所有状态的描述
        let states: [CameraService.SessionState] = [
            .notConfigured, .configuring, .configured, .running, .stopped, .error
        ]
        
        for state in states {
            XCTAssertFalse(state.description.isEmpty, "状态 \(state) 应该有描述")
        }
    }
    
    /// 测试相机模式枚举
    func testCameraModeEnumeration() {
        let modes: [CameraService.CameraMode] = [.photo, .rawPhoto, .proRAW]
        
        for mode in modes {
            XCTAssertFalse(mode.description.isEmpty, "模式 \(mode) 应该有描述")
        }
    }
    
    // MARK: - 会话配置测试
    
    /// 测试相机会话配置
    func testCameraSessionConfiguration() async {
        // 在模拟器中，相机设备可能不可用
        do {
            try await cameraService.configureSession()
            XCTAssertTrue(
                cameraService.sessionState == .configured || cameraService.sessionState == .error,
                "配置后状态应为已配置或错误"
            )
        } catch {
            // 在模拟器中期望失败
            XCTAssertTrue(error is CameraService.CameraError, "错误应为相机错误类型")
        }
    }
    
    /// 测试重复配置会话
    func testDuplicateSessionConfiguration() async {
        // 首次配置
        do {
            try await cameraService.configureSession()
        } catch {
            // 模拟器中可能失败，忽略
        }
        
        let firstState = cameraService.sessionState
        
        // 再次配置
        do {
            try await cameraService.configureSession()
            XCTAssertEqual(cameraService.sessionState, firstState, "重复配置不应改变状态")
        } catch {
            // 预期可能失败
        }
    }
    
    // MARK: - 模式切换测试
    
    /// 测试相机模式设置
    func testCameraModeSettings() async {
        // 测试设置不同模式
        let modes: [CameraService.CameraMode] = [.photo, .rawPhoto, .proRAW]
        
        for mode in modes {
            do {
                try await cameraService.setCameraMode(mode)
                XCTAssertEqual(cameraService.currentMode, mode, "模式应该正确设置")
            } catch {
                // 某些模式可能不支持（如ProRAW在模拟器中）
                if let cameraError = error as? CameraService.CameraError {
                    switch cameraError {
                    case .rawNotSupported, .proRAWNotSupported, .sessionNotRunning:
                        // 这些错误是预期的
                        break
                    default:
                        XCTFail("意外的相机错误: \(cameraError)")
                    }
                } else {
                    XCTFail("设置模式失败: \(error)")
                }
            }
        }
    }
    
    // MARK: - 设备能力测试
    
    /// 测试设备能力检查
    func testDeviceCapabilities() {
        // 测试设备能力属性（这些不会崩溃）
        XCTAssertNoThrow(cameraService.supportsRAWCapture)
        XCTAssertNoThrow(cameraService.supportsProRAW)
        XCTAssertNoThrow(cameraService.supportsFlash)
        XCTAssertNoThrow(cameraService.maxZoomFactor)
    }
    
    /// 测试缩放因子设置
    func testZoomFactorSettings() async {
        // 测试有效的缩放因子
        let validFactors: [CGFloat] = [1.0, 1.5, 2.0]
        
        for factor in validFactors {
            do {
                try await cameraService.setZoomFactor(factor)
                XCTAssertEqual(cameraService.zoomFactor, factor, accuracy: 0.01, "缩放因子应该正确设置")
            } catch {
                // 在没有设备的情况下期望失败
                XCTAssertTrue(error is CameraService.CameraError)
            }
        }
    }
    
    /// 测试无效缩放因子
    func testInvalidZoomFactors() async {
        let invalidFactors: [CGFloat] = [0.5, -1.0, 100.0]
        
        for factor in invalidFactors {
            do {
                try await cameraService.setZoomFactor(factor)
                // 应该被限制在有效范围内
                XCTAssertTrue(
                    cameraService.zoomFactor >= 1.0 && cameraService.zoomFactor <= cameraService.maxZoomFactor,
                    "缩放因子应该被限制在有效范围内"
                )
            } catch {
                // 预期可能失败
            }
        }
    }
    
    // MARK: - 闪光灯测试
    
    /// 测试闪光灯切换
    func testFlashToggle() {
        let initialState = cameraService.isFlashEnabled
        
        cameraService.toggleFlash()
        XCTAssertNotEqual(cameraService.isFlashEnabled, initialState, "闪光灯状态应该切换")
        
        cameraService.toggleFlash()
        XCTAssertEqual(cameraService.isFlashEnabled, initialState, "闪光灯状态应该回到初始状态")
    }
    
    // MARK: - 便捷属性测试
    
    /// 测试便捷属性
    func testConvenienceProperties() {
        XCTAssertNoThrow(cameraService.isCameraAvailable)
        XCTAssertNoThrow(cameraService.canCapture)
        XCTAssertFalse(cameraService.deviceInfo.isEmpty, "设备信息不应为空")
        XCTAssertFalse(cameraService.sessionDescription.isEmpty, "会话描述不应为空")
    }
    
    // MARK: - 错误处理测试
    
    /// 测试相机错误枚举
    func testCameraErrorTypes() {
        let errors: [CameraService.CameraError] = [
            .configurationFailed("测试"),
            .deviceNotFound,
            .permissionDenied,
            .sessionNotRunning,
            .captureError("测试"),
            .rawNotSupported,
            .proRAWNotSupported,
            .deviceChangeFailed("测试")
        ]
        
        for error in errors {
            XCTAssertNotNil(error.errorDescription, "错误应该有描述")
            XCTAssertFalse(error.errorDescription!.isEmpty, "错误描述不应为空")
        }
    }
    
    /// 测试会话未运行时的操作
    func testOperationsWithoutRunningSession() async {
        // 确保会话未运行
        XCTAssertNotEqual(cameraService.sessionState, .running)
        
        // 测试需要运行会话的操作
        do {
            try await cameraService.switchCamera()
            XCTFail("切换相机应该失败")
        } catch {
            XCTAssertTrue(error is CameraService.CameraError)
        }
        
        do {
            try await cameraService.setCameraMode(.proRAW)
            XCTFail("设置模式应该失败")
        } catch {
            XCTAssertTrue(error is CameraService.CameraError)
        }
        
        do {
            _ = try await cameraService.capturePhoto()
            XCTFail("照片捕获应该失败")
        } catch {
            XCTAssertTrue(error is CameraService.CameraError)
        }
    }
}

// MARK: - 照片捕获结果测试

class CapturedPhotoResultTests: XCTestCase {
    
    /// 测试照片捕获结果初始化
    func testCapturedPhotoResultInitialization() {
        let testData = "test photo data".data(using: .utf8)!
        let testRawData = "test raw data".data(using: .utf8)!
        let testDepthData = "test depth data".data(using: .utf8)!
        let testMetadata = ["test": "metadata"]
        let testDate = Date()
        
        let result = CapturedPhotoResult(
            photoData: testData,
            rawPhotoData: testRawData,
            depthData: testDepthData,
            metadata: testMetadata,
            captureMode: .rawPhoto,
            timestamp: testDate,
            fileSize: Int64(testData.count + testRawData.count + testDepthData.count)
        )
        
        XCTAssertEqual(result.photoData, testData)
        XCTAssertEqual(result.rawPhotoData, testRawData)
        XCTAssertEqual(result.depthData, testDepthData)
        XCTAssertEqual(result.captureMode, .rawPhoto)
        XCTAssertEqual(result.timestamp, testDate)
        XCTAssertTrue(result.hasRawData)
        XCTAssertFalse(result.formattedFileSize.isEmpty)
    }
    
    /// 测试没有RAW数据的结果
    func testResultWithoutRawData() {
        let result = CapturedPhotoResult(
            photoData: "test".data(using: .utf8)!,
            rawPhotoData: nil,
            depthData: nil,
            metadata: nil,
            captureMode: .photo,
            timestamp: Date(),
            fileSize: 4
        )
        
        XCTAssertFalse(result.hasRawData)
        XCTAssertEqual(result.captureMode, .photo)
    }
    
    /// 测试文件大小格式化
    func testFileSizeFormatting() {
        let sizes: [Int64] = [1024, 1048576, 10485760] // 1KB, 1MB, 10MB
        
        for size in sizes {
            let result = CapturedPhotoResult(
                photoData: nil,
                rawPhotoData: nil,
                depthData: nil,
                metadata: nil,
                captureMode: .photo,
                timestamp: Date(),
                fileSize: size
            )
            
            XCTAssertFalse(result.formattedFileSize.isEmpty, "格式化的文件大小不应为空")
            XCTAssertTrue(
                result.formattedFileSize.contains("KB") || result.formattedFileSize.contains("MB"),
                "格式化的文件大小应包含单位"
            )
        }
    }
}

// MARK: - 性能测试

class CameraServicePerformanceTests: XCTestCase {
    
    var cameraService: CameraService!
    
    override func setUp() {
        super.setUp()
        cameraService = CameraService.shared
    }
    
    override func tearDown() {
        cameraService = nil
        super.tearDown()
    }
    
    /// 测试相机服务初始化性能
    func testCameraServiceInitializationPerformance() {
        measure {
            _ = CameraService.shared
        }
    }
    
    /// 测试模式切换性能
    func testModeSwichingPerformance() {
        let modes: [CameraService.CameraMode] = [.photo, .rawPhoto, .proRAW]
        
        measure {
            Task {
                for mode in modes {
                    do {
                        try await cameraService.setCameraMode(mode)
                    } catch {
                        // 预期在测试环境中可能失败
                    }
                }
            }
        }
    }
    
    /// 测试设备能力查询性能
    func testDeviceCapabilityQueryPerformance() {
        measure {
            _ = cameraService.supportsRAWCapture
            _ = cameraService.supportsProRAW
            _ = cameraService.supportsFlash
            _ = cameraService.maxZoomFactor
            _ = cameraService.isCameraAvailable
            _ = cameraService.canCapture
        }
    }
}