//
//  AddWordView.swift
//  appsDemo1
//
//  Created by 染谷宙志 on 2026/06/21.
//

import SwiftUI
import SwiftData
import NaturalLanguage

struct AddWordView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var russian = ""
    @State private var japanese = ""
    @State private var example = ""
    
    var body: some View {
        Form {
            TextField("ロシア語", text: $russian)
            TextField("日本語", text: $japanese)
            TextField("例文", text: $example)
        }
        .navigationTitle("単語追加")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    let word = Word(russian: russian, japanese: japanese, example: example)
                    let reading = getJapaneseReading(japanese)
                    print("日本語：\(japanese)")
                    print("自動取得した読み：\(reading)")
                    word.japaneseReading = reading
                    modelContext.insert(word)
                    
                    do {
                        try modelContext.save()
                        print("保存成功")
                        
                    } catch {
                        print("保存失敗: \(error)")
                    }
                    dismiss()
                }
            }
        }
    }
}
func getJapaneseReading(_ text: String) -> String {
    let tagger = NLTagger(tagSchemes: [.tokenType])
    tagger.string = text

    let tokenizer = CFStringTokenizerCreate(
        nil,
        text as CFString,
        CFRange(location: 0, length: text.utf16.count),
        kCFStringTokenizerUnitWordBoundary,
        Locale(identifier: "ja_JP") as CFLocale
    )

    var result = ""

    var tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)

    while tokenType.rawValue != 0 {
        if let latin = CFStringTokenizerCopyCurrentTokenAttribute(
            tokenizer,
            kCFStringTokenizerAttributeLatinTranscription
        ) as? String {
            result += latin
        }

        tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
    }

    return result
}
#Preview {
    AddWordView()
    .modelContainer(for: Word.self)
}
