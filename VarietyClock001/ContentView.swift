import SwiftUI

struct ContentView: View {
    @State private var clocks: [ClockData] = [.defaultClock()]

    var body: some View {
        NavigationStack {
            Group {
                if clocks.isEmpty {
                    ContentUnavailableView(
                        "時計がありません",
                        systemImage: "clock",
                        description: Text("右上の＋ボタンで時計を追加できます。")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach($clocks) { $clock in
                                ClockCard(clock: $clock)
                            }
                            .onDelete(perform: deleteClocks)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("時計")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: addClock) {
                        Label("時計を追加", systemImage: "plus")
                    }
                }
            }
        }
    }

    private func addClock() {
        clocks.append(
            ClockData(
                name: "時計\(clocks.count + 1)",
                utcOffsetHours: 9
            )
        )
    }

    private func deleteClocks(at offsets: IndexSet) {
        clocks.remove(atOffsets: offsets)
    }
}

private struct ClockCard: View {
    @Binding var clock: ClockData

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(clock.name)
                    .font(.headline)

                Spacer()

                NavigationLink {
                    SettingDataA(clock: $clock)
                } label: {
                    Label("設定", systemImage: "gearshape")
                        .labelStyle(.iconOnly)
                }
                .accessibilityLabel("\(clock.name)の設定")
            }

            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(
                    context.date,
                    format: Date.FormatStyle()
                        .hour(
                            clock.uses24HourFormat
                                ? .twoDigits(amPM: .omitted)
                                : .twoDigits(amPM: .abbreviated)
                        )
                        .minute(.twoDigits)
                        .second(.twoDigits)
                )
                .font(.system(size: 48, weight: .medium, design: .rounded))
                .monospacedDigit()
                .environment(\.timeZone, clock.timeZone)
            }

            Text("\(clock.utcOffsetText)・\(clock.uses24HourFormat ? "24時間表示" : "12時間表示")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    ContentView()
}
