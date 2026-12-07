//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

import SwiftUI

public struct TextCaptureView: View {
    public var onSave: (String) -> Void
    
    public init(onSave: @escaping (String) -> Void) {
        self.onSave = onSave
    }
    
    public var body: some View {
        
    }
}

#Preview {
    TextCaptureView(onSave: { _ in })
}
