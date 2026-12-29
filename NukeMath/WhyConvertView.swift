//
//  WhyConvertView.swift
//  NukeMath
//
//  Created by Matthew Lonis on 12/17/26.
//

import SwiftUI

/// Sheet explaining why cook times need converting, with food-safety tips and a disclaimer.
struct WhyConvertView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Microwave instructions are written for a specific wattage. If your microwave is less powerful than the one the box was tested with, the same time can leave food underheated in the middle, and that's where bacteria can survive. Nuke Math adjusts the time so your microwave delivers about the same amount of heat the box expects.")
                } header: {
                    header("Why convert cook times?", systemImage: "bolt.fill")
                }

                Section {
                    Text("Microwaves leave cold spots, especially in thick or frozen foods. Follow the box's directions to stir, rotate, or flip partway through, and let food stand for the time listed. Standing time is part of the cooking.")
                } header: {
                    header("Microwaves heat unevenly", systemImage: "circle.dotted")
                }

                Section {
                    Text("The only way to know food is safe is to check it. Make sure food reaches the internal temperature listed on the package. For leftovers and reheated foods, that's 165°F (74°C). A food thermometer takes out the guesswork.")
                } header: {
                    header("Check the temperature", systemImage: "thermometer.medium")
                }

                Section {
                    Text("**Times are estimates.** Nuke Math uses a simple ratio between wattages. Real results vary by microwave, food, and container.")
                    Text("**Big jumps are less accurate.** Converting between very different wattages (like 1200W to 700W) is less reliable. Check food early and add time in short bursts.")
                    Text("**Microwaves lose power with age.** Older microwaves can put out less power than their label says. If food often comes out underdone, try setting your microwave's wattage a little lower in Settings.")
                    Text("**Starting temperature matters.** Frozen, refrigerated, and room-temperature foods heat differently. Use the box time that matches how your food starts.")
                    Text("**Match the power level.** If the box says to cook at 50% power, set your microwave to 50% too, then use the converted time.")
                    Text("**Follow the package.** Nuke Math only adjusts the time. Always follow the package instructions and make sure food is cooked thoroughly to the internal temperature listed before eating.")
                } header: {
                    header("Good to know", systemImage: "exclamationmark.triangle")
                } footer: {
                    Text("Nuke Math is a convenience tool and does not guarantee food safety.")
                }
            }
            .navigationTitle("Why Convert?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .accessibilityIdentifier("whyConvertDoneButton")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// A section header with a small orange symbol before the title.
    private func header(_ title: LocalizedStringKey, systemImage: String) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(.orange)
        }
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            WhyConvertView()
        }
}
