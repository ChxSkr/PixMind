import Foundation
import Photos
import UIKit

/// 照片库统一入口：负责拉取全量资源、按需解码图片、监听图库变化。
///
/// 设计要点：
/// - 只保存 PHFetchResult<PHAsset>（元数据），不缓存 UIImage；
///   缩略图/原图均由调用方按需异步请求，控制内存峰值。
/// - 按 creationDate 倒序排列（符合产品要求：最新在前）。
/// - 注册 PHPhotoLibraryChangeObserver，图库增删改时整体重载并发通知
///   （细粒度增量 diff 属于第五阶段「智能索引」的工作，此处先保证正确性）。
final class PhotoLibraryService: NSObject {

    static let shared = PhotoLibraryService()

    /// 图库发生变化时发出的通知（在主线程投递）。
    static let libraryDidChangeNotification = Notification.Name("PixMind.libraryDidChange")

    private let imageManager = PHImageManager.default()

    private let fetchOptions: PHFetchOptions = {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        options.predicate = NSPredicate(
            format: "mediaType == %d OR mediaType == %d",
            PHAssetMediaType.image.rawValue,
            PHAssetMediaType.video.rawValue
        )
        return options
    }()

    /// 仅在主线程读写；UI 均运行在主线程。
    private var fetchResult: PHFetchResult<PHAsset>?
    private var isObserving = false

    // MARK: - 拉取

    /// 拉取（或重新拉取）全量照片与视频。
    func reload() {
        fetchResult = PHAsset.fetchAssets(with: fetchOptions)
        startObservingIfNeeded()
    }

    var count: Int { fetchResult?.count ?? 0 }

    func asset(at index: Int) -> PHAsset? {
        guard let result = fetchResult, index >= 0, index < result.count else { return nil }
        return result.object(at: index)
    }

    func record(at index: Int) -> PhotoRecord? {
        asset(at: index).map(PhotoRecord.init)
    }

    func record(for asset: PHAsset) -> PhotoRecord {
        PhotoRecord(asset: asset)
    }

    // MARK: - 图库变化监听（增量同步的基础）

    func startObservingIfNeeded() {
        guard !isObserving else { return }
        PHPhotoLibrary.shared().register(self)
        isObserving = true
    }

    private func reloadAndNotify() {
        reload()
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: Self.libraryDidChangeNotification, object: nil)
        }
    }

    // MARK: - 图片解码（按需、异步）

    /// 请求缩略图。fastFormat 保证回调只执行一次，continuation 安全。
    func thumbnail(for asset: PHAsset, targetSize: CGSize) async -> UIImage? {
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        options.isNetworkAccessAllowed = false
        return await withCheckedContinuation { continuation in
            imageManager.requestImage(
                for: asset,
                targetSize: targetSize,
                contentMode: .aspectFill,
                options: options
            ) { image, _ in
                continuation.resume(returning: image)
            }
        }
    }

    /// 请求高清原图（详情页使用）。highQualityFormat 保证回调只执行一次。
    func fullImage(for asset: PHAsset) async -> UIImage? {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = false
        return await withCheckedContinuation { continuation in
            imageManager.requestImage(
                for: asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .aspectFit,
                options: options
            ) { image, _ in
                continuation.resume(returning: image)
            }
        }
    }
}

// MARK: - PHPhotoLibraryChangeObserver

extension PhotoLibraryService: PHPhotoLibraryChangeObserver {
    func photoLibraryDidChange(_ changeInstance: PHChange) {
        guard let result = fetchResult,
              let details = changeInstance.changeDetails(for: result),
              details.hasIncrementalChanges || !details.insertedObjects.isEmpty || !details.removedObjects.isEmpty
        else { return }
        // 第五阶段将把整体重载替换为基于 localIdentifier 的增量索引更新。
        reloadAndNotify()
    }
}
