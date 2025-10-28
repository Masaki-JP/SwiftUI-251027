import Foundation

struct Pokemon: Codable, Identifiable {
    let id: Int
    let name: String
    let sprites: Sprites
    
    enum PokemonType: String, CaseIterable {
        case fire, water, grass
    }
    
    struct Sprites: Codable {
        let front_default: URL
        let other: OtherObject
        
        struct OtherObject: Codable {
            let home: HomeObject
            
            struct HomeObject: Codable {
                let front_default: URL
            }
        }
    }
    
    init?(url: URL) async {
        guard let data = try? await URLSession.shared.data(from: url).0,
              let pokemon = try? JSONDecoder().decode(Pokemon.self, from: data) else { return nil }
        
        self.id = pokemon.id
        self.name = pokemon.name
        self.sprites = pokemon.sprites
    }
    
    static var samples: [Self] {
        let url = Bundle.main.url(forResource: "pokedex_001-151_v1", withExtension: "json")!
        let data = try! Data(contentsOf: url)
        return try! JSONDecoder().decode([Pokemon].self, from: data)
    }
    
    static var sample: Self {
        Self.samples.first!
    }
    
    static func samples(for type: Self.PokemonType) -> [Pokemon] {
        let url = Bundle.main.url(forResource: "pokedex_type-" + type.rawValue, withExtension: "json")!
        let data = try! Data(contentsOf: url)
        return try! JSONDecoder().decode([Pokemon].self, from: data)
    }
}
