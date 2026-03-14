import SwiftUI

struct ConverterListView: View {
    let category: SidebarItem
    @Binding var selectedConverter: ConverterType?
    
    var body: some View {
        List(category.converters) { converter in
            Button(action: { selectedConverter = converter }) {
                Label(converter.rawValue, systemImage: converter.icon)
            }
            .buttonStyle(.plain)
        }
        .navigationTitle(category.rawValue)
    }
}
