import Foundation

#if canImport(AppKit)
import AppKit
#endif

// MARK: - Host & Domain

public extension URL {
    /// Host with the `www.` prefix removed.
    ///
    ///     URL(string: "https://www.example.com")!.minimizedHost // "example.com"
    var minimizedHost: String? {
        guard let host = host else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    /// Top-level registrable domain (last two components).
    ///
    ///     URL(string: "https://blog.app.example.com")!.mainHost // "example.com"
    var mainHost: String? {
        guard let minimizedHost else { return nil }
        let parts = minimizedHost.split(separator: ".")
        guard parts.count > 2 else { return minimizedHost }
        return parts.suffix(2).joined(separator: ".")
    }

    /// URL string without scheme and `www.` prefix.
    ///
    ///     URL(string: "https://www.example.com/path")!.urlStringWithoutScheme // "example.com/path"
    var urlStringWithoutScheme: String {
        guard let scheme else { return absoluteString }
        let stripped = absoluteString.replacingOccurrences(of: "\(scheme)://", with: "")
        return stripped.hasPrefix("www.") ? String(stripped.dropFirst(4)) : stripped
    }

    /// Scheme + host as a string, without path or query.
    ///
    ///     URL(string: "https://example.com/path?q=1")!.schemeAndHost // "https://example.com"
    var schemeAndHost: String? {
        guard let components = URLComponents(url: self, resolvingAgainstBaseURL: false),
              let rangeOfScheme = components.rangeOfScheme,
              let rangeOfHost = components.rangeOfHost else { return nil }
        return String(absoluteString[rangeOfScheme.lowerBound..<rangeOfHost.upperBound])
    }

    /// URL containing only the scheme, host, and port.
    ///
    ///     URL(string: "https://example.com/path")!.domain // "https://example.com/"
    var domain: URL? {
        guard let host, let scheme else { return nil }
        let base = port.map { "\(scheme)://\(host):\($0)/" } ?? "\(scheme)://\(host)/"
        return URL(string: base)
    }

    /// Whether this URL is just a domain with no meaningful path.
    var isDomain: Bool {
        pathComponents.count <= 1
    }
}

// MARK: - Normalization & Cleanup

public extension URL {
    /// Ensures the URL has a scheme, defaulting to `http://` if missing.
    var urlWithScheme: URL {
        if scheme != nil && scheme != "localhost" { return self }
        return URL(string: "http://\(absoluteString)") ?? self
    }

    /// URL string with trailing `/` and `?` removed, scheme and `www.` stripped.
    ///
    ///     URL(string: "https://www.example.com/")!.cleanDisplayString // "example.com"
    var cleanDisplayString: String {
        var str = urlStringWithoutScheme
        if let last = str.last, ["/", "?"].contains(String(last)) {
            str = String(str.dropLast())
        }
        return str
    }

    /// Removes the path if it is just a root `/`.
    ///
    ///     URL(string: "https://example.com/")!.rootPathRemoved // "https://example.com"
    var rootPathRemoved: URL {
        guard var c = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return self }
        if c.path == "/" { c.path = "" }
        return c.url ?? self
    }

    /// Ensures the path is at least `/`.
    var withRootPath: URL {
        guard var c = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return self }
        if c.path.isEmpty { c.path = "/" }
        return c.url ?? self
    }

    /// Removes the fragment component.
    var fragmentRemoved: URL? {
        guard var c = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return nil }
        c.fragment = nil
        return c.url
    }

    /// Replaces the URL scheme.
    func replacingScheme(with newScheme: String) -> URL {
        guard var c = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return self }
        c.scheme = newScheme
        return c.url ?? self
    }

    /// URL with query and fragment removed, path truncated to its first component.
    ///
    ///     URL(string: "https://example.com/blog/post?id=1")!.domainPath0
    ///     // "https://example.com/blog"
    var domainPath0: URL? {
        guard var c = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return nil }
        c.query = nil
        c.fragment = nil
        let parts = c.path.split(separator: "/")
        c.path = parts.isEmpty ? "/" : "/\(parts[0])"
        return c.url
    }

    /// Shortened display string, truncating the middle if longer than `maxLength`.
    ///
    ///     URL(string: "https://example.com/very/long/path")!.shortString(maxLength: 20)
    ///     // "example.c..long/path"
    func shortString(maxLength: Int = 20) -> String {
        let candidate = urlStringWithoutScheme
        if candidate.count <= maxLength { return candidate }
        let chunk = (maxLength / 2) - 1
        return candidate.prefix(chunk) + ".." + candidate.suffix(chunk)
    }
}

// MARK: - Checks

public extension URL {
    /// Whether two URLs share the same origin (scheme, host, port).
    func isSameOrigin(as other: URL) -> Bool {
        scheme == other.scheme && host == other.host && port == other.port
    }

    /// Whether the URL points to a common image file format.
    var isImageURL: Bool {
        ["png", "jpg", "jpeg", "gif", "webp", "svg", "avif"].contains(pathExtension.lowercased())
    }

    /// Whether this is a search engine results page (Google, Bing, DuckDuckGo, Ecosia).
    var isSearchEngineResultPage: Bool {
        guard let c = URLComponents(url: self, resolvingAgainstBaseURL: false),
              let host = c.host, let query = c.query else { return false }
        if host.contains("google") && c.path == "/search" { return true }
        if host.contains("bing") && c.path == "/search" { return true }
        if host.contains("ecosia") && c.path == "/search" { return true }
        if host.contains("duckduckgo") && c.path == "/" && query.hasPrefix("q=") { return true }
        return false
    }

    /// Whether this URL points to a directory on the filesystem.
    var isDirectory: Bool {
        (try? resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
    }
}

// MARK: - File URLs

public extension URL {
    /// Returns a unique file URL by appending `-2`, `-3`, etc. if a file already exists.
    ///
    ///     let url = URL(fileURLWithPath: "/tmp/file.txt")
    ///     url.availableFileURL() // "/tmp/file-2.txt" if file.txt exists
    func availableFileURL(fileManager: FileManager = .default) -> URL {
        guard isFileURL else { return self }
        var url = self
        let directory = url.deletingLastPathComponent()
        let splits = url.lastPathComponent.split(separator: ".")
        let name = splits[0]
        let ext = splits.dropFirst().joined(separator: ".")
        var count = 2
        while fileManager.fileExists(atPath: url.path) {
            url = directory.appendingPathComponent("\(name)-\(count)").appendingPathExtension(ext)
            count += 1
        }
        return url
    }

    #if canImport(AppKit)
    /// Reveal this URL in Finder.
    func showInFinder() {
        if isDirectory {
            NSWorkspace.shared.selectFile(nil, inFileViewerRootedAtPath: path)
        } else {
            NSWorkspace.shared.activateFileViewerSelecting([self])
        }
    }

    /// Open this URL with a specific application by bundle identifier.
    func openWithApplication(bundleIdentifier: String) {
        guard let appUrl = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) else { return }
        let config = NSWorkspace.OpenConfiguration()
        config.promptsUserIfNeeded = true
        config.activates = true
        NSWorkspace.shared.open([self], withApplicationAt: appUrl, configuration: config)
    }
    #endif
}
