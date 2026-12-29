//
//  TraceViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import SwiftUI
import TraceCore
import TraceiOS
import UIKit

typealias TraceScreenStore = TraceStore & PhotoStore & Sendable

struct TraceScreen {
    let viewModel: TraceViewModel
    let addPhoto: (UIImage) -> Void
}

enum TraceViewComposer {
    static func composeTraceScreen(
        capturedImage: UIImage,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork,
        schedule: @escaping ScheduleAutosave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        onAddPhoto: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) -> TraceScreen {
        let traceID = UUID()
        let createdAt = Date()
        let textBlockID = UUID()
        let traceLoader = TraceLoader(store: store)
        let makePhotoSave = { image in
            photoSave(capturedImage: image, traceID: traceID, store: store, backgroundWork: backgroundWork)
        }

        let textBlock = TextBlockOperations(
            addText: { try traceLoader.saveTextBlock(id: textBlockID, createdAt: createdAt, text: $0, toTraceWith: traceID) },
            replaceText: { try traceLoader.replaceText(with: $0, ofBlockWith: textBlockID) },
            removeText: { try traceLoader.removeBlock(with: textBlockID, fromTraceWith: traceID) }
        )
        let autosave = TextAutosave(
            initialText: "",
            save: textBlock.save,
            discard: textBlock.remove,
            schedule: schedule,
            currentTime: currentTime
        )

        let viewModel = TraceViewModel(
            firstPhoto: makePhotoSave(capturedImage),
            autosave: autosave,
            onAddPhoto: onAddPhoto,
            onClose: onClose
        )

        return TraceScreen(viewModel: viewModel, addPhoto: { [weak viewModel] image in
            viewModel?.addPhoto(makePhotoSave(image))
        })
    }

    static func composeTraceScreenHost(
        capturedImage: UIImage,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork,
        cameraAccess: @escaping () -> CameraAccess,
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void,
        scheduleAutosave: @escaping ScheduleAutosave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        onClose: @escaping () -> Void
    ) -> TraceScreenHost {
        let navigation = TraceCameraNavigation()
        let screen = composeTraceScreen(
            capturedImage: capturedImage,
            store: store,
            backgroundWork: backgroundWork,
            schedule: scheduleAutosave,
            currentTime: currentTime,
            onAddPhoto: {
                cameraAccess().openCameraWhenAllowed(
                    requestAccess: requestCameraAccess,
                    show: { navigation.destination = .camera },
                    showError: { navigation.destination = .cameraError }
                )
            },
            onClose: onClose
        )
        return TraceScreenHost(navigation: navigation, screen: screen)
    }

    private static func photoSave(
        capturedImage: UIImage,
        traceID: UUID,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork
    ) -> PhotoSave {
        let blockID = UUID()
        let createdAt = Date()

        return PhotoSave(
            capturedImage: Image(uiImage: capturedImage),
            saveBlock: { completion in
                completion(Result { try TraceLoader(store: store).appendPhotoBlock(id: blockID, createdAt: createdAt, toTraceWith: traceID) })
            },
            prepare: { completion in
                backgroundWork.run({ try prepare(capturedImage) }, completion: completion)
            },
            savePhoto: { preparedPhoto, completion in
                backgroundWork.run({
                    try PhotoLoader(store: store).save(
                        blockID: blockID,
                        mainImage: preparedPhoto.mainImage,
                        thumbnail: preparedPhoto.thumbnail
                    )
                }, completion: completion)
            },
            removeBlock: { completion in
                completion(Result { try TraceLoader(store: store).removeBlock(with: blockID, fromTraceWith: traceID) })
            }
        )
    }

    private nonisolated static func prepare(_ image: UIImage) throws -> PreparedPhoto {
        let versions = try PhotoPreparation.prepare(image)
        return PreparedPhoto(mainImage: versions.mainImage, thumbnail: versions.thumbnail)
    }
}
