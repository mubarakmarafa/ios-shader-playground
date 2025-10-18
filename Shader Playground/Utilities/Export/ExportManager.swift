import SwiftUI

enum ExportManager {
    static func writeFiles(for demo: Demo) throws -> [URL] {
        let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("ShaderExport_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        var urls: [URL] = []
        for item in demo.exportItems {
            let url = tmpDir.appendingPathComponent(item.fileName)
            try item.contents.data(using: .utf8)?.write(to: url)
            urls.append(url)
        }
        return urls
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}


