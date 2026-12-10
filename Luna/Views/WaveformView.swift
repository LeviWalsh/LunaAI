import SwiftUI

struct WaveformView: View {
    let audioLevel: CGFloat
    private let barCount = 7

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<barCount, id: \.self) { index in
                WaveformBar(
                    audioLevel: audioLevel,
                    barIndex: index,
                    totalBars: barCount
                )
            }
        }
    }
}

struct WaveformBar: View {
    let audioLevel: CGFloat
    let barIndex: Int
    let totalBars: Int

    @State private var animatedLevel: CGFloat = 0.2

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [Theme.gold, Theme.goldLight]),
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
            .frame(width: 4, height: max(8, animatedLevel * 40))
            .onChange(of: audioLevel) { newLevel in
                let delay = Double(barIndex) * 0.03
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(.easeInOut(duration: 0.12)) {
                        let center = CGFloat(totalBars) / 2.0
                        let centerOffset = abs(CGFloat(barIndex) - center)
                        let scale = 1.0 - (centerOffset / CGFloat(totalBars) * 0.6)
                        animatedLevel = newLevel * scale + 0.2
                    }
                }
            }
    }
}
