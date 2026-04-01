#!/bin/bash

echo "=== Kindred Paws 项目诊断脚本 ==="
echo ""

PROJECT_DIR="/Users/Zhuanz/Desktop/AI/Kindred Paws"

echo "1. 检查项目文件..."
if [ -f "$PROJECT_DIR/Kindred Paws.xcodeproj/project.pbxproj" ]; then
    echo "✅ project.pbxproj 存在"
else
    echo "❌ project.pbxproj 不存在"
fi

if [ -f "$PROJECT_DIR/Kindred Paws.xcodeproj/xcshareddata/xcschemes/Kindred Paws.xcscheme" ]; then
    echo "✅ scheme 文件存在"
else
    echo "❌ scheme 文件不存在"
fi

echo ""
echo "2. 检查关键配置..."
IPHONE_TARGET=$(grep "IPHONEOS_DEPLOYMENT_TARGET" "$PROJECT_DIR/Kindred Paws.xcodeproj/project.pbxproj" | grep -v "//" | head -1 | sed 's/.*= \([^;]*\);.*/\1/')
echo "   iOS Deployment Target: $IPHONE_TARGET"

SDKROOT=$(grep "SDKROOT" "$PROJECT_DIR/Kindred Paws.xcodeproj/project.pbxproj" | grep -v "//" | head -1 | sed 's/.*= \([^;]*\);.*/\1/')
echo "   SDKROOT: $SDKROOT"

SUPPORTED_PLATFORMS=$(grep "SUPPORTED_PLATFORMS" "$PROJECT_DIR/Kindred Paws.xcodeproj/project.pbxproj" | grep -v "//" | head -1 | sed 's/.*= \([^;]*\);.*/\1/')
echo "   Supported Platforms: $SUPPORTED_PLATFORMS"

echo ""
echo "3. 检查Xcode SDK..."
xcodebuild -showsdks 2>&1 | grep "iOS SDKs" -A 2 | head -3

echo ""
echo "4. 检查可用的scheme..."
xcodebuild -list -project "$PROJECT_DIR/Kindred Paws.xcodeproj" 2>&1 | grep -A 10 "Schemes:"

echo ""
echo "5. 检查源文件数量..."
SWIFT_COUNT=$(find "$PROJECT_DIR/Kindred Paws" -name "*.swift" -type f | wc -l)
echo "   Swift 文件数: $SWIFT_COUNT"

echo ""
echo "=== 诊断完成 ==="
echo ""
echo "如果看到问题,请参考 XCODE_SETUP_GUIDE.md 文件获取解决方案"
