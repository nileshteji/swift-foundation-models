//
//  FlavorForgeResultView.swift
//  SwiftAiDemo
//

import SwiftUI

struct FlavorForgeResultView: View {
    var viewModel: FlavorForgeViewModel

    private var isLoading: Bool {
        viewModel.isGenerating
    }

    var body: some View {
        VStack(spacing: 12) {
            switch viewModel.uiState {
            case .loading:
                RecipeCardView(
                    recipe: .empty,
                    nutritionText: nil,
                    pairingText: nil,
                    isResponding: true,
                    isLoadingExtras: true,
                    loadingStatusText: "Warming up the kitchen"
                )
            case .streaming(let data):
                RecipeCardView(
                    recipe: data.recipe,
                    nutritionText: data.nutritionText,
                    pairingText: data.pairingText,
                    isResponding: true,
                    isLoadingExtras: data.nutritionText == nil || data.pairingText == nil,
                    loadingStatusText: data.statusText
                )
            case .error:
                EmptyView()
            case .success(let data):
                RecipeCardView(
                    recipe: data.recipe,
                    nutritionText: data.nutritionText,
                    pairingText: data.pairingText,
                    isResponding: false,
                    isLoadingExtras: false,
                    loadingStatusText: nil
                )
            case .idle:
                EmptyView()
            }

            HStack(spacing: 12) {
                Button("Reroll") {
                    viewModel.generate()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.secondarySystemFill))
                .foregroundStyle(.primary)
                .clipShape(Capsule())
                .disabled(isLoading)

                Button(isLoading ? "Cancel" : "Start Over") {
                    viewModel.reset()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.orange)
                .foregroundStyle(.white)
                .clipShape(Capsule())
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}
