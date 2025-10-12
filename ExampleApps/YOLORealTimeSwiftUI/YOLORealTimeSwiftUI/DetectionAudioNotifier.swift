import AVFoundation
import Foundation
import YOLO

/// Handles speaking feedback when specific YOLO detections are observed.
@MainActor
final class DetectionAudioNotifier: ObservableObject {
  private let targetLabels: Set<String>
  private let confidenceThreshold: Float
  private let minimumInterval: TimeInterval
  private let synthesizer = AVSpeechSynthesizer()
  private var lastNotificationDate: Date = .distantPast

  init(targetLabels: [String], confidenceThreshold: Float = 0.5, minimumInterval: TimeInterval = 3.0) {
    self.targetLabels = Set(targetLabels.map { $0.lowercased() })
    self.confidenceThreshold = confidenceThreshold
    self.minimumInterval = minimumInterval
  }

  func process(result: YOLOResult) {
    guard shouldNotify(),
      let detection = result.boxes.first(where: { targetLabels.contains($0.cls.lowercased()) && $0.conf >= confidenceThreshold })
    else {
      return
    }

    lastNotificationDate = Date()
    speakDetection(for: detection.cls)
  }

  private func shouldNotify() -> Bool {
    Date().timeIntervalSince(lastNotificationDate) >= minimumInterval
  }

  private func speakDetection(for label: String) {
    let message = "\(label)が検出されました"
    let utterance = AVSpeechUtterance(string: message)
    utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
    synthesizer.speak(utterance)
  }
}
