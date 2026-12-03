
import SwiftUI
import UIKit

struct EditIOUView: View {

    @ObservedObject var viewModel: IOUViewModel
    @Environment(\.dismiss) private var dismiss

    let entry: IOUEntry

    @State private var friendName: String
    @State private var amount: String
    @State private var amountPaid: String
    @State private var reason: String
    @State private var expectedReturnDate: Date

    @State private var errorMessage = ""
    @State private var showSaveSuccess = false

    init(viewModel: IOUViewModel, entry: IOUEntry) {

        self.viewModel = viewModel
        self.entry = entry

        _friendName = State(initialValue: entry.friendName)
        _amount = State(initialValue: String(entry.amount))
        _amountPaid = State(initialValue: String(entry.amountPaid))
        _reason = State(initialValue: entry.reason)
        _expectedReturnDate = State(initialValue: entry.expectedReturnDate)
    }

    // MARK: - Amount Validation

    private var validAmounts: (total: Double, paid: Double)? {

        guard let total = Double(amount),
              let paid = Double(amountPaid),
              total > 0,
              paid >= 0,
              paid <= total else {
            return nil
        }

        return (total, paid)
    }

    // MARK: - Settlement Status

    private var settlementStatus: String {

        guard let values = validAmounts else {
            return "Invalid Amount"
        }

        if values.paid == 0 {
            return "Pending"
        } else if values.paid == values.total {
            return "Settled"
        } else {
            return "Partially Settled"
        }
    }

    var body: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 22) {

                    // MARK: - Header

                    VStack(alignment: .leading, spacing: 8) {

                        Text("UPDATE TRANSACTION")
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(2)
                            .foregroundColor(AppTheme.orange)

                        Text("Edit IOU")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)

                        Text("Update your transaction details below.")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.secondaryText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // MARK: - Friend Details

                    VStack(alignment: .leading, spacing: 18) {

                        sectionTitle("Friend Details", icon: "person")

                        customTextField(
                            title: "Friend Name",
                            placeholder: "Enter friend's name",
                            text: $friendName,
                            icon: "person.fill"
                        )

                        customTextField(
                            title: "Total Amount",
                            placeholder: "Enter total amount",
                            text: $amount,
                            icon: "indianrupeesign.circle.fill",
                            keyboard: .decimalPad
                        )

                        customTextField(
                            title: "Amount Paid",
                            placeholder: "Enter amount already paid",
                            text: $amountPaid,
                            icon: "checkmark.circle.fill",
                            keyboard: .decimalPad
                        )
                    }
                    .padding(20)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(18)

                    // MARK: - Transaction Information

                    VStack(alignment: .leading, spacing: 18) {

                        sectionTitle(
                            "Transaction Information",
                            icon: "doc.text"
                        )

                        VStack(alignment: .leading, spacing: 9) {

                            Text("Reason")
                                .font(.caption)
                                .foregroundColor(AppTheme.secondaryText)

                            HStack(alignment: .top, spacing: 12) {

                                Image(systemName: "text.alignleft")
                                    .foregroundColor(AppTheme.orange)
                                    .padding(.top, 12)

                                TextField(
                                    "Enter transaction reason",
                                    text: $reason,
                                    axis: .vertical
                                )
                                .lineLimit(3...5)
                                .foregroundColor(AppTheme.primaryText)
                            }
                            .padding(14)
                            .background(AppTheme.background)
                            .cornerRadius(13)
                        }

                        VStack(alignment: .leading, spacing: 10) {

                            Text("Expected Return Date")
                                .font(.caption)
                                .foregroundColor(AppTheme.secondaryText)

                            DatePicker(
                                "Return Date",
                                selection: $expectedReturnDate,
                                displayedComponents: .date
                            )
                            .datePickerStyle(.compact)
                            .tint(AppTheme.orange)
                            .colorScheme(.light)
                        }
                    }
                    .padding(20)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(18)

                    // MARK: - Settlement Preview

                    VStack(alignment: .leading, spacing: 18) {

                        sectionTitle(
                            "Settlement Preview",
                            icon: "chart.pie"
                        )

                        if let values = validAmounts {

                            previewRow("Total Amount", values.total)

                            previewRow("Amount Paid", values.paid)

                            previewRow(
                                "Pending Amount",
                                values.total - values.paid
                            )

                            Divider()

                            HStack {

                                Text("Current Status")
                                    .foregroundColor(AppTheme.secondaryText)

                                Spacer()

                                Text(settlementStatus)
                                    .fontWeight(.bold)
                                    .foregroundColor(
                                        values.paid == values.total
                                        ? AppTheme.success
                                        : values.paid > 0
                                        ? AppTheme.orange
                                        : AppTheme.danger
                                    )
                            }

                        } else {

                            Text("Enter valid amount and payment values.")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.danger)
                        }
                    }
                    .padding(20)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(18)

                    // MARK: - Error Message

                    if !errorMessage.isEmpty {

                        HStack(spacing: 10) {

                            Image(systemName: "exclamationmark.circle.fill")

                            Text(errorMessage)
                                .font(.subheadline)
                        }
                        .foregroundColor(AppTheme.danger)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(AppTheme.danger.opacity(0.10))
                        .cornerRadius(12)
                    }

                    // MARK: - Save Button

                    Button {
                        updateIOU()
                    } label: {

                        HStack(spacing: 10) {

                            Image(systemName: "checkmark.circle.fill")

                            Text("Save Changes")
                        }
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.orange)
                        .cornerRadius(AppTheme.cornerRadius)
                    }
                    .padding(.top, 4)
                }
                .padding()
            }
        }
        .navigationTitle("Edit IOU")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppTheme.darkBlue, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .alert("Changes Saved!", isPresented: $showSaveSuccess) {

            Button("OK") {
                dismiss()
            }

        } message: {

            Text("Your IOU transaction has been updated successfully.")
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 10) {

            Image(systemName: icon)
                .foregroundColor(AppTheme.orange)

            Text(title)
                .font(.headline)
                .foregroundColor(AppTheme.darkBlue)
        }
    }

    // MARK: - Custom Text Field

    private func customTextField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        icon: String,
        keyboard: UIKeyboardType = .default
    ) -> some View {

        VStack(alignment: .leading, spacing: 9) {

            Text(title)
                .font(.caption)
                .foregroundColor(AppTheme.secondaryText)

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .foregroundColor(AppTheme.orange)

                TextField(placeholder, text: text)
                    .keyboardType(keyboard)
                    .foregroundColor(AppTheme.primaryText)
            }
            .padding(14)
            .background(AppTheme.background)
            .cornerRadius(13)
        }
    }

    // MARK: - Preview Row

    private func previewRow(
        _ title: String,
        _ value: Double
    ) -> some View {

        HStack {

            Text(title)
                .foregroundColor(AppTheme.secondaryText)

            Spacer()

            Text(value, format: .currency(code: "INR"))
                .fontWeight(.medium)
                .foregroundColor(AppTheme.primaryText)
        }
        .font(.subheadline)
    }

    // MARK: - Update IOU

    private func updateIOU() {

        let name = friendName.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedReason = reason.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !name.isEmpty else {
            errorMessage = "Please enter friend name."
            return
        }

        guard !trimmedReason.isEmpty else {
            errorMessage = "Please enter a reason."
            return
        }

        guard let newAmount = Double(amount),
              newAmount > 0 else {
            errorMessage = "Enter a valid amount."
            return
        }

        guard let newAmountPaid = Double(amountPaid),
              newAmountPaid >= 0,
              newAmountPaid <= newAmount else {
            errorMessage = "Amount paid must be between zero and total amount."
            return
        }

        var updatedEntry = entry

        updatedEntry.friendName = name
        updatedEntry.amount = newAmount
        updatedEntry.amountPaid = newAmountPaid
        updatedEntry.reason = trimmedReason
        updatedEntry.expectedReturnDate = expectedReturnDate

        viewModel.updateEntry(updatedEntry)

        errorMessage = ""
        showSaveSuccess = true
    }
}

#Preview {

    let viewModel = IOUViewModel()

    NavigationStack {

        if let entry = viewModel.entries.first {

            EditIOUView(
                viewModel: viewModel,
                entry: entry
            )

        } else {

            Text("No IOU entries available")
        }
    }
}
