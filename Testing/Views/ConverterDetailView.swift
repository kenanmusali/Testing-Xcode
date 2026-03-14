import SwiftUI
import UniformTypeIdentifiers

struct ConverterDetailView: View {
    let converter: ConverterType
    @EnvironmentObject private var appState: AppState
    @State private var showingFilePicker = false
    @State private var isProcessing = false
    @State private var selectedFiles: [URL] = []
    
    var body: some View {
        VStack {
            if selectedFiles.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: converter.icon)
                        .font(.system(size: 80))
                        .foregroundStyle(.tint)
                    
                    Text(converter.rawValue)
                        .font(.largeTitle)
                        .bold()
                    
                    Text(converter.description)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button(action: { showingFilePicker = true }) {
                        Label("Select Files", systemImage: "plus")
                            .frame(maxWidth: 200)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            } else {
                // Conversion Interface
                ConverterInterfaceView(
                    converter: converter,
                    selectedFiles: $selectedFiles,
                    isProcessing: $isProcessing
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle(converter.rawValue)
        .toolbar {
            if !selectedFiles.isEmpty {
                ToolbarItem {
                    Button(action: { showingFilePicker = true }) {
                        Label("Add Files", systemImage: "plus")
                    }
                    .disabled(isProcessing)
                }
                
                ToolbarItem {
                    Button(action: { selectedFiles.removeAll() }) {
                        Label("Clear", systemImage: "trash")
                    }
                    .disabled(isProcessing)
                }
            }
            
            ToolbarItem {
                Button(action: showHistory) {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: converter.inputTypes,
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                selectedFiles.append(contentsOf: urls)
            case .failure(let error):
                appState.showError(error.localizedDescription)
            }
        }
    }
    
    private func showHistory() {
        // Show history view
    }
}
