import SwiftUI

/// AI 搜索页（第一、二阶段状态）。
/// 如实呈现：索引引擎尚未建立，输入框与示例可交互，但不会伪造搜索结果。
/// 第三阶段将接入 Vision + Core ML 本地索引后启用真实检索。
struct SearchView: View {
    @State private var query = ""
    @State private var showIndexPendingAlert = false

    private let examples = [
        "找出蓝紫色、带有游戏角色的桌面照片",
        "去年拍摄的蓝色天空照片",
        "包含猫咪的所有照片",
        "拍摄于厦门的照片",
        "包含「会议」文字的截图",
        "最清晰、适合分享的照片"
    ]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                SearchField(text: $query, onSubmit: { showIndexPendingAlert = true })
                    .padding(.horizontal)
                    .disabled(true)

                VStack(alignment: .leading, spacing: 12) {
                    Label("试试这样问", systemImage: "sparkles")
                        .font(.headline)

                    ForEach(examples, id: \.self) { example in
                        Button {
                            query = example
                            showIndexPendingAlert = true
                        } label: {
                            Text(example)
                                .font(.subheadline)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .tint(.primary)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 12)
            .navigationTitle("AI 搜索")
            .navigationBarTitleDisplayMode(.inline)
            .alert("索引尚未建立", isPresented: $showIndexPendingAlert) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text("AI 语义索引将在第三阶段（本地 AI 分析）接入后可用。当前版本不会伪造搜索结果。")
            }
        }
    }
}

private struct SearchField: View {
    @Binding var text: String
    let onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("用一句话描述你想找的照片", text: $text)
                .onSubmit(onSubmit)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}
