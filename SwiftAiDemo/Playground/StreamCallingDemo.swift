// StreamCallingDemo.swift
// Demo: Streaming structured responses from Foundation Models (canonical usage)

import Foundation
import Playgrounds
import FoundationModels

@Generable
struct PlaygroundArticle {
    @Guide(description: "The title of the article")
    var title: String

    @Guide(description: "The main body text of the article")
    var body: String
}

#Playground {
    let articleGenerationInstructions = "Write a health-related article. Stream the article as it's being generated."
    let session = LanguageModelSession(instructions: articleGenerationInstructions)
    let stream = session.streamResponse(to: "heart rate", generating: PlaygroundArticle.self)

    for try await article in stream {
        article.content
    }
}
