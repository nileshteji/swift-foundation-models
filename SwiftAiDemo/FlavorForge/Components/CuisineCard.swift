//
//  CuisineCard.swift
//  SwiftAiDemo
//

import SwiftUI

struct CuisineCard: View {
    let cuisine: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.largeTitle)
                    .foregroundColor(isSelected ? .white : color)
                Text(cuisine)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(maxWidth: .infinity, minHeight: 112)
            .background(isSelected ? color : Color(.secondarySystemFill))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: isSelected ? color.opacity(0.35) : .clear, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
