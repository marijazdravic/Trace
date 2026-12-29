//
//  Photo.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation

public struct Photo: Equatable, Sendable {
    public let data: Data
    
    public init?(data: Data) {
        self.data = data
        guard !data.isEmpty else { return nil }
    }
}
