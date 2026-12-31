# PixMind — iPhone 本地 AI 智能相册

Local First 架构的原生 iOS 应用：自然语言搜索你的相册，所有 AI 分析均在设备本地完成，照片不上传。

## 当前版本：0.1.0（第一/二阶段 — 相册基础）

已实现：
- PhotoKit 完整授权 / 有限授权（Limited）支持
- 全量照片与视频读取，按拍摄时间倒序
- 网格展示（自适应三列懒加载）、视频时长角标
- 高清原图详情查看 + 元数据展示
- 图库变化监听（增删改自动刷新）
- 「我的」页授权状态与真实索引状态展示
- 单元测试（权限映射、记录模型、时长格式化、服务初始状态）

未实现（如实声明）：
- AI 语义搜索 / OCR / 智能分类 —— 第三阶段接入 Vision + Core ML 后启用
- AI 对话 —— 第四阶段实现

## 在 macOS 上构建

要求：macOS + Xcode 15+ + Homebrew。

```bash
brew install xcodegen

cd PixMind
./Scripts/build.sh            # 编译
./Scripts/build.sh --test     # 编译 + 运行单元测试
```

或直接：

```bash
cd PixMind
xcodegen generate
open PixMind.xcodeproj   # 在 Xcode 中选择 iPhone 模拟器运行
```

在真机运行时需要配置开发者签名（Signing & Capabilities 中选择你的 Team）。

## 工程结构

```
PixMind/
├── App/               # 应用入口、Tab 框架
├── Core/
│   ├── Permissions/   # PhotoKit 授权管理（完整/有限授权）
│   └── Utilities/     # 纯函数工具（可单测）
├── Features/
│   ├── Gallery/       # 相册网格、单元格、详情页、ViewModel
│   ├── Search/        # AI 搜索（第三阶段启用）
│   ├── Categories/    # 智能分类（第三阶段启用）
│   └── Settings/      # 我的：授权、索引状态、隐私说明
├── Models/            # PhotoRecord 等轻量记录
├── Services/          # PhotoLibraryService（拉取/解码/变化监听）
├── Resources/         # Assets.xcassets、（第三阶段）MLModels/
├── Tests/             # 单元测试
└── project.yml        # XcodeGen 工程定义
```

## 隐私

- 照片原图只保留在设备上，不联网上传
- 支持完整授权与「仅限所选照片」两种模式，可在系统设置中随时撤销
- 不打印包含照片内容的日志
