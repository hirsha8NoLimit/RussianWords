//
//  ContentView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/12.
//

import SwiftUI
import SwiftData

enum SortOption: String, CaseIterable {
    case russian = "ロシア語順"
    case japanese = "日本語順"
    case favorite = "お気に入り優先"
}

struct ContentView: View {
    @State private var showQuizWarning = false
    @State private var showQuiz = false
    @Query private var words: [Word]
    
    
    var body: some View {
        NavigationStack {
            SearchWordView()
                .navigationTitle("ロシア語単語帳")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        QuizButton(
                            showWarning: $showQuizWarning,
                            canStartQuiz: words.count >= 4
                        ) {
                            showQuiz = true
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink {
                            AddWordView()
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
                .navigationDestination(isPresented: $showQuiz) {
                    QuizView()
                }
         }
    }
}
struct QuizButton: View {
    @Binding var showWarning: Bool
    let canStartQuiz: Bool
    let startQuiz: () -> Void
    
    var body: some View {
        Button {
            if canStartQuiz {
                showWarning = false
                startQuiz()
            } else {
                showWarning = true
            }
        } label: {
            Text("クイズ")
        }
        .popover(
            isPresented: $showWarning,
            attachmentAnchor: .point(.bottom),
            arrowEdge: .top
        ) {
            VStack {
                Text("4択クイズには4個以上の単語が必要です")
                    .font(.body)
                    .foregroundStyle(.white)
                    .padding()
            }
            .presentationBackground(.orange.opacity(0.9))
            .presentationCompactAdaptation(.popover)
        }
    }
}
