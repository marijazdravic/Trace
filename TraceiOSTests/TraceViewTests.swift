//
//  TraceViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation
import Testing
import TraceiOS
import SwiftUI
import ViewInspector
import TraceCore

struct TraceViewTests {
    private static let capturedImage = Image("captured image")
    private let textSaveErrorMessage = "Could not save the text."
    private let photoSaveErrorMessage = "Could not save the photo."
    private let photoRemovalErrorMessage = "Could not remove the photo."
    private let unsavedPhotoWarning = "The unsaved photo will be lost."
    private let unsavedPhotoAndTextWarning = "The unsaved photo and your text changes will be lost."
    private let unsavedTextWarning = "Your text changes will be lost."
    private let additionalPhotoImage = Image(systemName: "photo")

    @Test
    func onAppear_showsCapturedImageWhileSaveIsPending() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)

        try sut.callOnAppear()

        #expect(spy.messages == [.saveBlock])
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func capturedImage_fitsScreenKeepingAspectRatio() throws {
        let (sut, _) = makeSUT()

        #expect(try sut.capturedImageFitsScreen())
    }

    @Test
    func onAppearAgain_doesNotStartAnotherSave() throws {
        let (sut, spy) = makeSUT()

        try sut.callOnAppear()
        try sut.callOnAppear()

        #expect(spy.messages == [.saveBlock])
    }

    @Test
    func traceSaveSuccess_requestsPreparation() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()

        spy.completeBlockSave(with: .success(()))

        #expect(spy.messages == [.saveBlock, .prepare])
    }

    @Test
    func preparationSuccess_requestsPhotoSaveWithPreparedPhoto() throws {
        let (sut, spy) = makeSUT()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))

        spy.completePreparation(with: .success(preparedPhoto))

        #expect(spy.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto)])
    }

    @Test
    func photoSaveFailure_showsErrorMessageWithCapturedImage() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(uniquePreparedPhoto()))
        #expect(sut.errorMessage() == nil)

        spy.completePhotoSave(with: .failure(anyNSError()))

        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func photoSaveFailure_offersTryAgainAndDiscardPhoto() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()

        fail(.photoSave, on: spy)

        #expect(try sut.tryAgainButton().title() == "Try Again")
        #expect(try sut.leaveButton().title() == "Discard Photo")
    }

    @Test
    func tryAgainAfterPhotoSaveFailure_savesSamePreparedPhotoOnce() throws {
        let (sut, spy) = makeSUT()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(preparedPhoto))
        spy.completePhotoSave(with: .failure(anyNSError()))
        let tryAgainButton = try sut.tryAgainButton()

        try tryAgainButton.tap()
        try tryAgainButton.tap()

        #expect(spy.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto), .savePhoto(preparedPhoto)])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func traceSaveFailure_showsErrorMessageWithoutRequestingPreparation() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()

        spy.completeBlockSave(with: .failure(anyNSError()))

        #expect(spy.messages == [.saveBlock])
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func tryAgainAfterTraceSaveFailure_savesTraceOnceThenPrepares() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .failure(anyNSError()))
        let tryAgainButton = try sut.tryAgainButton()

        try tryAgainButton.tap()
        try tryAgainButton.tap()
        #expect(spy.messages == [.saveBlock, .saveBlock])
        #expect(sut.errorMessage() == nil)

        spy.completeBlockSave(with: .success(()), at: 1)
        #expect(spy.messages == [.saveBlock, .saveBlock, .prepare])
    }

    @Test
    func preparationFailure_showsErrorMessageWithoutRequestingPhotoSave() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()

        fail(.preparation, on: spy)

        #expect(spy.messages == [.saveBlock, .prepare])
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func tryAgainAfterPreparationFailure_preparesOnceThenSavesPhoto() throws {
        let (sut, spy) = makeSUT()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        fail(.preparation, on: spy)
        let tryAgainButton = try sut.tryAgainButton()

        try tryAgainButton.tap()
        try tryAgainButton.tap()
        #expect(spy.messages == [.saveBlock, .prepare, .prepare])
        #expect(sut.errorMessage() == nil)

        spy.completePreparation(with: .success(preparedPhoto), at: 1)
        #expect(spy.messages == [.saveBlock, .prepare, .prepare, .savePhoto(preparedPhoto)])
    }

    @Test
    func leaveAfterPhotoSaveFailure_warnsThatPhotoWillBeLost() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        #expect(sut.leaveWarning() == nil)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_asksToDiscardPhotoOrCancel() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)

        try sut.tapLeave()

        #expect(try sut.leaveWarningTitle() == "Discard Photo?")
        #expect(try sut.leaveWithoutSavingButton().title() == "Discard Photo")
        #expect(try sut.stayButton().title() == "Cancel")
    }

    @Test
    func leaveButtonAction_doesNotWarnAfterTryAgainStarted() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let leaveButton = try sut.leaveButton()
        try sut.tryAgainButton().tap()

        try leaveButton.tap()

        #expect(sut.leaveWarning() == nil)
    }

    @Test
    func stay_keepsCapturedImageAndErrorMessage() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapStay()

        #expect(sut.leaveWarning() == nil)
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
        #expect(spy.messages == messagesBeforeLeaving)
    }

    @Test
    func leaveWithoutSavingBeforeBlockIsSaved_closesWithoutRemovingAnything() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.blockSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()

        #expect(spy.messages == messagesBeforeLeaving + [.close])
        #expect(sut.leaveWarning() == nil)
    }

    @Test
    func leaveWithoutSavingButtonAction_closesOnceWhenActivatedTwiceBeforeBlockIsSaved() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.blockSave, on: spy)
        try sut.tapLeave()
        let leaveWithoutSavingButton = try sut.leaveWithoutSavingButton()

        try leaveWithoutSavingButton.tap()
        try leaveWithoutSavingButton.tap()

        #expect(spy.messages == [.saveBlock, .close])
    }

    @Test
    func discardPhotoButtonAction_removesPhotoBlockAfterPreparationFailure() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.preparation, on: spy)
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == [.saveBlock, .prepare, .removeBlock, .close])
    }

    @Test
    func leaveWithoutSavingButtonAction_closesConfirmationAfterTryAgainStarted() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let tryAgainButton = try sut.tryAgainButton()
        try sut.tapLeave()
        let leaveWithoutSavingButton = try sut.leaveWithoutSavingButton()
        try tryAgainButton.tap()

        try leaveWithoutSavingButton.tap()

        #expect(sut.leaveWarning() == nil)
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func leaveWithoutSavingAfterPhotoSaveFailure_removesPhotoBlockOnceThenCloses() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()
        let leaveWithoutSavingButton = try sut.leaveWithoutSavingButton()

        try leaveWithoutSavingButton.tap()
        try leaveWithoutSavingButton.tap()
        #expect(spy.messages == messagesBeforeLeaving + [.removeBlock])

        spy.completeBlockRemoval(with: .success(()))
        #expect(spy.messages == messagesBeforeLeaving + [.removeBlock, .close])
    }

    @Test
    func photoBlockRemovalFailure_staysOpenWithCapturedImageAndError() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        let messagesBeforeFailure = spy.messages

        spy.completeBlockRemoval(with: .failure(anyNSError()))

        #expect(spy.messages == messagesBeforeFailure)
        #expect(sut.errorMessage() == photoRemovalErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
        #expect(!sut.showsLeaveButton())
    }

    @Test
    func tryAgainAfterPhotoBlockRemovalFailure_removesPhotoBlockOnceThenCloses() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        spy.completeBlockRemoval(with: .failure(anyNSError()))
        let messagesBeforeRetry = spy.messages
        let tryAgainButton = try sut.tryAgainButton()

        try tryAgainButton.tap()
        try tryAgainButton.tap()
        #expect(spy.messages == messagesBeforeRetry + [.removeBlock])
        #expect(sut.errorMessage() == nil)

        spy.completeBlockRemoval(with: .success(()), at: 1)
        #expect(spy.messages == messagesBeforeRetry + [.removeBlock, .close])
    }

    // MARK: - Text

    @Test
    func textTypedWhilePhotoSaves_isSavedAfterAutosavePause() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()

        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == [.saveBlock, .addText(anyEdit())])
    }

    @Test
    func textTypedAfterPhotoIsSaved_isSavedAfterAutosavePause() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages

        try sut.typeText(anyEdit())
        #expect(spy.messages == messagesBeforeTyping)

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit())])
    }

    @Test
    func laterTextSave_replacesTextOfSavedBlock() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        let messagesAfterFirstSave = spy.messages

        try sut.typeText(anotherEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesAfterFirstSave + [.replaceText(anotherEdit())])
    }

    @Test
    func clearingSavedText_removesTextBlock() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        let messagesBeforeClearing = spy.messages

        try sut.typeText(emptyText())

        #expect(spy.messages == messagesBeforeClearing + [.removeText])
    }

    @Test
    func clearingUnsavedText_removesNothing() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages

        try sut.typeText(anyEdit())
        try sut.typeText(emptyText())

        #expect(spy.messages == messagesBeforeTyping)
    }

    @Test
    func textAfterClearing_addsTextBlockAgain() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        try sut.typeText(emptyText())
        let messagesAfterClearing = spy.messages

        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesAfterClearing + [.addText(anyEdit())])
    }

    @Test
    func textSaveFailureWhileTyping_showsNoErrorAndKeepsPhoto() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages

        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit())])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func sceneBackground_savesUnsavedTextWhilePhotoSaves() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyText())

        try sut.callScenePhaseChange(to: .background)

        #expect(spy.messages == [.saveBlock, .addText(anyText())])
    }

    @Test
    func onDisappear_savesUnsavedText() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.callOnDisappear()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit())])
    }

    // MARK: - Home

    @Test
    func homeWithNothingToSave_closes() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeHome = spy.messages

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeHome + [.close])
    }

    @Test
    func homeWithUnsavedText_savesTextThenCloses() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit()), .close])
    }

    @Test
    func homeTextSaveFailure_staysOpenWithTextAndError() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit())])
        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == anyEdit())
    }

    @Test
    func homeButtonAction_offersDiscardChangesWhenTextSaveFails() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(try sut.leaveButton().title() == "Discard Changes")
    }

    @Test
    func discardChangesButtonAction_asksToDiscardChangesOrCancel() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tapLeave()

        #expect(try sut.leaveWarningTitle() == "Discard Changes?")
        #expect(try sut.leaveWithoutSavingButton().title() == "Discard Changes")
        #expect(try sut.stayButton().title() == "Cancel")
    }

    @Test
    func tryAgainAfterHomeTextSaveFailure_savesTextThenCloses() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit()), .addText(anyEdit()), .close])
    }

    @Test
    func homeButtonAction_keepsFailedTextEditUntilTryAgainSavesItAndCloses() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        let saveError = anyNSError()
        spy.textReplaceResults = [.failure(saveError), .failure(saveError), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        let messagesAfterFirstSave = spy.messages
        let editedText = anotherEdit()
        try sut.typeText(editedText)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        let messagesAfterAutosave = messagesAfterFirstSave + [.replaceText(editedText)]
        #expect(spy.messages == messagesAfterAutosave)

        try sut.tapHome()

        let messagesAfterHome = messagesAfterAutosave + [.replaceText(editedText)]
        #expect(spy.messages == messagesAfterHome)
        try #require(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == editedText)

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesAfterHome + [.replaceText(editedText), .close])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func homeButtonAction_keepsFailedTextRemovalUntilTryAgainRemovesItAndCloses() throws {
        let (sut, spy) = makeSUT()
        let removalError = anyNSError()
        spy.textRemoveResults = [.failure(removalError), .failure(removalError), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        let messagesAfterFirstSave = spy.messages
        try sut.typeText(emptyText())
        let messagesAfterClearing = messagesAfterFirstSave + [.removeText]
        #expect(spy.messages == messagesAfterClearing)

        try sut.tapHome()

        let messagesAfterHome = messagesAfterClearing + [.removeText]
        #expect(spy.messages == messagesAfterHome)
        try #require(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == emptyText())

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesAfterHome + [.removeText, .close])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func homeWhilePhotoSaves_showsProgressThenClosesAfterPhotoIsSaved() throws {
        let (sut, spy) = makeSUT()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(preparedPhoto))
        #expect(!sut.showsProgress())

        try sut.tapHome()
        #expect(sut.showsProgress())
        #expect(spy.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto)])

        spy.completePhotoSave(with: .success(()))
        #expect(spy.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto), .close])
    }

    @Test
    func homeWhilePhotoSaves_staysOpenWhenTextSaveFails() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        try sut.tapHome()

        completePhotoSaving(on: spy)

        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func homePhotoSaveFailure_staysOpenUntilTryAgainSavesPhoto() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(uniquePreparedPhoto()))
        try sut.tapHome()

        spy.completePhotoSave(with: .failure(anyNSError()))
        #expect(!sut.showsProgress())
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(!spy.messages.contains(.close))

        try sut.tryAgainButton().tap()
        #expect(sut.showsProgress())

        spy.completePhotoSave(with: .success(()), at: 1)
        #expect(spy.messages.last == .close)
    }

    @Test
    func textChangedAfterHomeTextSaveFailure_keepsScreenOpenWhenTryAgainSavesText() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.typeText(anotherEdit())
        try sut.tryAgainButton().tap()

        #expect(spy.messages.last == .addText(anotherEdit()))
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func autosaveAfterHomeTextSaveFailure_removesErrorWhenTextIsSaved() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.last == .addText(anotherEdit()))
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func leaveAfterHomeTextSaveFailure_warnsThatOnlyTextChangesWillBeLost() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedTextWarning)
    }

    @Test
    func leaveAfterPhotoSaveFailureWithText_warnsThatOnlyPhotoWillBeLost() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoWarning)
    }

    @Test
    func leaveWithoutSavingAfterPhotoSaveFailure_savesTextThenCloses() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == messagesBeforeLeaving + [.removeBlock, .addText(anyEdit()), .close])
    }

    @Test
    func leaveWithoutSavingAfterPhotoSaveFailure_staysOpenWithoutPhotoWhenTextSaveFails() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()
        spy.completeBlockRemoval(with: .success(()))

        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == anyEdit())
        #expect(throws: (any Error).self) { try sut.shownImage() }
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func tryAgainAfterPhotoBlockRemovalFailure_staysOpenAndSavesTextTypedAfterFailure() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        spy.completeBlockRemoval(with: .failure(anyNSError()))
        try sut.typeText(anyEdit())

        try sut.tryAgainButton().tap()
        spy.completeBlockRemoval(with: .success(()), at: 1)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.contains(.addText(anyEdit())))
        #expect(!spy.messages.contains(.close))
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func textChangedAfterHomePhotoSaveFailure_keepsScreenOpenWhenTryAgainSavesPhoto() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.tapHome()
        fail(.photoSave, on: spy)
        try sut.typeText(anyEdit())

        try sut.tryAgainButton().tap()
        spy.completePhotoSave(with: .success(()), at: 1)

        #expect(sut.errorMessage() == nil)
        #expect(!sut.showsProgress())
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func tryAgainButtonAction_savesTextTogetherWithPhoto() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        try sut.typeText(anyText())
        try sut.tapHome()
        fail(.photoSave, on: spy)
        try sut.typeText(anyEdit())

        try sut.tryAgainButton().tap()
        spy.completePhotoSave(with: .success(()), at: 1)

        #expect(spy.messages.contains(.addText(anyEdit())))
        #expect(sut.errorMessage() == nil)
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func homeButtonAction_savesTextBeforeRetryingPhoto() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.typeText(anyEdit())
        let messagesBeforeHome = spy.messages

        try sut.tapHome()

        #expect(spy.messages.dropFirst(messagesBeforeHome.count).first == .addText(anyEdit()))
    }

    @Test
    func sceneBackground_retriesTextAfterHomeTextSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeBackground = spy.messages

        try sut.callScenePhaseChange(to: .background)

        #expect(spy.messages == messagesBeforeBackground + [.addText(anyEdit())])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func sceneBackground_savesTextAfterPhotoSaveFailure() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.typeText(anyEdit())
        let messagesBeforeBackground = spy.messages

        try sut.callScenePhaseChange(to: .background)

        #expect(spy.messages == messagesBeforeBackground + [.addText(anyEdit())])
        #expect(sut.errorMessage() == photoSaveErrorMessage)
    }

    @Test
    func leaveWithoutSavingAfterHomeTextSaveFailure_closesWithoutSavingOrRemoving() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()

        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func leaveWithoutSaving_doesNotSaveDiscardedTextAfterAutosavePause() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        let messagesAfterLeaving = spy.messages

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesAfterLeaving)
    }

    @Test
    func leaveWithoutSavingAfterAutosaveSavesText_closesScreen() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())
        try sut.tapLeave()
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        try sut.tapLeaveWithoutSaving()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit()), .addText(anotherEdit()), .close])
    }

    @Test
    func textReturnedToSavedTextAfterHomeTextSaveFailure_removesErrorAndDiscardChanges() throws {
        let (sut, spy) = makeSUT()
        spy.textReplaceResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        try sut.typeText(anotherEdit())
        try sut.tapHome()
        try #require(sut.errorMessage() == textSaveErrorMessage)

        try sut.typeText(anyText())

        #expect(sut.errorMessage() == nil)
        #expect(throws: (any Error).self) { try sut.leaveButton() }
    }

    @Test
    func discardChangesButtonAction_closesOnceWhenActivatedTwice() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeDiscard = spy.messages
        try sut.tapLeave()
        let discardChangesButton = try sut.leaveWithoutSavingButton()

        try discardChangesButton.tap()
        try discardChangesButton.tap()

        #expect(spy.messages == messagesBeforeDiscard + [.close])
    }

    @Test
    func homeButtonAction_doesNothingAfterDiscardChanges() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        let messagesAfterDiscard = spy.messages

        try sut.tapHome()

        #expect(spy.messages == messagesAfterDiscard)
    }

    @Test
    func onDisappearAfterLeavingWithoutSaving_savesNothing() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()
        let messagesAfterLeaving = spy.messages

        try sut.callOnDisappear()

        #expect(spy.messages == messagesAfterLeaving)
    }

    @Test
    func confirmationDismissedAfterDiscard_doesNotSaveDiscardedText() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapLeave()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        try sut.tapLeaveWithoutSaving()
        let messagesAfterLeaving = spy.messages

        try confirmation.dismiss()
        try sut.callOnDisappear()

        #expect(spy.messages == messagesAfterLeaving)
    }

    @Test
    func confirmationDismissedWhilePhotoBlockIsRemoved_closesAfterRemoval() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapLeave()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        try sut.tapLeaveWithoutSaving()
        let messagesAfterLeaving = spy.messages

        try confirmation.dismiss()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == messagesAfterLeaving + [.close])
    }

    @Test
    func stayAfterHomeTextSaveFailure_keepsScreenOpenWhenTryAgainSavesText() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapLeave()
        try sut.tapStay()

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit()), .addText(anyEdit())])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func homeAfterPhotoSaveFailure_savesPhotoAgainThenCloses() throws {
        let (sut, spy) = makeSUT()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(preparedPhoto))
        spy.completePhotoSave(with: .failure(anyNSError()))

        try sut.tapHome()
        #expect(spy.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto), .savePhoto(preparedPhoto)])
        #expect(sut.showsProgress())

        spy.completePhotoSave(with: .success(()), at: 1)
        #expect(spy.messages.last == .close)
    }

    // MARK: - Additional Photo

    @Test
    func addPhoto_isAvailableOnlyAfterFirstPhotoIsSaved() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        #expect(try sut.addPhotoButton().isDisabled())

        completePhotoSaving(on: spy)

        #expect(try !sut.addPhotoButton().isDisabled())
    }

    @Test
    func addPhoto_requestsCameraAndChangesNothingElse() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTap = spy.messages

        try sut.addPhotoButton().tap()

        #expect(spy.messages == messagesBeforeTap + [.openCamera])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func addedPhoto_isShownUnderFirstPhotoAndSavesItsSteps() throws {
        let firstImage = Image("first image")
        let addedImage = additionalPhotoImage
        let (sut, viewModel, spy) = makeScreen(capturedImage: firstImage)
        let addedPhoto = TraceViewSpy()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeAdding = spy.messages

        viewModel.addPhoto(makePhotoSave(capturedImage: addedImage, spy: addedPhoto))
        #expect(try sut.shownImages() == [firstImage, addedImage])

        addedPhoto.completeBlockSave(with: .success(()))
        addedPhoto.completePreparation(with: .success(preparedPhoto))
        #expect(addedPhoto.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto)])
        #expect(spy.messages == messagesBeforeAdding)
    }

    @Test
    func addPhoto_isUnavailableWhileAddedPhotoSaves() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)

        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        #expect(try sut.addPhotoButton().isDisabled())

        completePhotoSaving(on: addedPhoto)
        #expect(try !sut.addPhotoButton().isDisabled())
    }

    @Test
    func textTypedWhileAddedPhotoSaves_isSavedAfterAutosavePause() throws {
        let scheduler = TestScheduler()
        let (sut, viewModel, spy) = makeScreen(scheduler: scheduler)
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: TraceViewSpy()))
        let messagesBeforeTyping = spy.messages

        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesBeforeTyping + [.addText(anyEdit())])
    }

    @Test
    func addedPhotoBlockSaveFailure_showsErrorWithoutSavingPhoto() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))

        fail(.blockSave, on: addedPhoto)

        #expect(addedPhoto.messages == [.saveBlock])
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.addPhotoButton().isDisabled())
    }

    @Test
    func tryAgainAfterAddedPhotoSaveFailure_savesOnlySamePreparedPhoto() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        addedPhoto.completeBlockSave(with: .success(()))
        addedPhoto.completePreparation(with: .success(preparedPhoto))
        addedPhoto.completePhotoSave(with: .failure(anyNSError()))
        let messagesBeforeRetry = spy.messages

        try sut.tryAgainButton().tap()

        #expect(addedPhoto.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto), .savePhoto(preparedPhoto)])
        #expect(spy.messages == messagesBeforeRetry)
    }

    @Test
    func leaveAfterAddedPhotoSaveFailure_warnsThatOnlyNewPhotoWillBeLost() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_warnsOnlyAboutNewPhotoWhenTextIsSaved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        let text = anyText()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(text)
        try #require(spy.messages.last == .addText(text))
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_keepsWarningWhenAutosaveSavesTextWhileConfirmationIsOpen() throws {
        let scheduler = TestScheduler()
        let (sut, viewModel, spy) = makeScreen(scheduler: scheduler)
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.typeText(anyText())
        try sut.tapHome()
        addedPhoto.completePhotoSave(with: .failure(anyNSError()), at: 1)
        try sut.typeText(anyEdit())
        try sut.tapLeave()
        try #require(sut.leaveWarning() == unsavedPhotoAndTextWarning)

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        try #require(spy.messages.last == .addText(anyEdit()))
        #expect(sut.leaveWarning() == unsavedPhotoAndTextWarning)
    }

    @Test
    func discardChangesButtonAction_warnsOnlyAboutTextWhenAdditionalPhotoIsSaved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        completePhotoSaving(on: addedPhoto)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try #require(sut.errorMessage() == textSaveErrorMessage)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedTextWarning)
    }

    @Test
    func confirmationDismissed_keepsTextAndErrorWithoutClosing() throws {
        let (sut, spy) = makeSUT()
        spy.textAddResults = [.failure(anyNSError())]
        let text = anyEdit()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(text)
        try sut.tapHome()
        try sut.tapLeave()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        let messagesBeforeDismissal = spy.messages

        try confirmation.dismiss()

        #expect((try? sut.inspect().vStack().confirmationDialog()) == nil)
        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == text)
        #expect(spy.messages == messagesBeforeDismissal)
    }

    @Test
    func leaveWithoutSavingAfterAddedPhotoSaveFailure_removesOnlyItsBlockThenCloses() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()
        #expect(addedPhoto.messages.last == .removeBlock)
        #expect(spy.messages == messagesBeforeLeaving)

        addedPhoto.completeBlockRemoval(with: .success(()))
        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func leaveWithoutSavingAfterAddedPhotoBlockSaveFailure_closesWithoutRemoval() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.blockSave, on: addedPhoto)
        let messagesBeforeLeaving = spy.messages
        try sut.tapLeave()

        try sut.tapLeaveWithoutSaving()

        #expect(addedPhoto.messages == [.saveBlock])
        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func addedPhotoBlockRemovalFailure_staysOpenUntilTryAgainRemovesIt() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.tapLeave()
        try sut.tapLeaveWithoutSaving()

        addedPhoto.completeBlockRemoval(with: .failure(anyNSError()))
        #expect(sut.errorMessage() == photoRemovalErrorMessage)
        #expect(!spy.messages.contains(.close))

        try sut.tryAgainButton().tap()
        addedPhoto.completeBlockRemoval(with: .success(()), at: 1)
        #expect(spy.messages.last == .close)
    }

    @Test
    func homeWhileAddedPhotoSaves_waitsThenClosesAfterItIsSaved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))

        try sut.tapHome()
        #expect(sut.showsProgress())
        #expect(!spy.messages.contains(.close))

        completePhotoSaving(on: addedPhoto)
        #expect(spy.messages.last == .close)
    }

    @Test
    func homeButtonAction_savesTextTypedWhileAdditionalPhotoSavesThenCloses() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        let messagesBeforeHome = spy.messages
        try sut.tapHome()
        try sut.typeText(anyEdit())
        #expect(spy.messages == messagesBeforeHome)

        completePhotoSaving(on: addedPhoto)

        #expect(spy.messages == messagesBeforeHome + [.addText(anyEdit()), .close])
    }

    @Test
    func homeWhileAddedPhotoSaves_staysOpenWithErrorWhenItsSaveFails() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        try sut.tapHome()

        fail(.photoSave, on: addedPhoto)

        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(!sut.showsProgress())
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func homeAfterAddedPhotoSaveFailure_savesItAgainThenCloses() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        let preparedPhoto = uniquePreparedPhoto()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        addedPhoto.completeBlockSave(with: .success(()))
        addedPhoto.completePreparation(with: .success(preparedPhoto))
        addedPhoto.completePhotoSave(with: .failure(anyNSError()))

        try sut.tapHome()
        #expect(addedPhoto.messages == [.saveBlock, .prepare, .savePhoto(preparedPhoto), .savePhoto(preparedPhoto)])
        #expect(sut.showsProgress())

        addedPhoto.completePhotoSave(with: .success(()), at: 1)
        #expect(spy.messages.last == .close)
    }

    @Test
    func leaveAfterAddedPhotoSaveFailureWithUnsavedText_warnsThatOnlyPhotoWillBeLost() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        try sut.typeText(anyEdit())
        fail(.photoSave, on: addedPhoto)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoWarning)
    }

    @Test
    func leaveAfterHomeTextSaveFailure_isNotPossibleWhileAddedPhotoSaves() throws {
        let (sut, viewModel, spy) = makeScreen()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapLeave()
        let leaveWithoutSavingButton = try sut.leaveWithoutSavingButton()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: TraceViewSpy()))

        try leaveWithoutSavingButton.tap()

        #expect(!sut.showsLeaveButton())
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func leaveAfterHomeTextSaveFailure_isNotPossibleWhileAddedPhotoBlockIsRemoved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.tapLeave()
        let leaveWithoutSavingButton = try sut.leaveWithoutSavingButton()
        try leaveWithoutSavingButton.tap()
        #expect(!sut.showsLeaveButton())

        try leaveWithoutSavingButton.tap()
        addedPhoto.completeBlockRemoval(with: .success(()))

        #expect(spy.messages.filter { $0 == .close }.count == 1)
    }

    @Test
    func addedPhotoSavedAfterHomeTextSaveFailure_keepsScreenOpenWithError() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        try sut.typeText(anyEdit())
        try sut.tapHome()

        completePhotoSaving(on: addedPhoto)

        #expect(spy.messages.last == .addText(anyEdit()))
        #expect(sut.errorMessage() == textSaveErrorMessage)
    }

    @Test
    func addedPhotoAfterHomeTextSaveFailure_withdrawsHomeRequest() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textAddResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))

        completePhotoSaving(on: addedPhoto)
        try sut.tryAgainButton().tap()

        #expect(spy.messages.last == .addText(anyEdit()))
        #expect(!spy.messages.contains(.close))
        #expect(!sut.showsProgress())
    }

    @Test
    func addPhotoWhileAddedPhotoSaves_isRefused() throws {
        let (sut, viewModel, spy) = makeScreen()
        let secondPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: TraceViewSpy()))

        viewModel.addPhoto(makePhotoSave(capturedImage: Image("second image"), spy: secondPhoto))

        #expect(try sut.shownImages().count == 2)
        #expect(secondPhoto.messages.isEmpty)
    }

    @Test
    func addPhotoAfterClosing_isRefused() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.tapHome()

        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))

        #expect(addedPhoto.messages.isEmpty)
    }

    @Test
    func leaveAfterHomeTextSaveFailureAndAddedPhotoFailure_warnsAboutBoth() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textAddResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapLeave()

        #expect(sut.leaveWarning() == unsavedPhotoAndTextWarning)
    }

    @Test
    func addPhotoButtonAction_doesNotRequestCameraAfterClosing() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let addPhotoButton = try sut.addPhotoButton()
        try sut.tapHome()

        try addPhotoButton.tap()

        #expect(spy.messages.last == .close)
    }

    // MARK: - Memory

    @Test(arguments: [PendingStep.preparation, .blockSave, .photoSave, .blockRemoval])
    func pendingStep_doesNotKeepViewModelOrPhotoSaveAlive(pendingStep: PendingStep) throws {
        let spy = TraceViewSpy()
        weak var weakViewModel: TraceViewModel?
        weak var weakPhotoSave: PhotoSave?

        do {
            let photoSave = makePhotoSave(capturedImage: Self.capturedImage, spy: spy)
            let viewModel = makeViewModel(firstPhoto: photoSave, spy: spy)
            weakViewModel = viewModel
            weakPhotoSave = photoSave
            try wait(for: pendingStep, sut: TraceView(model: viewModel), spy: spy)
        }

        #expect(weakViewModel == nil)
        #expect(weakPhotoSave == nil)
    }

    @Test
    func pendingAddedPhoto_doesNotKeepViewModelOrItselfAlive() throws {
        let spy = TraceViewSpy()
        let addedPhotoSpy = TraceViewSpy()
        weak var weakViewModel: TraceViewModel?
        weak var weakAddedPhoto: PhotoSave?

        do {
            let viewModel = makeViewModel(firstPhoto: makePhotoSave(capturedImage: Self.capturedImage, spy: spy), spy: spy)
            let addedPhoto = makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhotoSpy)
            weakViewModel = viewModel
            weakAddedPhoto = addedPhoto
            try TraceView(model: viewModel).callOnAppear()
            completePhotoSaving(on: spy)
            viewModel.addPhoto(addedPhoto)
        }

        #expect(weakViewModel == nil)
        #expect(weakAddedPhoto == nil)
    }

    // MARK: - Helpers

    private func makeSUT(
        capturedImage: Image = Self.capturedImage,
        scheduler: TestScheduler = TestScheduler()
    ) -> (sut: TraceView, spy: TraceViewSpy) {
        let (sut, _, spy) = makeScreen(capturedImage: capturedImage, scheduler: scheduler)
        return (sut, spy)
    }

    private func makeScreen(
        capturedImage: Image = Self.capturedImage,
        scheduler: TestScheduler = TestScheduler()
    ) -> (sut: TraceView, viewModel: TraceViewModel, spy: TraceViewSpy) {
        let spy = TraceViewSpy()
        let firstPhoto = makePhotoSave(capturedImage: capturedImage, spy: spy)
        let viewModel = makeViewModel(firstPhoto: firstPhoto, spy: spy, scheduler: scheduler)
        return (TraceView(model: viewModel), viewModel, spy)
    }

    private func makeViewModel(
        firstPhoto: PhotoSave,
        spy: TraceViewSpy,
        scheduler: TestScheduler = TestScheduler()
    ) -> TraceViewModel {
        TraceViewModel(
            firstPhoto: firstPhoto,
            autosave: makeAutosave(spy: spy, scheduler: scheduler),
            onAddPhoto: spy.openCamera,
            onClose: spy.close
        )
    }

    private func makePhotoSave(capturedImage: Image, spy: TraceViewSpy) -> PhotoSave {
        PhotoSave(
            capturedImage: capturedImage,
            saveBlock: spy.saveBlock,
            prepare: spy.prepare,
            savePhoto: spy.savePhoto,
            removeBlock: spy.removeBlock
        )
    }

    private func makeAutosave(spy: TraceViewSpy, scheduler: TestScheduler) -> TextAutosave {
        let textBlock = TextBlockOperations(addText: spy.addText, replaceText: spy.replaceText, removeText: spy.removeText)
        return TextAutosave(
            initialText: "",
            save: textBlock.save,
            discard: textBlock.remove,
            schedule: scheduler.schedule,
            currentTime: { scheduler.currentInstant }
        )
    }

    enum FailedStep {
        case blockSave
        case preparation
        case photoSave
    }

    private func completePhotoSaving(on spy: TraceViewSpy) {
        spy.completeBlockSave(with: .success(()))
        spy.completePreparation(with: .success(uniquePreparedPhoto()))
        spy.completePhotoSave(with: .success(()))
    }

    private func fail(_ step: FailedStep, on spy: TraceViewSpy) {
        switch step {
        case .blockSave:
            spy.completeBlockSave(with: .failure(anyNSError()))
        case .preparation:
            spy.completeBlockSave(with: .success(()))
            spy.completePreparation(with: .failure(anyNSError()))
        case .photoSave:
            spy.completeBlockSave(with: .success(()))
            spy.completePreparation(with: .success(uniquePreparedPhoto()))
            spy.completePhotoSave(with: .failure(anyNSError()))
        }
    }

    enum PendingStep {
        case blockSave
        case preparation
        case photoSave
        case blockRemoval
    }

    private func wait(for step: PendingStep, sut: TraceView, spy: TraceViewSpy) throws {
        try sut.callOnAppear()
        switch step {
        case .blockSave:
            break
        case .preparation:
            spy.completeBlockSave(with: .success(()))
        case .photoSave:
            spy.completeBlockSave(with: .success(()))
            spy.completePreparation(with: .success(uniquePreparedPhoto()))
        case .blockRemoval:
            fail(.photoSave, on: spy)
            try sut.tapLeave()
            try sut.tapLeaveWithoutSaving()
        }
    }

    private func uniquePreparedPhoto() -> PreparedPhoto {
        PreparedPhoto(mainImage: uniquePhoto(), thumbnail: uniquePhoto())
    }

    private func uniquePhoto() -> Photo {
        Photo(data: Data(UUID().uuidString.utf8))!
    }

    private final class TraceViewSpy {
        enum Message: Equatable {
            case prepare
            case saveBlock
            case savePhoto(PreparedPhoto)
            case removeBlock
            case addText(String)
            case replaceText(String)
            case removeText
            case openCamera
            case close
        }

        private(set) var messages = [Message]()
        var textAddResults = [Result<Void, Error>]()
        var textReplaceResults = [Result<Void, Error>]()
        var textRemoveResults = [Result<Void, Error>]()
        private var preparationCompletions = [@MainActor (Result<PreparedPhoto, Error>) -> Void]()
        private var blockSaveCompletions = [@MainActor (Result<Void, Error>) -> Void]()
        private var photoSaveCompletions = [@MainActor (Result<Void, Error>) -> Void]()
        private var blockRemovalCompletions = [@MainActor (Result<Void, Error>) -> Void]()

        func prepare(completion: @escaping @MainActor (Result<PreparedPhoto, Error>) -> Void) {
            messages.append(.prepare)
            preparationCompletions.append(completion)
        }

        func saveBlock(completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
            messages.append(.saveBlock)
            blockSaveCompletions.append(completion)
        }

        func savePhoto(_ preparedPhoto: PreparedPhoto, completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
            messages.append(.savePhoto(preparedPhoto))
            photoSaveCompletions.append(completion)
        }

        func removeBlock(completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
            messages.append(.removeBlock)
            blockRemovalCompletions.append(completion)
        }

        func addText(_ text: TextContent) throws {
            messages.append(.addText(text.text))
            guard !textAddResults.isEmpty else { return }
            try textAddResults.removeFirst().get()
        }

        func replaceText(_ text: TextContent) throws {
            messages.append(.replaceText(text.text))
            guard !textReplaceResults.isEmpty else { return }
            try textReplaceResults.removeFirst().get()
        }

        func removeText() throws {
            messages.append(.removeText)
            guard !textRemoveResults.isEmpty else { return }
            try textRemoveResults.removeFirst().get()
        }

        func openCamera() {
            messages.append(.openCamera)
        }

        func close() {
            messages.append(.close)
        }

        func completePreparation(with result: Result<PreparedPhoto, Error>, at index: Int = 0) {
            preparationCompletions[index](result)
        }

        func completeBlockSave(with result: Result<Void, Error>, at index: Int = 0) {
            blockSaveCompletions[index](result)
        }

        func completePhotoSave(with result: Result<Void, Error>, at index: Int = 0) {
            photoSaveCompletions[index](result)
        }

        func completeBlockRemoval(with result: Result<Void, Error>, at index: Int = 0) {
            blockRemovalCompletions[index](result)
        }
    }
}
