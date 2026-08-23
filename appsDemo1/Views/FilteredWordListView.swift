//
//  FilteredWordListView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/04.
//

import SwiftUI
import SwiftData


struct FilteredWordListView: View {
    @Query private var words: [Word]
    let sortOption: SortOption
    let searchText: String
    let showFavoritesOnly: Bool
    @Environment(\.modelContext)
    private var modelContext
    @State private var currentPage = 1
    private let itemsPerPage = 5

    init(searchText: String, sortOption: SortOption, showFavoritesOnly: Bool) {
        self.searchText = searchText
        self.sortOption = sortOption
        self.showFavoritesOnly = showFavoritesOnly
        
        if searchText.isEmpty {
            let predicate = #Predicate<Word> { word in
                true
            }
            _words = Query(filter: predicate)
        } else {
            let predicate = #Predicate<Word> { word in
                word.russian.contains(searchText) ||
                word.japanese.contains(searchText)
            }
            _words = Query(filter: predicate)
        }
    }
    private var filteredWords: [Word] {
        if showFavoritesOnly {
            return words.filter { word in
                word.isFavorite
            }
        } else {
            return words
        }
    }
    var sortedWords: [Word] {
        switch sortOption {
        case .russian:
            return filteredWords.sorted {
                $0.russian.localizedCompare($1.russian) == .orderedAscending
            }

        case .japanese:
            return filteredWords.sorted {
                    $0.japaneseReading.localizedCompare(
                        $1.japaneseReading
                    ) == .orderedAscending
                }

        case .favorite:
            return filteredWords.sorted {
                if $0.isFavorite != $1.isFavorite {
                    return $0.isFavorite
                }

                return $0.russian.localizedCompare($1.russian) == .orderedAscending
            }
        }
    }
    private var pagedWords: [Word] {
        let startIndex = (currentPage - 1) * itemsPerPage
        let endIndex = min(startIndex + itemsPerPage, sortedWords.count)

        guard startIndex < sortedWords.count else {
            return []
        }

        return Array(sortedWords[startIndex..<endIndex])
    }
    private var totalPages: Int {
        max(1, Int(ceil(Double(sortedWords.count) / Double(itemsPerPage))))
    }
    private func updateJapaneseReadings() {
        var needsSave = false

        for word in words {
            if word.japaneseReading.isEmpty {
                word.japaneseReading = getJapaneseReading(word.japanese)
                needsSave = true
            }
        }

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
            List {
                ForEach(pagedWords) { word in
                    HStack {
                        Button {
                            word.isFavorite.toggle()
                            try? modelContext.save()
                        } label: {
                            Image(systemName: word.isFavorite ? "star.fill" : "star")
                                .foregroundStyle(word.isFavorite ? .yellow : .gray)
                        }
                        .buttonStyle(.plain)
                        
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
                .onDelete { indexSet in
                    for index in indexSet {
                        let word = pagedWords[index]
                        modelContext.delete(word)
                    }
                    
                    try? modelContext.save()
                }
            }
            // 2ページ以上あるときだけ表示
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

                    ForEach(1...totalPages, id: \.self) { page in
                        Button {
                            currentPage = page
                        } label: {
                            Text("\(page)")
                                .fontWeight(
                                    currentPage == page ? .bold : .regular
                                )
                                .frame(minWidth: 28, minHeight: 36)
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
        .onChange(of: totalPages) { _, newTotalPages in
            if currentPage > newTotalPages {
                currentPage = newTotalPages
            }
        }
        .onChange(of: searchText) { _, _ in
            currentPage = 1
        }
        .onChange(of: sortOption) { _, _ in
            currentPage = 1
        }
        .onChange(of: showFavoritesOnly) { _, _ in
            currentPage = 1
        }
        .onAppear {
            updateJapaneseReadings()
        }
    }
}
