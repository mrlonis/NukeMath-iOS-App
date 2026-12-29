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

    /// The narrowest a wheel can be, before it is magnified, without cutting off "59 min".
    private static let minimumWheelWidth: CGFloat = 95

    /// 100 at the default text size, growing with Dynamic Type like text of about the wheels' size.
    /// Scaled values are rounded to whole pixels, so a base of 1 would grow in big jumps.
    @ScaledMetric(relativeTo: .title3) private var textPercent: CGFloat = 100

    /// How much to enlarge the wheels for the text size, before allowing for the width.
    private var textScale: CGFloat { min(max(textPercent / 100, 1), 1.8) }

    /// The height on screen. It grows less than the text, showing fewer rows, to leave room to scroll the page.
    private var height: CGFloat { 216 + (textScale - 1) * 80 }

    /// Wheel text ignores Dynamic Type and its rows have a fixed height, so the wheels are magnified instead.
    /// Limited on narrow screens so the text still fits with both wheels side by side.
    private func wheelScale(forWidth width: CGFloat) -> CGFloat {
        max(1, min(textScale, width / 2 / Self.minimumWheelWidth))
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = wheelScale(forWidth: proxy.size.width)
            wheels
                .frame(width: proxy.size.width / scale, height: height / scale)
                .scaleEffect(scale, anchor: .topLeading)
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
