import SwiftUI

@resultBuilder
struct PagesBuilder {
    static func buildBlock<each PageContent: View>(
        _ components: repeat Page<each PageContent>
    ) -> ([String], (repeat each PageContent))  {
        var symbolImageNames = [String]()
        repeat symbolImageNames.append((each components).symbolImageName)
        
        return (symbolImageNames, (repeat (each components).content))
    }
}
