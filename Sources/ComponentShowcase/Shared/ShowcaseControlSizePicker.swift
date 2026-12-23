import SwiftUI

/// A picker over every `ControlSize`, for pages whose components follow `controlSize(_:)`.
struct ShowcaseControlSizePicker: View {
    @Binding var selection: ControlSize

    var body: some View {
        ShowcasePicker("Control size", selection: $selection) {
            ForEach(ControlSize.allCases, id: \.self) { size in
                Text(Self.title(for: size)).tag(size)
            }
        }
    }

    static func title(for size: ControlSize) -> String {
        switch size {
        case .mini: "Mini"
        case .small: "Small"
        case .regular: "Regular"
        case .large: "Large"
        case .extraLarge: "Extra large"
        @unknown default: "Other"
        }
    }
}

#Preview {
    @Previewable @State var size = ControlSize.regular
    ShowcaseControlSizePicker(selection: $size)
        .padding()
}
