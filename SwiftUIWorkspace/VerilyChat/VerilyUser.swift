import Foundation

struct VerilyUser: Identifiable, Codable {
    let id: String
    let name: String
}

extension VerilyUser {
    static let me = VerilyUser(id: "u1", name: "You")
    static let friend = VerilyUser(id: "u2", name: "Sam")
}
