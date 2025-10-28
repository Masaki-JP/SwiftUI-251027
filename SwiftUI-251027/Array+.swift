import Foundation

extension Array {
    func chunked(by size: Int) -> [[Element]] {
        guard size > 0 else { return [] }
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

extension Array where Element: Identifiable {
    var hashFromIDs: Int {
        var hasher = Hasher()
        for element in self {
            hasher.combine(element.id)
        }
        return hasher.finalize()
    }
}
