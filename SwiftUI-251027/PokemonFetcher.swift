import Foundation

enum PokemonFetcher {
    static func fetch(for type: Pokemon.PokemonType) async -> [Pokemon]? {
        guard let typeSearchURL = URL(string: "https://pokeapi.co/api/v2/type/\(type)/"),
              let data = try? await URLSession.shared.data(from: typeSearchURL).0,
              let typeSearchResponse = try? JSONDecoder().decode(TypeSearchResponse.self, from: data)
        else { return nil }
        
        let pokemonURLs = typeSearchResponse.pokemon.map { $0.pokemon.url }
        
        return await withTaskGroup { group in
            pokemonURLs.forEach { url in
                group.addTask {
                    await Pokemon(url: url)
                }
            }
            
            return await group.compactMap(\.self)
                .reduce(into: [Pokemon]()) { pokemons, pokemon in
                    pokemons.append(pokemon)
                }
                .sorted { $0.id < $1.id }
        }
    }
}

private struct TypeSearchResponse: Decodable {
    let pokemon: [PokemonObject]
    
    struct PokemonObject: Decodable {
        let pokemon: TypeSearchResponse.Pokemon
    }
    
    struct Pokemon: Decodable {
        let url: URL
    }
}
