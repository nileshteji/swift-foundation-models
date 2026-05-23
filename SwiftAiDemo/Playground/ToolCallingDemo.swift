// ToolCallingDemo.swift
// Demo: Tool Calling with Foundation Models (Official Tool Protocol)

import Foundation
import Playgrounds
import FoundationModels

struct PlaygroundGetWeatherTool: Tool {
    let name = "getWeather"
    let description = "Get the current weather for a city."
    
    @Generable
    struct Arguments {
        @Guide(description: "The city to fetch weather for")
        var city: String
    }
    
    func call(arguments: Arguments) async throws -> String {
        // Demo logic; in real usage, call an API
        return "It's sunny and 29°C in \(arguments.city)."
    }
}

struct PlaygroundGetLocalTimeTool: Tool {
    let name = "getLocalTime"
    let description = "Get the local time for a city."
    
    @Generable
    struct Arguments {
        @Guide(description: "The city to check local time for")
        var city: String
    }
    
    func call(arguments: Arguments) async throws -> String {
        // Demo logic; in real usage, call an API
        return "It's 3:45 PM in \(arguments.city)."
    }
}

#Playground {
    let session = LanguageModelSession(tools:[PlaygroundGetWeatherTool(), PlaygroundGetLocalTimeTool()]) {
        "You are a travel assistant. You can call tools to fetch live weather and local time."
    }
    
    // Ask the model to use tools
    let response = try await session.respond(
        to: "What's the weather and current time in Paris?"
    )
}
