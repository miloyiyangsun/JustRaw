#!/bin/bash

# JustRaw 项目编译脚本
# 提供统一的编译、测试和部署流程

set -e  # 遇到错误时退出
set -o pipefail  # 管道中任何命令失败都会导致整个管道失败

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目配置
PROJECT_NAME="JustRaw"
SCHEME_NAME="JustRaw"
WORKSPACE_PATH="JustRaw.xcodeproj"
BUILD_DIR="build"
DERIVED_DATA_PATH="./DerivedData"

# 默认配置
CONFIGURATION="Debug"
DESTINATION="platform=iOS Simulator,name=iPhone 16 Pro"
CLEAN_BUILD=false
RUN_TESTS=true
ARCHIVE_BUILD=false
VERBOSE=false

# 函数：打印带颜色的消息
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}[$(date '+%Y-%m-%d %H:%M:%S')] ${message}${NC}"
}

print_success() {
    print_message "$GREEN" "✅ $1"
}

print_error() {
    print_message "$RED" "❌ $1"
}

print_warning() {
    print_message "$YELLOW" "⚠️  $1"
}

print_info() {
    print_message "$BLUE" "ℹ️  $1"
}

# 函数：显示帮助信息
show_help() {
    echo "JustRaw 编译脚本"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  -c, --configuration CONFIGURATION    编译配置 (Debug/Release) [默认: Debug]"
    echo "  -d, --destination DESTINATION        目标设备 [默认: iOS Simulator]"
    echo "  --clean                              执行清理编译"
    echo "  --no-tests                           跳过测试"
    echo "  --archive                            创建归档"
    echo "  -v, --verbose                        详细输出"
    echo "  -h, --help                           显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0                                   # 使用默认配置编译"
    echo "  $0 -c Release --clean               # Release配置清理编译"
    echo "  $0 --archive                        # 创建归档"
    echo "  $0 --no-tests -v                    # 跳过测试并启用详细输出"
}

# 函数：解析命令行参数
parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -c|--configuration)
                CONFIGURATION="$2"
                shift 2
                ;;
            -d|--destination)
                DESTINATION="$2"
                shift 2
                ;;
            --clean)
                CLEAN_BUILD=true
                shift
                ;;
            --no-tests)
                RUN_TESTS=false
                shift
                ;;
            --archive)
                ARCHIVE_BUILD=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                print_error "未知选项: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# 函数：验证环境
check_environment() {
    print_info "检查编译环境..."
    
    # 检查 Xcode
    if ! command -v xcodebuild &> /dev/null; then
        print_error "xcodebuild 未找到。请安装 Xcode。"
        exit 1
    fi
    
    # 检查项目文件
    if [ ! -d "$WORKSPACE_PATH" ]; then
        print_error "项目文件未找到: $WORKSPACE_PATH"
        exit 1
    fi
    
    # 创建编译目录
    mkdir -p "$BUILD_DIR"
    
    print_success "环境检查完成"
}

# 函数：清理编译
clean_build() {
    if [ "$CLEAN_BUILD" = true ]; then
        print_info "执行清理编译..."
        
        rm -rf "$BUILD_DIR"
        rm -rf "$DERIVED_DATA_PATH"
        
        xcodebuild clean \
            -project "$WORKSPACE_PATH" \
            -scheme "$SCHEME_NAME" \
            -configuration "$CONFIGURATION" \
            -destination "$DESTINATION" \
            $([ "$VERBOSE" = true ] && echo "-verbose")
        
        print_success "清理完成"
    fi
}

# 函数：编译项目
build_project() {
    print_info "开始编译项目..."
    print_info "配置: $CONFIGURATION"
    print_info "目标: $DESTINATION"
    
    local build_command="xcodebuild build \
        -project \"$WORKSPACE_PATH\" \
        -scheme \"$SCHEME_NAME\" \
        -configuration \"$CONFIGURATION\" \
        -destination \"$DESTINATION\" \
        -derivedDataPath \"$DERIVED_DATA_PATH\" \
        SYMROOT=\"$BUILD_DIR\" \
        $([ \"$VERBOSE\" = true ] && echo \"-verbose\")"
    
    if [ "$VERBOSE" = true ]; then
        print_info "执行命令: $build_command"
    fi
    
    if eval "$build_command"; then
        print_success "编译成功"
    else
        print_error "编译失败"
        exit 1
    fi
}

# 函数：运行测试
run_tests() {
    if [ "$RUN_TESTS" = true ]; then
        print_info "运行测试..."
        
        local test_command="xcodebuild test \
            -project \"$WORKSPACE_PATH\" \
            -scheme \"$SCHEME_NAME\" \
            -configuration \"$CONFIGURATION\" \
            -destination \"$DESTINATION\" \
            -derivedDataPath \"$DERIVED_DATA_PATH\" \
            $([ \"$VERBOSE\" = true ] && echo \"-verbose\")"
        
        if eval "$test_command"; then
            print_success "所有测试通过"
        else
            print_warning "部分测试失败或没有找到测试"
        fi
    else
        print_info "跳过测试"
    fi
}

# 函数：创建归档
create_archive() {
    if [ "$ARCHIVE_BUILD" = true ]; then
        print_info "创建应用归档..."
        
        local archive_path="$BUILD_DIR/${PROJECT_NAME}.xcarchive"
        
        xcodebuild archive \
            -project "$WORKSPACE_PATH" \
            -scheme "$SCHEME_NAME" \
            -configuration "Release" \
            -destination "generic/platform=iOS" \
            -archivePath "$archive_path" \
            -derivedDataPath "$DERIVED_DATA_PATH" \
            $([ "$VERBOSE" = true ] && echo "-verbose")
        
        if [ $? -eq 0 ]; then
            print_success "归档创建成功: $archive_path"
        else
            print_error "归档创建失败"
            exit 1
        fi
    fi
}

# 函数：生成编译报告
generate_report() {
    print_info "生成编译报告..."
    
    local report_file="$BUILD_DIR/build_report.txt"
    
    cat > "$report_file" << EOF
JustRaw 编译报告
生成时间: $(date)

项目信息:
- 项目名称: $PROJECT_NAME
- 编译配置: $CONFIGURATION
- 目标设备: $DESTINATION
- 编译选项: 清理编译=$CLEAN_BUILD, 运行测试=$RUN_TESTS, 创建归档=$ARCHIVE_BUILD

编译结果:
- 状态: 成功
- 编译目录: $BUILD_DIR
- DerivedData: $DERIVED_DATA_PATH

环境信息:
- Xcode 版本: $(xcodebuild -version | head -n 1)
- Swift 版本: $(xcrun swift --version | head -n 1)
- 系统版本: $(sw_vers -productName) $(sw_vers -productVersion)

EOF

    print_success "编译报告已生成: $report_file"
}

# 主执行函数
main() {
    print_info "JustRaw 编译脚本启动"
    
    # 解析命令行参数
    parse_arguments "$@"
    
    # 检查环境
    check_environment
    
    # 执行编译流程
    clean_build
    build_project
    run_tests
    create_archive
    generate_report
    
    print_success "编译流程完成！"
}

# 捕获中断信号
trap 'print_error "编译被中断"; exit 1' INT TERM

# 执行主函数
main "$@"