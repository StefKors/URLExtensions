import Testing
import Foundation
@testable import URLExtensions

@Suite("URLExtensions")
struct URLExtensionsTests {

    // MARK: - Host & Domain

    @Test("minimizedHost strips www prefix")
    func minimizedHostStripsWWW() {
        let url = URL(string: "https://www.example.com/path")!
        #expect(url.minimizedHost == "example.com")
    }

    @Test("minimizedHost keeps host without www")
    func minimizedHostNoWWW() {
        let url = URL(string: "https://blog.example.com")!
        #expect(url.minimizedHost == "blog.example.com")
    }

    @Test("mainHost extracts registrable domain")
    func mainHostExtractsDomain() {
        let url = URL(string: "https://blog.app.example.com")!
        #expect(url.mainHost == "example.com")
    }

    @Test("mainHost returns full host when only two parts")
    func mainHostTwoParts() {
        let url = URL(string: "https://example.com")!
        #expect(url.mainHost == "example.com")
    }

    @Test("urlStringWithoutScheme removes scheme and www")
    func urlStringWithoutScheme() {
        let url = URL(string: "https://www.example.com/path?q=1")!
        #expect(url.urlStringWithoutScheme == "example.com/path?q=1")
    }

    @Test("schemeAndHost returns only scheme and host")
    func schemeAndHost() {
        let url = URL(string: "https://example.com/path?q=1")!
        #expect(url.schemeAndHost == "https://example.com")
    }

    @Test("domain returns scheme + host URL")
    func domainURL() {
        let url = URL(string: "https://example.com/blog/post")!
        #expect(url.domain?.absoluteString == "https://example.com/")
    }

    @Test("isDomain true for bare domain")
    func isDomainTrue() {
        let url = URL(string: "https://example.com")!
        #expect(url.isDomain)
    }

    @Test("isDomain false for URL with path")
    func isDomainFalse() {
        let url = URL(string: "https://example.com/blog")!
        #expect(!url.isDomain)
    }

    // MARK: - Normalization

    @Test("urlWithScheme adds http when missing")
    func urlWithSchemeAddsHTTP() {
        let url = URL(string: "example.com")!
        #expect(url.urlWithScheme.absoluteString == "http://example.com")
    }

    @Test("urlWithScheme keeps existing scheme")
    func urlWithSchemeKeepsExisting() {
        let url = URL(string: "https://example.com")!
        #expect(url.urlWithScheme.absoluteString == "https://example.com")
    }

    @Test("cleanDisplayString strips scheme, www, trailing slash")
    func cleanDisplayString() {
        let url = URL(string: "https://www.example.com/")!
        #expect(url.cleanDisplayString == "example.com")
    }

    @Test("rootPathRemoved strips trailing slash on bare domain")
    func rootPathRemoved() {
        let url = URL(string: "https://example.com/")!
        #expect(url.rootPathRemoved.absoluteString == "https://example.com")
    }

    @Test("rootPathRemoved keeps path when not just root")
    func rootPathRemovedKeepsPath() {
        let url = URL(string: "https://example.com/blog/")!
        #expect(url.rootPathRemoved.absoluteString == "https://example.com/blog/")
    }

    @Test("fragmentRemoved strips fragment")
    func fragmentRemoved() {
        let url = URL(string: "https://example.com/page#section")!
        #expect(url.fragmentRemoved?.absoluteString == "https://example.com/page")
    }

    @Test("replacingScheme swaps scheme")
    func replacingScheme() {
        let url = URL(string: "http://example.com")!
        #expect(url.replacingScheme(with: "https").absoluteString == "https://example.com")
    }

    @Test("domainPath0 truncates to first path component")
    func domainPath0() {
        let url = URL(string: "https://example.com/blog/post?id=1#top")!
        #expect(url.domainPath0?.absoluteString == "https://example.com/blog")
    }

    @Test("shortString truncates long URLs")
    func shortString() {
        let url = URL(string: "https://example.com/very/long/path/to/something")!
        let short = url.shortString(maxLength: 20)
        #expect(short.count <= 20)
        #expect(short.contains(".."))
    }

    @Test("shortString returns full string when short enough")
    func shortStringNoTruncation() {
        let url = URL(string: "https://ex.com")!
        let short = url.shortString(maxLength: 20)
        #expect(!short.contains(".."))
    }

    // MARK: - Checks

    @Test("isSameOrigin matches scheme, host, port")
    func isSameOriginTrue() {
        let a = URL(string: "https://example.com/page1")!
        let b = URL(string: "https://example.com/page2")!
        #expect(a.isSameOrigin(as: b))
    }

    @Test("isSameOrigin fails on different scheme")
    func isSameOriginDifferentScheme() {
        let a = URL(string: "https://example.com")!
        let b = URL(string: "http://example.com")!
        #expect(!a.isSameOrigin(as: b))
    }

    @Test("isImageURL detects image extensions")
    func isImageURL() {
        #expect(URL(string: "https://example.com/photo.jpg")!.isImageURL)
        #expect(URL(string: "https://example.com/icon.PNG")!.isImageURL)
        #expect(URL(string: "https://example.com/image.webp")!.isImageURL)
        #expect(!URL(string: "https://example.com/doc.pdf")!.isImageURL)
    }

    @Test("isSearchEngineResultPage detects Google")
    func isSearchEngineGoogle() {
        let url = URL(string: "https://www.google.com/search?q=swift")!
        #expect(url.isSearchEngineResultPage)
    }

    @Test("isSearchEngineResultPage detects DuckDuckGo")
    func isSearchEngineDDG() {
        let url = URL(string: "https://duckduckgo.com/?q=swift")!
        #expect(url.isSearchEngineResultPage)
    }

    @Test("isSearchEngineResultPage false for regular URL")
    func isSearchEngineRegular() {
        let url = URL(string: "https://example.com/search?q=test")!
        #expect(!url.isSearchEngineResultPage)
    }

    // MARK: - File URLs

    @Test("isDirectory returns true for known directory")
    func isDirectoryTrue() {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        #expect(url.isDirectory)
    }

    @Test("isDirectory returns false for a file")
    func isDirectoryFalseForFile() {
        let url = URL(fileURLWithPath: "/etc/hosts")
        #expect(!url.isDirectory)
    }

    @Test("availableFileURL returns self when no conflict")
    func availableFileURLNoConflict() {
        let url = URL(fileURLWithPath: "/tmp/nonexistent-file-\(UUID().uuidString).txt")
        #expect(url.availableFileURL() == url)
    }

    @Test("availableFileURL returns self for non-file URL")
    func availableFileURLNonFile() {
        let url = URL(string: "https://example.com/file.txt")!
        #expect(url.availableFileURL() == url)
    }
}
