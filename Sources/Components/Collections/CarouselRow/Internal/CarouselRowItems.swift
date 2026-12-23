/// Pairs each element with its identity and position on demand, so a row never copies its
/// collection to number the items.
struct CarouselRowItems<Base: RandomAccessCollection, ID: Hashable>: RandomAccessCollection {

    struct Element: Identifiable {
        let id: ID
        let element: Base.Element
        let position: Int
    }

    let base: Base
    let idKeyPath: KeyPath<Base.Element, ID>

    var startIndex: Base.Index { base.startIndex }
    var endIndex: Base.Index { base.endIndex }

    func index(after index: Base.Index) -> Base.Index { base.index(after: index) }
    func index(before index: Base.Index) -> Base.Index { base.index(before: index) }
    func index(_ index: Base.Index, offsetBy distance: Int) -> Base.Index { base.index(index, offsetBy: distance) }
    func distance(from start: Base.Index, to end: Base.Index) -> Int { base.distance(from: start, to: end) }

    subscript(index: Base.Index) -> Element {
        let element = base[index]
        return Element(
            id: element[keyPath: idKeyPath], element: element, position: distance(from: startIndex, to: index))
    }
}
