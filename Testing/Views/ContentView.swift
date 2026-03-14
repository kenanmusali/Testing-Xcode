import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedSidebarItem: SidebarItem?
    @State private var selectedConverter: ConverterType?
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            // Sidebar
            SidebarView(selectedItem: $selectedSidebarItem)
                .glassBackground()
        } content: {
            // Converters List
            if let selectedItem = selectedSidebarItem {
                ConverterListView(category: selectedItem, selectedConverter: $selectedConverter)
                    .glassBackground()
            }
        } detail: {
            // Converter Detail
            if let converter = selectedConverter {
                ConverterDetailView(converter: converter)
                    .glassBackground()
            } else {
                WelcomeView()
                    .glassBackground()
            }
        }
    }
}
