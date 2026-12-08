//
//  TextCaptureUIComposer.swift
//  TraceiOS
//

public final class TextCaptureUIComposer {
    public static func composeTextCaptureView(
    onSave: @escaping (String) throws -> Void,
    onClose: @escaping () -> Void) -> TextCaptureView {
        let viewModel = TextCaptureViewModel(onSave: onSave, onClose: onClose)
        return TextCaptureView(model: viewModel)
    }
}
