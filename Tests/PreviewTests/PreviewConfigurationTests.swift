import Configuration
import Testing
@testable import Preview

@Suite("Preview configuration")
struct PreviewConfigurationTests {
    @Test("Host and port use environment values and command-line overrides")
    func address() async throws {
        let environment = EnvironmentVariablesProvider(environmentVariables: [
            "HOST": "127.0.0.1",
            "HOSTNAME": "container-id",
            "PORT": "8125",
            "VAPOR_ENV": "production",
        ])
        let config = try await makeConfigReader(
            arguments: ["Preview", "--hostname", "localhost", "--port", "8126"],
            environment: environment
        )
        #expect(config.string(forKey: "hostname") == "localhost")
        #expect(config.int(forKey: "port") == 8126)
        #expect(config.string(forKey: "vapor.env") == "production")
    }

    @Test("Host and port are read from the environment")
    func environmentAddress() async throws {
        let environment = EnvironmentVariablesProvider(environmentVariables: [
            "HOST": "127.0.0.1", "HOSTNAME": "container-id", "PORT": "8125",
        ])
        let config = try await makeConfigReader(arguments: ["Preview"], environment: environment)
        #expect(config.string(forKey: "hostname") == "127.0.0.1")
        #expect(config.int(forKey: "port") == 8125)
    }

    @Test("Docker hostname does not override the defaults")
    func defaults() async throws {
        let environment = EnvironmentVariablesProvider(environmentVariables: ["HOSTNAME": "container-id"])
        let config = try await makeConfigReader(arguments: ["Preview"], environment: environment)
        #expect(config.string(forKey: "hostname") == "0.0.0.0")
        #expect(config.int(forKey: "port") == 8090)
    }

    @Test("Unsupported alternative addresses fail explicitly", arguments: [
        ["Preview", "--bind", "127.0.0.1:8125"],
        ["Preview", "--unix-socket", "/tmp/preview.sock"],
    ])
    func alternativeAddress(arguments: [String]) async {
        let environment = EnvironmentVariablesProvider(environmentVariables: [
            "HOST": "0.0.0.0", "HOSTNAME": "container-id", "PORT": "8090",
        ])
        await #expect(throws: (any Error).self) {
            try await makeConfigReader(arguments: arguments, environment: environment)
        }
    }

    @Test("Invalid port fails rather than falling back")
    func invalidPort() async {
        let environment = EnvironmentVariablesProvider(environmentVariables: ["PORT": "invalid"])
        await #expect(throws: (any Error).self) {
            try await makeConfigReader(arguments: ["Preview"], environment: environment)
        }
    }
}
