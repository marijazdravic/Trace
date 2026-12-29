//
//  RootView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore

struct RootView<Content: View>: View {
    let viewModel: RootViewModel
    let content: (CaptureStore) -> Content

    var body: some View {
        switch viewModel.openedStore {
        case .success(let store):
            content(store)
        case .failure:
            StorageErrorView(retry: viewModel.retry)
        }
    }
}
