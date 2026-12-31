import Photos
import SwiftUI

/// 网格单元：进入可见区域时才异步请求缩略图（懒加载，控制内存）。
struct PhotoGridCell: View {
    let asset: PHAsset

    @State private var thumbnail: UIImage?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Rectangle()
                .fill(.quaternary)
                .aspectRatio(1, contentMode: .fit)

            if let thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
            }

            if asset.mediaType == .video {
                HStack(spacing: 3) {
                    Image(systemName: "play.fill")
                    Text(DurationFormatter.string(from: asset.duration))
                        .monospacedDigit()
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.black.opacity(0.55), in: Capsule())
                .padding(4)
            }
        }
        .clipped()
        .contentShape(Rectangle())
        .task(id: asset.localIdentifier) {
            let targetSize = CGSize(width: 320, height: 320)
            thumbnail = await PhotoLibraryService.shared.thumbnail(for: asset, targetSize: targetSize)
        }
    }
}
