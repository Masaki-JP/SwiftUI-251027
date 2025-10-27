import SwiftUI

struct ContentView: View {
    private static let padding: CGFloat = 15
    
    var body: some View {
        ProfileView {
            RoundedRectangle(cornerRadius: 30)
                .fill(.blue.gradient)
                .frame(height: 350)
                .padding(Self.padding)
        } pages: {
            Page(symbolImageName: "sailboat") {
                DummyView(.red, count: 50)
            }
            Page(symbolImageName: "cablecar") {
                DummyView(.yellow, count: 10)
            }
            Page(symbolImageName: "motorcycle") {
                DummyView(.indigo, count: 5)
            }
        } onRefresh: {
            do {
                try await Task.sleep(for: .seconds(2.0))
                print("Refresh Data")
            } catch {
                print(error)
            }
        }
    }
    
    func DummyView(_ color: Color, count: Int) -> some View {
        LazyVStack(spacing: 12) {
            ForEach(0..<count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.gradient)
                    .frame(height: 45)
            }
        }
        .padding(Self.padding)
    }
}

#Preview {
    ContentView()
}
