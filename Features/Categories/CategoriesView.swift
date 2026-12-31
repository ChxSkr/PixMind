import SwiftUI

/// 智能分类页（第一、二阶段状态）。
/// 分类入口如实展示为「待索引」，不使用假数据冒充分类结果。
/// 第三阶段 Vision 分析完成后，此处将改为真实分类统计。
struct CategoriesView: View {
    private let plannedCategories: [(name: String, symbol: String)] = [
        ("人物", "person.2.fill"),
        ("动物", "cat.fill"),
        ("风景", "mountain.2.fill"),
        ("食物", "fork.knife"),
        ("游戏", "gamecontroller.fill"),
        ("建筑", "building.2.fill"),
        ("文档与截图", "doc.text.fill"),
        ("场景与颜色", "paintpalette.fill")
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("分类功能需要先完成本地 AI 索引")
                                .font(.subheadline.weight(.medium))
                            Text("Vision 图像分析将在第三阶段接入。索引完成后，这里会显示每个分类的真实照片数量与入口。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "hourglass")
                            .foregroundStyle(.tint)
                    }
                }

                Section("规划中的分类") {
                    ForEach(plannedCategories, id: \.name) { category in
                        Label(category.name, systemImage: category.symbol)
                            .foregroundStyle(.secondary)
                    }
                    .disabled(true)
                }
            }
            .navigationTitle("智能分类")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
