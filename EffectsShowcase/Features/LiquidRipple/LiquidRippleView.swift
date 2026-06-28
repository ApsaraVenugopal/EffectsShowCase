//
//  LiquidRippleView.swift
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

import SwiftUI
import AVFoundation

struct LiquidRippleView: View {
    @StateObject private var audioMonitor = AudioMonitor()
    
    var body: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { geometry in
                ZStack {
                    // 1. The Visual Canvas (Background Gradient)
                    LinearGradient(
                        colors: [.indigo, .black, .purple.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                    
                    // 2. The User Interface Elements
                    VStack(spacing: 24) {
                        Spacer()
                        
                        // Microscopic icon that pulses physically with the voice volume
                        Image(systemName: "waveform.circle.fill")
                            .font(.system(size: 90, weight: .ultraLight))
                            .foregroundStyle(.white)
                            .scaleEffect(1.0 + CGFloat(audioMonitor.audioLevel * 0.4))
                            .animation(.easeOut(duration: 0.08), value: audioMonitor.audioLevel)
                        
                        Text(audioMonitor.audioLevel > 0.05 ? "Listening to Voice..." : "Speak to Distort Screen")
                            .font(.title3.bold())
                            .foregroundStyle(.white.opacity(0.9))
                            .tracking(1)
                        
                        Spacer()
                        
                        // Simple live metric display to verify calculations are working
                        Text("Normalized Node Energy: \(String(format: "%.2f", audioMonitor.audioLevel))")
                            .font(.caption2.monospaced())
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.bottom, 16)
                    }
                }
                // 3. Connect the native Metal Shader
                .layerEffect(
                    ShaderLibrary.voicePulseEffect(
                        .float2(geometry.size.width / 2, geometry.size.height / 2),
                        // Remainder loop prevents potential floating point calculation precision issues over long runs
                        .float(timeline.date.timeIntervalSinceReferenceDate.remainder(dividingBy: 10000)),
                        .float(audioMonitor.audioLevel)
                    ),
                    maxSampleOffset: CGSize(width: 60, height: 60)
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Safely verify microphone permissions before booting up the audio stream tap
            AVAudioApplication.requestRecordPermission { granted in
                if granted {
                    audioMonitor.startMonitoring()
                }
            }
        }
        .onDisappear {
            // Clean up resources immediately when user leaves this view
            audioMonitor.stopMonitoring()
        }
    }
}

#Preview {
    NavigationStack {
        LiquidRippleView()
    }
}
