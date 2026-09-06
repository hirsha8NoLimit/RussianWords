//
//  QuizView.swift
//  appsDemo1
//
//  Created by Hirsha on 2026/08/15.
//

import SwiftUI
import SwiftData

struct QuizView: View {

    // SwiftDataから登録済みの単語を取得
    @Query private var words: [Word]

    // 現在出題している単語
    @State private var currentWord: Word?

    // 「答えを見る」が押されたかどうか
    @State private var showingAnswer = false

    // 4択として表示する選択肢
    @State private var choices: [Word] = []

    // ユーザーが選択した単語
    @State private var selectedWord: Word?

    // 解答済みかどうか
    @State private var hasAnswered = false

    var body: some View {
        VStack(spacing: 30) {
            Text("ロシア語クイズ")
                .font(.largeTitle)
                .bold()

            // 出題する単語が存在する場合
            if let word = currentWord {
                Text(word.russian)
                    .font(.system(size: 40))
                    .bold()

                // 4択の選択肢を表示
                ForEach(choices) { choice in
                    Button {
                        selectedWord = choice
                    } label: {
                        Text(choice.japanese)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                choiceBackgroundColor(
                                    choice: choice,
                                    correctWord: word
                                )
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    // 解答後は選択肢を変更できないようにする
                    .disabled(hasAnswered)
                }

                // 解答前のみ操作ボタンを表示
                if !hasAnswered {
                    Button("解答する") {
                        hasAnswered = true
                    }
                    .buttonStyle(.borderedProminent)

                    // 選択肢を選ぶまでは解答できない
                    .disabled(selectedWord == nil)

                    Button("答えを見る") {
                        showingAnswer = true
                    }
                    .buttonStyle(.borderedProminent)
                }

                // 解答後に正解・不正解を表示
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

                        // 次の問題を生成
                        Button("次の問題") {
                            createQuestion()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                // 「答えを見る」を押した場合に正解を表示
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

        // クイズ画面が表示されたときに最初の問題を生成
        .onAppear {
            createQuestion()
        }
    }

    // ランダムに問題と4択の選択肢を生成する
    func createQuestion() {

        // 単語が1件もない場合は何もしない
        guard let question = words.randomElement() else {
            return
        }

        currentWord = question

        // 正解以外からランダムに3件取得
        let otherWords = words
            .filter { $0.id != question.id }
            .shuffled()
            .prefix(3)

        // 不正解3件 + 正解1件で4択を作る
        choices = Array(otherWords) + [question]

        // 正解の位置が固定されないよう順番をシャッフル
        choices.shuffle()

        // 前の問題の状態をリセット
        selectedWord = nil
        showingAnswer = false
        hasAnswered = false
    }

    // 選択肢の状態に応じて背景色を決定する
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

            // ユーザーが選んだ不正解
            if choice.id == selectedWord?.id {
                return Color.red.opacity(0.35)
            }

            // その他の選択肢
            return Color.gray.opacity(0.15)
        }

        // 解答前：現在選択しているもの
        if choice.id == selectedWord?.id {
            return Color.gray.opacity(0.3)
        }

        // 解答前：未選択
        return Color.gray.opacity(0.15)
    }
}
