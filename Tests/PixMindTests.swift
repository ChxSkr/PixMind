import XCTest
@testable import PixMind

final class PixMindTests: XCTestCase {

    // MARK: - 权限映射

    func testPermissionMappingCoversAllPhotoKitStatuses() {
        XCTAssertEqual(PhotoPermissionMapper.map(.notDetermined), .notDetermined)
        XCTAssertEqual(PhotoPermissionMapper.map(.restricted), .restricted)
        XCTAssertEqual(PhotoPermissionMapper.map(.denied), .denied)
        XCTAssertEqual(PhotoPermissionMapper.map(.authorized), .authorized)
        XCTAssertEqual(PhotoPermissionMapper.map(.limited), .limited)
    }

    func testBrowseGateAllowsAuthorizedAndLimitedOnly() {
        XCTAssertTrue(PhotoAccessLevel.authorized.canBrowse)
        XCTAssertTrue(PhotoAccessLevel.limited.canBrowse)
        XCTAssertFalse(PhotoAccessLevel.notDetermined.canBrowse)
        XCTAssertFalse(PhotoAccessLevel.denied.canBrowse)
        XCTAssertFalse(PhotoAccessLevel.restricted.canBrowse)
    }

    // MARK: - PhotoRecord

    func testMediaTypeMapping() {
        XCTAssertEqual(PhotoRecord.MediaType(assetMediaType: .image), .image)
        XCTAssertEqual(PhotoRecord.MediaType(assetMediaType: .video), .video)
        // 非图像/视频资源一律归为 image，不会出现在默认 fetch 谓词中
        XCTAssertEqual(PhotoRecord.MediaType(assetMediaType: .audio), .image)
        XCTAssertEqual(PhotoRecord.MediaType(assetMediaType: .unknown), .image)
    }

    // MARK: - 工具函数

    func testDurationFormatting() {
        XCTAssertEqual(DurationFormatter.string(from: 0), "0:00")
        XCTAssertEqual(DurationFormatter.string(from: 9.4), "0:09")
        XCTAssertEqual(DurationFormatter.string(from: 65.4), "1:05")
        XCTAssertEqual(DurationFormatter.string(from: 3700), "1:01:40")
    }

    // MARK: - 服务初始状态

    func testServiceStartsEmptyWithoutAuthorization() {
        // 未授权时 fetchAssets 返回空结果，count 必须为 0，不能崩溃。
        let service = PhotoLibraryService()
        service.reload()
        XCTAssertEqual(service.count, 0)
        XCTAssertNil(service.asset(at: 0))
        XCTAssertNil(service.record(at: 0))
    }
}
