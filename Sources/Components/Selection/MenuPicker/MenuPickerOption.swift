/// One entry of a ``MenuPicker``, read from a caller's item through its key paths.
struct MenuPickerOption<ID: Hashable>: Identifiable {
    let id: ID
    let title: String

    /// Reads the options from `items` in order, leaving out any item that repeats an earlier ID.
    /// Repeated titles are kept: only the ID identifies an option.
    static func unique<Data: Sequence>(
        _ items: Data,
        id: KeyPath<Data.Element, ID>,
        title: KeyPath<Data.Element, String>
    ) -> [MenuPickerOption] {
        var seen = Set<ID>()
        return items.compactMap { item in
            let value = item[keyPath: id]
            guard seen.insert(value).inserted else { return nil }
            return MenuPickerOption(id: value, title: item[keyPath: title])
        }
    }
}
