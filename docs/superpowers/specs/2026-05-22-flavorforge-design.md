# FlavorForge Design Spec

| | |
|---|---|
| **App** | SwiftAiDemo |
| **Feature** | FlavorForge — AI Recipe Creator |
| **Date** | 2026-05-22 |
| **Status** | Approved |

---

## 1. Purpose

Build an engaging, visually polished demo screen that showcases **all three** Foundation Models APIs (Guided Generation, Streaming, Tool Calling) through a single interactive flow: an AI-powered recipe generator. The user selects a cuisine, dietary preference, and available ingredients, then the model streams a rich, structured recipe with optional tool-based enhancements (nutrition info and ingredient substitution suggestions).

## 2. User Flow

```
┌──────────────────┐
│  FlavorForge Tab │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐     ┌──────────────────┐
│  Cuisine Grid    │────▶│  Ingredient Tags │
│  (6 categories)  │     │  + Dietary Prefs │
└──────────────────┘     └────────┬─────────┘
                                 │
                                 ▼
                    ┌────────────────────────┐
                    │   "Generate Recipe"      │
                    │     (Primary CTA)        │
                    └───────────┬────────────┘
                                │
                                ▼
                     ┌──────────────────────┐
                     │  Loading Overlay     │
                     │  (Animated sparkle)    │
                     └──────────┬───────────┘
                                │
                                ▼
                    ┌──────────────────────────┐
                    │  Streaming Recipe Card   │
                    │  ┌──────────────────┐    │
                    │  │ Title (streams)  │    │
                    │  │ ──────────────── │    │
                    │  │ Description      │    │
                    │  │ (streams live)   │    │
                    │  │ ──────────────── │    │
                    │  │ Ingredients List │    │
                    │  │ Steps (ordered)  │    │
                    │  │ ──────────────── │    │
                    │  │ Nutrition Panel  │◄───┼── Tool calling
                    │  │ Pairing Suggestion│◄──┼── Tool calling
                    │  │ Cooking Time     │    │
                    │  └──────────────────┘    │
                    └──────────────────────────┘
```

## 3. Architecture

### Files & Responsibilities

| File | Purpose |
|---|---|
| `DemoShowcaseView.swift` | Add new tab entry for FlavorForge |
| `FlavorForgeView.swift` | Main view: state, layout, user input, recipe card |
| `RecipeModels.swift` | `@Generable` structs (`Recipe`, `Ingredient`, `Step`) + tool structs |
| `RecipeCardView.swift` | Reusable streaming recipe card subview |
| `CuisineGrid.swift` | Reusable cuisine selection grid |
| `IngredientChips.swift` | Reusable tag-based ingredient selector |

## 4. Foundation Models Feature Coverage

### 4.1 Guided Generation
- Define `@Generable struct Recipe` with `@Guide` annotations.
- The model outputs a fully structured recipe with typed fields.

### 4.2 Streaming
- Use `streamResponse(generating: Recipe.self)` so the title and description appear character-by-character in real-time.
- Steps and ingredients populate as they arrive.

### 4.3 Tool Calling
- `GetNutritionTool` — receives an array of ingredients, returns estimated calories/protein/fat/carbs.
- `GetWinePairingTool` — receives a cuisine + main protein, returns a wine suggestion.
- Both tools are registered on the same `LanguageModelSession` before calling `respond(to:)`.

## 5. Data Models

```swift
@Generable
struct Recipe {
    @Guide(description: "Catchy title for the recipe")
    var title: String
    
    @Guide(description: "A vivid 2-3 sentence description of the dish")
    var description: String
    
    @Guide(description: "Total prep + cook time, e.g. '35 minutes'")
    var cookingTime: String
    
    @Guide(description: "How many people this serves")
    var servings: Int
    
    @Guide(description: "List of all ingredients needed")
    @Guide(.count(10))
    var ingredients: [Ingredient]
    
    @Guide(description: "Numbered cooking steps")
    @Guide(.count(8))
    var steps: [Step]
}

@Generable
struct Ingredient {
    @Guide(description: "Quantity, e.g. '2 tbsp'")
    var quantity: String
    @Guide(description: "Name of the ingredient")
    var name: String
}

@Generable
struct Step {
    @Guide(description: "Instruction for this step")
    var instruction: String
}
```

### Tool Models

```swift
struct GetNutritionTool: Tool {
    let name = "getNutrition"
    let description = "Calculate estimated nutrition facts for a list of ingredients."
    @Generable struct Arguments {
        @Guide(description: "Array of ingredient names")
        @Guide(.count(10))
        var ingredients: [String]
    }
    func call(arguments: Arguments) async throws -> String { ... }
}

struct GetWinePairingTool: Tool {
    let name = "getWinePairing"
    let description = "Suggest a wine pairing for a given cuisine and main protein."
    @Generable struct Arguments {
        @Guide(description: "The cuisine type, e.g. Italian, Japanese, Mexican")
        var cuisine: String
        @Guide(description: "The main protein or base, e.g. chicken, tofu, salmon")
        var protein: String
    }
    func call(arguments: Arguments) async throws -> String { ... }
}
```

## 6. UI Design

### 6.1 Input Screen
- **Top:** Hero title "FlavorForge" with a chef hat symbol.
- **Cuisine Grid:** 6 large tappable cards (2 columns) — Italian 🇮🇹, Japanese 🇯🇵, Mexican 🇲🇽, Indian 🇮🇳, Mediterranean 🇬🇷, Thai 🇹🇭.
- **Dietary Preferences:** Segmented control rows — Vegetarian, Vegan, Gluten-Free, Keto, None.
- **Available Ingredients:** Chips (pre-defined set + "Custom" text field). Pre-defined: chicken, tofu, salmon, rice, pasta, eggs, tomatoes, spinach, mushrooms, avocado.
- **CTA:** Large "Generate Recipe" pill button at bottom, disabled until cuisine selected.

### 6.2 Recipe Card (Streaming State)
- **Image placeholder:** A blurred abstract food-color gradient that resolves as recipe loads.
- **Title:** Large, bold — streams in live.
- **Badges row:** Cuisine icon, dietary badge, cooking time, servings.
- **Description:** Italic, streams in live.
- **Ingredients:** Checkbox-style list with quantity + name.
- **Steps:** Numbered list, bold step numbers.
- **Extras panel:** Nutrition callout + wine pairing badge (populated by tools, appear with a subtle shimmer until ready).
- **Actions:** "Reroll" (new recipe, same prefs), "Start Over" (back to input).

### 6.3 Visual Style
- Warm food-inspired palette: `orange` accent, cream backgrounds, soft shadows.
- `thinMaterial` / `ultraThinMaterial` surfaces.
- Smooth transitions between input and result states.

## 7. Error Handling

- Network/model errors → inline red banner with retry button.
- Tool call errors gracefully degrade (hide nutrition/wine panels, show "N/A").
- Empty streaming timeout → show "Something went wrong, try again."

## 8. State Machine

```
[Input] ──generate──▶ [Loading] ──stream begins──▶ [Streaming] ──stream ends──▶ [Complete]
   ▲                    │
   └────────────────────┘
   reset / reroll
```

## 9. Testing / Verification

- Tap each cuisine → ensure valid `Recipe` structure generated.
- Verify streaming updates `title` and `description` progressively.
- Verify tool calls populate nutrition and wine panels.
- Check dietary constraints surfaced in prompt (e.g., "make it vegan").

## 10. Out of Scope (YAGNI)

- No camera / photo input.
- No persistence / saved recipes.
- No real external API calls for nutrition (mocked estimation).
- No custom model selection (uses default session).
