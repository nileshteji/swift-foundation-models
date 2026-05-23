//
//  SwiftAiDemoApp.swift
//  SwiftAiDemo
//
//  Created by Nilesh Teji on 21/05/26.
//

import SwiftUI

@main
struct SwiftAiDemoApp: App {
    @State private var flavorForgeViewModel = FlavorForgeViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
