import SwiftUI

/// 「我的」页：索引状态、授权状态、隐私说明。
/// 当前阶段展示的都是真实读取的数据（授权状态、图库数量），不含虚构信息。
struct SettingsView: View {
    @StateObject private var permissionManager = PhotoPermissionManager()
    @State private var libraryCount = PhotoLibraryService.shared.count

    var body: some View {
        NavigationStack {
            List {
                Section("照片授权") {
                    HStack {
                        Label(permissionManager.status.title, systemImage: permissionManager.status.systemImage)
                            .foregroundStyle(permissionManager.status.canBrowse ? .green : .orange)
                        Spacer()
                    }

                    switch permissionManager.status {
                    case .notDetermined:
                        Button("请求照片访问权限") {
                            Task { await permissionManager.requestAccess() }
                        }
                    case .denied, .restricted:
                        Button("打开系统设置") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                    case .authorized, .limited:
                        Button("重新检测授权状态") {
                            permissionManager.refresh()
                            libraryCount = PhotoLibraryService.shared.count
                        }
                    }
                }

                Section("索引状态") {
                    LabeledContent("已加载照片/视频", value: "\(libraryCount)")
                    LabeledContent("AI 语义索引", value: "未建立")
                    LabeledContent("OCR 文字索引", value: "未建立")
                    LabeledContent("模型版本", value: "待接入")
                }

                Section {
                    Label {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Local First 隐私承诺")
                                .font(.subheadline.weight(.medium))
                            Text("• 照片原图只保留在您的 iPhone 上\n• AI 分析使用 Vision / Core ML 在设备本地完成\n• 标签、识别结果与搜索索引仅存储在本地\n• 不上传照片，不收集个人信息\n• 您可在系统设置中随时撤销授权")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(.tint)
                    }
                }

                Section("关于") {
                    LabeledContent("版本", value: "0.1.0（第一阶段）")
                    LabeledContent("最低系统要求", value: "iOS 17.0")
                }
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                permissionManager.refresh()
                libraryCount = PhotoLibraryService.shared.count
            }
        }
    }
}
