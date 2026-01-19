import Foundation

class SmartIconManager {
    static let shared = SmartIconManager()
    
    // Mapping keywords to SF Symbols (Apple's Icon Pack)
    private let symbolMap: [String: String] = [
        // Tech
        "phone": "iphone", "iphone": "iphone", "pixel": "smartphone", "android": "smartphone",
        "laptop": "laptopcomputer", "mac": "laptopcomputer", "macbook": "laptopcomputer", "computer": "desktopcomputer",
        "ipad": "ipad", "tablet": "ipad.gen2",
        "headphones": "headphones", "airpods": "airpods.pro", "beats": "headphones",
        "camera": "camera.fill", "sony": "camera.fill", "lens": "camera.aperture",
        "watch": "applewatch", "smartwatch": "applewatch",
        "game": "gamecontroller.fill", "ps5": "gamecontroller.fill", "xbox": "xbox.logo", "nintendo": "gamecontroller.fill", "switch": "gamecontroller.fill",
        "tv": "tv.fill", "monitor": "display",
        
        // Fashion
        "shoe": "shoe.fill", "sneakers": "shoe.fill", "boots": "shoe.2.fill", "heels": "shoe.fill",
        "shirt": "tshirt.fill", "jacket": "jacket.fill", "hoodie": "tshirt.fill",
        "dress": "figure.dress.line.vertical.figure", // SF Symbol doesn't have a simple dress, using abstract
        "bag": "bag.fill", "backpack": "backpack.fill", "purse": "handbag.fill", "wallet": "wallet.pass.fill",
        "glasses": "eyeglasses", "sunglasses": "sun.max.fill",
        "ring": "sparkles", "jewelry": "sparkles", "necklace": "sparkles",
        
        // Home & Lifestyle
        "coffee": "cup.and.saucer.fill", "espresso": "cup.and.saucer.fill",
        "chair": "chair.lounge.fill", "sofa": "sofa.fill", "couch": "sofa.fill",
        "table": "table.furniture.fill", "desk": "table.furniture.fill",
        "bed": "bed.double.fill", "pillow": "bed.double.fill",
        "light": "lamp.floor.fill", "lamp": "lamp.table.fill",
        "plant": "leaf.fill", "flower": "florals.fill", "vase": "fork.knife", // approximations
        "book": "book.closed.fill", "kindle": "text.book.closed.fill",
        "guitar": "guitars.fill", "music": "music.note", "vinyl": "opticaldisc.fill",
        
        // Transport
        "car": "car.fill", "tesla": "car.side.fill",
        "bike": "bicycle",
        "scooter": "scooter",
        "plane": "airplane", "trip": "airplane", "flight": "airplane",
        
        // Misc
        "food": "fork.knife", "dinner": "wineglass.fill", "lunch": "takeoutbag.and.cup.and.straw.fill",
        "ticket": "ticket.fill", "concert": "music.mic",
        "lego": "puzzlepiece.fill", "toy": "teddybear.fill"
    ]
    
    func predictIcon(for text: String) -> String {
        let options = text.lowercased().split(separator: " ")
        
        // Check for exact matches in the last few words
        for word in options.reversed() {
            let key = String(word)
            
            // Check singular
            if let match = symbolMap[key] {
                return match
            }
            
            // Check singular from plural (simple 's' removal)
            if key.hasSuffix("s") {
                let singular = String(key.dropLast())
                if let match = symbolMap[singular] {
                    return match
                }
            }
        }
        
        return "bag.fill" // Default SF Symbol
    }
}
