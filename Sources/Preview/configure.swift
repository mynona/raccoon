import Configuration
import HTML
import Raccoon
import SGML
import Vapor

/// Environment variables of the preview app:
/// - `HOST` (default `0.0.0.0`) and `PORT` (default `8090`) set the address.
/// - `--hostname` / `--port` on the command line take precedence.
///
/// Map Vapor's `hostname` key to `HOST`, not Docker's `HOSTNAME`.
func makeConfigReader(
    arguments: [String] = CommandLine.arguments,
    environment: EnvironmentVariablesProvider = .init()
) async throws -> ConfigReader {
    let commandLine = CommandLineArgumentsProvider(arguments: arguments)
    let environment = environment.mapKeys { key in
        key.components == ["hostname"] ? AbsoluteConfigKey(["host"], context: key.context) : key
    }
    let config = ConfigReader(providers: [
        commandLine,
        environment,
        InMemoryProvider(values: [
            "hostname": .init(.string("0.0.0.0"), isSecret: false),
            "port": .init(.int(8090), isSecret: false),
        ]),
    ])
    guard config.string(forKey: "bind") == nil, config.string(forKey: "unix-socket") == nil else {
        throw PreviewConfigurationError.unsupportedAddress
    }
    _ = try await config.fetchInt(forKey: "port")
    return config
}

private enum PreviewConfigurationError: Error, CustomStringConvertible {
    case unsupportedAddress

    var description: String {
        "Preview supports --hostname and --port, not --bind or --unix-socket."
    }
}

func configure(_ app: Application) async throws {
    app.routes.defaultMaxBodySize = "4mb"
    app.middleware.use(SecurityHeadersMiddleware())
    app.middleware.use(app.makeFileMiddleware())
    try await routes(app)
}
