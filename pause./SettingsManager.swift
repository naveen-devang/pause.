import SwiftUI
import Combine
import WidgetKit

struct Currency: Hashable, Identifiable {
    let code: String   // e.g. "USD"
    let symbol: String // e.g. "$"
    let name: String   // e.g. "US Dollar"
    var id: String { code }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var id: String { rawValue }
}

class SettingsManager: ObservableObject {
    @AppStorage("customCurrencyCode") var customCurrencyCode: String = "" // Empty = Auto
    @AppStorage("appTheme") var appTheme: AppTheme = .system
    
    static let shared = SettingsManager()

    
    // The active currency code (resolved)
    var activeCurrencyCode: String {
        if customCurrencyCode.isEmpty {
            return Locale.autoupdatingCurrent.currency?.identifier ?? "USD"
        }
        return customCurrencyCode
    }
    
    // The active currency symbol (resolved)
    var currencySymbol: String {
        if customCurrencyCode.isEmpty {
            return Locale.autoupdatingCurrent.currencySymbol ?? "$"
        }
        return getSymbol(for: customCurrencyCode)
    }
    
    func getSymbol(for code: String) -> String {
        // Simple lookup or use the pre-generated list logic
        return allAvailableCurrencies.first(where: { $0.code == code })?.symbol ?? code
    }
    
    // Generate complete list
    let allAvailableCurrencies: [Currency]
    
    init() {
        self.allAvailableCurrencies = SettingsManager.generateCurrencyList()
    }
    
    private static func generateCurrencyList() -> [Currency] {
        var map: [String: Currency] = [:]
        let allLocales = Locale.availableIdentifiers.map { Locale(identifier: $0) }
        
        // Populate standard list first
        for code in Locale.commonISOCurrencyCodes {
            let name = Locale.current.localizedString(forCurrencyCode: code) ?? code
            map[code] = Currency(code: code, symbol: code, name: name)
        }
        
        // Optimisation Heuristic: Find Shortest Symbol
        // Iterate all locales, if a locale uses a currency, check its symbol.
        // We update the map if we find a shorter symbol than code (or what we have).
        for locale in allLocales {
            guard let code = locale.currency?.identifier, map[code] != nil else { continue }
            guard let symbol = locale.currencySymbol else { continue }
            
            // Heuristic: We prefer symbols that are NOT the code itself (e.g. "$" over "USD")
            // And generally shorter is better, but "$" is better than "US$".
            // Also avoid ambigous symbols if we want strictness? The user said "forcing $ instead of US$".
            
            var current = map[code]!
            
            // Should we replace?
            // If current symbol is the Code (3 chars), and new one is shorter (1-2 chars), take it.
            // If current is "US$", new is "$", take "$".
            
            if symbol.count < current.symbol.count {
                current = Currency(code: code, symbol: symbol, name: current.name)
                map[code] = current
            }
        }
        
        return Array(map.values).sorted { $0.code < $1.code }
    }
    
    // Widget Data Sync
    func updateWidgetData(totalSaved: Double) {
        // Must match App Group in Xcode
        guard let shared = UserDefaults(suiteName: "group.com.pause.app") else { return }
        shared.set(totalSaved, forKey: "totalSaved")
        shared.set(activeCurrencyCode, forKey: "currencyCode")
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// Extension to specifically help looking up symbols
extension SettingsManager {
    static func getSymbolConfigured(for currencyCode: String) -> String {
        // Attempt to find a matching locale for this currency
        // This is the "Heuristic" part
        let identifiers = Locale.availableIdentifiers
        for identifier in identifiers {
            let locale = Locale(identifier: identifier)
            if locale.currency?.identifier == currencyCode {
                if let symbol = locale.currencySymbol {
                    return symbol
                }
            }
        }
        return currencyCode
    }
}
