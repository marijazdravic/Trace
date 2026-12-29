//
//  TraceView+TestHelpers.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceiOS
import ViewInspector

extension TraceView {
    func callOnAppear() throws {
        try inspect().vStack().callOnAppear()
    }

    func callOnDisappear() throws {
        try inspect().vStack().callOnDisappear()
    }

    func callScenePhaseChange(to phase: ScenePhase) throws {
        try inspect().vStack().callOnChange(oldValue: ScenePhase.active, newValue: phase)
    }

    func shownImage() throws -> Image {
        try view(ViewType.Image.self, withId: AccessibilityID.capturedImage).actualImage().rootImage()
    }

    func shownImages() throws -> [Image] {
        try inspect().findAll(ViewType.Image.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.capturedImage
        }).map { try $0.actualImage().rootImage() }
    }

    func typeText(_ text: String) throws {
        try view(ViewType.TextEditor.self, withId: AccessibilityID.textEditor).setInput(text)
    }

    func saveText(_ text: String) throws {
        try typeText(text)
        try callScenePhaseChange(to: .background)
    }

    func typedText() throws -> String {
        try view(ViewType.TextEditor.self, withId: AccessibilityID.textEditor).input()
    }

    func capturedImageFitsScreen() throws -> Bool {
        let image = try view(ViewType.Image.self, withId: AccessibilityID.capturedImage)
        let isResizable = (try? image.actualImage().resizableParameters()) != nil
        return try isResizable && image.isScaledToFit()
    }

    func addPhotoButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.addPhotoButton)
    }

    func tryAgainButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.retryButton)
    }

    func homeButtonTitle() throws -> String {
        try view(ViewType.Button.self, withId: AccessibilityID.homeButton).find(ViewType.Text.self).string()
    }

    func addPhotoButtonTitle() throws -> String {
        try addPhotoButton().find(ViewType.Text.self).string()
    }

    func tapHome() throws {
        try view(ViewType.Button.self, withId: AccessibilityID.homeButton).tap()
    }

    func showsProgress() -> Bool {
        (try? view(ViewType.ProgressView.self, withId: AccessibilityID.progressIndicator)) != nil
    }

    func tapDiscard() throws {
        try discardButton().tap()
    }

    func showsDiscardButton() -> Bool {
        (try? discardButton()) != nil
    }

    func tapCancelDiscard() throws {
        try cancelDiscardButton().tap()
    }

    func cancelDiscardButton() throws -> InspectableView<ViewType.Button> {
        try discardDialogButton(withId: AccessibilityID.discardCancelButton)
    }

    func discardConfirmationTitle() throws -> String {
        try inspect().vStack().confirmationDialog().title().string()
    }

    func tapConfirmDiscard() throws {
        try confirmDiscardButton().tap()
    }

    func confirmDiscardButton() throws -> InspectableView<ViewType.Button> {
        try discardDialogButton(withId: AccessibilityID.discardConfirmationButton)
    }

    func discardWarning() -> String? {
        try? inspect().vStack().confirmationDialog().message().text().string()
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: AccessibilityID.errorMessage).string()
    }

    func discardButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.discardButton)
    }

    private func discardDialogButton(withId identifier: String) throws -> InspectableView<ViewType.Button> {
        try inspect().vStack().confirmationDialog().actions().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }

    private func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }
}

extension InspectableView where View == ViewType.Button {
    func title() throws -> String {
        try labelView().text().string()
    }
}
