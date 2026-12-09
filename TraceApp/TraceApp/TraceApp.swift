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
            TextCaptureUIComposer.composeTextCaptureView { _ in } onClose: {
                navigation.route = nil
            }
        }
    }
}

enum CaptureRoute: Identifiable {
    case text
    var id: Self { self }
}

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?
}


final class CaptureViewComposer {
    static func composeCaptureView() -> some View {
        let navigation = CaptureNavigation()
        let capture = CaptureView(onTextTap: { navigation.route = .text },
                           onPhotoTap: {},
                           onCollectionTap: {})
        
        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
