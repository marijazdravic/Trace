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
    private let tryAgainButtonTitle = "Try Again"
    private let cancelButtonTitle = "Cancel"
    private let discardChangesButtonTitle = "Discard Changes"
    private let discardPhotoButtonTitle = "Discard Photo"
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
    func init_showsHomeAndAddPhotoButtonTitles() throws {
        let (sut, _) = makeSUT()

        #expect(try sut.homeButtonTitle() == "Home")
        #expect(try sut.addPhotoButtonTitle() == "Add photo")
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

        #expect(try sut.tryAgainButton().title() == tryAgainButtonTitle)
        #expect(try sut.discardButton().title() == discardPhotoButtonTitle)
    }

    @Test
    func tryAgainButtonAction_retriesTheSamePhotoOnceAfterSaveFails() throws {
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
    func tryAgainButtonAction_retriesTheTraceOnceThenPreparesThePhoto() throws {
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
    func tryAgainButtonAction_retriesPreparationOnceThenSavesThePhoto() throws {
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
    func discardPhotoButtonAction_warnsThatThePhotoWillBeLostWhenSavingFails() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        #expect(sut.discardWarning() == nil)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_asksToDiscardPhotoOrCancel() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)

        try sut.tapDiscard()

        #expect(try sut.discardConfirmationTitle() == "Discard Photo?")
        #expect(try sut.confirmDiscardButton().title() == discardPhotoButtonTitle)
        #expect(try sut.cancelDiscardButton().title() == cancelButtonTitle)
    }

    @Test
    func discardPhotoButtonAction_doesNotOpenConfirmationAfterRetryStarts() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let discardButton = try sut.discardButton()
        try sut.tryAgainButton().tap()

        try discardButton.tap()

        #expect(sut.discardWarning() == nil)
    }

    @Test
    func cancelButtonAction_keepsCapturedImageAndError() throws {
        let capturedImage = Self.capturedImage
        let (sut, spy) = makeSUT(capturedImage: capturedImage)
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapCancelDiscard()

        #expect(sut.discardWarning() == nil)
        #expect(sut.errorMessage() == photoSaveErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
        #expect(spy.messages == messagesBeforeLeaving)
    }

    @Test
    func discardPhotoButtonAction_closesWithoutDeletingAnythingWhenTheBlockWasNeverSaved() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.blockSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()

        #expect(spy.messages == messagesBeforeLeaving + [.close])
        #expect(sut.discardWarning() == nil)
    }

    @Test
    func discardPhotoButtonAction_closesOnceWhenConfirmedTwiceBeforeTheBlockIsSaved() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.blockSave, on: spy)
        try sut.tapDiscard()
        let confirmDiscardButton = try sut.confirmDiscardButton()

        try confirmDiscardButton.tap()
        try confirmDiscardButton.tap()

        #expect(spy.messages == [.saveBlock, .close])
    }

    @Test
    func discardPhotoButtonAction_removesPhotoBlockAfterPreparationFailure() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.preparation, on: spy)
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == [.saveBlock, .prepare, .removeBlock, .close])
    }

    @Test
    func discardPhotoButtonAction_dismissesConfirmationAndKeepsTraceOpenAfterRetryStarts() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let tryAgainButton = try sut.tryAgainButton()
        try sut.tapDiscard()
        let confirmDiscardButton = try sut.confirmDiscardButton()
        try tryAgainButton.tap()

        try confirmDiscardButton.tap()

        #expect(sut.discardWarning() == nil)
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func discardPhotoButtonAction_removesThePhotoOnceThenClosesWhenConfirmedTwice() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()
        let confirmDiscardButton = try sut.confirmDiscardButton()

        try confirmDiscardButton.tap()
        try confirmDiscardButton.tap()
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
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
        let messagesBeforeFailure = spy.messages

        spy.completeBlockRemoval(with: .failure(anyNSError()))

        #expect(spy.messages == messagesBeforeFailure)
        #expect(sut.errorMessage() == photoRemovalErrorMessage)
        #expect(try sut.shownImage() == capturedImage)
        #expect(!sut.showsDiscardButton())
    }

    @Test
    func tryAgainButtonAction_removesThePhotoOnceThenClosesAfterRemovalFails() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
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

        #expect(spy.messages == [.saveBlock, .saveText(anyEdit())])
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
        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit())])
    }

    @Test
    func laterTextSave_savesTheNewText() throws {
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

        #expect(spy.messages == messagesAfterFirstSave + [.saveText(anotherEdit())])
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
    func textAfterClearing_isSavedAgain() throws {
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

        #expect(spy.messages == messagesAfterClearing + [.saveText(anyEdit())])
    }

    @Test
    func textSaveFailureWhileTyping_showsNoErrorAndKeepsPhoto() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages

        try sut.typeText(anyEdit())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit())])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func sceneBackground_savesUnsavedTextWhilePhotoSaves() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyText())

        try sut.callScenePhaseChange(to: .background)

        #expect(spy.messages == [.saveBlock, .saveText(anyText())])
    }

    @Test
    func onDisappear_savesUnsavedText() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.callOnDisappear()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit())])
    }

    // MARK: - Home

    @Test
    func homeButtonAction_closesWhenEverythingIsSaved() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeHome = spy.messages

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeHome + [.close])
    }

    @Test
    func homeButtonAction_savesPendingTextThenCloses() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit()), .close])
    }

    @Test
    func homeButtonAction_keepsTheTextAndShowsAnErrorWhenSavingFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit())])
        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == anyEdit())
    }

    @Test
    func homeButtonAction_offersDiscardChangesWhenTextSaveFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())

        try sut.tapHome()

        #expect(try sut.discardButton().title() == discardChangesButtonTitle)
    }

    @Test
    func discardChangesButtonAction_asksToDiscardChangesOrCancel() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tapDiscard()

        #expect(try sut.discardConfirmationTitle() == "Discard Changes?")
        #expect(try sut.confirmDiscardButton().title() == discardChangesButtonTitle)
        #expect(try sut.cancelDiscardButton().title() == cancelButtonTitle)
    }

    @Test
    func tryAgainButtonAction_savesTheTextThenClosesAfterHomeFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit()), .saveText(anyEdit()), .close])
    }

    @Test
    func homeButtonAction_keepsFailedTextEditUntilTryAgainSavesItAndCloses() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        let saveError = anyNSError()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        spy.textSaveResults = [.failure(saveError), .failure(saveError), .success(())]
        let messagesAfterFirstSave = spy.messages
        let editedText = anotherEdit()
        try sut.typeText(editedText)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        let messagesAfterAutosave = messagesAfterFirstSave + [.saveText(editedText)]
        #expect(spy.messages == messagesAfterAutosave)

        try sut.tapHome()

        let messagesAfterHome = messagesAfterAutosave + [.saveText(editedText)]
        #expect(spy.messages == messagesAfterHome)
        try #require(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == editedText)

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesAfterHome + [.saveText(editedText), .close])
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
    func homeButtonAction_showsProgressThenClosesWhenThePhotoIsSaved() throws {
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
    func homeButtonAction_staysOpenWhenTextSavingFailsWhileThePhotoSaves() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        try sut.tapHome()

        completePhotoSaving(on: spy)

        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func homeButtonAction_staysOpenUntilTheFailedPhotoSaveSucceedsOnRetry() throws {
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
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.typeText(anotherEdit())
        try sut.tryAgainButton().tap()

        #expect(spy.messages.last == .saveText(anotherEdit()))
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func autosaveAfterHomeTextSaveFailure_removesErrorWhenTextIsSaved() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.last == .saveText(anotherEdit()))
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func discardChangesButtonAction_warnsOnlyAboutTextWhenItsSaveFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedTextWarning)
    }

    @Test
    func discardPhotoButtonAction_warnsOnlyAboutThePhotoWhenTextHasUnsavedEdits() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_preservesTheTextThenClosesWhenOnlyThePhotoFails() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == messagesBeforeLeaving + [.removeBlock, .saveText(anyEdit()), .close])
    }

    @Test
    func discardPhotoButtonAction_keepsTheTraceOpenWithoutThePhotoWhenTextSavingFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        try sut.typeText(anyEdit())
        fail(.photoSave, on: spy)
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()
        spy.completeBlockRemoval(with: .success(()))

        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == anyEdit())
        #expect(throws: (any Error).self) { try sut.shownImage() }
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func tryAgainButtonAction_savesNewTextAndKeepsTheTraceOpenAfterPhotoRemovalFails() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        try sut.callOnAppear()
        fail(.photoSave, on: spy)
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
        spy.completeBlockRemoval(with: .failure(anyNSError()))
        try sut.typeText(anyEdit())

        try sut.tryAgainButton().tap()
        spy.completeBlockRemoval(with: .success(()), at: 1)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.contains(.saveText(anyEdit())))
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
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        try sut.typeText(anyText())
        try sut.tapHome()
        fail(.photoSave, on: spy)
        try sut.typeText(anyEdit())

        try sut.tryAgainButton().tap()
        spy.completePhotoSave(with: .success(()), at: 1)

        #expect(spy.messages.contains(.saveText(anyEdit())))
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

        #expect(spy.messages.dropFirst(messagesBeforeHome.count).first == .saveText(anyEdit()))
    }

    @Test
    func sceneBackground_retriesTextAfterHomeTextSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeBackground = spy.messages

        try sut.callScenePhaseChange(to: .background)

        #expect(spy.messages == messagesBeforeBackground + [.saveText(anyEdit())])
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

        #expect(spy.messages == messagesBeforeBackground + [.saveText(anyEdit())])
        #expect(sut.errorMessage() == photoSaveErrorMessage)
    }

    @Test
    func discardChangesButtonAction_closesWithoutChangingStoredContentWhenTextSavingFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()

        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func discardChangesButtonAction_keepsDiscardedTextOutOfStorageAfterAnAutosavePause() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
        let messagesAfterLeaving = spy.messages

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == messagesAfterLeaving)
    }

    @Test
    func discardChangesButtonAction_closesWhenAutosaveHasAlreadySavedTheText() throws {
        let scheduler = TestScheduler()
        let (sut, spy) = makeSUT(scheduler: scheduler)
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.typeText(anotherEdit())
        try sut.tapDiscard()
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        try sut.tapConfirmDiscard()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit()), .saveText(anotherEdit()), .close])
    }

    @Test
    func textReturnedToSavedTextAfterHomeTextSaveFailure_removesErrorAndDiscardChanges() throws {
        let (sut, spy) = makeSUT()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(anyText())
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.typeText(anotherEdit())
        try sut.tapHome()
        try #require(sut.errorMessage() == textSaveErrorMessage)

        try sut.typeText(anyText())

        #expect(sut.errorMessage() == nil)
        #expect(throws: (any Error).self) { try sut.discardButton() }
    }

    @Test
    func discardChangesButtonAction_closesOnceWhenActivatedTwice() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        let messagesBeforeDiscard = spy.messages
        try sut.tapDiscard()
        let discardChangesButton = try sut.confirmDiscardButton()

        try discardChangesButton.tap()
        try discardChangesButton.tap()

        #expect(spy.messages == messagesBeforeDiscard + [.close])
    }

    @Test
    func homeButtonAction_doesNothingAfterDiscardChanges() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
        let messagesAfterDiscard = spy.messages

        try sut.tapHome()

        #expect(spy.messages == messagesAfterDiscard)
    }

    @Test
    func onDisappearAfterDiscard_savesNothing() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()
        let messagesAfterLeaving = spy.messages

        try sut.callOnDisappear()

        #expect(spy.messages == messagesAfterLeaving)
    }

    @Test
    func confirmationDismissedAfterDiscard_doesNotSaveDiscardedText() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapDiscard()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        try sut.tapConfirmDiscard()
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
        try sut.tapDiscard()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        try sut.tapConfirmDiscard()
        let messagesAfterLeaving = spy.messages

        try confirmation.dismiss()
        spy.completeBlockRemoval(with: .success(()))

        #expect(spy.messages == messagesAfterLeaving + [.close])
    }

    @Test
    func cancelButtonAction_keepsTheTraceOpenWhenRetrySavesTheTextAfterHomeFails() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        let messagesBeforeTyping = spy.messages
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapDiscard()
        try sut.tapCancelDiscard()

        try sut.tryAgainButton().tap()

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit()), .saveText(anyEdit())])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func homeButtonAction_savesThePhotoAgainThenClosesAfterAnInitialFailure() throws {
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
    func addPhotoButtonAction_requestsTheCameraWithoutChangingTheTrace() throws {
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

        #expect(spy.messages == messagesBeforeTyping + [.saveText(anyEdit())])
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
    func tryAgainButtonAction_retriesOnlyTheSameAdditionalPhotoAfterSavingFails() throws {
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
    func discardPhotoButtonAction_warnsOnlyAboutTheNewPhotoWhenSavingItFails() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_warnsOnlyAboutNewPhotoWhenTextIsSaved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        let text = anyText()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.saveText(text)
        try #require(spy.messages.last == .saveText(text))
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardPhotoButtonAction_keepsWarningWhenAutosaveSavesTextWhileConfirmationIsOpen() throws {
        let scheduler = TestScheduler()
        let (sut, viewModel, spy) = makeScreen(scheduler: scheduler)
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.typeText(anyText())
        try sut.tapHome()
        addedPhoto.completePhotoSave(with: .failure(anyNSError()), at: 1)
        try sut.typeText(anyEdit())
        try sut.tapDiscard()
        try #require(sut.discardWarning() == unsavedPhotoAndTextWarning)

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        try #require(spy.messages.last == .saveText(anyEdit()))
        #expect(sut.discardWarning() == unsavedPhotoAndTextWarning)
    }

    @Test
    func discardChangesButtonAction_warnsOnlyAboutTextWhenAdditionalPhotoIsSaved() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        completePhotoSaving(on: addedPhoto)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try #require(sut.errorMessage() == textSaveErrorMessage)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedTextWarning)
    }

    @Test
    func confirmationDismissed_keepsTextAndErrorWithoutClosing() throws {
        let (sut, spy) = makeSUT()
        spy.textSaveResults = [.failure(anyNSError())]
        let text = anyEdit()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(text)
        try sut.tapHome()
        try sut.tapDiscard()
        let confirmation = try sut.inspect().vStack().confirmationDialog()
        let messagesBeforeDismissal = spy.messages

        try confirmation.dismiss()

        #expect((try? sut.inspect().vStack().confirmationDialog()) == nil)
        #expect(sut.errorMessage() == textSaveErrorMessage)
        #expect(try sut.typedText() == text)
        #expect(spy.messages == messagesBeforeDismissal)
    }

    @Test
    func discardPhotoButtonAction_removesOnlyTheNewPhotoThenClosesWhenSavingItFails() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()
        #expect(addedPhoto.messages.last == .removeBlock)
        #expect(spy.messages == messagesBeforeLeaving)

        addedPhoto.completeBlockRemoval(with: .success(()))
        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func discardPhotoButtonAction_closesWithoutDeletingAnythingWhenAddingTheBlockFails() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.blockSave, on: addedPhoto)
        let messagesBeforeLeaving = spy.messages
        try sut.tapDiscard()

        try sut.tapConfirmDiscard()

        #expect(addedPhoto.messages == [.saveBlock])
        #expect(spy.messages == messagesBeforeLeaving + [.close])
    }

    @Test
    func tryAgainButtonAction_removesTheAdditionalPhotoThenClosesAfterRemovalFails() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.tapDiscard()
        try sut.tapConfirmDiscard()

        addedPhoto.completeBlockRemoval(with: .failure(anyNSError()))
        #expect(sut.errorMessage() == photoRemovalErrorMessage)
        #expect(!spy.messages.contains(.close))

        try sut.tryAgainButton().tap()
        addedPhoto.completeBlockRemoval(with: .success(()), at: 1)
        #expect(spy.messages.last == .close)
    }

    @Test
    func homeButtonAction_waitsForTheAdditionalPhotoToSaveBeforeClosing() throws {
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

        #expect(spy.messages == messagesBeforeHome + [.saveText(anyEdit()), .close])
    }

    @Test
    func homeButtonAction_staysOpenWithErrorWhenAddedPhotoSaveFails() throws {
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
    func homeButtonAction_savesTheAdditionalPhotoAgainThenClosesAfterSavingFails() throws {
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
    func discardPhotoButtonAction_warnsOnlyAboutTheAdditionalPhotoWhenTextHasUnsavedEdits() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        try sut.typeText(anyEdit())
        fail(.photoSave, on: addedPhoto)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoWarning)
    }

    @Test
    func discardChangesButtonAction_doesNotCloseWhileAnAdditionalPhotoSaves() throws {
        let (sut, viewModel, spy) = makeScreen()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        try sut.tapDiscard()
        let confirmDiscardButton = try sut.confirmDiscardButton()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: TraceViewSpy()))

        try confirmDiscardButton.tap()

        #expect(!sut.showsDiscardButton())
        #expect(!spy.messages.contains(.close))
    }

    @Test
    func discardPhotoButtonAction_closesOnceWhenConfirmedAgainWhileRemovingThePhoto() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)
        try sut.tapDiscard()
        let confirmDiscardButton = try sut.confirmDiscardButton()
        try confirmDiscardButton.tap()
        #expect(!sut.showsDiscardButton())

        try confirmDiscardButton.tap()
        addedPhoto.completeBlockRemoval(with: .success(()))

        #expect(spy.messages.filter { $0 == .close }.count == 1)
    }

    @Test
    func addedPhotoSavedAfterHomeTextSaveFailure_keepsScreenOpenWithError() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        try sut.typeText(anyEdit())
        try sut.tapHome()

        completePhotoSaving(on: addedPhoto)

        #expect(spy.messages.last == .saveText(anyEdit()))
        #expect(sut.errorMessage() == textSaveErrorMessage)
    }

    @Test
    func addedPhotoAfterHomeTextSaveFailure_withdrawsHomeRequest() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textSaveResults = [.failure(anyNSError()), .success(())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))

        completePhotoSaving(on: addedPhoto)
        try sut.tryAgainButton().tap()

        #expect(spy.messages.last == .saveText(anyEdit()))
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
    func discardPhotoButtonAction_warnsAboutThePhotoAndTextWhenBothSavesFail() throws {
        let (sut, viewModel, spy) = makeScreen()
        let addedPhoto = TraceViewSpy()
        spy.textSaveResults = [.failure(anyNSError())]
        try sut.callOnAppear()
        completePhotoSaving(on: spy)
        try sut.typeText(anyEdit())
        try sut.tapHome()
        viewModel.addPhoto(makePhotoSave(capturedImage: additionalPhotoImage, spy: addedPhoto))
        fail(.photoSave, on: addedPhoto)

        try sut.tapDiscard()

        #expect(sut.discardWarning() == unsavedPhotoAndTextWarning)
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
        weak var weakViewModel: TraceViewModel<Image>?
        weak var weakPhotoSave: PhotoSave<Image>?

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
        weak var weakViewModel: TraceViewModel<Image>?
        weak var weakAddedPhoto: PhotoSave<Image>?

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
    ) -> (sut: TraceView, viewModel: TraceViewModel<Image>, spy: TraceViewSpy) {
        let spy = TraceViewSpy()
        let firstPhoto = makePhotoSave(capturedImage: capturedImage, spy: spy)
        let viewModel = makeViewModel(firstPhoto: firstPhoto, spy: spy, scheduler: scheduler)
        return (TraceView(model: viewModel), viewModel, spy)
    }

    private func makeViewModel(
        firstPhoto: PhotoSave<Image>,
        spy: TraceViewSpy,
        scheduler: TestScheduler = TestScheduler()
    ) -> TraceViewModel<Image> {
        TraceViewModel(
            firstPhoto: firstPhoto,
            autosave: makeAutosave(spy: spy, scheduler: scheduler),
            onAddPhoto: spy.openCamera,
            onClose: spy.close
        )
    }

    private func makePhotoSave(capturedImage: Image, spy: TraceViewSpy) -> PhotoSave<Image> {
        PhotoSave(
            capturedImage: capturedImage,
            saveBlock: spy.saveBlock,
            prepare: spy.prepare,
            savePhoto: spy.savePhoto,
            removeBlock: spy.removeBlock
        )
    }

    private func makeAutosave(spy: TraceViewSpy, scheduler: TestScheduler) -> TextAutosave {
        TextAutosave(
            initialText: emptyText(),
            save: spy.saveText,
            discard: spy.removeText,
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
            try sut.tapDiscard()
            try sut.tapConfirmDiscard()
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
            case saveText(String)
            case removeText
            case openCamera
            case close
        }

        private(set) var messages = [Message]()
        var textSaveResults = [Result<Void, Error>]()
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

        func saveText(_ text: TextContent) throws {
            messages.append(.saveText(text.text))
            guard !textSaveResults.isEmpty else { return }
            try textSaveResults.removeFirst().get()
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
