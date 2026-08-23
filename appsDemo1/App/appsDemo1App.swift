//
//  appsDemo1App.swift
//  appsDemo1
//
//  Created by 染谷宙志 on 2026/06/12.
//

import SwiftUI
import SwiftData

@main
struct appsDemo1App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Word.self)
    }
}
