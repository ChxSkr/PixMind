import Combine
import Foundation
import Photos

/// 相册页 ViewModel：持有数量统计，监听图库变化通知并自动刷新。
@MainActor
final class GalleryViewModel: ObservableObject {
    @Published private(set) var itemCount: Int

    private let service: PhotoLibraryService
    private var changeObserver: NSObjectProtocol?

    init(service: PhotoLibraryService = .shared) {
        self.service = service
        self.itemCount = service.count

        changeObserver = NotificationCenter.default.addObserver(
            forName: PhotoLibraryService.libraryDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.reloadCount()
            }
        }
    }

    deinit {
        if let changeObserver {
            NotificationCenter.default.removeObserver(changeObserver)
        }
    }

    /// 用户授权后（或图库变化后）调用，刷新统计与数据源。
    func reloadCount() {
        itemCount = service.count
        objectWillChange.send()
    }

    func asset(at index: Int) -> PHAsset? {
        service.asset(at: index)
    }

    func record(at index: Int) -> PhotoRecord? {
        service.record(at: index)
    }
}
