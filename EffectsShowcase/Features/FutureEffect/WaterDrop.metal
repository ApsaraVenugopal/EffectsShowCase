//
//  WaterDrop.metal
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]] half4 multiWaterRipple(
    float2 position,
    SwiftUI::Layer layer,
    float currentTime,
    float3 r1,
    float3 r2,
    float3 r3
) {
    // Group the 3 ripples into an array for easy looping
    float3 ripples[3] = {r1, r2, r3};
    
    // Water Physics Constants (Tune these for different viscosities)
    float amplitude = 25.0;  // How deep the ripple distorts
    float frequency = 0.12;  // How close the wave rings are to each other
    float decay = 1.8;       // How fast the ripple dies out
    float speed = 1200.0;    // How fast the wave travels outward
    
    float2 totalOffset = float2(0.0);
    float totalHighlight = 0.0;
    
    // Calculate the effect of all 3 ripples on this specific pixel
    for (int i = 0; i < 3; i++) {
        // ripples[i].z holds the exact timestamp the screen was touched
        float age = currentTime - ripples[i].z;
        
        // Only process if the ripple is active (under 4 seconds old)
        if (age > 0.0 && age < 4.0 && ripples[i].z > 0.0) {
            float2 origin = float2(ripples[i].x, ripples[i].y);
            float dist = length(position - origin);
            
            // Calculate how long it takes for the wave to reach this pixel
            float delay = dist / speed;
            float localTime = age - delay;
            
            // If the wave has reached this pixel, apply distortion
            if (localTime > 0.0) {
                // The core physics math for a decaying transverse wave
                float ripplePhase = (dist * frequency) - (localTime * 30.0);
                float rippleAmount = amplitude * sin(ripplePhase) * exp(-decay * age);
                
                // Nudge the pixel away from the origin of the touch
                float2 direction = normalize(position - origin);
                totalOffset += direction * rippleAmount;
                
                // Catch the "light" on the peaks of the waves
                totalHighlight += (rippleAmount / amplitude) * 0.12;
            }
        }
    }
    
    // Sample the displaced pixel
    half4 color = layer.sample(position + totalOffset);
    
    // Apply the water specular highlight
    color.rgb += totalHighlight * color.a;
    
    return color;
}
