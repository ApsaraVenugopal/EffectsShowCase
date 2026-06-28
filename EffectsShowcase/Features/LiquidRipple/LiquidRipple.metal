//
//  LiquidRipple.metal
//  EffectsShowcase
//
//  Created by Apsara Kurumbooru Venugopal on 28.06.26.
//

#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]] half4 voicePulseEffect(
    float2 position,
    SwiftUI::Layer layer,
    float2 origin,
    float time,
    float audioLevel
) {
    // 1. Calculate the spatial distance from the center origin point
    float distance = length(position - origin);
    
    // 2. Build a continuous sine wave traveling outwards away from center
    // Multiplying distance modifies frequency; multiplying time modifies progression speed
    float wave = sin((distance * 0.035) - (time * 7.5));
    
    // 3. Scale peak displacement directly using the real-time audio amplitude
    // 1.5 acts as a baseline subtle resting drift; peaks scale up to 45.0 pixels
    float amplitude = 1.5 + (audioLevel * 43.5);
    
    // 4. Compute total displacement force
    float rippleForce = amplitude * wave;
    
    // 5. Apply an exponential dampening factor so distortions blend into smooth corners
    float falloff = exp(-distance * 0.0025);
    
    // 6. Project vector directions away from center and displace sample target
    float2 directionVector = normalize(position - origin);
    float2 displacedSampleCoordinates = position + (rippleForce * falloff) * directionVector;
    
    // 7. Extract the color slice from the displaced view matrix
    half4 screenColor = layer.sample(displacedSampleCoordinates);
    
    // 8. Generate a chromatic overlay tint based on the structural peak of the ripple
    screenColor.rgb += 0.12 * (rippleForce / 45.0) * screenColor.a;
    
    return screenColor;
}
