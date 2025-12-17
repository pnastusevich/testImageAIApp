import Foundation
import UIKit
import Combine

protocol FileManagerServiceProtocol {
    func saveImage(_ image: UIImage, withId id: String) -> String?
    func loadImage(fromPath path: String) -> UIImage?
    func saveProfileImage(_ image: UIImage) -> String?
    func loadProfileImage(fromPath path: String?) -> UIImage?
    func getAllSavedImagePaths() -> [String]
}

class FileManagerService: FileManagerServiceProtocol {
    private let fileManager = FileManager.default
    
    private var documentsDirectory: URL {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var imagesDirectory: URL {
        let url = documentsDirectory.appendingPathComponent("Images")
        if !fileManager.fileExists(atPath: url.path) {
            try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }
    
    private var profileImagePath: URL {
        documentsDirectory.appendingPathComponent("profile_image.jpg")
    }
    
    func saveImage(_ image: UIImage, withId id: String) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        let fileURL = imagesDirectory.appendingPathComponent("\(id).jpg")
        
        do {
            try imageData.write(to: fileURL)
            return fileURL.path
        } catch {
            print("Error saving image: \(error)")
            return nil
        }
    }
    
    func loadImage(fromPath path: String) -> UIImage? {
        guard let imageData = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return UIImage(data: imageData)
    }
    
    func saveProfileImage(_ image: UIImage) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        
        do {
            try imageData.write(to: profileImagePath)
            return profileImagePath.path
        } catch {
            print("Error saving profile image: \(error)")
            return nil
        }
    }
    
    func loadProfileImage(fromPath path: String?) -> UIImage? {
        guard let path = path else {
            return nil
        }
        guard let imageData = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return UIImage(data: imageData)
    }
    
    func getAllSavedImagePaths() -> [String] {
        guard let files = try? fileManager.contentsOfDirectory(at: imagesDirectory, includingPropertiesForKeys: nil) else {
            return []
        }
        return files.map { $0.path }
    }
}

