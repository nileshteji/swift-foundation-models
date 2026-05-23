//
//  FlavorForgeInputView.swift
//  SwiftAiDemo
//

import SwiftUI

struct FlavorForgeInputView: View {
    var viewModel: FlavorForgeViewModel

    private var isLoading: Bool {
        viewModel.isGenerating
    }

    var body: some View {
        VStack(spacing: 32) {
            headerBanner
            cuisineGrid
            dietSelector
            ingredientSelector
            generateButton
        }
        .padding(.horizontal)
        .padding(.vertical, 20)
    }

    private var headerBanner: some View {
        VStack(spacing: 8) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.orange.gradient)
            Text("FlavorForge")
                .font(.largeTitle.bold())
            Text("Pick a cuisine, select ingredients, and let Apple Intelligence cook something up")
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var cuisineGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Cuisine")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(FlavorForgeCatalog.cuisines) { cuisine in
                    CuisineCard(
                        cuisine: cuisine.name,
                        icon: cuisine.icon,
                        color: cuisine.color,
                        isSelected: viewModel.selectedCuisine == cuisine.name
                    ) {
                        viewModel.selectedCuisine = cuisine.name
                    }
                }
            }
        }
    }

    private var dietSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Dietary Preference")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(FlavorForgeCatalog.diets, id: \.self) { diet in
                        Button {
                            viewModel.selectedDiet = diet
                        } label: {
                            Text(diet)
                                .font(.subheadline.weight(.medium))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(viewModel.selectedDiet == diet ? Color.orange : Color(.tertiarySystemFill))
                                .foregroundStyle(viewModel.selectedDiet == diet ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var ingredientSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Available Ingredients")
            FlowLayout(spacing: 12) {
                ForEach(FlavorForgeCatalog.ingredientOptions, id: \.self) { ingredient in
                    IngredientChip(
                        label: ingredient,
                        isSelected: viewModel.selectedIngredients.contains(ingredient)
                    ) {
                        viewModel.toggleIngredient(ingredient)
                    }
                }
            }
        }
    }

    private var generateButton: some View {
        Button {
            viewModel.generate()
        } label: {
            HStack(spacing: 8) {
                if viewModel.isGenerating {
                    ProgressView().tint(.white)
                }
                Text(isLoading ? "Generating Recipe..." : "Generate Recipe")
                    .font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(viewModel.canGenerate ? Color.orange : Color(.white))
            .foregroundStyle(.white)
            .clipShape(Capsule())
        }
        .disabled(!viewModel.canGenerate)
        .padding(.top, 8)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.title3.weight(.bold))
            .foregroundStyle(.primary)
    }
}

struct FlavorForgeCuisineOption: Identifiable {
    let name: String
    let icon: String
    let color: Color

    var id: String { name }
}

enum FlavorForgeCatalog {
    static let cuisines: [FlavorForgeCuisineOption] = [
        .init(name: "Italian", icon: "fork.knife", color: .orange),
        .init(name: "Japanese", icon: "fish.fill", color: .red),
        .init(name: "Mexican", icon: "flame.fill", color: .green),
        .init(name: "Indian", icon: "leaf", color: .orange),
        .init(name: "Mediterranean", icon: "sun.max", color: .teal),
        .init(name: "Thai", icon: "fork.knife.circle", color: .pink)
    ]

    static let diets = ["None", "Vegetarian", "Vegan", "Gluten-Free", "Keto"]

    static let ingredientOptions = [
        "chicken", "tofu", "salmon", "shrimp", "ground beef",
        "rice", "pasta", "noodles", "eggs", "potatoes",
        "tomatoes", "spinach", "mushrooms", "bell peppers", "onions",
        "garlic", "avocado", "coconut milk", "chickpeas", "cheese",
        "yogurt", "lemons", "soy sauce", "olive oil", "basil"
    ]
}
