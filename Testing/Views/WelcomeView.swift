import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject private var appState: AppState
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "arrow.left.arrow.right.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(.tint)
            
            Text("Universal Converter")
                .font(.largeTitle)
                .bold()
            
            Text("Select a converter from the sidebar to begin")
                .font(.title3)
                .foregroundStyle(.secondary)
            
            if !appState.conversionHistory.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recent Conversions")
                        .font(.headline)
                    
                    // Fixed: Use Array() to convert the SubSequence to Array
                    ForEach(Array(appState.conversionHistory.prefix(3))) { record in
                        HStack {
                            Image(systemName: "clock")
                            // Fixed: Access the first element of the arrays
                            Text("\((record.inputFiles.first ?? "Unknown")) → \((record.outputFiles.first ?? "Unknown"))")
                                .font(.subheadline)
                                .lineLimit(1)
                            Spacer()
                            Text(record.date, style: .relative)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                    }
                }
                .frame(maxWidth: 400)
                .padding()
            }
            
            // Add a tip section
            if appState.conversionHistory.isEmpty {
                VStack(spacing: 15) {
                    TipRow(icon: "photo", title: "Image Converters", description: "Convert between JPG, PNG, GIF, HEIC and PDF")
                    TipRow(icon: "doc.text", title: "Document Converters", description: "Extract text and images from PDFs")
                    TipRow(icon: "play.rectangle", title: "Media Converters", description: "Create GIFs from videos, extract audio")
                    TipRow(icon: "archivebox", title: "Archive Converters", description: "Zip and unzip files easily")
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(15)
                .padding(.horizontal)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// Helper view for tips
struct TipRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
}

// Preview
struct WelcomeView_Previews: PreviewProvider {
    static var previews: some View {
        WelcomeView()
            .environmentObject(AppState.preview)
            .frame(width: 600, height: 500)
    }
}
