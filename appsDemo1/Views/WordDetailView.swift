//
//  WordDetailView.swift
//  appsDemo1
//
//  Created by 染谷宙志 on 2026/06/21.
//

import SwiftUI
import SwiftData

struct WordDetailView: View {
    @Bindable var word: Word
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section("単語") {
                TextField("ロシア語", text: $word.russian)
            }
            Section("意味") {
                TextField("日本語", text: $word.japanese)
            }
            Section("例文") {
                TextField("例文", text: $word.example, axis: .vertical)
                    .lineLimit(3...6)
            }
        }
        .navigationTitle("編集")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
    }
}
