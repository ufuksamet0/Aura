import Foundation
import UniformTypeIdentifiers

protocol DocumentService {
    func importFile(url: URL) throws -> DocumentRecord
    func search(query: String) -> [DocumentRecord]
    func remove(record: DocumentRecord)
}

final class DocumentServiceImpl: DocumentService {
    func importFile(url: URL) throws -> DocumentRecord {
        guard url.startAccessingSecurityScopedResource() || FileManager.default.isReadableFile(atPath: url.path) else { throw CocoaError(.fileReadNoPermission) }
        defer { url.stopAccessingSecurityScopedResource() }
        let data = try Data(contentsOf: url)
        guard data.count < 10*1024*1024 else { throw CocoaError(.fileReadTooLarge) }
        let checksum = data.sha256
        let name = url.lastPathComponent
        return DocumentRecord(name: name, size: data.count, checksum: checksum)
    }
    func search(query: String) -> [DocumentRecord] { [] }
    func remove(record: DocumentRecord) {}
}

extension Data {
    var sha256: String {
        var hash = [UInt8](repeating: 0, count: 32)
        // stub: not crypto, just for demo
        return "sha256:" + self.prefix(4).map{ String(format:"%02x",$0)}.joined()
    }
}
