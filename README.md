<p align="center">
<h1 align="center">URLExtensions</h1>
</p>

#### Supported Platforms
<img src="https://stefkors.com/api/platform/index.svg?os=macos,ios" />

A collection of useful `URL` extensions for Swift. Host extraction, normalization, display formatting, origin checks, search engine detection, file utilities, and macOS Finder integration.

## Install

Add this URL to your Swift Package dependencies:

```
https://github.com/StefKors/URLExtensions
```

## Usage

```swift
import URLExtensions

let url = URL(string: "https://www.blog.example.com/path?q=1#section")!

// Host & Domain
url.minimizedHost          // "blog.example.com"
url.mainHost               // "example.com"
url.schemeAndHost           // "https://www.blog.example.com"
url.domain                  // "https://www.blog.example.com/"
url.isDomain                // false

// Display strings
url.urlStringWithoutScheme  // "blog.example.com/path?q=1#section"
url.cleanDisplayString      // "blog.example.com/path?q=1#section"
url.shortString(maxLength: 25) // "blog.exampl..?q=1#section"

// Normalization
url.rootPathRemoved         // strips trailing / on bare domains
url.fragmentRemoved         // removes #section
url.domainPath0             // "https://www.blog.example.com/path"
url.replacingScheme(with: "http")
url.urlWithScheme           // ensures http:// if no scheme

// Checks
url.isSameOrigin(as: otherURL)
url.isImageURL              // true for .jpg, .png, .webp, .svg, etc.
url.isSearchEngineResultPage // detects Google, Bing, DuckDuckGo, Ecosia

// File URLs
url.isDirectory
url.availableFileURL()      // appends -2, -3, etc. if file exists

// macOS only
url.showInFinder()
url.openWithApplication(bundleIdentifier: "com.apple.TextEdit")
```

## API

### Host & Domain
| Property | Returns |
|----------|---------|
| `minimizedHost` | Host without `www.` prefix |
| `mainHost` | Top-level registrable domain (last 2 components) |
| `urlStringWithoutScheme` | Full URL string without scheme or `www.` |
| `schemeAndHost` | Scheme + host only |
| `domain` | URL with only scheme, host, and port |
| `isDomain` | Whether URL has no meaningful path |

### Normalization
| Property / Method | Description |
|-------------------|-------------|
| `urlWithScheme` | Ensures URL has a scheme (defaults to `http://`) |
| `cleanDisplayString` | Stripped of scheme, `www.`, trailing `/` and `?` |
| `rootPathRemoved` | Removes path if it's just `/` |
| `withRootPath` | Ensures path is at least `/` |
| `fragmentRemoved` | URL without fragment |
| `replacingScheme(with:)` | Swaps the URL scheme |
| `domainPath0` | URL truncated to first path component, no query/fragment |
| `shortString(maxLength:)` | Middle-truncated display string |

### Checks
| Property / Method | Description |
|-------------------|-------------|
| `isSameOrigin(as:)` | Matches scheme, host, and port |
| `isImageURL` | Detects png, jpg, gif, webp, svg, avif |
| `isSearchEngineResultPage` | Detects Google, Bing, DuckDuckGo, Ecosia |
| `isDirectory` | Whether file URL points to a directory |

### File URLs
| Method | Description |
|--------|-------------|
| `availableFileURL()` | Unique file URL (appends `-2`, `-3`, etc.) |
| `showInFinder()` | Reveal in Finder (macOS only) |
| `openWithApplication(bundleIdentifier:)` | Open with specific app (macOS only) |

## License

MIT
