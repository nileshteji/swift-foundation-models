//
//  IngredientChip.swift
//  SwiftAiDemo
//

import SwiftUI

struct IngredientChip: View {
    let label: String
    let isSelected: Bool
    var isCustom: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                if isCustom {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? (isCustom ? Color.red.opacity(0.15) : Color.orange.opacity(0.15)) : Color(.tertiarySystemFill))
            .foregroundStyle(isSelected ? (isCustom ? .red : .orange) : .secondary)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? (isCustom ? Color.red.opacity(0.3) : Color.orange.opacity(0.3)) : .clear, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}
