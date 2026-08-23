//
//  QuizView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/15.
//

import SwiftUI
import SwiftData

struct QuizView: View {
    @Query private var words: [Word]
    @State private var currentWord: Word?
    @State private var showingAnswer = false
    @State private var choices: [Word] = []
    @State private var selectedWord: Word?
    @State private var hasAnswered = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text("ロシア語クイズ")
                .font(.largeTitle)
                .bold()
            
            if let word = currentWord {
                Text(word.russian)
                    .font(.system(size: 40))
                    .bold()
                ForEach(choices) { choice in
                    Button {
                        selectedWord = choice
                    } label: {
                        Text(choice.japanese)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                choiceBackgroundColor(choice: choice, correctWord: word)
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(hasAnswered)
                }
                if !hasAnswered {
                    Button("解答する") {
                        hasAnswered = true
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(selectedWord == nil)
                    Button("答えを見る") {
                        showingAnswer = true
                    }
                    .buttonStyle(.borderedProminent)
                }

                // 正解・不正解
                if hasAnswered {
                    VStack(spacing: 12) {
                        if selectedWord?.id == word.id {
                            Text("✅ 正解！")
                                .font(.title2)
                                .bold()
                        } else {
                            Text("❌ 不正解")
                                .font(.title2)
                                .bold()
                            
                            Text("正解：\(word.japanese)")
                                .font(.title3)
                        }
                        Button("次の問題") {
                            createQuestion()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                if showingAnswer {
                    Text("正解：\(word.japanese)")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            } else {
                Text("単語がありません")
                    .font(.title2)
            }
        }
        .padding()
        .onAppear {
            createQuestion()
        }
    }
    func createQuestion() {
        guard let question = words.randomElement() else {
            return
        }
        currentWord = question
        let otherWords = words
            .filter { $0.id != question.id }
            .shuffled()
            .prefix(3)
        choices = Array(otherWords) + [question]
        choices.shuffle()
        selectedWord = nil
        showingAnswer = false
        hasAnswered = false
    }
    func choiceBackgroundColor(
        choice: Word,
        correctWord: Word
    ) -> Color {
        
        // 解答後
        if hasAnswered {
            
            // 正解の選択肢
            if choice.id == correctWord.id {
                return Color.green.opacity(0.35)
            }
            
            // 自分が選んだ不正解
            if choice.id == selectedWord?.id {
                return Color.red.opacity(0.35)
            }
            
            // その他
            return Color.gray.opacity(0.15)
        }
        
        // 解答前：自分が選択しているもの
        if choice.id == selectedWord?.id {
            return Color.gray.opacity(0.3)
        }
        
        // 解答前：未選択
        return Color.gray.opacity(0.15)
    }
}
