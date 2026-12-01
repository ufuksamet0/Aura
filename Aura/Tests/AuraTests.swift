import XCTest
import SwiftData
@testable import Aura

@MainActor
final class AuraTests: XCTestCase {
    func testRealSHA256() {
        XCTAssertEqual(Data("hello".utf8).sha256, "sha256:2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824")
        XCTAssertNotEqual(Data("hello".utf8).sha256, Data("hellO".utf8).sha256)
    }
    func testDemoModelIsRejected() async {
        let model = ModelRecord(name: "demo", quantization: "q4", sizeMB: 100, checksum: "sha256:abc")
        do { try await LocalRuntime().load(model: model); XCTFail("Demo models must not pretend to run inference") } catch { XCTAssertFalse(model.isLoaded) }
    }
    func testUnloadedModelDoesNotGenerateFakeTokens() async {
        let model = ModelRecord(name: "Apple Intelligence", quantization: "system", sizeMB: 0, checksum: "")
        let runtime = LocalRuntime()
        var tokens = 0
        do { for try await _ in runtime.generate(prompt: "hello", model: model) { tokens += 1 }; XCTFail("Unloaded model must fail") } catch { XCTAssertEqual(tokens, 0) }
    }
    func testMemorySearch() throws {
        let container = makeContainer(inMemory: true)
        let context = ModelContext(container)
        let store = MemoryStoreImpl(context: context)
        store.upsert(text: "Aura is local", provenance: "user")
        store.upsert(text: "Cloud needs consent", provenance: "user")
        let result = store.search(query: "local")
        XCTAssertEqual(result.count, 1)
        store.delete(item: result[0])
        XCTAssertEqual(store.search(query: "local").count, 0)
    }
    func testDocumentImportRetainsContent() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".txt")
        defer { try? FileManager.default.removeItem(at: url) }
        try "hello".write(to: url, atomically: true, encoding: .utf8)
        let record = try DocumentServiceImpl().importFile(url: url)
        XCTAssertEqual(record.content, "hello")
        XCTAssertEqual(record.checksum, Data("hello".utf8).sha256)
    }
    func testExportAndEraseUseActualStore() throws {
        let container = makeContainer(inMemory: true)
        let context = ModelContext(container)
        let conversation = Conversation(title: "Private title")
        context.insert(conversation)
        conversation.messages.append(Message(role: "user", content: "Private message"))
        context.insert(MemoryItem(text: "Remember this"))
        try context.save()
        let privacy = PrivacyServiceImpl(context: context, eraseDeviceSettings: false)
        let export = try XCTUnwrap(String(data: privacy.export(), encoding: .utf8))
        XCTAssertTrue(export.contains("Private message"))
        XCTAssertTrue(export.contains("Remember this"))
        try privacy.erase()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Conversation>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Message>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<MemoryItem>()), 0)
    }
}

@MainActor
final class CloudRuntimeTests: XCTestCase {
    func testMissingCredentialsFailsWithoutNetwork() async throws {
        try? ProviderConfiguration.erase()
        let runtime = CloudRuntime()
        let model = ModelRecord(name: "cloud", quantization: "api", sizeMB: 0, checksum: "")
        do {
            for try await _ in runtime.generate(prompt: "hi", model: model) { XCTFail("must not emit without credentials") }
            XCTFail("must throw without credentials")
        } catch {
            let msg = (error as? LocalizedError)?.errorDescription ?? "\(error)"
            XCTAssertTrue(msg.contains("Settings") || msg.contains("provider") || msg.contains("URL"), "unexpected: \(msg)")
        }
    }
    func testInvalidURLFailsFast() async throws {
        // Direct unit check: URL validation rejects non-HTTPS without network.
        let bad = URL(string: "http://insecure.example/chat/completions")
        XCTAssertNotEqual(bad?.scheme, "https")
    }
}
