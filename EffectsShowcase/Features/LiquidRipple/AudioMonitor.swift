//
//  AudioMonitor.swift
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

import AVFoundation
import Combine

class AudioMonitor: ObservableObject {
    // This value will range from 0.0 (silence) to 1.0 (loud)
    @Published var audioLevel: Float = 0.0
    private let engine = AVAudioEngine()
    
    func startMonitoring() {
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        
        // Tap into the live audio stream
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frames = buffer.frameLength
            
            // 1. Calculate RMS (Root Mean Square) volume
            var rms: Float = 0
            for i in 0..<Int(frames) {
                let sample = channelData[i]
                rms += sample * sample
            }
            rms = sqrt(rms / Float(frames))
            
            // 2. Convert to decibels (usually ranges from -160 to 0)
            let db = 20 * log10(rms)
            
            // 3. Normalize to a 0.0 to 1.0 scale
            // Normal conversational voice peaks around -10 dB.
            // We set the floor at -50 dB to ignore background room noise.
            let normalized = max(0.0, min(1.0, (db + 50) / 40))
            
            DispatchQueue.main.async {
                // 4. Apply Exponential Moving Average (EMA) smoothing
                // This prevents the visualizer from jittering violently
                self?.audioLevel = (self?.audioLevel ?? 0) * 0.8 + normalized * 0.2
            }
        }
        
        try? engine.start()
    }
    
    func stopMonitoring() {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
    }
}
