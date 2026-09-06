//
//  appsDemo1App.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/12.
//

import SwiftUI
import SwiftData

// アプリのエントリーポイント
@main
struct appsDemo1App: App {
    var body: some Scene {
        WindowGroup {
            // アプリ起動時に最初に表示する画面
            ContentView()
                // 端末の設定に関係なくライトモードで表示
                .preferredColorScheme(.light)
        }
        // WordモデルをSwiftDataの保存対象として登録
        .modelContainer(for: Word.self)
    }
}
