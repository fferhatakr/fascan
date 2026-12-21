import SwiftUI
import SwiftData
import AVFoundation

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @Query private var receipts: [Receipt]
    @State private var showDeleteConfirmation = false

    // TODO: 4. günde GitHub Pages'teki gizlilik sayfasının adresiyle değiştir
    private let privacyPolicyURL = URL(string: "https://github.com/fferhatakr/fascan")!

    private var cameraStatus: String {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return "Açık"
        case .denied: return "Kapalı"
        case .restricted: return "Kısıtlı"
        case .notDetermined: return "Sorulmadı"
        @unknown default: return "Bilinmiyor"
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Veri") {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Tüm fişleri sil", systemImage: "trash")
                    }
                    .disabled(receipts.isEmpty)
                }

                Section {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        row("Kamera izni", value: cameraStatus)
                    }.tint(.primary)

                    Link(destination: privacyPolicyURL) {
                        row("Gizlilik politikası")
                    }
                } header: {
                    Text("Gizlilik")
                } footer: {
                    Text("Fişlerin yalnızca bu iPhone'da işlenir, geliştiriciye hiçbir veri gelmez")
                }

                Section {
                    LabeledContent {
                        Text(appVersion)
                    } label: {
                        Label("Sürüm", systemImage: "info.circle")
                    }
                } header: {
                    Text("Hakkında")
                } footer: {
                    Text("Geliştiren: Ferhat Akar")
                }
            }
            .navigationTitle("Ayarlar")
            .confirmationDialog("Tüm fişler silinsin mi?",
                                isPresented: $showDeleteConfirmation,
                                titleVisibility: .visible) {
                Button("Sil", role: .destructive) { deleteAllReceipts() }
                Button("Vazgeç", role: .cancel) { }
            } message: {
                Text("\(receipts.count) fiş kalıcı olarak silinecek. Bu işlem geri alınamaz.")
            }
        }
    }

    /// Dokunulabilen satırlar için ortak görünüm: ikon, başlık, sağda değer ve ok.
    private func row(_ title: String, value: String? = nil) -> some View {
        HStack {
            Text(title)
            Spacer()
            if let value {
                Text(value).foregroundStyle(.secondary)
            }
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
    }

    private func deleteAllReceipts() {
        for receipt in receipts {
            modelContext.delete(receipt)
        }
        try? modelContext.save()
    }
}

#Preview {
    SettingsView()
        .modelContainer(PreviewData.makeContainer())
}
