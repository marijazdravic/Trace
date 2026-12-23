//
//  TraceScreenHost.swift
//  TraceApp
//
//  Created by Marija Zdravic on 23.12.2026..
//

import SwiftUI
import TraceiOS
import UIKit

struct TraceScreenHost: View {
    let navigation: TraceCameraNavigation
    let screen: TraceScreen

    var body: some View {
        TraceView(model: screen.viewModel)
            .fullScreenCover(isPresented: isShowing(.camera)) {
                CameraView(onCapture: usePhoto, onCancel: closeCamera)
                    .ignoresSafeArea()
            }
            .cameraErrorAlert(isPresented: isShowing(.cameraError))
    }

    private func usePhoto(_ image: UIImage) {
        closeCamera()
        screen.addPhoto(image)
    }

    private func closeCamera() {
        navigation.destination = nil
    }

    private func isShowing(_ destination: TraceDestination) -> Binding<Bool> {
        Binding(
            get: { navigation.destination == destination },
            set: { isShown in
                guard !isShown, navigation.destination == destination else { return }
                navigation.destination = nil
            }
        )
    }
}
