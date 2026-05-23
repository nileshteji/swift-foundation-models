//
//  FlavorForgeErrorView.swift
//  SwiftAiDemo
//

import SwiftUI

struct FlavorForgeErrorView: View {
    let message: String
    let retry: () -> Void
    let reset: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)

            Text("Something went wrong")
                .font(.title2.bold())

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 12) {
                Button("Try Again") {
                    retry()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.secondarySystemFill))
                .foregroundStyle(.primary)
                .clipShape(Capsule())

                Button("Start Over") {
                    reset()
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.orange)
                .foregroundStyle(.white)
                .clipShape(Capsule())
            }
            .padding(.horizontal)
        }
        .padding(.horizontal)
        .padding(.vertical, 32)
    }
}
