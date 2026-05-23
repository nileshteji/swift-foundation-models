// GuidedGenerationDemo.swift
// Demo: Using Foundation Models for guided structured generation

import Foundation
import Playgrounds
import FoundationModels

#Playground {
    let session = LanguageModelSession {
        "You are a structured event planner. Generate event details following the provided structure."
    }

    // Generate a structured event plan using guided generation
    let plan = try await session.respond(
        to: "Plan a one-day tech conference in Singapore for 200 people.",
        generating: EventPlan.self
    )
    
    print("Generated Event Plan:")
    print(plan)
}

@Generable
struct EventPlan {
    @Guide(description: "Name of the event")
    var eventName: String
    
    @Guide(description: "Date of the event")
    var date: String
    
    @Guide(description: "Location of the event")
    var location: String
    
    @Guide(description: "Schedule with up to 4 main sessions")
    @Guide(.count(4))
    var schedule: [Session]
}

@Generable
struct Session {
    @Guide(description: "Title of the session")
    var title: String
    
    @Guide(description: "Speaker for the session")
    var speaker: String
    
    @Guide(description: "Start time (e.g., 09:00)")
    var startTime: String
    
    @Guide(description: "End time (e.g., 10:00)")
    var endTime: String
}
