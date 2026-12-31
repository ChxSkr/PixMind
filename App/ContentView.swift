import SwiftUI

/// 应用主框架：四个底部 Tab。
/// AI 搜索 / 智能分类在第一、二阶段为真实占位（如实说明，未建立索引前不提供假数据）。
struct ContentView: View {
    var body: some View {
        TabView {
            GalleryView()
                .tabItem { Label("相册", systemImage: "photo.on.rectangle.angled") }

            SearchView()
                .tabItem { Label("AI 搜索", systemImage: "text.magnifyingglass") }

            CategoriesView()
                .tabItem { Label("智能分类", systemImage: "square.grid.2x2.fill") }

            SettingsView()
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
        }
    }
}

#Preview {
    ContentView()
}
