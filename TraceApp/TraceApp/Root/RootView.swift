//
//  RootView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore
import TraceiOS

struct RootView: View {
    let storeOpening: StoreOpening

    var body: some View {
        switch storeOpening.result {
        case .success(let store):
            CaptureViewComposer.composeCaptureView(save: TraceLoader(store: store).saveTrace)
        case .failure:
            storageErrorView()
        }
    }

    private func storageErrorView() -> some View {
        ContentUnavailableView {
            Label {
                Text(RootViewComposer.storageErrorMessage)
                    .accessibilityIdentifier(AccessibilityID.storageErrorMessage)
            } icon: {
                Image(systemName: "externaldrive.badge.exclamationmark")
            }
        } description: {
            Text("Try opening your saved data again.")
        } actions: {
            Button("Try again", action: storeOpening.retry)
                .accessibilityIdentifier(AccessibilityID.retryButton)
        }
    }
}
