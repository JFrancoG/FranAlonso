import PDFKit
import SwiftUI

/// Weak, scene-local presentation anchor for the current PDF's editable Mail composer.
@MainActor
final class BillingMailAnchor {
    weak var controller: UIViewController?
}

struct BillingArchivePDFView: UIViewControllerRepresentable {
    let data: Data
    let anchor: BillingMailAnchor

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        let viewer = PDFView()
        viewer.autoScales = true
        viewer.displayMode = .singlePageContinuous
        viewer.displayDirection = .vertical
        viewer.document = PDFDocument(data: data)
        controller.view = viewer
        anchor.controller = controller
        return controller
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        anchor.controller = controller
    }

    static func dismantleUIViewController(_ controller: UIViewController, coordinator: ()) {
        (controller.viewIfLoaded as? PDFView)?.document = nil
    }
}

#Preview("Original PDF", traits: .modifier(BillingArchivePreview())) {
    @Previewable @Environment(\.archiveSample) var sample
    if let sample {
        BillingArchivePDFView(data: sample.pdf, anchor: BillingMailAnchor())
    }
}
