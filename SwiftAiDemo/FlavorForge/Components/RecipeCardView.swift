//
//  RecipeCardView.swift
//  SwiftAiDemo
//
//  Created by Nilesh Teji on 21/05/26.
//

import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    let nutritionText: String?
    let pairingText: String?
    let isResponding: Bool
    let isLoadingExtras: Bool
    let loadingStatusText: String?
    
    var body: some View {
        VStack(spacing: 0) {
            // Hero image placeholder
            imageHeader
            
            VStack(alignment: .leading, spacing: 20) {
                // Title
                titleSection
                
                // Metadata badges
                badgesSection
                
                // Description
                if !recipe.description.isEmpty {
                    descriptionSection
                        .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .bottom)), removal: .opacity))
                } else if isResponding {
                    loadingSection(title: "About", lines: 3)
                        .transition(.opacity)
                }
                
                // Ingredients
                if !recipe.ingredients.isEmpty {
                    ingredientsSection
                        .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.98)), removal: .opacity))
                } else if isResponding {
                    loadingSection(title: "Ingredients", lines: 4)
                        .transition(.opacity)
                }
                
                // Steps
                if !recipe.steps.isEmpty {
                    stepsSection
                        .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .bottom)), removal: .opacity))
                } else if isResponding {
                    loadingSection(title: "Instructions", lines: 4)
                        .transition(.opacity)
                }
                
                // Extras
                if nutritionText != nil || pairingText != nil || isLoadingExtras {
                    extrasSection
                }
            }
            .padding(20)
        }
        .background(Color(.white))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 8)
        .padding(.horizontal)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.title)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.description)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.cookingTime)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.servings)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.ingredients.count)
        .animation(.spring(response: 0.45, dampingFraction: 0.86), value: recipe.steps.count)
        .animation(.easeInOut(duration: 0.25), value: nutritionText)
        .animation(.easeInOut(duration: 0.25), value: pairingText)
    }
    
    // MARK: - Hero Image
    private var imageHeader: some View {
        ZStack {
            // Abstract gradient background
            RoundedRectangle(cornerRadius: 24)
                .fill(cuisineGradient)
                .frame(height: 180)
                .overlay(
                    Image(systemName: cuisineIcon)
                        .font(.system(size: 72))
                        .foregroundStyle(.white.opacity(0.3))
                )
            
            // Shimmer overlay while responding
            if isResponding {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [.clear, .white.opacity(0.15), .clear]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 180)
                    .shimmerEffect()
            }
        }
    }
    
    // MARK: - Title
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !recipe.title.isEmpty {
                Text(recipe.title)
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            } else if isResponding {
                HStack(spacing: 8) {
                    Text(loadingStatusText ?? "Generating")
                        .font(.title2.bold())
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                    ProgressView()
                        .scaleEffect(0.75)
                        .tint(.orange)
                }
                .padding(.vertical, 4)
                .transition(.opacity)
            }
        }
    }
    
    // MARK: - Metadata Badges
    private var badgesSection: some View {
        HStack(spacing: 12) {
            if !recipe.cookingTime.isEmpty {
                Badge(icon: "clock.fill", text: recipe.cookingTime, color: .blue)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
            if recipe.servings > 0 {
                Badge(icon: "person.2.fill", text: "\(recipe.servings) servings", color: .green)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
            if isResponding {
                Badge(icon: "sparkles", text: loadingStatusText ?? "Generating...", color: .orange)
                    .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
        }
        .padding(.vertical, 2)
    }
    
    // MARK: - Description
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("About")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            
            Text(recipe.description)
                .font(.body)
                .foregroundStyle(.primary)
                .lineSpacing(2)
        }
    }
    
    // MARK: - Ingredients
    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "basket.fill", title: "Ingredients", count: recipe.ingredients.count)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
                ForEach(Array(recipe.ingredients.enumerated()), id: \.offset) { index, ingredient in
                    HStack(alignment: .top, spacing: 6) {
                        Text("•")
                            .foregroundStyle(.orange)
                            .font(.subheadline.weight(.bold))
                        
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ingredient.name)
                                .font(.subheadline.weight(.medium))
                            Text(ingredient.quantity)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 2)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemFill).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Steps
    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "list.number", title: "Instructions", count: recipe.steps.count)
            
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(
                                Circle()
                                    .fill(LinearGradient(colors: [.orange, .red.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            )
                        
                        Text(step.instruction)
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemFill).opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    // MARK: - Extras
    private var extrasSection: some View {
        VStack(spacing: 12) {
            if let nutrition = nutritionText {
                extraCard(icon: "chart.bar.fill", iconColor: .green, title: "Nutrition", content: nutrition)
            } else if isLoadingExtras {
                loadingExtraCard(icon: "chart.bar.fill", title: "Nutrition")
            }
            
            if let pairing = pairingText {
                extraCard(icon: "wineglass.fill", iconColor: .purple, title: "Pairing", content: pairing)
            } else if isLoadingExtras {
                loadingExtraCard(icon: "wineglass.fill", title: "Pairing")
            }
        }
    }
    
    // MARK: - Helper Views
    private func sectionHeader(icon: String, title: String, count: Int) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.orange)
            Text(title)
                .font(.headline.weight(.semibold))
            Spacer()
            Text("\(count)")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color(.tertiarySystemFill))
                .clipShape(Capsule())
        }
    }
    
    private func loadingSection(title: String, lines: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(0..<lines, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 10)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(.tertiarySystemFill),
                                    Color(.secondarySystemFill).opacity(0.9),
                                    Color(.tertiarySystemFill)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: index == lines - 1 ? 220 : 280, height: 14)
                }
            }
            .shimmerEffect()
        }
        .padding()
        .background(Color(.secondarySystemFill).opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func extraCard(icon: String, iconColor: Color, title: String, content: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 36, height: 36)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(content)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemFill).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func loadingExtraCard(icon: String, title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 36, height: 36)
                .background(Color(.tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text("Analyzing...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            
            ProgressView()
                .scaleEffect(0.8)
        }
        .padding()
        .background(Color(.secondarySystemFill).opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .transition(.opacity)
    }
    
    // MARK: - Computed
    private var cuisineGradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [.orange, .red.opacity(0.7)]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var cuisineIcon: String {
        // Could be extended to detect actual cuisine
        "fork.knife"
    }
}

// MARK: - Badge
struct Badge: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption2.weight(.semibold))
                .contentTransition(.numericText())
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
    }
}

// MARK: - Shimmer
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -1
    @State private var opacity: Double = 0.72
    
    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .overlay {
                GeometryReader { geo in
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .white.opacity(0.9), location: 0.5),
                            .init(color: .clear, location: 1)
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .rotationEffect(.degrees(8))
                    .offset(x: phase * geo.size.width)
                    .blendMode(.screen)
                }
                .mask(content)
            }
            .onAppear {
                withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
                    phase = 1.6
                }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    opacity = 1
                }
            }
    }
}

extension View {
    func shimmerEffect() -> some View {
        modifier(ShimmerModifier())
    }
}

#Preview {
    ScrollView {
        RecipeCardView(
            recipe: Recipe(
                title: "Spicy Thai Basil Chicken",
                description: "A fragrant and fiery stir-fry bursting with Thai basil, chilies, and garlic. Served over jasmine rice for a complete meal.",
                cookingTime: "25 minutes",
                servings: 2,
                ingredients: [
                    Ingredient(quantity: "300g", name: "chicken thigh"),
                    Ingredient(quantity: "1 cup", name: "Thai basil leaves"),
                    Ingredient(quantity: "3 cloves", name: "garlic")
                ],
                steps: [
                    Step(instruction: "Mince garlic and chilies. Prepare all ingredients before cooking."),
                    Step(instruction: "Heat oil in a wok over high heat until smoking.")
                ]
            ),
            nutritionText: "Estimated per serving: 420 kcal, 32g protein, 15g carbs, 8g fat.",
            pairingText: "Pairing: Gewürztraminer or Thai iced tea with lime. This complements the fragrant basil and chili heat.",
            isResponding: false,
            isLoadingExtras: false,
            loadingStatusText: nil
        )
        .padding(.vertical)
    }
}
