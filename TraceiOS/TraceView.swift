//
//  TraceView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

public struct TraceView: View {
    private let model: TraceViewModel

    public init(model: TraceViewModel) {
        self.model = model
    }

    public var body: some View {
        model.capturedImage
            .onAppear(perform: model.startSaving)
    }
}
