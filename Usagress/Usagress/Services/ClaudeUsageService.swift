import Foundation

enum ClaudeUsageService {
    private struct UsageResponse: Decodable {
        struct Window: Decodable {
            let utilization: Double?
            let resetsAt: String?

            enum CodingKeys: String, CodingKey {
                case utilization
                case resetsAt = "resets_at"
            }
        }

        let fiveHour: Window?
        let sevenDay: Window?

        enum CodingKeys: String, CodingKey {
            case fiveHour = "five_hour"
            case sevenDay = "seven_day"
        }
    }

    static func fetchUsage(credential: ResolvedCredential) async throws -> ClaudeUsageSnapshot {
        var request = URLRequest(url: AppConstants.Claude.oauthUsageURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(credential.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(AppConstants.Claude.anthropicBetaHeader, forHTTPHeaderField: "anthropic-beta")
        request.setValue(AppConstants.Claude.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw UsagressError.network(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else {
            throw UsagressError.network("Invalid response.")
        }

        switch http.statusCode {
        case 200:
            break
        case 401, 403:
            throw UsagressError.invalidCredential(provider: "Claude")
        default:
            throw UsagressError.httpStatus(provider: "Claude", code: http.statusCode)
        }

        let decoded: UsageResponse
        do {
            decoded = try JSONDecoder().decode(UsageResponse.self, from: data)
        } catch {
            throw UsagressError.decodingFailed(provider: "Claude")
        }

        return ClaudeUsageSnapshot(
            session: mapWindow(
                id: "session",
                title: "Session",
                window: decoded.fiveHour
            ),
            weekly: mapWindow(
                id: "weekly",
                title: "Weekly",
                window: decoded.sevenDay
            ),
            fetchedAt: Date(),
            source: credential.source
        )
    }

    private static func mapWindow(id: String, title: String, window: UsageResponse.Window?) -> UsageWindow? {
        guard let window, let utilization = window.utilization, utilization.isFinite else {
            return nil
        }

        let percentUsed = normalizePercent(utilization)
        return UsageWindow(
            id: id,
            title: title,
            percentUsed: percentUsed,
            resetsAt: parseResetDate(window.resetsAt)
        )
    }

    /// API may return 0...1 or 0...100 depending on account/path.
    private static func normalizePercent(_ value: Double) -> Double {
        let percent = value <= 1.0 ? value * 100.0 : value
        return min(max(percent, 0), 100)
    }

    private static func parseResetDate(_ value: String?) -> Date? {
        guard let value, !value.isEmpty else { return nil }

        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = fractional.date(from: value) {
            return date
        }

        let basic = ISO8601DateFormatter()
        basic.formatOptions = [.withInternetDateTime]
        if let date = basic.date(from: value) {
            return date
        }

        if let epoch = TimeInterval(value) {
            return Date(timeIntervalSince1970: epoch)
        }

        return nil
    }
}
