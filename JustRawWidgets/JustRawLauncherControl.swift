import WidgetKit
import SwiftUI

/// JustRaw锁屏快捷启动控件
/// 用于在锁屏左下角快速启动JustRaw相机应用
@available(iOS 18.0, *)
struct JustRawLauncherControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "JustRaw.Launcher") {
            ControlWidgetButton(action: LaunchJustRawIntent()) {
                Label("JustRaw", systemImage: "camera.aperture")
            }
            .tint(.orange) // 橙色主题，匹配应用色彩
        }
        .displayName("JustRaw 相机")
        .description("快速启动RAW相机拍摄")
    }
}