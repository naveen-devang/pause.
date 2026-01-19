import SwiftUI
import SwiftData

struct AddItemView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    @StateObject private var settings = SettingsManager.shared
    
    @State private var name: String = ""
    @State private var priceString: String = ""
    @State private var category: ImpulseItem.Category = .impulse
    @State private var selectedDurationIndex: Int = 1
    @State private var currentIcon: String = "🛍️"
    
    let durations: [(String, TimeInterval)] = [
        ("24h", 86400),
        ("48h", 172800),
        ("72h", 259200)
    ]
    
    var isValid: Bool {
        return Double(priceString) != nil
    }
    
     var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Header
                Text("New Impulse")
                    .font(.largeTitle.bold())
                    .padding(.top)
                
                VStack(spacing: 24) {
                    // Name and Icon
                    HStack(spacing: 12) {
                        // Magic Icon
                        ZStack {
                            Circle()
                                .fill(Theme.Colors.cardBackground)
                                .frame(width: 50, height: 50)
                                .shadow(color: Color.black.opacity(0.05), radius: 5)
                            
                            Image(systemName: currentIcon)
                                .font(.system(size: 24))
                                .symbolRenderingMode(.hierarchical)
                                .foregroundStyle(Theme.mainGradient)
                                .contentTransition(.symbolEffect(.replace))
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: currentIcon)
                        }
                        
                        TextField("Item Name (Optional)", text: $name)
                            .font(.title2)
                            .padding()
                            .background(Theme.Colors.cardBackground)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 5)
                            .onChange(of: name) { _, newValue in
                                withAnimation {
                                    currentIcon = SmartIconManager.shared.predictIcon(for: newValue)
                                }
                            }
                    }
                    
                    // Price
                    HStack {
                        Text(settings.currencySymbol)
                            .font(.headline)
                            .foregroundColor(Theme.secondaryText)
                        TextField("0.00", text: $priceString)
                            .keyboardType(.decimalPad)
                            .font(.largeTitle.weight(.bold))
                    }
                    .padding()
                    .background(Theme.Colors.cardBackground)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.05), radius: 5)
                    
                    // Category
                    HStack {
                        ForEach(ImpulseItem.Category.allCases, id: \.self) { cat in
                            Button(action: {
                                withAnimation { category = cat }
                                Haptics.selection()
                            }) {
                                Text(cat.rawValue)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.vertical, 12)
                                    .frame(maxWidth: .infinity)
                                    .background(category == cat ? Theme.Colors.selectedButton : Theme.Colors.cardBackground)
                                    .foregroundColor(category == cat ? Theme.background : Theme.primaryText)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                                    )
                            }
                        }
                    }
                    
                    // Timer Duration
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Wait For")
                            .font(.caption.weight(.medium))
                            .foregroundColor(Theme.secondaryText)
                            .textCase(.uppercase)
                        
                        HStack(spacing: 12) {
                            ForEach(0..<durations.count, id: \.self) { index in
                                let item = durations[index]
                                Button(action: {
                                    withAnimation { selectedDurationIndex = index }
                                    Haptics.selection()
                                }) {
                                    VStack {
                                        Text(item.0)
                                            .font(.headline)
                                            .fontWeight(.bold)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(selectedDurationIndex == index ? Theme.Colors.selectedButton : Theme.Colors.cardBackground)
                                    .foregroundColor(selectedDurationIndex == index ? Theme.background : Theme.primaryText)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(selectedDurationIndex == index ? Theme.Colors.selectedButton : Color.gray.opacity(0.1), lineWidth: 2)
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                PrimaryButton("Start Waiting", isDisabled: !isValid) {
                    saveItem()
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
    }
    
    func saveItem() {
        guard let price = Double(priceString) else { return }
        let duration = durations[selectedDurationIndex].1
        
        let newItem = ImpulseItem(
            name: name,
            price: price,
            category: category,
            duration: duration,
            icon: currentIcon
        )
        newItem.currencyCode = settings.activeCurrencyCode
        
        modelContext.insert(newItem)
        
        // Notifications
        NotificationManager.shared.requestPermission()
        NotificationManager.shared.scheduleNotifications(for: newItem)
        
        Haptics.success()
        dismiss()
    }
}
