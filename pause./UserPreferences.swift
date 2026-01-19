import SwiftUI
import Combine

class UserPreferences: ObservableObject {
    @Published var currencyCode: String {
        didSet {
            UserDefaults.standard.set(currencyCode, forKey: "currencyCode")
        }
    }
    
    static let shared = UserPreferences()
    
    init() {
        self.currencyCode = UserDefaults.standard.string(forKey: "currencyCode") ?? Locale.current.currency?.identifier ?? "USD"
    }
    
    // Common currencies
    let availableCurrencies = [
        "USD", "EUR", "GBP", "JPY", "CNY", "INR", "CAD", "AUD", "KRW", "RUB", "BRL", "IDR", "MXN", "SAR", "TRY" // Added major ones
    ].sorted()
}
