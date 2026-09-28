import AVKit
import Foundation

class VideoDownloader: NSObject, URLSessionDownloadDelegate {
    static let shared = VideoDownloader()
    private override init() {}
    
    private var task: URLSessionDownloadTask?
    private var resumeData: Data?
    private var isDownloading = false  // 🔒 download state flag
    
    func download() {
        guard !isDownloading else {
            print("⚠️ Download already in progress — skipping new request.")
            return
        }

        isDownloading = true
        
        guard let videoUrlString = AppUserDefaults.value(forKey: .masterVideoURL).stringValue.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: videoUrlString) else {
            print("❌ Invalid video URL.")
            isDownloading = false
            return
        }
        
        if let videoURL = URL(string: videoUrlString) {
            VideoCache.shared.preloadVideo(from: videoURL)
        }
        
        let fileManager = FileManager.default
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationUrl = documentDirectory.appendingPathComponent("video.mp4")
        
        let savedVideoUrlString = AppUserDefaults.value(forKey: .savedmasterVideoURL).stringValue
        if fileManager.fileExists(atPath: destinationUrl.path), savedVideoUrlString == videoUrlString {
            print("✅ Video already downloaded and up to date.")
            isDownloading = false
            return
        }
        
        if fileManager.fileExists(atPath: destinationUrl.path) {
            try? fileManager.removeItem(at: destinationUrl)
        }
        
        let config = URLSessionConfiguration.background(withIdentifier: "com.app.videoDownload")
        let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        
        print("⬇️ Starting download...")
        task = session.downloadTask(with: url)
        task?.resume()
    }
    
    func pause() {
        guard isDownloading else { return }
        task?.cancel(byProducingResumeData: { data in
            self.resumeData = data
            self.isDownloading = false
        })
    }
    
    func resume() {
        guard let resumeData = resumeData, !isDownloading else { return }
        let config = URLSessionConfiguration.background(withIdentifier: "com.app.videoDownload")
        let session = URLSession(configuration: config, delegate: self, delegateQueue: nil)
        task = session.downloadTask(withResumeData: resumeData)
        task?.resume()
        self.resumeData = nil
        self.isDownloading = true
    }
    
    func deleteDownloadedFile() {
        let fileManager = FileManager.default
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationUrl = documentDirectory.appendingPathComponent("video.mp4")
        
        if fileManager.fileExists(atPath: destinationUrl.path) {
            do {
                try fileManager.removeItem(at: destinationUrl)
                AppUserDefaults.save(value: "", forKey: .LocalmasterVideoURL)
                AppUserDefaults.save(value: "", forKey: .savedmasterVideoURL)
                print("🗑️ Video deleted successfully.")
            } catch {
                print("❌ Failed to delete video: \(error.localizedDescription)")
            }
        } else {
            print("⚠️ No video file found to delete.")
        }
    }
    
    // MARK: - Delegate
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        let fileManager = FileManager.default
        let documentDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationUrl = documentDirectory.appendingPathComponent("video.mp4")
        
        do {
            try? fileManager.removeItem(at: destinationUrl)
            try fileManager.moveItem(at: location, to: destinationUrl)
            AppUserDefaults.save(value: destinationUrl.absoluteString, forKey: .LocalmasterVideoURL)
            AppUserDefaults.save(value: AppUserDefaults.value(forKey: .masterVideoURL).stringValue, forKey: .savedmasterVideoURL)
            print("✅ Download complete: \(destinationUrl.path)")
        } catch {
            print("❌ Failed to move video: \(error.localizedDescription)")
        }
        
        isDownloading = false
    }
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if let error = error {
            print("❌ Download failed: \(error.localizedDescription)")
        }
        isDownloading = false
    }
}



// MARK: - VideoCache.swift
final class VideoCache {
    static let shared = VideoCache()
    private init() {}

    private var preloadedPlayer: AVPlayer?

    func preloadVideo(from url: URL) {
        let asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        preloadedPlayer = AVPlayer(playerItem: item)

        // Start buffering silently
        preloadedPlayer?.pause()
        _ = preloadedPlayer?.currentItem?.asset // trigger loading
    }

    func getPreloadedPlayer() -> AVPlayer? {
        return preloadedPlayer
    }

    func clear() {
        preloadedPlayer = nil
    }
}
