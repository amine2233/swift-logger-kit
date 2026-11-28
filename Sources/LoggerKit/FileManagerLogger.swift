import Foundation

protocol FileManagerLogger: Sendable {
    func fileExists(atPath path: String) -> Bool
    @discardableResult
    func createFile(atPath path: String, contents data: Data?, attributes attr: [FileAttributeKey: Any]?)
        -> Bool
}

extension FileManager: @retroactive @unchecked Sendable {}
extension FileManager: FileManagerLogger {}
