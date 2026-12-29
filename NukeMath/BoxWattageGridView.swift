//
//  BoxWattageGridView.swift
//  NukeMath
//
//  Created by Matthew Lonis on 12/15/26.
//

import SwiftUI

/// Chips for the wattage printed on the food box, plus an Other chip for any wattage not listed.
struct BoxWattageGridView: View {
    let options: [Int]
    @Binding var selection: Int

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @State private var isShowingOther = false

    /// Three columns, or two at accessibility text sizes so the labels stay readable.
    private var columns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: 10), count: count)
    }

    /// True when the selected wattage came from Other rather than one of the chips.
    private var isOtherSelected: Bool { !options.contains(selection) }

    /// Black reads best on orange, except in light mode with Increase Contrast, where the system orange is much darker.
    private var selectedTextColor: Color {
        colorScheme == .light && colorSchemeContrast == .increased ? .white : .black
    }

    /// "Other…", or the chosen wattage once there is one: "Other: 850W".
    private var otherTitle: Text {
        isOtherSelected
            ? Text("Other: \(selection, format: .number.grouping(.never))W")
            : Text("Other…")
    }

    var body: some View {
        VStack(spacing: 10) {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(options, id: \.self) { watts in
                    let isSelected = watts == selection
                    Button {
                        selection = watts
                    } label: {
                        chip(Text(verbatim: "\(watts)W"), isSelected: isSelected)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(watts) watts")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityIdentifier("boxWatts-\(watts)")
                }
            }

            Button {
                isShowingOther = true
            } label: {
                chip(otherTitle, isSelected: isOtherSelected)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isOtherSelected ? "Other wattage, \(selection) watts" : "Other wattage")
            .accessibilityAddTraits(isOtherSelected ? .isSelected : [])
            .accessibilityIdentifier("boxWatts-other")
        }
        .sensoryFeedback(.selection, trigger: selection)
        .sheet(isPresented: $isShowingOther) {
            OtherWattageView(selection: $selection)
        }
    }

    private func chip(_ title: Text, isSelected: Bool) -> some View {
        title
            .font(.headline)
            .monospacedDigit()
            .lineLimit(1)
            // Low enough for "1000W" to fit on a 320-point screen at the largest text size, even with Bold Text on.
            .minimumScaleFactor(0.6)
            .foregroundStyle(isSelected ? selectedTextColor : Color.primary)
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(
                isSelected ? Color.orange : Color(uiColor: .secondarySystemBackground),
                in: .rect(cornerRadius: 12)
            )
            .contentShape(.rect)
    }
}

#Preview("Chip selected") {
    @Previewable @State var selection = 1100
    BoxWattageGridView(options: [700, 800, 900, 1000, 1100, 1200], selection: $selection)
        .padding()
}

#Preview("Other selected") {
    @Previewable @State var selection = 850
    BoxWattageGridView(options: [700, 800, 900, 1000, 1100, 1200], selection: $selection)
        .padding()
}
