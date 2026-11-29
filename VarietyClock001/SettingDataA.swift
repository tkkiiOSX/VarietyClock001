import SwiftUI

struct SettingDataA: View {
    @Binding var clock: ClockData

    var body: some View {
        Form {
            Section("時計") {
                TextField("時計の名前", text: $clock.name)
            }

            Section("時差") {
                Stepper(value: $clock.utcOffsetHours, in: -12...14) {
                    HStack {
                        Text("UTCからの時差")
                        Spacer()
                        Text(clock.utcOffsetText)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("表示") {
                Toggle("24時間表示", isOn: $clock.uses24HourFormat)
            }
        }
        .navigationTitle("時計の設定")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingDataA(clock: .constant(.defaultClock()))
}
