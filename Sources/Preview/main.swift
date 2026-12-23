import Vapor

let app = try await Application(configReader: makeConfigReader())

do {
    try await configure(app)
    try await app.start()
}
catch {
    try await app.shutdown()
    throw error
}
