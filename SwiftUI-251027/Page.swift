import SwiftUI

struct Page<Content: View> {
    let symbolImageName: String
    let content: Content
    
    init(symbolImageName: String, @ViewBuilder content: () -> Content) {
        self.symbolImageName = symbolImageName
        self.content = content()
    }
}
