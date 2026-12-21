//
//  TraceView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

public struct TraceView<PreparedPhoto>: View {
    private let model: TraceViewModel<PreparedPhoto>

    public init(model: TraceViewModel<PreparedPhoto>) {
        self.model = model
    }

    public var body: some View {
        VStack {
            model.capturedImage

            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .accessibilityIdentifier(AccessibilityID.errorMessage)

                Button("Try again", action: model.tryAgain)
                    .accessibilityIdentifier(AccessibilityID.retryButton)
            }
        }
        .onAppear(perform: model.startSaving)
    }
}
