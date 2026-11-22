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
        let photoData = Data("any".utf8)
        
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
    
}
