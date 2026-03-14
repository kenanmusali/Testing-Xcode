import SwiftUI
import UniformTypeIdentifiers

enum SidebarItem: String, CaseIterable, Identifiable {
    case imageConverters = "Image Converters"
    case documentConverters = "Document Converters"
    case mediaConverters = "Media Converters"
    case archiveConverters = "Archive Converters"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .imageConverters: return "photo"
        case .documentConverters: return "doc.text"
        case .mediaConverters: return "play.rectangle"
        case .archiveConverters: return "archivebox"
        }
    }
    
    var converters: [ConverterType] {
        switch self {
        case .imageConverters:
            return [.imageToPDF, .pngToJPG, .jpgToPNG, .imageToGIF, .heicToJPG]
        case .documentConverters:
            return [.pdfToImages, .pdfToText, .textToPDF, .imagesToPDF]
        case .mediaConverters:
            return [.videoToGIF, .audioToMP3]
        case .archiveConverters:
            return [.zipFiles, .unzipFiles]
        }
    }
}

enum ConverterType: String, CaseIterable, Identifiable {
    case imageToPDF = "Image to PDF"
    case pngToJPG = "PNG to JPG"
    case jpgToPNG = "JPG to PNG"
    case imageToGIF = "Image to GIF"
    case heicToJPG = "HEIC to JPG"
    case pdfToImages = "PDF to Images"
    case pdfToText = "PDF to Text"
    case textToPDF = "Text to PDF"
    case imagesToPDF = "Images to PDF"
    case videoToGIF = "Video to GIF"
    case audioToMP3 = "Audio to MP3"
    case zipFiles = "ZIP Files"
    case unzipFiles = "Unzip Files"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .imageToPDF: return "doc.richtext"
        case .pngToJPG, .jpgToPNG, .imageToGIF, .heicToJPG: return "photo"
        case .pdfToImages: return "photo.on.rectangle"
        case .pdfToText: return "doc.text.magnifyingglass"
        case .textToPDF: return "doc.text"
        case .imagesToPDF: return "photo.stack"
        case .videoToGIF: return "video"
        case .audioToMP3: return "music.note"
        case .zipFiles, .unzipFiles: return "archivebox"
        }
    }
    
    var inputTypes: [UTType] {
        switch self {
        case .imageToPDF, .pngToJPG, .jpgToPNG, .imageToGIF, .heicToJPG:
            return [.image]
        case .pdfToImages, .pdfToText:
            return [.pdf]
        case .textToPDF:
            return [.plainText]
        case .imagesToPDF:
            return [.image]
        case .videoToGIF:
            return [.movie]
        case .audioToMP3:
            return [.audio]
        case .zipFiles:
            return [.folder]
        case .unzipFiles:
            return [UTType(filenameExtension: "zip")!]
        }
    }
    
    var outputExtension: String {
        switch self {
        case .imageToPDF, .imagesToPDF, .textToPDF:
            return "pdf"
        case .pngToJPG:
            return "jpg"
        case .jpgToPNG:
            return "png"
        case .imageToGIF:
            return "gif"
        case .heicToJPG:
            return "jpg"
        case .pdfToImages:
            return "png"
        case .pdfToText:
            return "txt"
        case .videoToGIF:
            return "gif"
        case .audioToMP3:
            return "mp3"
        case .zipFiles:
            return "zip"
        case .unzipFiles:
            return "folder"
        }
    }
    
    var description: String {
        switch self {
        case .imageToPDF:
            return "Convert images to PDF document"
        case .pngToJPG:
            return "Convert PNG images to JPG format"
        case .jpgToPNG:
            return "Convert JPG images to PNG format"
        case .imageToGIF:
            return "Convert images to GIF format"
        case .heicToJPG:
            return "Convert HEIC images to JPG format"
        case .pdfToImages:
            return "Extract images from PDF files"
        case .pdfToText:
            return "Extract text from PDF files"
        case .textToPDF:
            return "Convert text files to PDF"
        case .imagesToPDF:
            return "Combine multiple images into one PDF"
        case .videoToGIF:
            return "Convert videos to animated GIFs"
        case .audioToMP3:
            return "Convert audio files to MP3"
        case .zipFiles:
            return "Compress files into ZIP archive"
        case .unzipFiles:
            return "Extract files from ZIP archive"
        }
    }
    
    var supportsQuality: Bool {
        switch self {
        case .pngToJPG, .heicToJPG, .videoToGIF:
            return true
        default:
            return false
        }
    }
    
    var supportsMetadata: Bool {
        switch self {
        case .pngToJPG, .jpgToPNG, .heicToJPG:
            return true
        default:
            return false
        }
    }
}

// REMOVED: ConversionRecord struct from here - it's now only in AppState.swift
