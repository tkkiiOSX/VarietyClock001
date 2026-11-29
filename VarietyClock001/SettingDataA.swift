//
//  SwiftUIView.swift
//  tmp01
//
//  Created by Xcode2021 on 2026/11/21.
//

import SwiftUI

struct SettingDataA: View {
    @EnvironmentObject var myData: MyData
    var body: some View {
        Stepper(value: $myData.dataA) {
            Text("\(myData.dataA)")
        }
    }
}
