import Foundation

enum CodexUsageService {
    private struct UsageResponse: Decodable {
        struct RateLimit: Decodable {
            let primaryWindow: Window?
            let secondaryWindow: Window?

            enum CodingKeys: String, CodingKey {
                case primaryWindow = "primary_window"
                case secondaryWindow = "secondary_window"
            }
        }

        struct Window: Decodable {
            let usedPercent: Double?
            let resetAt: ResetAt?

            enum CodingKeys: String, CodingKey {
                case usedPercent = "used_percent"
                case resetAt = "reset_at"
            }
        }

        enum ResetAt: Decodable {
            case epoch(Double)
            case iso(String)

            init(from decoder: Decoder) throws {
                let container = try decoder.singleValueContainer()
                if let value = try? container.decode(Double.self) {
                    self = .epoch(value)
                    return
                }
                if let value = try? container.decode(Int.self) {
                    self = .epoch(Double(value))
                    return
                }
                if let value = try? container.decode(String.self) {
                    self = .iso(value)
                    return
                }
                throw DecodingError.typeMismatch(
                    ResetAt.self,
                    DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unsupported reset_at")
                )
            }

            var date: Date? {
                switch self {
                case .epoch(let value):
                    // Some payloads use ms.
                    let seconds = value > 10_000_000_000 ? value / 1000 : value
                    return Date(timeIntervalSince1970: seconds)
                case .iso(let value):
                    let fractional = ISO8601DateFormatter()
                    fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                    if let date = fractional.date(from: value) {
                        return date
                    }
                    let basic = ISO8601DateFormatter()
                    basic.formatOptions = [.withInternetDateTime]
                    return basic.date(from: value)
                }
            }
        }

        let rateLimit: RateLimit?

        enum CodingKeys: String, CodingKey {
            case rateLimit = "rate_limit"
        }
    }

    static func fetchUsage(credential: CodexResolvedCredential) async throws -> CodexUsageSnapshot {
        var request = URLRequest(url: AppConstants.Codex.usageURL)
        request.httpMethod = "GET"
        request.setValue("Bearer \(credential.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(AppConstants.Codex.userAgent, forHTTPHeaderField: "User-Agent")
        if let accountId = credential.accountId {
            request.setValue(accountId, forHTTPHeaderField: "ChatGPT-Account-Id")
        }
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
            throw UsagressError.invalidCredential(provider: "Codex")
        default:
            throw UsagressError.httpStatus(provider: "Codex", code: http.statusCode)
        }

        let decoded: UsageResponse
        do {
            decoded = try JSONDecoder().decode(UsageResponse.self, from: data)
        } catch {
            throw UsagressError.decodingFailed(provider: "Codex")
        }

        return CodexUsageSnapshot(
            session: mapWindow(
                id: "codex-session",
                title: "Session",
                window: decoded.rateLimit?.primaryWindow
            ),
            weekly: mapWindow(
                id: "codex-weekly",
                title: "Weekly",
                window: decoded.rateLimit?.secondaryWindow
            ),
            fetchedAt: Date(),
            source: credential.source
        )
    }

    private static func mapWindow(id: String, title: String, window: UsageResponse.Window?) -> UsageWindow? {
        guard let window, let usedPercent = window.usedPercent, usedPercent.isFinite else {
            return nil
        }
        return UsageWindow(
            id: id,
            title: title,
            percentUsed: normalizePercent(usedPercent),
            resetsAt: window.resetAt?.date
        )
    }

    private static func normalizePercent(_ value: Double) -> Double {
        let percent = value <= 1.0 ? value * 100.0 : value
        return min(max(percent, 0), 100)
    }
}
