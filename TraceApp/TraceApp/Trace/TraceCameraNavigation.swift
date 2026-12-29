//
//  TraceCameraNavigation.swift
//  TraceApp
//
//  Created by Marija Zdravic on 23.12.2026..
//

import Observation

enum TraceDestination {
    case camera
    case cameraError
}

@Observable
final class TraceCameraNavigation {
    var destination: TraceDestination?
}
