import SwiftUI

struct RHBarData: Identifiable {
    let id: Int, name: String, value: Double, color: Color
}
struct RHBarChart: View {
    let data: [RHBarData]
    var spacing: CGFloat = 12
    var columnWidth: CGFloat = 44
    private let labelAreaHeight: CGFloat = 22

    var body: some View {
        if data.isEmpty {
            ContentUnavailableView("No Data", systemImage: "chart.bar")
        } else {
            let max = data.map(\.value).max() ?? 0
            ZStack(alignment: .bottom) {
                ScrollView(.horizontal) {
                    HStack(alignment: .bottom, spacing: spacing) {
                        ForEach(data) { bar in column(bar, max: max).id(bar.id) }
                    }
                    .frame(maxHeight: .infinity)
                    .scrollTargetLayout()
                }
                .scrollIndicators(.hidden)
                // Left-aligned snapping: .viewAligned aligns each column to the leading edge.
                .scrollTargetBehavior(.viewAligned)
                // One baseline across the full chart width, sitting at the bottom of the bars.
                Rectangle().fill(.secondary.opacity(0.35))
                    .frame(height: 1)
                    .padding(.bottom, labelAreaHeight)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    // Scale from the bottom: tallest bar = full height, others proportional.
    private func column(_ bar: RHBarData, max: Double) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(bar.color)
                .scaleEffect(y: max > 0 ? CGFloat(bar.value / max) : 0, anchor: .bottom)
            Text(bar.name)
                .font(.caption2)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: labelAreaHeight - 6, alignment: .top)
                .padding(.top, 6)
        }
        .frame(width: columnWidth)
    }
}
// Shared ids (0, 1, 2...) let SwiftUI animate height and color between datasets.
private func bars(_ names: [String], _ values: [Double], _ colors: [Color]) -> [RHBarData] {
    values.indices.map { RHBarData(id: $0, name: names[$0], value: values[$0], color: colors[$0]) }
}
private let datasets: [(name: String, bars: [RHBarData])] = [
    ("Chart A", bars(["Jan", "Feb", "Mar", "Apr"], [40, 90, 60, 100], [.red, .orange, .yellow, .green])),
    ("Chart B", bars((1...16).map { "W\($0)" }, [55, 25, 85, 45, 100, 35, 70, 60, 90, 30, 75, 50, 95, 40, 65, 80],
                     [.indigo, .blue, .cyan, .teal, .mint, .purple, .pink, .orange, .red, .yellow,
                      .green, .indigo, .blue, .cyan, .teal, .mint])),
    ("Chart C", bars(["Mon", "Tue", "Wed", "Thu", "Fri"], [100, 0, 50, 25, 75], [.pink, .purple, .indigo, .blue, .teal]))
]
struct RHChartScreen: View {
    @State private var selected = 0
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                RHBarChart(data: datasets[selected].bars).padding(.horizontal, 24)
                HStack(spacing: 12) {
                    ForEach(datasets.indices, id: \.self) { index in
                        Button(datasets[index].name) { withAnimation(.easeInOut(duration: 0.4)) { selected = index } }
                            .buttonStyle(.borderedProminent).tint(selected == index ? .accentColor : .gray)
                    }
                }
            }
            .padding(.vertical).navigationTitle("Chart")
        }
    }
}

#Preview {
    RHChartScreen()
}
