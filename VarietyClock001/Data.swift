//
//  Data.swift
//  tmp01
//
//  Created by Xcode2021 on 2026/11/21.
//

import SwiftUI
import Combine

class MyData: ObservableObject {
    @Published var dataA: Int = 0
    @Published var dataB: Int = 0
}
