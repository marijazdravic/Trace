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

    func tapHome() throws {
        try view(ViewType.Button.self, withId: AccessibilityID.homeButton).tap()
    }

    func showsProgress() -> Bool {
        (try? view(ViewType.ProgressView.self, withId: AccessibilityID.progressIndicator)) != nil
    }

    func tapLeave() throws {
        try leaveButton().tap()
    }

    func showsLeaveButton() -> Bool {
        (try? leaveButton()) != nil
    }

    func tapStay() throws {
        try stayButton().tap()
    }

    func stayButton() throws -> InspectableView<ViewType.Button> {
        try leaveWarningButton(withId: AccessibilityID.stayButton)
    }

    func leaveWarningTitle() throws -> String {
        try inspect().vStack().confirmationDialog().title().string()
    }

    func tapLeaveWithoutSaving() throws {
        try leaveWithoutSavingButton().tap()
    }

    func leaveWithoutSavingButton() throws -> InspectableView<ViewType.Button> {
        try leaveWarningButton(withId: AccessibilityID.leaveWithoutSavingButton)
    }

    func leaveWarning() -> String? {
        try? inspect().vStack().confirmationDialog().message().text().string()
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: AccessibilityID.errorMessage).string()
    }

    func leaveButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.leaveButton)
    }

    private func leaveWarningButton(withId identifier: String) throws -> InspectableView<ViewType.Button> {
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
