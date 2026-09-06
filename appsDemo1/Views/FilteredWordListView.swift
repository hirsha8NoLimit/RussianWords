//
//  FilteredWordListView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/04.
//

import SwiftUI
import SwiftData

struct FilteredWordListView: View {

    // SwiftDataから検索条件に一致する単語を取得
    @Query private var words: [Word]

    // 親Viewから受け取る表示条件
    let sortOption: SortOption
    let searchText: String
    let showFavoritesOnly: Bool

    // SwiftDataの保存・削除などを行うためのコンテキスト
    @Environment(\.modelContext)
    private var modelContext

    // 現在表示しているページ番号
    @State private var currentPage = 1

    // 1ページに表示する単語数
    private let itemsPerPage = 5

    // 検索文字列に応じてSwiftDataの取得条件を設定
    init(
        searchText: String,
        sortOption: SortOption,
        showFavoritesOnly: Bool
    ) {
        self.searchText = searchText
        self.sortOption = sortOption
        self.showFavoritesOnly = showFavoritesOnly

        if searchText.isEmpty {
            // 検索文字列が空の場合はすべての単語を取得
            let predicate = #Predicate<Word> { word in
                true
            }

            _words = Query(filter: predicate)
        } else {
            // ロシア語または日本語に検索文字列を含む単語を取得
            let predicate = #Predicate<Word> { word in
                word.russian.contains(searchText) ||
                word.japanese.contains(searchText)
            }

            _words = Query(filter: predicate)
        }
    }

    // お気に入り表示が有効な場合はお気に入りだけに絞り込む
    private var filteredWords: [Word] {
        if showFavoritesOnly {
            return words.filter { word in
                word.isFavorite
            }
        } else {
            return words
        }
    }

    // 選択された並び替え方法に応じて単語一覧を並び替える
    var sortedWords: [Word] {
        switch sortOption {

        case .russian:
            // ロシア語のアルファベット順
            return filteredWords.sorted {
                $0.russian.localizedCompare($1.russian) == .orderedAscending
            }

        case .japanese:
            // 日本語の読み順
            return filteredWords.sorted {
                $0.japaneseReading.localizedCompare(
                    $1.japaneseReading
                ) == .orderedAscending
            }

        case .favorite:
            // お気に入りを先頭にし、
            // 同じ状態の場合はロシア語順に並び替える
            return filteredWords.sorted {
                if $0.isFavorite != $1.isFavorite {
                    return $0.isFavorite
                }

                return $0.russian.localizedCompare(
                    $1.russian
                ) == .orderedAscending
            }
        }
    }

    // 現在のページに表示する単語だけを取り出す
    private var pagedWords: [Word] {
        let startIndex = (currentPage - 1) * itemsPerPage
        let endIndex = min(
            startIndex + itemsPerPage,
            sortedWords.count
        )

        // 表示対象がない場合は空配列を返す
        guard startIndex < sortedWords.count else {
            return []
        }

        return Array(sortedWords[startIndex..<endIndex])
    }

    // 総ページ数を計算
    private var totalPages: Int {
        max(
            1,
            Int(
                ceil(
                    Double(sortedWords.count) /
                    Double(itemsPerPage)
                )
            )
        )
    }

    // 過去に登録済みで日本語読みが空の単語に読みを補完する
    private func updateJapaneseReadings() {
        var needsSave = false

        for word in words {
            if word.japaneseReading.isEmpty {
                word.japaneseReading = getJapaneseReading(word.japanese)
                needsSave = true
            }
        }

        // 更新対象があった場合のみSwiftDataへ保存
        if needsSave {
            do {
                try modelContext.save()
            } catch {
                print("読みの更新に失敗: \(error)")
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {

            // 現在のページに該当する単語一覧を表示
            List {
                ForEach(pagedWords) { word in
                    HStack {

                        // お気に入り状態を切り替えるボタン
                        Button {
                            word.isFavorite.toggle()
                            try? modelContext.save()
                        } label: {
                            Image(
                                systemName:
                                    word.isFavorite
                                    ? "star.fill"
                                    : "star"
                            )
                            .foregroundStyle(
                                word.isFavorite
                                ? .yellow
                                : .gray
                            )
                        }
                        .buttonStyle(.plain)

                        // 単語詳細画面へのリンク
                        NavigationLink {
                            WordDetailView(word: word)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(word.russian)
                                    .font(.headline)

                                Text(word.japanese)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)

                                Text(word.example)
                                    .font(.caption2)
                            }
                        }
                    }
                }

                // スワイプ削除
                .onDelete { indexSet in
                    for index in indexSet {
                        let word = pagedWords[index]
                        modelContext.delete(word)
                    }

                    try? modelContext.save()
                }
            }

            // 2ページ以上ある場合のみページ切り替えUIを表示
            if totalPages > 1 {
                HStack(spacing: 8) {

                    Button("先頭へ") {
                        currentPage = 1
                    }
                    .disabled(currentPage == 1)
                    .padding(.vertical, 8)

                    Button("前へ") {
                        currentPage -= 1
                    }
                    .disabled(currentPage == 1)
                    .padding(.vertical, 8)

                    // ページ番号ボタン
                    ForEach(1...totalPages, id: \.self) { page in
                        Button {
                            currentPage = page
                        } label: {
                            Text("\(page)")
                                .fontWeight(
                                    currentPage == page
                                    ? .bold
                                    : .regular
                                )
                                .frame(
                                    minWidth: 28,
                                    minHeight: 36
                                )
                        }
                        .disabled(currentPage == page)
                    }

                    Button("次へ") {
                        currentPage += 1
                    }
                    .disabled(currentPage == totalPages)
                    .padding(.vertical, 8)
                }
                .font(.body)
                .padding(.vertical, 12)
            }
        }

        // データ件数の変化でページ数が減った場合、
        // 存在する最後のページへ移動する
        .onChange(of: totalPages) { _, newTotalPages in
            if currentPage > newTotalPages {
                currentPage = newTotalPages
            }
        }

        // 検索条件が変わったら1ページ目へ戻す
        .onChange(of: searchText) { _, _ in
            currentPage = 1
        }

        // 並び替え条件が変わったら1ページ目へ戻す
        .onChange(of: sortOption) { _, _ in
            currentPage = 1
        }

        // お気に入り表示条件が変わったら1ページ目へ戻す
        .onChange(of: showFavoritesOnly) { _, _ in
            currentPage = 1
        }

        // 画面表示時に未設定の日本語読みを補完
        .onAppear {
            updateJapaneseReadings()
        }
    }
}
