//
//  FlavorForgeView.swift
//  SwiftAiDemo
//

import SwiftUI

struct FlavorForgeView: View {
    @State var viewModel: FlavorForgeViewModel = FlavorForgeViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    content
                }
            }
            .background(Color(.white))
            .toolbar {
                toolbarContent
            }
        }
        .task {
            viewModel.prepare()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.uiState {
        case .idle:
            FlavorForgeInputView(viewModel: viewModel)
        case .loading, .streaming, .success:
            FlavorForgeResultView(viewModel: viewModel)
        case .error(let message):
            FlavorForgeErrorView(
                message: message,
                retry: { viewModel.generate() },
                reset: { viewModel.reset() }
            )
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        switch viewModel.uiState {
        case .idle:
            ToolbarItemGroup() {
            }
        case .loading, .streaming, .error, .success:
            ToolbarItem() {
                Button("Start Over") {
                    viewModel.reset()
                }
            }
        }
    }
}

#Preview {
    FlavorForgeView(viewModel: FlavorForgeViewModel())
}
