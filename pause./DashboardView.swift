import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query(filter: #Predicate<ImpulseItem> { $0.statusRaw == "Skipped" }) var skippedItems: [ImpulseItem]
    @Environment(\.modelContext) var modelContext
    @StateObject private var settings = SettingsManager.shared
    @State private var showSettings = false
    
    var totalSaved: Double {
        skippedItems.reduce(0) { $0 + $1.price }
    }
    
    var biggestSave: ImpulseItem? {
        skippedItems.max(by: { $0.price < $1.price })
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Money Saved")
                            .font(.largeTitle.weight(.bold))
                            .foregroundColor(Theme.primaryText)
                        
                        Theme.Typography.subheadline("The app that pays for itself.")
                    }
                    Spacer()
                    
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(Theme.secondaryText)
                            .padding(8)
                            .background(Theme.Colors.cardBackground)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.05), radius: 5)
                    }
                }
                .padding(.top)
                
                // Piggy Bank Jar
                PiggyBankView(totalSaved: totalSaved, currencyCode: settings.activeCurrencyCode)
                
                // Compound Effect Insight
                if totalSaved > 0 {
                    let futureValue = totalSaved * pow(1.07, 10) // 7% over 10 years
                    HStack(spacing: 4) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.caption2)
                        Text("Could be")
                            .font(.caption)
                        Text(futureValue.formatted(.currency(code: settings.activeCurrencyCode)))
                            .font(.caption.bold())
                        Text("in 10y (invested @ 7%)")
                            .font(.caption)
                    }
                    .foregroundColor(Theme.Colors.successGreen)
                    .padding(.vertical, 4)
                    .padding(.horizontal, 12)
                    .background(Theme.Colors.mintBg)
                    .clipShape(Capsule())
                }
                
                if let biggest = biggestSave {
                    Text("Biggest win: \(biggest.name.isEmpty ? "Item" : biggest.name) (\(biggest.price.formatted(.currency(code: biggest.currencyCode))))")
                        .font(.caption)
                        .foregroundColor(Theme.secondaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.sand.opacity(0.3))
                        .clipShape(Capsule())
                }
                
                // Insights / Top Regrets
                if !skippedItems.isEmpty {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Impulses Resisted")
                            .font(.title2.weight(.bold))
                        
                        ForEach(skippedItems) { item in
                            HStack {
                                Image(systemName: item.icon)
                                    .font(.title2)
                                    .foregroundStyle(Theme.mainGradient)
                                    .padding(.trailing, 8)
                                    
                                VStack(alignment: .leading) {
                                    Text(item.name.isEmpty ? "Unnamed Item" : item.name)
                                        .font(.headline)
                                    Text(item.skippedReason?.rawValue ?? "Skipped")
                                        .font(.caption)
                                        .foregroundColor(Theme.secondaryText)
                                }
                                Spacer()
                                Text(item.price.formatted(.currency(code: item.currencyCode)))
                                    .font(.subheadline.monospacedDigit())
                            }
                            .padding()
                            .background(Theme.Colors.cardBackground)
                            .cornerRadius(12)
                            .contentShape(Rectangle())
                            .contextMenu {
                                Button {
                                    // Restore
                                    item.status = .waiting
                                    item.startedAt = Date()
                                    Haptics.success()
                                } label: {
                                    Label("Start Timer Again", systemImage: "arrow.clockwise")
                                }
                                
                                Button(role: .destructive) {
                                    modelContext.delete(item)
                                    Haptics.impact(.medium)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "leaf")
                            .font(.largeTitle)
                            .foregroundColor(Theme.Colors.sand)
                        Text("No savings yet. Start a timer!")
                            .font(.subheadline)
                            .foregroundColor(Theme.secondaryText)
                    }
                    .padding(.top, 40)
                }
            }
            .padding()
        }
        .background(Theme.background)
        .onChange(of: totalSaved) { _, newValue in
            settings.updateWidgetData(totalSaved: newValue)
        }
        .sheet(isPresented: $showSettings) {
             SettingsView()
        }
    }
}
