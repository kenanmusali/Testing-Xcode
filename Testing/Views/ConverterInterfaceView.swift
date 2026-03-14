import SwiftUI

struct ConverterInterfaceView: View {
    let converter: ConverterType
    @Binding var selectedFiles: [URL]
    @Binding var isProcessing: Bool
    @EnvironmentObject private var appState: AppState
    
    @State private var quality: Double = 0.8
    @State private var preserveMetadata = true
    @State private var progress: Double = 0
    
    var body: some View {
        VStack(spacing: 20) {
            // Selected Files List
            List {
                Section("Selected Files (\(selectedFiles.count))") {
                    ForEach(selectedFiles, id: \.self) { file in
                        HStack {
                            Image(systemName: "doc.fill")
                            Text(file.lastPathComponent)
                            Spacer()
                            Button(action: { removeFile(file) }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .onDelete { indexSet in
                        selectedFiles.remove(atOffsets: indexSet)
                    }
                }
            }
            .frame(height: 200)
            
            // Options
            VStack(spacing: 15) {
                if converter.supportsQuality {
                    VStack(alignment: .leading) {
                        Text("Quality: \(Int(quality * 100))%")
                        Slider(value: $quality, in: 0.1...1.0)
                    }
                }
                
                if converter.supportsMetadata {
                    Toggle("Preserve Metadata", isOn: $preserveMetadata)
                }
                
                if isProcessing {
                    ProgressView("Converting...", value: progress, total: 1.0)
                        .progressViewStyle(.linear)
                }
            }
            .padding()
            .background(.ultraThinMaterial)
            .cornerRadius(15)
            
            // Convert Button
            Button(action: startConversion) {
                Label("Convert", systemImage: "arrow.triangle.2.circlepath")
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(isProcessing)
        }
        .padding()
    }
    
    private func removeFile(_ file: URL) {
        selectedFiles.removeAll { $0 == file }
    }
    
    private func startConversion() {
        isProcessing = true
        progress = 0
        
        Task {
            // Simulate conversion progress
            for i in 1...10 {
                try? await Task.sleep(nanoseconds: 300_000_000)
                await MainActor.run {
                    progress = Double(i) / 10.0
                }
            }
            
            await MainActor.run {
                isProcessing = false
                appState.addToHistory(ConversionRecord(
                    date: Date(),
                    inputFile: selectedFiles.first?.lastPathComponent ?? "",
                    outputFile: "converted.\(converter.outputExtension)",
                    converterType: converter.rawValue,
                    success: true
                ))
                selectedFiles.removeAll()
            }
        }
    }
}
