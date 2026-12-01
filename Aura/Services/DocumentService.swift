import Foundation
import UniformTypeIdentifiers
import CryptoKit
import PDFKit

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
        let record = DocumentRecord(name: name, size: data.count, checksum: checksum)
        if url.pathExtension.lowercased() == "pdf" {
            guard let document = PDFDocument(data: data), let text = document.string else { throw CocoaError(.fileReadCorruptFile) }
            record.content = String(text.prefix(500000))
        } else {
            guard let text = String(data: data, encoding: .utf8) else { throw CocoaError(.fileReadInapplicableStringEncoding) }
            record.content = String(text.prefix(500000))
        }
        return record
    }
    func search(query: String) -> [DocumentRecord] { [] }
    func remove(record: DocumentRecord) {}
}

extension Data {
    var sha256: String {
        "sha256:" + SHA256.hash(data: self).map { String(format: "%02x", $0) }.joined()
    }
}
