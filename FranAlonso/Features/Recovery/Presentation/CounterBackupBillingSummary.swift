#if FRANALONSO_AUTH_FIXTURE
import SwiftUI

struct CounterBackupBillingSummary: View {
    let title: LocalizedStringResource
    let billing: CounterBackupBilling

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.title3.bold())
                .accessibilityHeading(.h2)
            if billing.isEmpty {
                Text(.recoveryBillingEmpty)
            } else {
                Text(.recoveryBillingAdvice)
                metric(.recoveryPayments, billing.payments)
                metric(.recoveryVoided, billing.voided)
                metric(.recoveryNoRequest, billing.withoutRequest)
                metric(.recoveryWithRequest, billing.withRequest)
                Text(.recoveryBillingRequests)
                    .font(.headline)
                    .accessibilityHeading(.h3)
                metric(.recoveryDocuments, billing.documents)
                metric(.recoveryPending, billing.pending)
                metric(.recoveryNumbering, billing.numbering)
                metric(.recoveryRendering, billing.rendering)
                metric(.recoveryUnconfirmed, billing.unconfirmedUploads)
                Text(.recoveryBillingNote)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func metric(_ label: LocalizedStringResource, _ count: Int) -> some View {
        LabeledContent {
            Text(count, format: .number)
                .foregroundStyle(.textPrimary)
        } label: {
            Text(label)
        }
        .accessibilityElement(children: .combine)
    }
}

extension CounterBackupBilling {
    static let preview = Self(
        payments: 2,
        voided: 0,
        withoutRequest: 0,
        withRequest: 0,
        documents: 2,
        numbering: 0,
        rendering: 0,
        unconfirmedUploads: 1
    )
}

#Preview("Payment and PDF review", traits: .modifier(CounterPreviewModifier())) {
    ScrollView {
        CounterBackupBillingSummary(title: .recoveryExternalBilling, billing: .preview)
            .foregroundStyle(.textPrimary)
            .frame(maxWidth: 560)
            .padding()
    }
}

#Preview("No payments", traits: .modifier(CounterPreviewModifier())) {
    let empty = CounterBackupBilling(
        payments: 0,
        voided: 0,
        withoutRequest: 0,
        withRequest: 0,
        documents: 0,
        numbering: 0,
        rendering: 0,
        unconfirmedUploads: 0
    )
    ScrollView {
        CounterBackupBillingSummary(title: .recoveryAutomaticBilling, billing: empty)
            .foregroundStyle(.textPrimary)
            .frame(maxWidth: 560)
            .padding()
    }
}
#endif
