import WidgetKit

/// Widget Bundle入口点
/// 注册所有Widget和Control Widget到系统
@main
struct JustRawWidgetBundle: WidgetBundle {
    
    @WidgetBundleBuilder
    var body: some Widget {
        // 注册JustRaw锁屏启动控件
        if #available(iOS 18.0, *) {
            JustRawLauncherControl()
        }
    }
}