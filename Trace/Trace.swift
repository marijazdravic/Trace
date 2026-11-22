//
//  Trace.swift
//  Trace
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Foundation

public struct Trace: Equatable {
    let id: UUID
    let photo: Photo
    
    public init(id: UUID, photo: Photo) {
        self.id = id
        self.photo = photo
    }
}
