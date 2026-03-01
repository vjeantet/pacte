import Foundation

struct LogEntry: Codable, Identifiable {
    let id: UInt64
    let timestamp: String
    let status: Int
    let method: String
    let url: String
    let parentProxy: String

    enum CodingKeys: String, CodingKey {
        case id
        case timestamp
        case status
        case method
        case url
        case parentProxy = "parent_proxy"
    }
}
