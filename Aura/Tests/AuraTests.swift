import XCTest
import SwiftData
@testable import Aura

final class AuraTests: XCTestCase {
    func testModelChecksum() async throws {
        let m = ModelRecord(name: "t", quantization: "q4", sizeMB: 100, checksum: "bad")
        let rt = LocalRuntime()
        do { try await rt.load(model: m); XCTFail("should throw") } catch { }
        let good = ModelRecord(name: "t2", quantization: "q4", sizeMB: 100, checksum: "sha256:abc")
        try await rt.load(model: good)
        XCTAssertTrue(good.isLoaded)
    }
    func testStreamingCancel() async throws {
        let m = ModelRecord(name: "t", quantization: "q4", sizeMB: 100, checksum: "sha256:abc")
        let rt = LocalRuntime()
        try await rt.load(model: m)
        let stream = rt.generate(prompt: "hello", model: m)
        rt.cancel()
        var count = 0
        do { for try await _ in stream { count += 1 } } catch {}
        // should cancel quickly, not emit all tokens
        XCTAssertLessThan(count, 9)
    }
    func testMemorySearch() throws {
        let container = makeContainer(inMemory: true)
        let ctx = ModelContext(container)
        let store = MemoryStoreImpl(context: ctx)
        store.upsert(text: "Aura is local", provenance: "user")
        store.upsert(text: "Cloud needs consent", provenance: "user")
        let res = store.search(query: "local")
        XCTAssertEqual(res.count, 1)
        store.delete(item: res[0])
        XCTAssertEqual(store.search(query: "local").count, 0)
    }
    func testDocumentImport() throws {
        let svc = DocumentServiceImpl()
        let url = URL(fileURLWithPath: "/tmp/aura_test.txt")
        try? "hello".write(to: url, atomically: true, encoding: .utf8)
        let rec = try svc.importFile(url: url)
        XCTAssertEqual(rec.name, "aura_test.txt")
    }
}
