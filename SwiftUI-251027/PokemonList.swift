import SwiftUI

struct PokemonList: View {
    var pokemons: [Pokemon]
    
    init(_ pokemons: [Pokemon]) {
        self.pokemons = pokemons
    }
    
    var body: some View {
        LazyVStack(spacing: .zero) {
            ForEach(pokemons.chunked(by: 3), id: \.hashFromIDs) { chunk in
                HStack(spacing: .zero) {
                    ForEach(chunk) { pokemon in
                        asyncImage(url: pokemon.sprites.other.home.front_default, name: pokemon.name)
                            .frame(maxWidth: .infinity)
                    }
                    .frame(height: 100)
                }
            }
        }
    }
    
    func asyncImage(url: URL, name: String) -> some View {
        AsyncImage(url: url) { imagePhase in
            switch imagePhase {
            case .empty:
                ProgressView()
                
            case .success(let image):
                self.image(image: image, name: name)
                
            case .failure(let error):
                Text(error.localizedDescription)
                
            @unknown default:
                fatalError()
            }
        }
    }
    
    func image(image: Image, name: String) -> some View {
        image
            .resizable()
            .scaledToFit()
            .padding(.horizontal, 16)
            .padding(.bottom, 28)
            .overlay(alignment: .bottom) {
                Text(name)
                    .font(.headline)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.bottom, 4)
            }
    }
}

#Preview {
    ScrollView {
        PokemonList(Pokemon.samples)
    }
}
