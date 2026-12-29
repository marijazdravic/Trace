//
//  PhotoTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import Testing
import TraceCore

struct PhotoTests {
    
    @Test
    func init_makesAPhotoFromNonEmptyBytes() {
        let photoData = anyPhotoData()
        
        let photo = Photo(data: photoData)
        
        #expect(photo != nil)
        #expect(photo?.data == photoData)
    }
    
    @Test
    func init_doesntMakePhotoOnEmptyBytes() {
        let photoData = Data()
        
        let photo = Photo(data: photoData)
        
        #expect(photo == nil)
    }

    @Test
    func photo_canBeReturnedFromABackgroundTask() async throws {
        let photoData = anyPhotoData()

        let photo = try await Task.detached {
            try #require(Photo(data: photoData))
        }.value

        #expect(photo.data == photoData)
    }

    // MARK: - Helpers

    private func anyPhotoData() -> Data {
        Data("any".utf8)
    }
}
