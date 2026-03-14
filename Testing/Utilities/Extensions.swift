import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    static var heic: UTType {
        UTType(filenameExtension: "heic") ?? .image
    }
    
    static var gif: UTType {
        UTType(filenameExtension: "gif") ?? .image
    }
    
    static var webp: UTType {
        UTType(filenameExtension: "webp") ?? .image
    }
}
