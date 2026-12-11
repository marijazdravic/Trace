//
//  TraceAppApp.swift
//  TraceApp
//
//  Created by Marija Zdravic on 09.12.2026..
//

import SwiftUI
import SwiftData
import TraceiOS
import TraceCore
import TraceStorage

@main
struct TraceApp: App {
    private let loader: TraceLoader
    private let store: TraceStore
    
    init() {
        let configuration = ModelConfiguration()
        self.store = try! SwiftDataTraceStore(configuration: configuration)
        self.loader = TraceLoader(store: store)
    }
    
    var body: some Scene {
        WindowGroup {
            CaptureViewComposer.composeCaptureView(save: loader.saveTrace)
        }
    }
}

struct CaptureRootView: View {
    @Bindable var navigation: CaptureNavigation
    let capture: CaptureView

    var body: some View {
        capture.sheet(item: $navigation.route) { route in
            switch route {
            case .text(let viewModel):
                TextCaptureView(model: viewModel)
            }
        }
    }
}

enum CaptureRoute: Identifiable {
    case text(TextCaptureViewModel)

    var id: String {
        switch self {
        case .text: "text"
        }
    }
}

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?
}


final class CaptureViewComposer {
    static func composeCaptureView(save: @escaping (Trace) throws -> Void) -> some View {
        let navigation = CaptureNavigation()
        let capture = CaptureView(
            onTextTap: {
                let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                    save: save,
                    onClose: { navigation.route = nil })
                navigation.route = .text(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    @ViewBuilder
    static func composeRootView(openStore: @escaping () throws -> TraceStore) -> some View {
        switch Result(catching: openStore) {
        case .success(let store):
            CaptureViewComposer.composeCaptureView(save: TraceLoader(store: store).saveTrace)
        case .failure:
            Text(storageErrorMessage)
                .accessibilityIdentifier(AccessibilityID.storageErrorMessage)
        }
    }
}
