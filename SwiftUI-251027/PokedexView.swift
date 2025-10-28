import SwiftUI

struct PokedexView: View {
    var firePokemons: [Pokemon]
    var waterPokemons: [Pokemon]
    var grassPokemons: [Pokemon]
    
    private static let padding: CGFloat = 15
    
    var body: some View {
        ProfileView {
            Text("Today's Pick-up Pokemon!")
                .foregroundStyle(.white)
                .font(.title2)
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .frame(height: 250)
                .background(.orange.gradient, in: .rect(cornerRadius: 20))
                .padding()
        } pages: {
            Page(symbolImageName: "flame") {
                pokemonList(firePokemons)
            }
            Page(symbolImageName: "drop") {
                pokemonList(waterPokemons)
            }
            Page(symbolImageName: "leaf") {
                pokemonList(grassPokemons)
            }
        } onRefresh: {
            await refreshAction()
        }
    }
    
    func pokemonList(_ pokemons: [Pokemon]) -> some View {
        PokemonList(pokemons)
            .padding(Self.padding)
    }
    
    func refreshAction() async {
        do {
            try await Task.sleep(for: .seconds(2.0))
            print("Refresh Data")
        } catch {
            print(error)
        }
    }
}

#Preview {
    PokedexView(
        firePokemons: Pokemon.samples(for: .fire),
        waterPokemons: Pokemon.samples(for: .water),
        grassPokemons: Pokemon.samples(for: .grass)
    )
}
