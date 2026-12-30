@testable import AppBundle
import Foundation
import Testing

@MainActor
@Suite(.serializedGlobally)
struct LocalConfigTest {
    @Test func parseActiveConfig() throws {
        setUpWorkspacesForTests()
        let source = try String(contentsOf: projectRoot.appending(component: ".active.toml"), encoding: .utf8)
        let result = parseConfig(source)
        assertEquals(result.strErrors, [])
        assertEquals(result.strWarnings, [])
        assertTrue(result.allowReloadConfig)
    }
}
