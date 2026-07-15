import Foundation
import Combine

struct TravelPhrase: Identifiable {
    let id: String
    let language: String
    let phrase: String
    let translation: String
}

enum ReferenceCatalog {
    static let phrases: [TravelPhrase] = [
        TravelPhrase(id: "es_hello", language: "Spanish", phrase: "Hola", translation: "Hello"),
        TravelPhrase(id: "es_thanks", language: "Spanish", phrase: "Gracias", translation: "Thank you"),
        TravelPhrase(id: "es_help", language: "Spanish", phrase: "¿Me puede ayudar?", translation: "Can you help me?"),
        TravelPhrase(id: "es_where", language: "Spanish", phrase: "¿Dónde está...?", translation: "Where is...?"),
        TravelPhrase(id: "fr_hello", language: "French", phrase: "Bonjour", translation: "Hello"),
        TravelPhrase(id: "fr_thanks", language: "French", phrase: "Merci", translation: "Thank you"),
        TravelPhrase(id: "fr_bill", language: "French", phrase: "L'addition, s'il vous plaît", translation: "The bill, please"),
        TravelPhrase(id: "fr_help", language: "French", phrase: "Pouvez-vous m'aider?", translation: "Can you help me?"),
        TravelPhrase(id: "de_hello", language: "German", phrase: "Guten Tag", translation: "Good day"),
        TravelPhrase(id: "de_thanks", language: "German", phrase: "Danke", translation: "Thank you"),
        TravelPhrase(id: "de_please", language: "German", phrase: "Bitte", translation: "Please"),
        TravelPhrase(id: "it_hello", language: "Italian", phrase: "Ciao", translation: "Hello"),
        TravelPhrase(id: "it_thanks", language: "Italian", phrase: "Grazie", translation: "Thank you"),
        TravelPhrase(id: "it_water", language: "Italian", phrase: "Un bicchiere d'acqua", translation: "A glass of water"),
        TravelPhrase(id: "jp_hello", language: "Japanese", phrase: "こんにちは", translation: "Hello"),
        TravelPhrase(id: "jp_thanks", language: "Japanese", phrase: "ありがとう", translation: "Thank you"),
        TravelPhrase(id: "jp_excuse", language: "Japanese", phrase: "すみません", translation: "Excuse me")
    ]
}

final class Feature3ViewModel: ObservableObject {
    @Published var expandedLanguages: Set<String> = []
    @Published var showSuccess = false

    func addPhraseFavorite(_ id: String, store: AppDataStore) {
        let wasFavorite = store.favoritePhrases.contains(id)
        store.toggleFavoritePhrase(id)
        if !wasFavorite {
            HapticFeedback.favoriteAdded()
            showSuccess = true
        } else {
            HapticFeedback.tap()
        }
    }
}
