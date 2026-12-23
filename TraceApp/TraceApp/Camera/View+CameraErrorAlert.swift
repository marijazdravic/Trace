//
//  View+CameraErrorAlert.swift
//  TraceApp
//
//  Created by Marija Zdravic on 23.12.2026..
//

import SwiftUI

extension View {
    func cameraErrorAlert(isPresented: Binding<Bool>) -> some View {
        alert("The camera isn't available.", isPresented: isPresented) {
            Button("OK", role: .cancel) {}
        }
    }
}
