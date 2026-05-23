// ManualDecodingDemo.swift
// Demo: Without @Generable, we must request JSON text and decode it manually

import Foundation
import Playgrounds
import FoundationModels

#Playground {
    let session = LanguageModelSession {
        """
        You are a structured event planner.
        Respond with JSON only.
        Do not add markdown fences.
        Use this exact schema:
        {
          \"name\": String,
          \"date\": String,
          \"venue\": String,
          \"agenda\": [
            {
              \"title\": String,
              \"speakerName\": String,
              \"startsAt\": String,
              \"endsAt\": String
            }
          ]
        }
        """
    }

    let response = try await session.respond(
        to: "Plan a one-day tech conference in Singapore for 200 people."
    )

    let data = Data(response.content.utf8)
    let plan = try JSONDecoder().decode(ManualEventPlan.self, from: data)

    [
        "Manual JSON decode -> \(plan.name) with \(plan.agenda.count) sessions",
        "Harder because: prompt schema + raw string response + JSONDecoder + formatting failure risk"
    ]
}

struct ManualEventPlan: Decodable {
    let name: String
    let date: String
    let venue: String
    let agenda: [ManualSession]
}

struct ManualSession: Decodable {
    let title: String
    let speakerName: String
    let startsAt: String
    let endsAt: String
}
