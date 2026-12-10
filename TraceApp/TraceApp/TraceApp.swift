//
//  TraceAppApp.swift
//  TraceApp
//
//  Created by Marija Zdravic on 09.12.2026..
//

import SwiftUI
import TraceiOS

@main
struct TraceApp: App {
    var body: some Scene {
        WindowGroup {
            CaptureViewComposer.composeCaptureView()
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
    static func composeCaptureView() -> some View {
        let navigation = CaptureNavigation()
        let capture = CaptureView(
            onTextTap: {
                let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                    save: { _ in },
                    onClose: { navigation.route = nil })
                navigation.route = .text(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
