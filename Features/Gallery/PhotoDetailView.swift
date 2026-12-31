import Photos
import SwiftUI

/// 照片/视频详情页：高清原图查看 + 元数据展示。
struct PhotoDetailView: View {
    let asset: PHAsset

    @State private var fullImage: UIImage?
    @State private var isLoading = true
    @State private var loadFailed = false

    private var record: PhotoRecord {
        PhotoLibraryService.shared.record(for: asset)
    }

    var body: some View {
        VStack(spacing: 0) {
            imageArea

            metadataSection
        }
        .background(.black.opacity(0.02))
        .navigationTitle(record.isVideo ? "视频详情" : "照片详情")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: asset.localIdentifier) {
            fullImage = await PhotoLibraryService.shared.fullImage(for: asset)
            isLoading = false
            loadFailed = (fullImage == nil)
        }
    }

    @ViewBuilder
    private var imageArea: some View {
        ZStack {
            Color(.systemGray6)

            if let fullImage {
                Image(uiImage: fullImage)
                    .resizable()
                    .scaledToFit()
            } else if isLoading {
                ProgressView()
            } else if loadFailed {
                VStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.title)
                        .foregroundStyle(.secondary)
                    Text("无法加载原图")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .aspectRatio(CGSize(width: asset.pixelWidth, height: max(asset.pixelHeight, 1)), contentMode: .fit)
    }

    private var metadataSection: some View {
        List {
            row("类型", record.isVideo ? "视频" : "照片")
            if record.isVideo {
                row("时长", DurationFormatter.string(from: record.duration))
            }
            if let date = record.creationDate {
                row("拍摄时间", date.formatted(date: .abbreviated, time: .shortened))
            }
            row("分辨率", record.resolutionText)
            row("收藏", record.isFavorite ? "是" : "否")
            row("本地标识", record.id)
                .fontDesign(.monospaced)
        }
        .scrollContentBackground(.hidden)
    }

    private func row(_ title: String, _ value: String) -> some View {
        LabeledContent {
            Text(value)
                .font(.callout)
                .foregroundStyle(.secondary)
        } label: {
            Text(title)
        }
    }
}
