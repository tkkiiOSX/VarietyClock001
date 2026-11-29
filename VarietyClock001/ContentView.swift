//
//  ContentView.swift
//  tmp01
//
//  Created by Xcode2021 on 2026/11/21.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var myData: MyData
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("\(myData.dataA)")
                NavigationLink(destination: SettingDataA()) {
                    Text("設定")
                }
                Text("\(myData.dataB)")
                Text("\(myData.dataA + myData.dataB)")
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(MyData())
}
