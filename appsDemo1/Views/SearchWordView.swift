//
//  SearchWordView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/04.
//

import SwiftUI
import SwiftData

struct SearchWordView: View {

    // 検索欄に入力された文字列
    @State private var searchText = ""

    // お気に入りのみ表示するかどうか
    @State private var showFavoritesOnly = false

    // 現在選択されている並び替え方法
    @State private var sortOption: SortOption = .russian

    var body: some View {
        VStack {

            // ロシア語・日本語の検索文字列を入力
            TextField(
                "ロシア語・日本語で検索",
                text: $searchText
            )
            .textFieldStyle(.roundedBorder)
            .padding()

            // すべて表示／お気に入りのみ表示を切り替える
            Picker("表示", selection: $showFavoritesOnly) {
                Text("すべて")
                    .tag(false)

                Text("★お気に入り")
                    .tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // 単語一覧の並び替え方法を選択
            Picker("並び替え", selection: $sortOption) {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Text(option.rawValue)
                        .tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // 検索・絞り込み・並び替え条件を単語一覧へ渡す
            FilteredWordListView(
                searchText: searchText,
                sortOption: sortOption,
                showFavoritesOnly: showFavoritesOnly
            )
        }
    }
}
