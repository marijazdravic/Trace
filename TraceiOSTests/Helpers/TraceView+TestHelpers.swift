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

    func shownImage() throws -> Image {
        try inspect().find(ViewType.Image.self).actualImage()
    }

    func tryAgainButton() throws -> InspectableView<ViewType.Button> {
        try inspect().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.retryButton
        })
    }

    func tapLeave() throws {
        try leaveButton().tap()
    }

    func showsLeaveButton() -> Bool {
        (try? leaveButton()) != nil
    }

    func tapStay() throws {
        try leaveWarningButton(withId: AccessibilityID.stayButton).tap()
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
        try? inspect().find(ViewType.Text.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.errorMessage
        }).string()
    }

    private func leaveButton() throws -> InspectableView<ViewType.Button> {
        try inspect().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.leaveButton
        })
    }

    private func leaveWarningButton(withId identifier: String) throws -> InspectableView<ViewType.Button> {
        try inspect().vStack().confirmationDialog().actions().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }
}
