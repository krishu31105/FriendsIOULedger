
import SwiftUI

struct IOUListView: View {

    @ObservedObject var viewModel: IOUViewModel

    @State private var searchText = ""
    @State private var selectedFilter = "All"
    @State private var selectedStatus = "All"
    @State private var entryToDelete: IOUEntry?
    @State private var showDeleteConfirmation = false

    private let filters = ["All", "Lent", "Borrowed"]

    private let statuses = [
        "All",
        "Pending",
        "Partially Settled",
        "Settled"
    ]

    // MARK: - Filtered Entries

    private var filteredEntries: [IOUEntry] {

        viewModel.entries.filter { entry in

            let matchesSearch =
                searchText.isEmpty ||
                entry.friendName.localizedCaseInsensitiveContains(searchText)

            let matchesType =
                selectedFilter == "All" ||
                entry.type.rawValue == selectedFilter

            let matchesStatus =
                selectedStatus == "All" ||
                entry.status.rawValue == selectedStatus

            return matchesSearch && matchesType && matchesStatus
        }
    }

    // MARK: - Main View

    var body: some View {

        NavigationStack {

            VStack(spacing: 18) {

                // Search Bar

                HStack(spacing: 12) {

                    Image(systemName: "magnifyingglass")
                        .foregroundColor(AppTheme.orange)

                    TextField(
                        "Search friends...",
                        text: $searchText
                    )
                    .foregroundColor(AppTheme.primaryText)
                    .autocorrectionDisabled()

                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(AppTheme.secondaryText)
                        }
                    }
                }
                .padding()
                .background(AppTheme.cardBackground)
                .cornerRadius(14)
                .shadow(color: .black.opacity(0.05), radius: 5, y: 2)

                // Type Filters

                HStack(spacing: 10) {

                    ForEach(filters, id: \.self) { filter in

                        Button {
                            selectedFilter = filter
                        } label: {

                            Text(filter)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    selectedFilter == filter
                                    ? AppTheme.darkBlue
                                    : AppTheme.cardBackground
                                )
                                .foregroundColor(
                                    selectedFilter == filter
                                    ? .white
                                    : AppTheme.darkBlue
                                )
                                .cornerRadius(11)
                        }
                    }
                }

                // Settlement Status Filters

                VStack(alignment: .leading, spacing: 10) {

                    Text("Settlement Status")
                        .font(.headline)
                        .foregroundColor(AppTheme.darkBlue)

                    ScrollView(.horizontal, showsIndicators: false) {

                        HStack(spacing: 9) {

                            ForEach(statuses, id: \.self) { status in

                                Button {
                                    selectedStatus = status
                                } label: {

                                    Text(status)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            selectedStatus == status
                                            ? AppTheme.orange
                                            : AppTheme.cardBackground
                                        )
                                        .foregroundColor(AppTheme.darkBlue)
                                        .cornerRadius(10)
                                }
                            }
                        }
                    }
                }

                // IOU Transactions

                List {

                    if filteredEntries.isEmpty {

                        VStack(spacing: 12) {

                            Image(systemName: "tray")
                                .font(.system(size: 40))
                                .foregroundColor(AppTheme.orange)

                            Text("No IOU transactions found")
                                .font(.headline)
                                .foregroundColor(AppTheme.darkBlue)

                            Text("Try another search or add a new IOU.")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.secondaryText)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 35)
                        .listRowBackground(AppTheme.background)

                    } else {

                        ForEach(filteredEntries) { entry in

                            NavigationLink {

                                IOUDetailView(
                                    viewModel: viewModel,
                                    entry: entry
                                )

                            } label: {

                                transactionCard(entry)
                            }
                            .listRowBackground(AppTheme.background)
                            .listRowSeparator(.hidden)
                        }
                        .onDelete { indexSet in

                            if let index = indexSet.first {
                                entryToDelete = filteredEntries[index]
                                showDeleteConfirmation = true
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .background(AppTheme.background)
            .navigationTitle("My IOUs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppTheme.darkBlue, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)

            // Delete Confirmation

            .alert(
                "Delete IOU?",
                isPresented: $showDeleteConfirmation
            ) {

                Button("Delete", role: .destructive) {

                    if let entry = entryToDelete {
                        viewModel.deleteEntry(entry)
                        entryToDelete = nil
                    }
                }

                Button("Cancel", role: .cancel) {
                    entryToDelete = nil
                }

            } message: {

                Text("Are you sure you want to delete this transaction?")
            }
        }
    }

    // MARK: - Transaction Card

    private func transactionCard(_ entry: IOUEntry) -> some View {

        HStack(spacing: 12) {

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 38))
                .foregroundColor(AppTheme.orange)

            VStack(alignment: .leading, spacing: 7) {

                Text(entry.friendName)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.darkBlue)

                Text(entry.type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppTheme.orange)

                Text(entry.status.rawValue)
                    .font(.caption)
                    .foregroundColor(AppTheme.secondaryText)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 7) {

                Text(
                    entry.amount,
                    format: .currency(code: "INR")
                )
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(AppTheme.darkBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

                Text(
                    "Pending: " +
                    entry.pendingAmount.formatted(
                        .currency(code: "INR")
                    )
                )
                .font(.caption)
                .foregroundColor(AppTheme.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(AppTheme.cardBackground)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(
            color: .black.opacity(0.06),
            radius: 5,
            y: 3
        )
        .padding(.vertical, 5)
    }
}

#Preview {
    IOUListView(viewModel: IOUViewModel())
}
