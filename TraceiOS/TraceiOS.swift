//
//  TraceiOS.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 05.12.2026..
//

import Foundation
import SwiftUI

public struct CaptureView: View {
    public init() {}
    public var body: some View {
        Button {
            
        } label: {
            Image(systemName: "camera")
        }
        .accessibilityIdentifier("photoOption")
        Button {
            
        } label: {
            Image(systemName: "pencil")
        }
        .accessibilityIdentifier("textOption")
        Button {
            
        } label: {
            Text("Collection")
        }
        .accessibilityIdentifier("collectionOption")
    }
}
