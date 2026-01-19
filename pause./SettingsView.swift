import SwiftUI

struct SettingsView: View {
    @StateObject private var settings = SettingsManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var showCurrencySelection = false
    
    private let mintGreen = Color(red: 0.35, green: 0.65, blue: 0.55)
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button(action: { showCurrencySelection = true }) {
                        HStack {
                            Image(systemName: "banknote.fill")
                                .foregroundColor(mintGreen)
                                .frame(width: 24)
                            Text("CURRENCY")
                                .font(.system(.body, design: .rounded))
                                .foregroundColor(Theme.primaryText)
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Text(settings.customCurrencyCode.isEmpty ? "Auto" : settings.customCurrencyCode)
                                    .fontWeight(.medium)
                                Text(settings.currencySymbol)
                                    .opacity(0.6)
                            }
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundColor(Theme.secondaryText)
                            
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color(UIColor.tertiaryLabel))
                        }
                    }
                } header: {
                    Text("General")
                }
                
                Section {
                    HStack {
                        Image(systemName: "sun.max.fill")
                            .foregroundColor(.orange)
                            .frame(width: 24)
                        
                        Picker("Appearance", selection: $settings.appTheme) {
                            ForEach(AppTheme.allCases) { theme in
                                Text(theme.rawValue).tag(theme)
                            }
                        }
                        .font(.system(.body, design: .rounded))
                    }
                } header: {
                    Text("Appearance")
                }
                
                Section {
                    HStack {
                        Text("Version")
                            .font(.system(.body, design: .rounded))
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .tint(mintGreen)
                }
            }
            .sheet(isPresented: $showCurrencySelection) {
                CurrencySelectionView()
            }
        }
    }
}
