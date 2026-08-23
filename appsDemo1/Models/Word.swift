//
//  Word.swift
//  appsDemo1
//
//  Created by 染谷宙志 on 2026/06/21.
//

import SwiftData

@Model
class Word {
    var russian:String
    var japanese:String
    var example:String
    var isFavorite: Bool = false
    var japaneseReading: String = ""
    
    init(russian: String, japanese: String, example: String, isFavorite: Bool = false) {
            self.russian = russian
            self.japanese = japanese
            self.example = example
            self.isFavorite = isFavorite
            self.japaneseReading = ""
    }
}
