import Foundation
import AVFoundation

@MainActor
class AudioManager: ObservableObject {
    static let shared = AudioManager()
    
    private var backgroundAudioPlayer: AVAudioPlayer?
    private var previewAudioPlayer: AVAudioPlayer?
    private var currentSound: BackgroundSound = .none_
    private var fadeTimer: Timer?
    
    private init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { }
    }
    
    // Play a short preview of the sound (3 seconds)
    func previewSound(_ sound: BackgroundSound) {
        // Stop any existing preview
        stopPreview()
        
        guard sound != .none_ else { return }
        
        if let audioData = generateAudioData(for: sound) {
            do {
                previewAudioPlayer = try AVAudioPlayer(data: audioData)
                previewAudioPlayer?.volume = 0.12
                previewAudioPlayer?.prepareToPlay()
                previewAudioPlayer?.play()

                // Stop preview after 3 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                    self?.stopPreview()
                }
            } catch { }
        }
    }
    
    func stopPreview() {
        previewAudioPlayer?.stop()
        previewAudioPlayer = nil
    }
    
    func playBackgroundSound(_ sound: BackgroundSound, fadeIn: Bool = false) {
        // If the same sound is already playing, don't restart it
        if currentSound == sound && backgroundAudioPlayer?.isPlaying == true {
            return
        }
        
        // Stop any currently playing sound
        stopBackgroundSound(fadeOut: false)
        
        guard sound != .none_ else { return }
        
        currentSound = sound
        
        // Generate the audio programmatically or use system sounds
        if let audioData = generateAudioData(for: sound) {
            do {
                backgroundAudioPlayer = try AVAudioPlayer(data: audioData)
                backgroundAudioPlayer?.numberOfLoops = -1 // Loop indefinitely
                
                if fadeIn {
                    backgroundAudioPlayer?.volume = 0.0
                    backgroundAudioPlayer?.prepareToPlay()
                    backgroundAudioPlayer?.play()
                    fadeInAudio()
                } else {
                    backgroundAudioPlayer?.volume = 0.12
                    backgroundAudioPlayer?.prepareToPlay()
                    backgroundAudioPlayer?.play()
                }
                
            } catch { }
        }
    }
    
    func stopBackgroundSound(fadeOut: Bool = false) {
        if fadeOut {
            fadeOutAudio {
                self.backgroundAudioPlayer?.stop()
                self.backgroundAudioPlayer = nil
                self.currentSound = .none_
            }
        } else {
            backgroundAudioPlayer?.stop()
            backgroundAudioPlayer = nil
            currentSound = .none_
        }
    }
    
    private func fadeInAudio() {
        fadeTimer?.invalidate()
        let targetVolume: Float = 0.12
        let steps: Float = 30.0
        let increment = targetVolume / steps
        let interval = 1.5 / TimeInterval(steps) // 1.5 second fade in
        
        var currentStep: Float = 0
        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            currentStep += 1
            let newVolume = increment * currentStep
            self.backgroundAudioPlayer?.volume = newVolume
            
            if currentStep >= steps {
                timer.invalidate()
                self.fadeTimer = nil
            }
        }
    }
    
    private func fadeOutAudio(completion: @escaping () -> Void) {
        fadeTimer?.invalidate()
        guard let player = backgroundAudioPlayer, player.volume > 0 else {
            completion()
            return
        }
        
        let startVolume = player.volume
        let steps: Float = 30.0
        let decrement = startVolume / steps
        let interval = 1.0 / TimeInterval(steps) // 1 second fade out
        
        var currentStep: Float = 0
        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                completion()
                return
            }
            
            currentStep += 1
            let newVolume = max(0, startVolume - (decrement * currentStep))
            self.backgroundAudioPlayer?.volume = newVolume
            
            if currentStep >= steps || newVolume <= 0 {
                timer.invalidate()
                self.fadeTimer = nil
                completion()
            }
        }
    }
    
    func setVolume(_ volume: Float) {
        backgroundAudioPlayer?.volume = max(0.0, min(1.0, volume))
    }
    
    // Generate simple audio data for each sound type
    private func generateAudioData(for sound: BackgroundSound) -> Data? {
        switch sound {
        case .none_:
            return nil
        case .rain:
            return generateRainSound(duration: 10.0) // Softer, filtered rain
        case .ambient:
            return generateTone(frequency: 110, duration: 10.0, volume: 0.15) // Low hum
        case .nature:
            return generateNatureSound(duration: 10.0) // Birds and subtle ambience
        case .worship:
            return generateTone(frequency: 261.63, duration: 10.0, volume: 0.2) // Middle C
        }
    }
    
    // Generate a sine wave tone
    private func generateTone(frequency: Double, duration: Double, volume: Float = 0.5) -> Data? {
        let sampleRate: Double = 44100.0
        let samples = Int(sampleRate * duration)
        var audioData = Data(capacity: samples * MemoryLayout<Int16>.size + 44)
        
        // WAV header
        audioData.append(contentsOf: "RIFF".utf8)
        let fileSize = UInt32(36 + samples * 2)
        audioData.append(contentsOf: withUnsafeBytes(of: fileSize.littleEndian) { Array($0) })
        audioData.append(contentsOf: "WAVE".utf8)
        audioData.append(contentsOf: "fmt ".utf8)
        audioData.append(contentsOf: [16, 0, 0, 0]) // fmt chunk size
        audioData.append(contentsOf: [1, 0]) // PCM
        audioData.append(contentsOf: [1, 0]) // Mono
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Array($0) })
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate * 2).littleEndian) { Array($0) })
        audioData.append(contentsOf: [2, 0]) // Block align
        audioData.append(contentsOf: [16, 0]) // Bits per sample
        audioData.append(contentsOf: "data".utf8)
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(samples * 2).littleEndian) { Array($0) })
        
        // Generate samples
        for i in 0..<samples {
            let sample = sin(2.0 * .pi * frequency * Double(i) / sampleRate) * Double(volume) * 32767.0
            let intSample = Int16(sample)
            audioData.append(contentsOf: withUnsafeBytes(of: intSample.littleEndian) { Array($0) })
        }
        
        return audioData
    }
    
    // Generate white noise (for rain/nature sounds)
    private func generateWhiteNoise(duration: Double, frequency: Double = 1.0) -> Data? {
        let sampleRate: Double = 44100.0
        let samples = Int(sampleRate * duration)
        var audioData = Data(capacity: samples * MemoryLayout<Int16>.size + 44)
        
        // WAV header
        audioData.append(contentsOf: "RIFF".utf8)
        let fileSize = UInt32(36 + samples * 2)
        audioData.append(contentsOf: withUnsafeBytes(of: fileSize.littleEndian) { Array($0) })
        audioData.append(contentsOf: "WAVE".utf8)
        audioData.append(contentsOf: "fmt ".utf8)
        audioData.append(contentsOf: [16, 0, 0, 0])
        audioData.append(contentsOf: [1, 0]) // PCM
        audioData.append(contentsOf: [1, 0]) // Mono
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Array($0) })
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate * 2).littleEndian) { Array($0) })
        audioData.append(contentsOf: [2, 0])
        audioData.append(contentsOf: [16, 0])
        audioData.append(contentsOf: "data".utf8)
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(samples * 2).littleEndian) { Array($0) })
        
        // Generate noise samples
        for _ in 0..<samples {
            let randomSample = Double.random(in: -1.0...1.0) * frequency * 0.2
            let intSample = Int16(randomSample * 32767.0)
            audioData.append(contentsOf: withUnsafeBytes(of: intSample.littleEndian) { Array($0) })
        }
        
        return audioData
    }
    
    // Generate rain sound with lower frequencies and softer volume
    private func generateRainSound(duration: Double) -> Data? {
        let sampleRate: Double = 44100.0
        let samples = Int(sampleRate * duration)
        var audioData = Data(capacity: samples * MemoryLayout<Int16>.size + 44)
        
        // WAV header
        audioData.append(contentsOf: "RIFF".utf8)
        let fileSize = UInt32(36 + samples * 2)
        audioData.append(contentsOf: withUnsafeBytes(of: fileSize.littleEndian) { Array($0) })
        audioData.append(contentsOf: "WAVE".utf8)
        audioData.append(contentsOf: "fmt ".utf8)
        audioData.append(contentsOf: [16, 0, 0, 0])
        audioData.append(contentsOf: [1, 0]) // PCM
        audioData.append(contentsOf: [1, 0]) // Mono
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Array($0) })
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate * 2).littleEndian) { Array($0) })
        audioData.append(contentsOf: [2, 0])
        audioData.append(contentsOf: [16, 0])
        audioData.append(contentsOf: "data".utf8)
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(samples * 2).littleEndian) { Array($0) })
        
        // Generate filtered noise with rain-like quality (lower frequencies, softer)
        var previousSample: Double = 0.0
        for _ in 0..<samples {
            let randomSample = Double.random(in: -1.0...1.0) * 0.05 // Much quieter
            // Simple low-pass filter for smoother rain sound
            let filtered = previousSample * 0.7 + randomSample * 0.3
            previousSample = filtered
            let intSample = Int16(filtered * 32767.0)
            audioData.append(contentsOf: withUnsafeBytes(of: intSample.littleEndian) { Array($0) })
        }
        
        return audioData
    }
    
    // Generate nature sound with bird-like chirps and gentle ambience
    private func generateNatureSound(duration: Double) -> Data? {
        let sampleRate: Double = 44100.0
        let samples = Int(sampleRate * duration)
        var audioData = Data(capacity: samples * MemoryLayout<Int16>.size + 44)
        
        // WAV header
        audioData.append(contentsOf: "RIFF".utf8)
        let fileSize = UInt32(36 + samples * 2)
        audioData.append(contentsOf: withUnsafeBytes(of: fileSize.littleEndian) { Array($0) })
        audioData.append(contentsOf: "WAVE".utf8)
        audioData.append(contentsOf: "fmt ".utf8)
        audioData.append(contentsOf: [16, 0, 0, 0])
        audioData.append(contentsOf: [1, 0]) // PCM
        audioData.append(contentsOf: [1, 0]) // Mono
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Array($0) })
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(sampleRate * 2).littleEndian) { Array($0) })
        audioData.append(contentsOf: [2, 0])
        audioData.append(contentsOf: [16, 0])
        audioData.append(contentsOf: "data".utf8)
        audioData.append(contentsOf: withUnsafeBytes(of: UInt32(samples * 2).littleEndian) { Array($0) })
        
        // Generate gentle ambience with occasional bird-like tones
        for i in 0..<samples {
            var sample = Double.random(in: -1.0...1.0) * 0.03 // Very quiet base ambience
            
            // Add occasional bird chirps (higher frequency tones)
            if i % 8000 < 200 { // Short chirp every ~0.18 seconds
                let chirpFreq = Double.random(in: 1800...3200) // Bird-like frequency
                let chirp = sin(2.0 * .pi * chirpFreq * Double(i) / sampleRate) * 0.06
                let envelope = Double(200 - (i % 8000)) / 200.0 // Fade out
                sample += chirp * envelope
            }
            
            let intSample = Int16(sample * 32767.0)
            audioData.append(contentsOf: withUnsafeBytes(of: intSample.littleEndian) { Array($0) })
        }
        
        return audioData
    }
}
