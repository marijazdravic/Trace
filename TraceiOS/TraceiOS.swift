//
//  TraceiOS.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 05.12.2026..
//

import Foundation
import SwiftUI

public struct CaptureView: View {
    private let onTextTap: () -> Void
    private let onPhotoTap: () -> Void
    
    public init(onTextTap: @escaping () -> Void,
                onPhotoTap: @escaping () -> Void
    ) {
        self.onTextTap = onTextTap
        self.onPhotoTap = onPhotoTap
    }
    
    public var body: some View {
        Button {
            onPhotoTap()
        } label: {
            Image(systemName: "camera")
        }
        .accessibilityIdentifier("photoOption")
        Button {
            onTextTap()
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
