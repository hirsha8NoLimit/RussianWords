//
//  AddWordView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/21.
//

import SwiftUI
import SwiftData
import NaturalLanguage

struct AddWordView: View {
    // SwiftDataのデータ操作に使用するコンテキスト
    @Environment(\.modelContext) private var modelContext

    // 現在の画面を閉じるための環境値
    @Environment(\.dismiss) private var dismiss

    // 入力フォームの内容を保持する状態変数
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
                    // 入力された内容から新しいWordを生成
                    let word = Word(
                        russian: russian,
                        japanese: japanese,
                        example: example
                    )

                    // 日本語訳から読み方を自動取得
                    let reading = getJapaneseReading(japanese)

                    print("日本語：\(japanese)")
                    print("自動取得した読み：\(reading)")

                    word.japaneseReading = reading

                    // SwiftDataの保存対象として追加
                    modelContext.insert(word)

                    do {
                        // SwiftDataへ変更内容を保存
                        try modelContext.save()
                        print("保存成功")
                    } catch {
                        print("保存失敗: \(error)")
                    }

                    // 保存後に単語追加画面を閉じる
                    dismiss()
                }
            }
        }
    }
}

// 日本語文字列からローマ字読みを取得する関数
func getJapaneseReading(_ text: String) -> String {
    let tagger = NLTagger(tagSchemes: [.tokenType])
    tagger.string = text

    // 日本語文字列を単語単位で解析するTokenizerを作成
    let tokenizer = CFStringTokenizerCreate(
        nil,
        text as CFString,
        CFRange(location: 0, length: text.utf16.count),
        kCFStringTokenizerUnitWordBoundary,
        Locale(identifier: "ja_JP") as CFLocale
    )

    var result = ""

    // 最初の単語へ移動
    var tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)

    // 文字列の最後まで単語を順番に処理
    while tokenType.rawValue != 0 {
        // 現在の単語のローマ字表記を取得
        if let latin = CFStringTokenizerCopyCurrentTokenAttribute(
            tokenizer,
            kCFStringTokenizerAttributeLatinTranscription
        ) as? String {
            result += latin
        }

        // 次の単語へ移動
        tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
    }

    return result
}

#Preview {
    AddWordView()
        .modelContainer(for: Word.self)
}
