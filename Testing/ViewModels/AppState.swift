import SwiftUI
import Combine

class AppState: ObservableObject {
    @Published var conversionHistory: [ConversionRecord] = []
    @Published var errorMessage: String?
    @Published var showingError = false
    @Published var settings = AppSettings()
    @Published var selectedSidebarItem: SidebarItem?
    @Published var selectedConverter: ConverterType?
    
    private let historyKey = "conversionHistory"
    private let settingsKey = "appSettings"
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadHistory()
        loadSettings()
        
        // Auto-save settings when changed
        $settings
            .debounce(for: .seconds(0.5), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.saveSettings()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - History Management
    
    func addToHistory(_ record: ConversionRecord) {
        // Add to beginning of array
        conversionHistory.insert(record, at: 0)
        
        // Limit history to 100 items
        if conversionHistory.count > 100 {
            conversionHistory = Array(conversionHistory.prefix(100))
        }
        
        saveHistory()
    }
    
    func clearHistory() {
        conversionHistory.removeAll()
        saveHistory()
    }
    
    func deleteHistoryItem(_ item: ConversionRecord) {
        conversionHistory.removeAll { $0.id == item.id }
        saveHistory()
    }
    
    private func saveHistory() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(conversionHistory)
            UserDefaults.standard.set(data, forKey: historyKey)
        } catch {
            print("Failed to save history: \(error)")
        }
    }
    
    private func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey) else { return }
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            conversionHistory = try decoder.decode([ConversionRecord].self, from: data)
        } catch {
            print("Failed to load history: \(error)")
        }
    }
    
    // MARK: - Error Handling
    
    func showError(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
            self.showingError = true
        }
    }
    
    func showError(_ error: Error) {
        showError(error.localizedDescription)
    }
    
    // MARK: - Settings Management
    
    private func saveSettings() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(settings)
            UserDefaults.standard.set(data, forKey: settingsKey)
        } catch {
            print("Failed to save settings: \(error)")
        }
    }
    
    private func loadSettings() {
        guard let data = UserDefaults.standard.data(forKey: settingsKey) else { return }
        
        do {
            let decoder = JSONDecoder()
            settings = try decoder.decode(AppSettings.self, from: data)
        } catch {
            print("Failed to load settings: \(error)")
        }
    }
    
    // MARK: - Utility Methods
    
    func getOutputDirectory(for inputURL: URL) -> URL {
        switch settings.outputLocation {
        case .sameAsInput:
            return inputURL.deletingLastPathComponent()
        case .desktop:
            return FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first!
        case .documents:
            return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        case .custom:
            if let customPath = settings.customOutputPath {
                return URL(fileURLWithPath: customPath)
            }
            return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        }
    }
    
    func generateOutputFileName(inputURL: URL, converterType: ConverterType) -> String {
        let originalName = inputURL.deletingPathExtension().lastPathComponent
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let timestamp = dateFormatter.string(from: Date())
        
        switch settings.namingConvention {
        case .original:
            return "\(originalName)_converted.\(converterType.outputExtension)"
        case .timestamp:
            return "converted_\(timestamp).\(converterType.outputExtension)"
        case .originalWithTimestamp:
            return "\(originalName)_\(timestamp).\(converterType.outputExtension)"
        }
    }
}

// MARK: - App Settings Model

struct AppSettings: Codable {
    var outputLocation: OutputLocation = .sameAsInput
    var customOutputPath: String?
    var namingConvention: NamingConvention = .originalWithTimestamp
    var autoOpenOutput: Bool = true
    var preserveFolderStructure: Bool = true
    var theme: AppTheme = .system
    var quality: Double = 0.8
    var preserveMetadata: Bool = true
    var maxConcurrentConversions: Int = 2
    var showNotifications: Bool = true
    
    enum CodingKeys: String, CodingKey {
        case outputLocation, customOutputPath, namingConvention
        case autoOpenOutput, preserveFolderStructure, theme
        case quality, preserveMetadata, maxConcurrentConversions, showNotifications
    }
}

// MARK: - Enums

enum OutputLocation: String, Codable, CaseIterable {
    case sameAsInput = "Same as Input"
    case desktop = "Desktop"
    case documents = "Documents"
    case custom = "Custom"
    
    var icon: String {
        switch self {
        case .sameAsInput: return "folder"
        case .desktop: return "desktopcomputer"
        case .documents: return "doc"
        case .custom: return "folder.badge.plus"
        }
    }
}

enum NamingConvention: String, Codable, CaseIterable {
    case original = "Original Name"
    case timestamp = "Timestamp"
    case originalWithTimestamp = "Original + Timestamp"
    
    var icon: String {
        switch self {
        case .original: return "doc.text"
        case .timestamp: return "clock"
        case .originalWithTimestamp: return "doc.text.below.ecg"
        }
    }
}

enum AppTheme: String, Codable, CaseIterable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Enhanced Conversion Record

struct ConversionRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    let inputFiles: [String]
    let outputFiles: [String]
    let converterType: String
    let success: Bool
    let duration: TimeInterval
    var isFavorite: Bool = false
    
    enum CodingKeys: String, CodingKey {
        case id, date, inputFiles, outputFiles, converterType, success, duration, isFavorite
    }
    
    init(id: UUID = UUID(), date: Date, inputFiles: [String], outputFiles: [String],
         converterType: String, success: Bool, duration: TimeInterval, isFavorite: Bool = false) {
        self.id = id
        self.date = date
        self.inputFiles = inputFiles
        self.outputFiles = outputFiles
        self.converterType = converterType
        self.success = success
        self.duration = duration
        self.isFavorite = isFavorite
    }
    
    // For backward compatibility
    init(date: Date, inputFile: String, outputFile: String, converterType: String, success: Bool) {
        self.id = UUID()
        self.date = date
        self.inputFiles = [inputFile]
        self.outputFiles = [outputFile]
        self.converterType = converterType
        self.success = success
        self.duration = 0
        self.isFavorite = false
    }
}

// MARK: - App State Extension for Preview

extension AppState {
    static var preview: AppState {
        let state = AppState()
        
        // Add sample history for preview
        let sampleRecords = [
            ConversionRecord(
                date: Date().addingTimeInterval(-3600),
                inputFiles: ["photo1.jpg"],
                outputFiles: ["photo1.png"],
                converterType: "JPG to PNG",
                success: true,
                duration: 1.5
            ),
            ConversionRecord(
                date: Date().addingTimeInterval(-7200),
                inputFiles: ["document.pdf"],
                outputFiles: ["page1.png", "page2.png"],
                converterType: "PDF to Images",
                success: true,
                duration: 3.2
            ),
            ConversionRecord(
                date: Date().addingTimeInterval(-86400),
                inputFiles: ["video.mp4"],
                outputFiles: ["animation.gif"],
                converterType: "Video to GIF",
                success: true,
                duration: 15.7
            )
        ]
        
        state.conversionHistory = sampleRecords
        return state
    }
}
