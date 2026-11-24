import Foundation

// Mirrors one element of all.json. Only the fields the app shows are decoded,
// extra keys in the JSON are ignored. Values that can be null in the API are Optional.
nonisolated struct Hero: Decodable {
    let id: Int
    let name: String
    let powerstats: Powerstats
    let appearance: Appearance
    let biography: Biography
    let images: Images

    struct Powerstats: Decodable {
        let intelligence: Int
        let strength: Int
        let speed: Int
        let durability: Int
        let power: Int
        let combat: Int
    }

    struct Appearance: Decodable {
        let gender: String
        let race: String?            // null for 164 heroes
        let height: [String]         // ["6'8", "203 cm"], metric can be "0 cm"
        let weight: [String]         // ["980 lb", "441 kg"], metric can be "0 kg"
        let eyeColor: String
        let hairColor: String
    }

    struct Biography: Decodable {
        let fullName: String         // can be ""
        let placeOfBirth: String     // can be "-"
        let firstAppearance: String  // can be "-"
        let publisher: String?       // can be null or ""
        let alignment: String        // "good", "bad", "neutral" or "-"
    }

    struct Images: Decodable {
        let md: String
        let lg: String
    }
}

// MARK: - Gender

enum Gender {
    case male, female, unknown

    init(_ raw: String) {
        switch raw.lowercased() {
        case "male": self = .male
        case "female": self = .female
        default: self = .unknown      // "-" and anything unexpected
        }
    }
}

extension Hero {
    var gender: Gender { Gender(appearance.gender) }
}

// MARK: - Messy data

extension Optional where Wrapped == String {
    // "-", "", "null", "0 cm" and "0 kg" mean "no data" in this API
    var cleaned: String? {
        guard let value = self?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        let empty: Set<String> = ["", "-", "null", "0 cm", "0 kg"]
        return empty.contains(value.lowercased()) ? nil : value
    }

    var orUnknown: String { cleaned ?? "Unknown" }
}

extension String {
    var cleaned: String? { Optional(self).cleaned }
    var orUnknown: String { Optional(self).orUnknown }
}
