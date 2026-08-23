//
//  SearchWordView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/04.
//

import SwiftUI
import SwiftData


struct SearchWordView: View {
    @State private var searchText = ""
    @State private var showFavoritesOnly = false
    @State private var sortOption: SortOption = .russian
    
    var body: some View {
        VStack {
            TextField(
                "ロシア語・日本語で検索",
                text: $searchText
            )
            .textFieldStyle(.roundedBorder)
            .padding()
            Picker("表示", selection: $showFavoritesOnly) {
                Text("すべて")
                    .tag(false)

                Text("★お気に入り")
                    .tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            Picker("並び替え", selection: $sortOption) {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Text(option.rawValue)
                        .tag(option)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            FilteredWordListView(
                searchText: searchText,
                sortOption: sortOption,
                showFavoritesOnly: showFavoritesOnly
            )
        }
    }
}
