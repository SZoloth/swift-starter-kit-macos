@testable import StarterApp
import Testing

@Suite("App Tests")
struct AppTests {
    @Test("Theme spacing values are positive")
    func themeSpacingPositive() {
        #expect(Theme.Spacing.xs > 0)
        #expect(Theme.Spacing.sm > 0)
        #expect(Theme.Spacing.md > 0)
        #expect(Theme.Spacing.lg > 0)
        #expect(Theme.Spacing.xl > 0)
        #expect(Theme.Spacing.xxl > 0)
    }

    @Test("Theme spacing values are ordered")
    func themeSpacingOrdered() {
        #expect(Theme.Spacing.xs < Theme.Spacing.sm)
        #expect(Theme.Spacing.sm < Theme.Spacing.md)
        #expect(Theme.Spacing.md < Theme.Spacing.lg)
        #expect(Theme.Spacing.lg < Theme.Spacing.xl)
        #expect(Theme.Spacing.xl < Theme.Spacing.xxl)
    }

    @Test("Theme radius values are positive")
    func themeRadiusPositive() {
        #expect(Theme.Radius.sm > 0)
        #expect(Theme.Radius.md > 0)
        #expect(Theme.Radius.lg > 0)
    }

    @Test("Feature flags have default values")
    func featureFlagsDefaults() {
        #expect(FeatureFlags.newOnboarding == false)
        #expect(FeatureFlags.experimentalAnimation == false)
    }
}
