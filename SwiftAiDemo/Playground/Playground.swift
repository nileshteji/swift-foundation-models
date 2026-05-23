//
//  Playground.swift
//  SwiftAiDemo
//
//  Created by Nilesh Teji on 21/05/26.
//

import Foundation
import Playgrounds
import FoundationModels

#Playground {
    let session = LanguageModelSession{
        "You are pro workout helper , which helps people to make the best workout according to there needs"
    }

    // Asynchronously generate a response from a text prompt.
    let response = try await session.respond(
        to: "Generate a 5-day hybrid workout for hyrox prep in bangkong"
    )
    
    
}


@Generable
struct Workout{
    @Guide(description: "What type of workout are you doing ")
    var typeOfWorkOut: String
    
    @Guide(description: "A list of day by day plan for workout")
    @Guide(.count(5))
    var workoutPlan: [WorkOutDetails]
    
}


@Generable
struct WorkOutDetails{
    @Guide(description: "Which body part is this workout for ")
    let bodyPart: String
    
    @Guide(.count(4))
    @Guide(description:"List of exercises to be done")
    let exercises: [Exercise]
}


@Generable
struct Exercise{
    @Guide(description: "Name of the exercise ")
    let name: String
    
    @Guide(description: "How many sets of this exercise ")
    let sets: Int
    
    @Guide(description: "How many reps of this exercise ")
    let reps: Int
}
