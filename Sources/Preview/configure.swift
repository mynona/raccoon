import Configuration
import Foundation
import HTML
import Raccoon
import SGML
import Vapor

/// Environment variables of the preview app:
/// - `HOST` (default `0.0.0.0`) and `PORT` (default `8090`) set the address.
/// - `--hostname` / `--port` on the command line win over both.
///
/// Vapor 5 reads the address from `hostname`/`port` in the `ConfigReader`, which includes the `HOSTNAME`
/// environment variable. Docker sets `HOSTNAME` to the container id and that would break the bind, so
/// `HOST` and `PORT` are mapped explicitly and rank above the environment provider.
func makeConfigReader() -> ConfigReader {
    let environment = ProcessInfo.processInfo.environment
    return ConfigReader(providers: [
        CommandLineArgumentsProvider(),
        InMemoryProvider(values: [
            "hostname": .init(
                .string(environment["HOST"] ?? "0.0.0.0"),
                isSecret: false
            ),
            "port": .init(
                .int(environment["PORT"].flatMap(Int.init) ?? 8090),
                isSecret: false
            ),
        ]),
        EnvironmentVariablesProvider(),
    ])
}

func configure(_ app: Application) async throws {
    app.routes.defaultMaxBodySize = "4mb"
    app.middleware.use(SecurityHeadersMiddleware())
    app.middleware.use(app.makeFileMiddleware())
    try await routes(app)
}
