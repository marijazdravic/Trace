//
//  CaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 05.12.2026..
//

import Foundation
import SwiftUI

public struct CaptureView: View {
    public enum AccessibilityID {
        public static let photoOption = "photoOption"
        public static let textOption = "textOption"
        public static let collectionOption = "collectionOption"
    }

    private let onTextTap: () -> Void
    private let onPhotoTap: () -> Void
    private let onCollectionTap: () -> Void
    
    public init(onTextTap: @escaping () -> Void,
                onPhotoTap: @escaping () -> Void,
                onCollectionTap: @escaping () -> Void
    ) {
        self.onTextTap = onTextTap
        self.onPhotoTap = onPhotoTap
        self.onCollectionTap = onCollectionTap
    }
    
    public var body: some View {
        Button {
            onPhotoTap()
        } label: {
            Image(systemName: SFSymbol.camera)
        }
        .accessibilityIdentifier(AccessibilityID.photoOption)
        Button {
            onTextTap()
        } label: {
            Image(systemName: "pencil")
        }
        .accessibilityIdentifier(AccessibilityID.textOption)
        Button {
            onCollectionTap()
        } label: {
            Text(.collection)
        }
        .accessibilityIdentifier(AccessibilityID.collectionOption)
    }
}
