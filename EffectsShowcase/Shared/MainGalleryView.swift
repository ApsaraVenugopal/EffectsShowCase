//
//  ContentView.swift
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

import SwiftUI

struct MainGalleryView: View {
    // This list makes your project highly extensible.
    // To add a new effect in the future, you just drop a new item into this array!
    let effects: [EffectItem] = [
            EffectItem(
                title: "Liquid Voice Ripple",
                description: "GPU-accelerated audio visualization using native Metal shaders and AVAudioEngine.",
                icon: "waveform.path.ecg",
                destination: AnyView(LiquidRippleView())
            ),
            // Add this new item right below it!
            EffectItem(
                title: "Interactive Water Surface",
                description: "Multi-touch wave physics using a circular buffer to track intersecting splash zones.",
                icon: "drop.fill",
                destination: AnyView(WaterDropView())
            )
        ]
    
    var body: some View {
        NavigationStack {
            List(effects) { effect in
                NavigationLink(destination: effect.destination) {
                    HStack(spacing: 16) {
                        Image(systemName: effect.icon)
                            .font(.title2)
                            .foregroundStyle(.purple)
                            .frame(width: 40, height: 40)
                            .background(Color(.systemGroupedBackground))
                            .clipShape(Circle())
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(effect.title)
                                .font(.headline)
                            Text(effect.description)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Shader Showcase")
        }
    }
}
#Preview {
    MainGalleryView()
}
