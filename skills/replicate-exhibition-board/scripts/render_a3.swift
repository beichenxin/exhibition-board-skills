import AppKit
import ImageIO
import UniformTypeIdentifiers
import WebKit

@MainActor
final class BoardSnapshot: NSObject, WKNavigationDelegate {
    private let web: WKWebView
    private let output: URL
    private let canvas = CGRect(x: 0, y: 0, width: 1000, height: 1414)

    init(input: URL, output: URL) {
        self.output = output
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        self.web = WKWebView(frame: canvas, configuration: configuration)
        super.init()
        web.navigationDelegate = self
        web.loadFileURL(input, allowingReadAccessTo: input.deletingLastPathComponent())
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor in
            do {
                try await writeSnapshot()
                exit(EXIT_SUCCESS)
            } catch {
                fail(error)
            }
        }
    }

    private func writeSnapshot() async throws {
        let loaded = try await web.callAsyncJavaScript(
            """
            await document.fonts.ready;
            const images = [...document.images];
            for (const image of images) image.loading = 'eager';
            const results = await Promise.allSettled(images.map(image => image.decode()));
            const failed = results.findIndex(result => result.status === 'rejected');
            if (failed !== -1) {
                const source = images[failed].getAttribute('src') || '(no src)';
                return source.slice(0, 160);
            }
            return images.length;
            """,
            arguments: [:], in: nil, contentWorld: .page
        )
        if let failedSource = loaded as? String {
            throw SnapshotError.missingImage(failedSource)
        }
        let configuration = WKSnapshotConfiguration()
        configuration.rect = canvas
        configuration.snapshotWidth = NSNumber(value: 3508)
        configuration.afterScreenUpdates = true
        let snapshot = try await web.takeSnapshot(configuration: configuration)
        guard let tiff = snapshot.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let image = bitmap.cgImage else {
            throw SnapshotError.bitmap
        }
        try savePrintPNG(image)
        print("Saved \(output.lastPathComponent) at 3508 × 4961 px, 300 DPI. Images loaded: \(loaded as? Int ?? 0).")
    }

    private func savePrintPNG(_ image: CGImage) throws {
        let width = 3508
        let height = 4961
        // WebKit measures snapshot width in points. Retina displays can return
        // twice as many pixels in each direction. Normalize only at export.
        let scale = image.width / width
        guard scale >= 1, image.width == width * scale,
              abs(image.height - height * scale) <= 4 * scale else {
            throw SnapshotError.dimensions(image.width, image.height)
        }
        guard let srgb = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(
                data: nil, width: width, height: height, bitsPerComponent: 8,
                bytesPerRow: 0, space: srgb, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              ) else {
            throw SnapshotError.bitmap
        }
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        context.setFillColor(CGColor(gray: 1, alpha: 1))
        context.fill(bounds)
        context.interpolationQuality = .high
        context.draw(image, in: bounds)

        let png = NSMutableData()
        guard let normalized = context.makeImage(),
              let writer = CGImageDestinationCreateWithData(png, UTType.png.identifier as CFString, 1, nil) else {
            throw SnapshotError.bitmap
        }
        let settings = [kCGImagePropertyDPIWidth: 300, kCGImagePropertyDPIHeight: 300] as CFDictionary
        CGImageDestinationAddImage(writer, normalized, settings)
        guard CGImageDestinationFinalize(writer) else { throw SnapshotError.bitmap }
        try (png as Data).write(to: output, options: .atomic)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        fail(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        fail(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        fail(NSError(
            domain: "WebKit", code: 1,
            userInfo: [NSLocalizedDescriptionKey: "The WebKit content process stopped unexpectedly."]
        ))
    }

    private func fail(_ error: Error) -> Never {
        FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
        exit(EXIT_FAILURE)
    }
}

private enum SnapshotError: LocalizedError {
    case bitmap
    case missingImage(String)
    case dimensions(Int, Int)

    var errorDescription: String? {
        switch self {
        case .bitmap:
            return "Could not encode the board as a PNG."
        case let .missingImage(source):
            return "Could not load image: \(source)"
        case let .dimensions(width, height):
            return "Unexpected snapshot dimensions: \(width) × \(height) px"
        }
    }
}

@main
struct Program {
    @MainActor static func main() {
        let arguments = CommandLine.arguments
        guard arguments.count == 3 else { exit(2) }
        let renderer = BoardSnapshot(
            input: URL(fileURLWithPath: arguments[1]),
            output: URL(fileURLWithPath: arguments[2])
        )
        DispatchQueue.main.asyncAfter(deadline: .now() + 45) {
            FileHandle.standardError.write(Data("Timed out after 45 seconds while rendering the board.\n".utf8))
            exit(EXIT_FAILURE)
        }
        withExtendedLifetime(renderer) { RunLoop.main.run() }
    }
}
