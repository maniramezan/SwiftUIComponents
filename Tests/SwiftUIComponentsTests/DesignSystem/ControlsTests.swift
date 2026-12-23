import DesignSystem
import SwiftUI
import Testing

@Suite("Control tokens")
struct ControlsTests {
    @Test("Control sizes grow in height and insets from mini to extra large")
    func metricsGrowWithControlSize() {
        let controls = DefaultControls()
        let metrics = [ControlSize.mini, .small, .regular, .large, .extraLarge].map(controls.metrics(for:))

        for (smaller, larger) in zip(metrics, metrics.dropFirst()) {
            #expect(smaller.height < larger.height)
            #expect(smaller.horizontalInset < larger.horizontalInset)
            #expect(smaller.verticalInset < larger.verticalInset)
        }
    }

    @Test("The regular size is as tall as the minimum hit target")
    func regularHeightMatchesHitTarget() {
        let controls = DefaultControls()

        #expect(controls.minimumHitTarget == 44)
        #expect(controls.metrics(for: .regular).height == controls.minimumHitTarget)
    }

    @Test("A theme can replace one size and keep the others")
    func themeOverridesOneSize() {
        let custom = ControlMetrics(height: 36, horizontalInset: 10, verticalInset: 6)
        let theme: any Theme = DefaultTheme(controls: DefaultControls(small: custom))

        #expect(theme.controls.metrics(for: .small) == custom)
        #expect(theme.controls.metrics(for: .large) == DefaultControls().metrics(for: .large))
    }

    @Test("Disabled opacity wins over pressed opacity")
    func opacityFollowsState() {
        let controls: any Controls = DefaultControls(pressedOpacity: 0.7, disabledOpacity: 0.3)

        #expect(controls.opacity(isEnabled: true) == 1)
        #expect(controls.opacity(isEnabled: true, isPressed: true) == 0.7)
        #expect(controls.opacity(isEnabled: false) == 0.3)
        #expect(controls.opacity(isEnabled: false, isPressed: true) == 0.3)
    }
}
