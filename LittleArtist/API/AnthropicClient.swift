import Foundation

enum AnthropicError: LocalizedError {
    case missingAPIKey
    case invalidResponse(Int)
    case noSVGInResponse
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:   return "API key not set — add it to Secrets.swift."
        case .invalidResponse(let code): return "API error \(code). Check your API key."
        case .noSVGInResponse: return "Claude didn't return a coloring page. Try again."
        case .network(let e): return e.localizedDescription
        }
    }
}

struct AnthropicClient {

    static func generateColoringPageSVG(subject: String) async throws -> String {
        let key = Secrets.anthropicAPIKey
        guard !key.isEmpty, key != "YOUR_API_KEY_HERE" else {
            throw AnthropicError.missingAPIKey
        }

        let prompt = """
        Create a simple SVG coloring page showing a cute \(subject) for a 3-5 year old child.

        Requirements:
        - Return ONLY the raw SVG markup — no code fences, no explanation, nothing before <svg or after </svg>
        - viewBox="0 0 800 1000"
        - White background rectangle covering the full canvas
        - Black outlines only — stroke="#000000", no fill or fill="none" on shapes
        - Stroke width: 8 to 14px (thick so small hands can color inside the lines)
        - Simple, rounded, friendly shapes — no fine details
        - Center the drawing with at least 60px margin on every side
        - No text or labels in the image
        """

        let body: [String: Any] = [
            "model": "claude-haiku-4-5",
            "max_tokens": 4096,
            "messages": [
                ["role": "user", "content": prompt]
            ]
        ]

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AnthropicError.network(error)
        }

        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            throw AnthropicError.invalidResponse(http.statusCode)
        }

        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content = (json["content"] as? [[String: Any]])?.first,
            let text = content["text"] as? String
        else { throw AnthropicError.noSVGInResponse }

        return extractSVG(from: text)
    }

    private static func extractSVG(from text: String) -> String {
        // Strip markdown code fences if Claude wrapped it anyway
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("```") {
            s = s.components(separatedBy: "\n").dropFirst().joined(separator: "\n")
            if s.hasSuffix("```") { s = String(s.dropLast(3)) }
        }
        // Find the <svg … </svg> block
        if let start = s.range(of: "<svg", options: .caseInsensitive),
           let end = s.range(of: "</svg>", options: [.caseInsensitive, .backwards]) {
            return String(s[start.lowerBound...end.upperBound])
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
