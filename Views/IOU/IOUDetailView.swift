
import SwiftUI

struct IOUDetailView: View {

    @ObservedObject var viewModel: IOUViewModel

    let entry: IOUEntry

    private var progress: Double {
        guard entry.amount > 0 else { return 0 }
        return min(max(entry.amountPaid / entry.amount, 0), 1)
    }

    private var transactionColor: Color {
        entry.type == .lent ? AppTheme.success : AppTheme.danger
    }

    var body: some View {

        ZStack {

            AppTheme.background
                .ignoresSafeArea()

            ScrollView {

                VStack(spacing: 20) {

                    // MARK: - Main Amount Card

                    VStack(spacing: 14) {

                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 65))
                            .foregroundColor(AppTheme.orange)

                        Text(entry.friendName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.primaryText)

                        Text(entry.type.rawValue.uppercased())
                            .font(.caption)
                            .fontWeight(.bold)
                            .tracking(1.5)
                            .foregroundColor(transactionColor)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 7)
                            .background(transactionColor.opacity(0.12))
                            .clipShape(Capsule())

                        Text(
                            entry.amount,
                            format: .currency(code: "INR")
                        )
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(AppTheme.orange)

                        Text("Total Transaction Amount")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .background(AppTheme.darkBlue)
                    .cornerRadius(22)

                    // MARK: - Transaction Information

                    VStack(alignment: .leading, spacing: 18) {

                        sectionTitle(
                            "Transaction Information",
                            icon: "doc.text"
                        )

                        detailRow("Friend Name", entry.friendName)

                        detailRow("Transaction Type", entry.type.rawValue)

                        detailRow(
                            "Transaction Date",
                            entry.date.formatted(
                                date: .long,
                                time: .omitted
                            )
                        )

                        detailRow("Reason", entry.reason)

                        detailRow(
                            "Expected Return",
                            entry.expectedReturnDate.formatted(
                                date: .long,
                                time: .omitted
                            )
                        )
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(22)

                    // MARK: - Settlement Information

                    VStack(alignment: .leading, spacing: 18) {

                        sectionTitle(
                            "Settlement Information",
                            icon: "chart.pie"
                        )

                        detailRow(
                            "Total Amount",
                            entry.amount.formatted(.currency(code: "INR"))
                        )

                        detailRow(
                            "Amount Paid",
                            entry.amountPaid.formatted(.currency(code: "INR"))
                        )

                        detailRow(
                            "Pending Amount",
                            entry.pendingAmount.formatted(.currency(code: "INR"))
                        )

                        Divider()

                        // Payment Progress

                        VStack(alignment: .leading, spacing: 10) {

                            HStack {

                                Text("Payment Progress")
                                    .foregroundColor(AppTheme.secondaryText)

                                Spacer()

                                Text("\(Int(progress * 100))%")
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.orange)
                            }

                            GeometryReader { geometry in

                                ZStack(alignment: .leading) {

                                    Capsule()
                                        .fill(AppTheme.lightBlue)

                                    Capsule()
                                        .fill(AppTheme.orange)
                                        .frame(
                                            width: geometry.size.width * progress
                                        )
                                }
                            }
                            .frame(height: 9)
                        }

                        // Settlement Status

                        HStack {

                            Image(
                                systemName: entry.status.rawValue == "Settled"
                                ? "checkmark.circle.fill"
                                : "clock.fill"
                            )
                            .foregroundColor(
                                entry.status.rawValue == "Settled"
                                ? AppTheme.success
                                : AppTheme.orange
                            )

                            Text("Status")
                                .foregroundColor(AppTheme.secondaryText)

                            Spacer()

                            Text(entry.status.rawValue)
                                .fontWeight(.bold)
                                .foregroundColor(AppTheme.primaryText)
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .cornerRadius(22)

                    // MARK: - Edit Button

                    NavigationLink {

                        EditIOUView(
                            viewModel: viewModel,
                            entry: entry
                        )

                    } label: {

                        HStack(spacing: 10) {

                            Image(systemName: "pencil")

                            Text("Edit IOU")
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
        .navigationTitle("IOU Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppTheme.darkBlue, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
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

    // MARK: - Detail Row

    private func detailRow(
        _ title: String,
        _ value: String
    ) -> some View {

        HStack(alignment: .top) {

            Text(title)
                .foregroundColor(AppTheme.secondaryText)

            Spacer()

            Text(value.isEmpty ? "Not provided" : value)
                .fontWeight(.medium)
                .foregroundColor(AppTheme.primaryText)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }
}

#Preview {

    let viewModel = IOUViewModel()

    NavigationStack {

        if let entry = viewModel.entries.first {

            IOUDetailView(
                viewModel: viewModel,
                entry: entry
            )

        } else {

            Text("No IOU entries available")
        }
    }
}
