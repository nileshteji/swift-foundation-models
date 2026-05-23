//
//  FlavorForgeViewModel.swift
//  SwiftAiDemo
//

import Foundation
import FoundationModels
import Observation

@MainActor
@Observable
final class FlavorForgeViewModel {
    private let sessionFactory: FlavorForgeSessionFactory
    private let generator: FlavorForgeGenerator
    private let model = SystemLanguageModel.default

    @ObservationIgnored
    private var generationTask: Task<Void, Never>?

    private var session: LanguageModelSession

    var selectedCuisine = ""
    var selectedDiet = "None"
    var selectedIngredients: Set<String> = []

    var uiState: UIState<FlavorForgeOutput> = .idle

    init(
        sessionFactory: FlavorForgeSessionFactory,
        generator: FlavorForgeGenerator
    ) {
        self.sessionFactory = sessionFactory
        self.generator = generator
        self.session = sessionFactory.makeSession()
    }
    
    convenience init() {
        self.init(
            sessionFactory: FlavorForgeSessionFactory(),
            generator: FlavorForgeGenerator()
        )
    }
    
    var canGenerate: Bool {
        guard !selectedCuisine.isEmpty else { return false }
        guard availabilityErrorMessage == nil else { return false }
        if isGenerating { return false }
        return true
    }

    var isGenerating: Bool {
        switch uiState {
        case .loading, .streaming:
            return true
        case .idle, .error, .success:
            return false
        }
    }
    
    var allIngredients: [String] {
        Array(selectedIngredients).sorted()
    }
    
    func prepare() {
        if let availabilityErrorMessage {
            uiState = .error(availabilityErrorMessage)
            return
        }

        if case .error = uiState {
            uiState = .idle
        }

        sessionFactory.prewarmIfNeeded()
    }
    
    func toggleIngredient(_ ingredient: String) {
        if selectedIngredients.contains(ingredient) {
            selectedIngredients.remove(ingredient)
        } else {
            selectedIngredients.insert(ingredient)
        }
    }
    
    func reset() {
        generationTask?.cancel()
        generationTask = nil
        uiState = .idle
    }

    func generate() {
        guard !selectedCuisine.isEmpty else { return }

        if let availabilityErrorMessage {
            uiState = .error(availabilityErrorMessage)
            return
        }

        generationTask?.cancel()
        uiState = .loading

        let request = FlavorForgeRequest(
            cuisine: selectedCuisine,
            diet: selectedDiet,
            ingredients: allIngredients
        )

        generationTask = Task { [generator, session] in
            do {
                let stream = generator.generateOutputStream(using: session, request: request)
                var latestSnapshot: LanguageModelSession.ResponseStream<FlavorForgeOutput>.Snapshot?

                for try await snapshot in stream {
                    try Task.checkCancellation()
                    latestSnapshot = snapshot
                    uiState = .streaming(data: snapshot.content)
                }

                guard let latestSnapshot else {
                    uiState = .error("No recipe was generated.")
                    return
                }

                let output = try FlavorForgeOutput(latestSnapshot.rawContent)
                uiState = .success(data: output)
            } catch is CancellationError {
                if isGenerating {
                    uiState = .idle
                }
            } catch {
                print(error.localizedDescription)
                uiState = .error(error.localizedDescription)
            }

            generationTask = nil
        }
    }

    private var availabilityErrorMessage: String? {
        switch model.availability {
        case .available:
            return nil
        case .unavailable(.deviceNotEligible):
            return "Foundation Models isn’t available on this device."
        case .unavailable(.appleIntelligenceNotEnabled):
            return "Apple Intelligence is turned off. Enable it in Settings to continue."
        case .unavailable(.modelNotReady):
            return "The model isn’t ready yet. Please try again later."
        case .unavailable:
            return "The model is currently unavailable."
        }
    }
}
