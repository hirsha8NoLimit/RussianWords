//
//  Word.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/21.
//

import SwiftData

// ロシア語の単語データを表すモデル
// @Modelを付けることで、SwiftDataを使って保存・取得できる
@Model
class Word {
    // ロシア語
    var russian: String
    
    // 日本語訳
    var japanese: String
    
    // 例文
    var example: String
    
    // お気に入り登録されているか
    var isFavorite: Bool = false
    
    // 日本語での読み方
    var japaneseReading: String = ""
    
    // 新しいWordを作成するときの初期値を設定
    init(
        russian: String,
        japanese: String,
        example: String,
        isFavorite: Bool = false
    ) {
        self.russian = russian
        self.japanese = japanese
        self.example = example
        self.isFavorite = isFavorite
        self.japaneseReading = ""
    }
}
