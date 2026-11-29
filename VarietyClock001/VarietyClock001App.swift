//
//  tmp01App.swift
//  tmp01
//
//  Created by Xcode2021 on 2026/11/21.
//

import SwiftUI

@main
struct VarietyClock001App: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(MyData())
        }
    }
}
