import Foundation
import Photos

/// 一张照片/视频的轻量记录，供 UI 与后续索引层使用。
/// 不持有 UIImage，避免内存膨胀；真实图片按需通过 PhotoLibraryService 请求。
struct PhotoRecord: Identifiable, Hashable, Sendable {
    enum MediaType: String, Sendable {
        case image
        case video

        init(assetMediaType: PHAssetMediaType) {
            switch assetMediaType {
            case .image: self = .image
            case .video: self = .video
            default: self = .image
            }
        }
    }

    /// 使用 PHAsset.localIdentifier 作为稳定 ID。
    let id: String
    let creationDate: Date?
    let modificationDate: Date?
    let mediaType: MediaType
    let pixelWidth: Int
    let pixelHeight: Int
    let duration: Double
    let isFavorite: Bool

    var isVideo: Bool { mediaType == .video }

    var resolutionText: String {
        "\(pixelWidth) × \(pixelHeight)"
    }
}

extension PhotoRecord {
    /// 从 PHAsset 构造轻量记录（只读取元数据，不解码图片）。
    init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.creationDate = asset.creationDate
        self.modificationDate = asset.modificationDate
        self.mediaType = MediaType(assetMediaType: asset.mediaType)
        self.pixelWidth = asset.pixelWidth
        self.pixelHeight = asset.pixelHeight
        self.duration = asset.duration
        self.isFavorite = asset.isFavorite
    }
}
