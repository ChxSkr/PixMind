import Foundation

/// 视频时长格式化工具（网格角标与详情页共用），纯函数、可单测。
enum DurationFormatter {
    /// 65.4 -> "1:05"；9.5 -> "0:09"；3700 -> "1:01:40"
    static func string(from duration: Double) -> String {
        guard duration > 0 else { return "0:00" }
        let total = Int(duration.rounded())
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}
