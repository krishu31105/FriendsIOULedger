
import SwiftUI

struct AddIOUView: View {

    @ObservedObject var viewModel: IOUViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var friendName = ""
    @State private var amount = ""
    @State private var selectedType: IOUType = .lent
    @State private var date = Date()
    @State private var reason = ""
    @State private var expectedReturnDate = Date()
    @State private var errorMessage = ""

    var body: some View {

        NavigationStack {

            Form {

                // MARK: - Transaction Details

                Section {
                    TextField("Enter friend's name", text: $friendName)
                        .foregroundColor(AppTheme.primaryText)

                    TextField("Enter amount", text: $amount)
                        .keyboardType(.decimalPad)
                        .foregroundColor(AppTheme.primaryText)

                    Picker("IOU Type", selection: $selectedType) {
                        ForEach(IOUType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .tint(AppTheme.orange)

                } header: {
                    Text("Transaction Details")
                        .foregroundColor(AppTheme.darkBlue)
                        .fontWeight(.bold)
                }

                // MARK: - Date Information

                Section {

                    DatePicker(
                        "Transaction Date",
                        selection: $date,
                        displayedComponents: .date
                    )

                    DatePicker(
                        "Expected Return Date",
                        selection: $expectedReturnDate,
                        displayedComponents: .date
                    )

                } header: {
                    Text("Date Information")
                        .foregroundColor(AppTheme.darkBlue)
                        .fontWeight(.bold)
                }

                // MARK: - Reason

                Section {

                    TextField(
                        "Enter reason",
                        text: $reason,
                        axis: .vertical
                    )
                    .lineLimit(3...5)
                    .foregroundColor(AppTheme.primaryText)

                } header: {
                    Text("Reason")
                        .foregroundColor(AppTheme.darkBlue)
                        .fontWeight(.bold)
                }

                // MARK: - Error Message

                if !errorMessage.isEmpty {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(AppTheme.danger)
                    }
                }

                // MARK: - Save Button

                Section {

                    Button {
                        saveIOU()
                    } label: {

                        HStack {
                            Spacer()

                            Text("Save IOU")
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .background(AppTheme.orange)
                        .cornerRadius(AppTheme.cornerRadius)
                    }
                    .listRowBackground(AppTheme.darkBlue)

                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.background)
            .tint(AppTheme.orange)
            .navigationTitle("Add New IOU")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.darkBlue, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Save IOU

    private func saveIOU() {

        guard !friendName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter your friend's name."
            return
        }

        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Please enter a valid amount."
            return
        }

        let newEntry = IOUEntry(
            friendName: friendName,
            amount: amountValue,
            type: selectedType,
            date: date,
            reason: reason,
            expectedReturnDate: expectedReturnDate,
            amountPaid: 0
        )

        viewModel.addEntry(newEntry)

        dismiss()
    }
}

#Preview {
    AddIOUView(viewModel: IOUViewModel())
}
