
import SwiftUI

struct DashboardView: View {

    @ObservedObject var viewModel: IOUViewModel

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 24) {

                    // MARK: - Welcome Header

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Welcome!")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)

                        Text("Your Friends IOU Dashboard")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.secondaryText)
                    }

                    // MARK: - Summary Cards

                    HStack(spacing: 14) {

                        summaryCard(
                            title: "To Receive",
                            amount: viewModel.totalToReceive,
                            icon: "arrow.down.left",
                            color: AppTheme.success
                        )

                        summaryCard(
                            title: "To Pay",
                            amount: viewModel.totalToPay,
                            icon: "arrow.up.right",
                            color: AppTheme.orange
                        )
                    }

                    // MARK: - Pending Entries

                    HStack(spacing: 16) {

                        Image(systemName: "clock.fill")
                            .font(.system(size: 30))
                            .foregroundColor(AppTheme.orange)

                        VStack(alignment: .leading, spacing: 5) {

                            Text("Pending Entries")
                                .font(.headline)
                                .foregroundColor(AppTheme.darkBlue)

                            Text("Transactions awaiting settlement")
                                .font(.caption)
                                .foregroundColor(AppTheme.secondaryText)
                        }

                        Spacer()

                        Text("\(viewModel.pendingEntriesCount)")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .cornerRadius(16)
                    .shadow(
                        color: .black.opacity(0.06),
                        radius: 6,
                        y: 3
                    )

                    // MARK: - Quick Actions

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Quick Actions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)

                        NavigationLink(
                            destination: IOUListView(viewModel: viewModel)
                        ) {

                            Label(
                                "View All IOUs",
                                systemImage: "list.bullet.rectangle"
                            )
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.darkBlue)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }

                        NavigationLink(
                            destination: AddIOUView(viewModel: viewModel)
                        ) {

                            Label(
                                "Add New IOU",
                                systemImage: "plus.circle.fill"
                            )
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.orange)
                            .foregroundColor(AppTheme.darkBlue)
                            .cornerRadius(14)
                        }
                    }

                    // MARK: - Recent Transactions

                    VStack(alignment: .leading, spacing: 14) {

                        Text("Recent Transactions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(AppTheme.darkBlue)

                        if viewModel.recentEntries.isEmpty {

                            VStack(spacing: 10) {

                                Image(systemName: "tray")
                                    .font(.system(size: 35))
                                    .foregroundColor(AppTheme.secondaryText)

                                Text("No transactions yet")
                                    .font(.headline)
                                    .foregroundColor(AppTheme.darkBlue)

                                Text("Add your first IOU transaction.")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.secondaryText)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(25)
                            .background(AppTheme.cardBackground)
                            .cornerRadius(16)

                        } else {

                            ForEach(viewModel.recentEntries) { entry in

                                HStack(spacing: 14) {

                                    Image(
                                        systemName: entry.type.rawValue == "Lent"
                                        ? "arrow.down.left.circle.fill"
                                        : "arrow.up.right.circle.fill"
                                    )
                                    .font(.system(size: 32))
                                    .foregroundColor(
                                        entry.type.rawValue == "Lent"
                                        ? AppTheme.success
                                        : AppTheme.orange
                                    )

                                    VStack(alignment: .leading, spacing: 5) {

                                        Text(entry.friendName)
                                            .font(.headline)
                                            .foregroundColor(AppTheme.darkBlue)

                                        Text(entry.type.rawValue)
                                            .font(.caption)
                                            .foregroundColor(AppTheme.secondaryText)

                                        Text(entry.status.rawValue)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .foregroundColor(AppTheme.orange)
                                    }

                                    Spacer()

                                    Text(
                                        String(
                                            format: "₹%.2f",
                                            entry.amount
                                        )
                                    )
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppTheme.darkBlue)
                                }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(16)
                                .shadow(
                                    color: .black.opacity(0.05),
                                    radius: 5,
                                    y: 2
                                )
                            }
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.background)
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Summary Card

    private func summaryCard(
        title: String,
        amount: Double,
        icon: String,
        color: Color
    ) -> some View {

        VStack(alignment: .leading, spacing: 14) {

            Image(systemName: icon)
                .font(.system(size: 25))
                .foregroundColor(color)

            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(AppTheme.secondaryText)

            Text(String(format: "₹%.2f", amount))
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.darkBlue)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .shadow(
            color: .black.opacity(0.06),
            radius: 6,
            y: 3
        )
    }
}
