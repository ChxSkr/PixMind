import Photos
import PhotosUI
import SwiftUI

/// 相册主页面：权限门控 + 网格展示。
/// 支持「完整授权」与「仅限所选照片」两种模式，后者顶部显示提示条。
struct GalleryView: View {
    @StateObject private var permissionManager = PhotoPermissionManager()
    @StateObject private var viewModel = GalleryViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch permissionManager.status {
                case .notDetermined:
                    PermissionPromptView { Task { await permissionManager.requestAccess() } }
                case .denied, .restricted:
                    PermissionDeniedView(level: permissionManager.status)
                case .authorized, .limited:
                    GalleryGridView(
                        viewModel: viewModel,
                        isLimited: permissionManager.status == .limited
                    )
                }
            }
            .navigationTitle("PixMind")
            .navigationBarTitleDisplayMode(.inline)
            .task { permissionManager.refresh() }
        }
    }
}

// MARK: - 权限引导

private struct PermissionPromptView: View {
    let onRequest: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.stack.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)

            Text("访问照片图库")
                .font(.title2.weight(.semibold))

            Text("PixMind 在设备本地分析您的照片，建立 AI 语义索引并支持自然语言搜索。照片不会被上传到任何云端。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button(action: onRequest) {
                Label("允许访问照片", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: 260)
            }
            .buttonStyle(.borderedProminent)

            Text("您也可以选择「仅限所选照片」，之后随时在系统设置中更改。")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct PermissionDeniedView: View {
    let level: PhotoAccessLevel

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: level.systemImage)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text(level.title)
                .font(.title3.weight(.semibold))

            Text("请在系统设置中允许 PixMind 访问照片，之后返回应用即可。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button("打开系统设置") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 网格

private struct GalleryGridView: View {
    @ObservedObject var viewModel: GalleryViewModel
    let isLimited: Bool

    private let columns = [GridItem(.adaptive(minimum: 108), spacing: 1)]

    var body: some View {
        VStack(spacing: 0) {
            if isLimited {
                LimitedBanner()
            }

            Text("共 \(viewModel.itemCount) 张照片与视频")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)

            if viewModel.itemCount == 0 {
                Spacer()
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 44))
                    .foregroundStyle(.tertiary)
                Text("暂无照片")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 1) {
                        ForEach(0..<viewModel.itemCount, id: \.self) { index in
                            if let asset = viewModel.asset(at: index) {
                                NavigationLink {
                                    PhotoDetailView(asset: asset)
                                } label: {
                                    PhotoGridCell(asset: asset)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
        }
        .task {
            // 授权刚刚完成时数据源可能还是空的，主动拉一次。
            if viewModel.itemCount == 0 {
                PhotoLibraryService.shared.reload()
                viewModel.reloadCount()
            }
        }
    }
}

/// Limited 授权模式下的提示条。
private struct LimitedBanner: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle")
                .font(.footnote)
            Text("您仅授权了部分照片")
                .font(.footnote)
            Spacer()
            Button("调整") {
                presentLimitedLibraryPicker()
            }
            .font(.footnote.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.yellow.opacity(0.15))
    }

    /// 在 SwiftUI 环境下唤起系统「选择更多照片」面板。
    private func presentLimitedLibraryPicker() {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let window = scenes.flatMap(\.windows).first(where: { $0.isKeyWindow }),
              let root = window.rootViewController
        else { return }
        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: top)
    }
}
