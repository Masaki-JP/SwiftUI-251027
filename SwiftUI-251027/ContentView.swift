import SwiftUI

struct ContentView: View {
    @State private var firePokemons: [Pokemon] = .init()
    @State private var waterPokemons: [Pokemon] = .init()
    @State private var grassPokemons: [Pokemon] = .init()
    
    var body: some View {
        Group {
            if !firePokemons.isEmpty && !waterPokemons.isEmpty && !grassPokemons.isEmpty {
                PokedexView(firePokemons: firePokemons, waterPokemons: waterPokemons, grassPokemons: grassPokemons)
            } else {
                ProgressView()
            }
        }
        .task(taskAction)
    }
    
    func taskAction() async {
        await withTaskGroup { group in
            Pokemon.PokemonType.allCases.forEach { pokemonType in
                group.addTask {
                    guard let pokemons = await PokemonFetcher.fetch(for: pokemonType) else {
                        return (Pokemon.PokemonType, [Pokemon])?.none
                    }
                    return (pokemonType, pokemons)
                }
            }
            
            for await result in group.compactMap(\.self) {
                switch result.0 {
                case .fire: self.firePokemons = result.1
                case .water: self.waterPokemons = result.1
                case .grass: self.grassPokemons = result.1
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
