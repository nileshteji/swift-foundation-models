//
//  RecipeModels.swift
//  SwiftAiDemo
//
//  Created by Nilesh Teji on 21/05/26.
//

import Foundation
import FoundationModels

// MARK: - @Generable Recipe Types

@Generable
struct Recipe {
    @Guide(description: "Catchy, appetizing title for the recipe (max 6 words)")
    var title: String
    
    @Guide(description: "A vivid 2-3 sentence description of the dish, its flavors, and origin inspiration")
    var description: String
    
    @Guide(description: "Total prep + cook time, e.g. '35 minutes'")
    var cookingTime: String
    
    @Guide(description: "How many people this serves")
    var servings: Int
    
    @Guide(description: "List of all ingredients needed with quantities")
    @Guide(.count(15))
    var ingredients: [Ingredient]
    
    @Guide(description: "Numbered cooking steps, clear and concise")
    @Guide(.count(10))
    var steps: [Step]
}

@Generable
struct Ingredient {
    @Guide(description: "Quantity with unit, e.g. '2 tbsp'")
    var quantity: String
    
    @Guide(description: "Name of the ingredient")
    var name: String
}

@Generable
struct Step {
    @Guide(description: "A single cooking instruction, 1-2 sentences max")
    var instruction: String
}

extension Recipe {
    static let empty = Recipe(
        title: "",
        description: "",
        cookingTime: "",
        servings: 0,
        ingredients: [],
        steps: []
    )
}

@Generable
struct FlavorForgeOutput {
    @Guide(description: "Catchy, appetizing title for the recipe (max 6 words)")
    var title: String

    @Guide(description: "A vivid 2-3 sentence description of the dish, its flavors, and origin inspiration")
    var description: String

    @Guide(description: "Total prep + cook time, e.g. '35 minutes'")
    var cookingTime: String

    @Guide(description: "How many people this serves")
    var servings: Int

    @Guide(description: "List of all ingredients needed with quantities")
    @Guide(.count(15))
    var ingredients: [Ingredient]

    @Guide(description: "Numbered cooking steps, clear and concise")
    @Guide(.count(10))
    var steps: [Step]

    @Guide(description: "Estimated nutrition per serving in one short sentence")
    var nutritionText: String

    @Guide(description: "A beverage pairing suggestion in one short sentence")
    var pairingText: String
}

extension FlavorForgeOutput {
    var recipe: Recipe {
        Recipe(
            title: title,
            description: description,
            cookingTime: cookingTime,
            servings: servings,
            ingredients: ingredients,
            steps: steps
        )
    }
}

extension FlavorForgeOutput.PartiallyGenerated {
    var recipe: Recipe {
        Recipe(
            title: title ?? "",
            description: description ?? "",
            cookingTime: cookingTime ?? "",
            servings: servings ?? 0,
            ingredients: (ingredients ?? []).compactMap { ingredient in
                guard let name = ingredient.name, !name.isEmpty else { return nil }
                return Ingredient(quantity: ingredient.quantity ?? "", name: name)
            },
            steps: (steps ?? []).compactMap { step in
                guard let instruction = step.instruction, !instruction.isEmpty else { return nil }
                return Step(instruction: instruction)
            }
        )
    }

    var statusText: String {
        if pairingText != nil || nutritionText != nil {
            return "Finishing touches"
        }
        if !(steps ?? []).isEmpty {
            return "Writing instructions"
        }
        if !(ingredients ?? []).isEmpty {
            return "Gathering ingredients"
        }
        if description != nil {
            return "Building flavor"
        }
        return "Forging your recipe"
    }
}

enum UIState<T: Generable> {
    case idle
    case loading
    case streaming(data: T.PartiallyGenerated)
    case error(String)
    case success(data: T)
}
