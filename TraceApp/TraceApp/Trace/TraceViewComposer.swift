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

struct PreparedPhoto: Sendable {
    let mainImage: Photo
    let thumbnail: Photo
}

struct TraceScreen {
    let viewModel: TraceViewModel<PreparedPhoto>
    let addPhoto: (UIImage) -> Void
}

enum TraceViewComposer {
    private struct InvalidTrace: Error {}

    static func composeTraceScreen(
        capturedImage: UIImage,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork,
        schedule: @escaping ScheduleDraftSave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        onAddPhoto: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) -> TraceScreen {
        let traceID = UUID()
        let photoBlockID = UUID()
        let createdAt = Date()
        let textBlockID = UUID()
        let traceLoader = TraceLoader(store: store)

        let firstPhoto = photoSave(
            capturedImage: capturedImage,
            blockID: photoBlockID,
            traceID: traceID,
            saveBlock: { completion in
                backgroundWork.run({
                    let block = Block(id: photoBlockID, createdAt: createdAt, content: .photo)
                    guard let trace = Trace(id: traceID, createdAt: createdAt, blocks: [block]) else { throw InvalidTrace() }
                    try TraceLoader(store: store).saveTrace(trace: trace)
                }, completion: completion)
            },
            store: store,
            backgroundWork: backgroundWork
        )

        let textBlock = TextBlockOperations(
            addText: { try traceLoader.addTextBlock(id: textBlockID, createdAt: createdAt, text: $0, toTraceWith: traceID) },
            replaceText: { try traceLoader.replaceText(with: $0, ofBlockWith: textBlockID) },
            removeText: { try traceLoader.removeBlock(with: textBlockID, fromTraceWith: traceID) }
        )
        let autosave = DraftAutosave(
            initialText: "",
            save: textBlock.save,
            discard: textBlock.remove,
            schedule: schedule,
            currentTime: currentTime
        )

        let viewModel = TraceViewModel(firstPhoto: firstPhoto, autosave: autosave, onAddPhoto: onAddPhoto, onClose: onClose)

        return TraceScreen(viewModel: viewModel, addPhoto: { [weak viewModel] image in
            let addedBlockID = UUID()
            let addedAt = Date()
            viewModel?.addPhoto(photoSave(
                capturedImage: image,
                blockID: addedBlockID,
                traceID: traceID,
                saveBlock: { completion in
                    completion(Result { try traceLoader.appendPhotoBlock(id: addedBlockID, createdAt: addedAt, toTraceWith: traceID) })
                },
                store: store,
                backgroundWork: backgroundWork
            ))
        })
    }

    static func composeTraceScreenHost(
        capturedImage: UIImage,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork,
        cameraAccess: @escaping () -> CameraAccess,
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void,
        scheduleDraftSave: @escaping ScheduleDraftSave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        onClose: @escaping () -> Void
    ) -> TraceScreenHost {
        let navigation = TraceCameraNavigation()
        let screen = composeTraceScreen(
            capturedImage: capturedImage,
            store: store,
            backgroundWork: backgroundWork,
            schedule: scheduleDraftSave,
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
        blockID: UUID,
        traceID: UUID,
        saveBlock: @escaping (@escaping PhotoSave<PreparedPhoto>.Completion<Void>) -> Void,
        store: TraceScreenStore,
        backgroundWork: BackgroundWork
    ) -> PhotoSave<PreparedPhoto> {
        PhotoSave(
            capturedImage: Image(uiImage: capturedImage),
            prepare: { completion in
                backgroundWork.run({ try prepare(capturedImage) }, completion: completion)
            },
            saveBlock: saveBlock,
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
