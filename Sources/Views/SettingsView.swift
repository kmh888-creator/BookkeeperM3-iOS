import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: Store
    @State private var showImport = false
    @State private var showShare = false
    @State private var shareURL: URL?

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0"
    }

    var body: some View {
        List {
            Section("数据归档") {
                Button {
                    export()
                } label: {
                    Label("导出归档", systemImage: "square.and.arrow.up")
                }
                Button {
                    showImport = true
                } label: {
                    Label("导入归档", systemImage: "square.and.arrow.down")
                }
                Text("导出归档可发给另一台设备，在同软件里导入读取")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("关于") {
                HStack {
                    Text("版本")
                    Spacer()
                    Text(version)
                        .foregroundColor(.secondary)
                }
                Link(destination: URL(string: "https://github.com/kmh888-creator/BookkeeperM3-iOS")!) {
                    HStack {
                        Text("GitHub 仓库")
                        Spacer()
                        Text("kmh888-creator/BookkeeperM3-iOS")
                            .foregroundColor(.m3Primary)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("设置")
        .fileImporter(isPresented: $showImport, allowedContentTypes: [.json, .data], allowsMultipleSelection: false) { result in
            handleImport(result)
        }
        .sheet(isPresented: $showShare) {
            if let shareURL {
                ShareSheet(url: shareURL)
            }
        }
    }

    private func export() {
        guard let data = store.exportArchiveData() else { return }
        let stamp = AppDate.stampString()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: ":", with: "")
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("bookkeeper-\(stamp).json")
        try? data.write(to: url)
        shareURL = url
        showShare = true
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            _ = url.startAccessingSecurityScopedResource()
            defer { url.stopAccessingSecurityScopedResource() }
            if let data = try? Data(contentsOf: url) {
                try? store.importArchive(data: data)
            }
        case .failure:
            break
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
