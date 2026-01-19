import SwiftUI

struct CurrencySelectionView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject var settings = SettingsManager.shared
    
    @State private var searchText = ""
    
    private let mintGreen = Color(red: 0.35, green: 0.65, blue: 0.55)
    
    var filteredCurrencies: [Currency] {
        if searchText.isEmpty {
            return settings.allAvailableCurrencies
        }
        return settings.allAvailableCurrencies.filter {
            $0.code.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var autoCurrencyCode: String {
        Locale.autoupdatingCurrent.currency?.identifier ?? "USD"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                    // Sticky "Auto" Button Section
                    Section {
                        Button(action: {
                            settings.customCurrencyCode = "" // Set to Auto
                            Haptics.selection()
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "globe")
                                    .font(.title2)
                                VStack(alignment: .leading) {
                                    Text("Auto (\(autoCurrencyCode))")
                                        .font(.system(.headline, design: .rounded))
                                        .bold()
                                    Text("Use system Region")
                                        .font(.caption)
                                        .opacity(0.8)
                                }
                                Spacer()
                                if settings.customCurrencyCode.isEmpty {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                }
                            }
                            .foregroundColor(settings.customCurrencyCode.isEmpty ? mintGreen : .primary)
                            .padding()
                            .background(settings.customCurrencyCode.isEmpty ? mintGreen.opacity(0.15) : Color(UIColor.systemBackground))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(settings.customCurrencyCode.isEmpty ? mintGreen : Color.clear, lineWidth: 2)
                            )
                        }
                        .padding()
                        .background(Color(UIColor.systemGroupedBackground)) // Sticky header bg
                    }
                    
                    // Currency List
                    ForEach(filteredCurrencies) { currency in
                        let isSelected = settings.customCurrencyCode == currency.code
                        
                        Button(action: {
                            settings.customCurrencyCode = currency.code
                            Haptics.selection()
                            dismiss()
                        }) {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(currency.code)
                                        .font(.system(.body, design: .rounded))
                                        .bold()
                                        .foregroundColor(Theme.primaryText)
                                    Text(currency.name)
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundColor(Theme.secondaryText)
                                        .opacity(0.5)
                                }
                                
                                Spacer()
                                
                                Text(currency.symbol)
                                    .font(.system(.body, design: .rounded))
                                    .foregroundColor(Theme.secondaryText)
                                    .opacity(0.4)
                                
                                if isSelected {
                                    Image(systemName: "checkmark")
                                        .font(.headline)
                                        .foregroundColor(mintGreen)
                                        .padding(.leading, 8)
                                }
                            }
                            .padding()
                            .contentShape(Rectangle()) // Full row tap
                        }
                        Divider()
                            .padding(.leading)
                    }
                }
            }
            .navigationTitle("Select Currency")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search Currency")
            .background(Color(UIColor.systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .tint(mintGreen)
    }
}
