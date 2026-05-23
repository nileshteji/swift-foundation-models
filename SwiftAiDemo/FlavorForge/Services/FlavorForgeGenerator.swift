//
//  FlavorForgeGenerator.swift
//  SwiftAiDemo
//

import FoundationModels

struct FlavorForgeRequest {
    let cuisine: String
    let diet: String
    let ingredients: [String]

    var prompt: String {
        var prompt = "Create an \(cuisine) recipe"
        if diet != "None" {
            prompt += " that is \(diet.lowercased())"
        }
        if !ingredients.isEmpty {
            prompt += ". Make sure to use some of these available food ingredients: \(ingredients.joined(separator: ", "))"
        }
        return prompt
    }
}

final class FlavorForgeSessionFactory {
    private var didPrewarm = false

    func makeSession() -> LanguageModelSession {
        LanguageModelSession(instructions: """
        You are an expert chef.
        Write in an enthusiastic, appetizing tone.
        """)
    }

    func prewarmIfNeeded() {
        guard !didPrewarm else { return }
        didPrewarm = true
        makeSession().prewarm()
    }
}

final class FlavorForgeGenerator {
    func generateOutputStream(
        using session: LanguageModelSession,
        request: FlavorForgeRequest
    ) -> LanguageModelSession.ResponseStream<FlavorForgeOutput> {
        session.streamResponse(to: request.prompt, generating: FlavorForgeOutput.self)
        
    }
}
