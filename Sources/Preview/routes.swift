import Vapor

func routes(_ app: Application) async throws {
    // Pure Raccoon core components and Home
    try await app.register(collection: RaccoonPreviewController())

    // File upload simulation and preview handling
    try await app.register(collection: FileUploadController())

    // FormBuilder error summary with simulated server-side validation
    try await app.register(collection: FormErrorSummaryController())
    try await app.register(
        collection: FormErrorSummaryController(validationMethod: .submit)
    )

    // Rating widget feedback endpoint (collects what the widget sends)
    try await app.register(collection: RatingFeedbackController())

    // Mock/simulation endpoints (uploads, fake search)
    try await app.register(collection: SimulationController())
}
