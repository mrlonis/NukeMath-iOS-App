//
//  BoxTimePickerView.swift
//  NukeMath
//
//  Created by Matthew Lonis on 12/15/26.
//

import SwiftUI

/// Minute and second wheels for the time printed on the food box.
struct BoxTimePickerView: View {
    private static let minuteOptions = Array(0...59)
    private static let secondOptions = Array(stride(from: 0, through: 55, by: 5))

    @Binding var minutes: Int
    @Binding var seconds: Int

    /// How much Dynamic Type enlarges text of about the wheels' size: 1 at the default text size.
    @ScaledMetric(relativeTo: .title3) private var textScale: CGFloat = 1

    /// Wheel text ignores Dynamic Type and its rows have a fixed height, so the wheels are magnified instead.
    /// Clamped so both wheels still fit side by side on the narrowest iPhone.
    private var wheelScale: CGFloat { min(max(textScale, 1), 1.8) }

    /// The height on screen. It grows less than the text, showing fewer rows, to leave room to scroll the page.
    private var height: CGFloat { 216 + (wheelScale - 1) * 80 }

    var body: some View {
        GeometryReader { proxy in
            wheels
                .frame(width: proxy.size.width / wheelScale, height: height / wheelScale)
                .scaleEffect(wheelScale, anchor: .topLeading)
        }
        .frame(height: height)
        .sensoryFeedback(.selection, trigger: minutes)
        .sensoryFeedback(.selection, trigger: seconds)
    }

    private var wheels: some View {
        HStack(spacing: 0) {
            Picker("Minutes", selection: $minutes) {
                ForEach(Self.minuteOptions, id: \.self) { minute in
                    Text("\(minute) min")
                        .accessibilityLabel(CookTimeFormatter.spoken(minute * 60))
                        .tag(minute)
                }
            }
            .pickerStyle(.wheel)
            // Side-by-side wheels steal each other's touches unless each one gets
            // an equal, flexible share of the width and is clipped to it.
            .frame(maxWidth: .infinity)
            .clipped()
            .accessibilityIdentifier("boxMinutes")

            Picker("Seconds", selection: $seconds) {
                ForEach(Self.secondOptions, id: \.self) { second in
                    Text("\(second) sec")
                        .accessibilityLabel(CookTimeFormatter.spoken(second))
                        .tag(second)
                }
            }
            .pickerStyle(.wheel)
            .frame(maxWidth: .infinity)
            .clipped()
            .accessibilityIdentifier("boxSeconds")
        }
    }
}

#Preview {
    @Previewable @State var minutes = 4
    @Previewable @State var seconds = 0
    BoxTimePickerView(minutes: $minutes, seconds: $seconds)
        .padding()
}

#Preview("Largest text") {
    @Previewable @State var minutes = 59
    @Previewable @State var seconds = 55
    BoxTimePickerView(minutes: $minutes, seconds: $seconds)
        .padding()
        .dynamicTypeSize(.accessibility5)
}
