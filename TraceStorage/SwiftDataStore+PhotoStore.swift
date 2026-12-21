//
//  SwiftDataStore+PhotoStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation
import SwiftData
import TraceCore

extension SwiftDataStore: PhotoStore {
    public func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
        let context = makeContext()
        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { $0.id == blockID })
        guard let record = try context.fetch(descriptor).first as? PhotoBlockRecord else {
            throw PhotoStoreError.photoBlockNotFound
        }
        record.mainImage = mainImage
        record.thumbnail = thumbnail
        try context.save()
    }
}
