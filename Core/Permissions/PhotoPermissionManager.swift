import Foundation
import Photos

/// 照片库访问级别的应用内表示，屏蔽 PHAuthorizationStatus 的细节。
enum PhotoAccessLevel: String, CaseIterable, Sendable {
    case notDetermined
    case restricted
    case denied
    case authorized
    case limited

    var title: String {
        switch self {
        case .notDetermined: return "未请求授权"
        case .restricted: return "受系统限制"
        case .denied: return "已被拒绝"
        case .authorized: return "完整授权"
        case .limited: return "仅限所选照片"
        }
    }

    var systemImage: String {
        switch self {
        case .notDetermined: return "questionmark.circle"
        case .restricted: return "lock.shield"
        case .denied: return "hand.raised.slash"
        case .authorized: return "checkmark.seal.fill"
        case .limited: return "photo.badge.plus"
        }
    }

    /// 是否允许浏览图库（完整授权或有限授权均可）。
    var canBrowse: Bool { self == .authorized || self == .limited }
}

enum PhotoPermissionMapper {
    static func map(_ status: PHAuthorizationStatus) -> PhotoAccessLevel {
        switch status {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .authorized: return .authorized
        case .limited: return .limited
        @unknown default: return .restricted
        }
    }
}

/// 照片权限管理器：负责读取、刷新和请求 PhotoKit 授权。
/// 支持「完整授权」与「仅限所选照片（Limited）」两种模式。
@MainActor
final class PhotoPermissionManager: ObservableObject {
    @Published private(set) var status: PhotoAccessLevel

    init() {
        status = PhotoPermissionMapper.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
    }

    func refresh() {
        status = PhotoPermissionMapper.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
    }

    /// 弹出系统授权对话框。用户可在其中选择「允许全部」或「仅限所选照片」。
    func requestAccess() async {
        let result = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        status = PhotoPermissionMapper.map(result)
    }
}
