//
//  WordDetailView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/21.
//

import SwiftUI
import SwiftData

struct WordDetailView: View {

    // 一覧画面から受け取ったWordを編集可能な状態で扱う
    @Bindable var word: Word

    // SwiftDataの変更内容を保存するためのコンテキスト
    @Environment(\.modelContext) private var modelContext

    // 編集画面を閉じるための環境値
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {

            // ロシア語を編集
            Section("単語") {
                TextField("ロシア語", text: $word.russian)
            }

            // 日本語訳を編集
            Section("意味") {
                TextField("日本語", text: $word.japanese)
            }

            // 例文を編集
            Section("例文") {
                TextField(
                    "例文",
                    text: $word.example,
                    axis: .vertical
                )
                .lineLimit(3...6)
            }
        }
        .navigationTitle("編集")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {

                    // 編集したWordの変更内容をSwiftDataへ保存
                    try? modelContext.save()

                    // 保存後に編集画面を閉じる
                    dismiss()
                }
            }
        }
    }
}
