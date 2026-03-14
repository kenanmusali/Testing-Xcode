import SwiftUI

struct SettingsView: View {
    @AppStorage("outputLocation") private var outputLocation = "sameAsInput"
    @AppStorage("autoOpenOutput") private var autoOpenOutput = true
    @AppStorage("theme") private var theme = "system"
    
    var body: some View {
        Form {
            Section("General") {
                Picker("Output Location", selection: $outputLocation) {
                    Text("Same as Input").tag("sameAsInput")
                    Text("Desktop").tag("desktop")
                    Text("Documents").tag("documents")
                    Text("Custom").tag("custom")
                }
                
                Toggle("Auto-open output files", isOn: $autoOpenOutput)
                
                Picker("Theme", selection: $theme) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }
            }
        }
        .padding()
        .frame(width: 400, height: 300)
    }
}
