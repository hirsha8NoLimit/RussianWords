//
//  ContentView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/06/12.
//

import SwiftUI
import SwiftData

// 単語一覧の並び替え方法
enum SortOption: String, CaseIterable {
    case russian = "ロシア語順"
    case japanese = "日本語順"
    case favorite = "お気に入り優先"
}

struct ContentView: View {
    // クイズ開始条件を満たしていない場合の警告表示
    @State private var showQuizWarning = false

    // クイズ画面への遷移状態
    @State private var showQuiz = false

    // SwiftDataから保存済みの単語一覧を取得
    @Query private var words: [Word]

    var body: some View {
        NavigationStack {
            SearchWordView()
                .navigationTitle("ロシア語単語帳")
                .toolbar {
                    // 左上にクイズボタンを表示
                    ToolbarItem(placement: .topBarLeading) {
                        QuizButton(
                            showWarning: $showQuizWarning,
                            canStartQuiz: words.count >= 4
                        ) {
                            showQuiz = true
                        }
                    }

                    // 右上に単語追加画面へのボタンを表示
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink {
                            AddWordView()
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }

                // showQuizがtrueになったときQuizViewへ遷移
                .navigationDestination(isPresented: $showQuiz) {
                    QuizView()
                }
        }
    }
}

// クイズ開始ボタン
// 単語が4件以上ある場合のみクイズ画面へ遷移する
struct QuizButton: View {
    // ContentView側の警告表示状態を受け取る
    @Binding var showWarning: Bool

    // クイズを開始できるかどうか
    let canStartQuiz: Bool

    // クイズ開始時に実行する処理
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

        // 単語が4件未満の場合に警告をポップオーバー表示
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
