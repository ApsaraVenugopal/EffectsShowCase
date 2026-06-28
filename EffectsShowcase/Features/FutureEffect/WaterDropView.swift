//
//  WaterDropView.swift
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

import SwiftUI

struct WaterDropView: View {
    // A Ring Buffer holding exactly 3 ripples (x, y, timestamp)
    @State private var ripples: [SIMD3<Float>] = Array(repeating: .zero, count: 3)
    @State private var rippleIndex = 0
    @State private var lastDragLocation: CGPoint? = nil
    @State private var startDate = Date()
    
    var body: some View {
            TimelineView(.animation) { timeline in
                GeometryReader { geometry in
                    ZStack {
                        Image("purple-macbook-pro-stock-5k-5120x2880-4026")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipped()
                        
                        VStack {
                            Spacer()
                            Text("Drag your finger across the screen")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding()
                                .background(.black.opacity(0.5), in: Capsule())
                                .padding(.bottom, 40)
                        }
                    }
                    // Apply the multi-touch Metal shader
                    .layerEffect(
                                        ShaderLibrary.multiWaterRipple(
                                            .float(Float(timeline.date.timeIntervalSince(startDate))),
                                            .float3(ripples[0].x, ripples[0].y, ripples[0].z),
                                            .float3(ripples[1].x, ripples[1].y, ripples[1].z),
                                            .float3(ripples[2].x, ripples[2].y, ripples[2].z)
                                        ),
                                        maxSampleOffset: CGSize(width: 40, height: 40)
                                    )
                    // The Touch/Drag Tracker
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { value in
                                                let now = Date().timeIntervalSince(startDate)
                                                
                                                if let last = lastDragLocation {
                                                    let distance = hypot(value.location.x - last.x, value.location.y - last.y)
                                                    if distance > 40 {
                                                        addRipple(at: value.location, time: now)
                                                        lastDragLocation = value.location
                                                    }
                                                } else {
                                                    addRipple(at: value.location, time: now)
                                                    lastDragLocation = value.location
                                                }
                                            }
                                            .onEnded { _ in
                                                lastDragLocation = nil
                                            }
                                    )
                }
                .ignoresSafeArea()
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    
    // Safely injects a new ripple into the buffer, overwriting the oldest one
    private func addRipple(at location: CGPoint, time: TimeInterval) {
        ripples[rippleIndex] = SIMD3<Float>(Float(location.x), Float(location.y), Float(time))
        rippleIndex = (rippleIndex + 1) % ripples.count
    }
}
