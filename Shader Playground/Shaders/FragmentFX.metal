#include <metal_stdlib>
using namespace metal;

struct VSOut {
    float4 position [[position]];
    float2 uv;
};

vertex VSOut fullscreenVertex(uint vid [[vertex_id]]) {
    float2 pos = float2((vid << 1) & 2, vid & 2);
    pos = pos * 2.0 - 1.0;
    VSOut out;
    out.position = float4(pos, 0.0, 1.0);
    out.uv = pos * 0.5 + 1.0 * 0.5; // map clip-space [-1,1] -> [0,1]
    return out;
}

// --- Card sampling helpers inlined in each fragment for compiler simplicity ---

struct Uniforms {
    float time;
    float2 touch;
    float amplitude;
    float frequency;
};

// Returns offset magnitude for a ripple wave
float ripple(float2 uv, float2 center, float t, float amp, float freq) {
    float2 d = uv - center;
    float r = length(d) + 1e-5;
    float wave = sin(r * freq - t * 4.0) * amp;
    return wave;
}

float sdRoundRect(float2 p, float2 center, float2 halfSize, float radius) {
    float2 d = abs(p - center) - (halfSize - float2(radius, radius));
    return length(max(d, 0.0)) - radius;
}

fragment float4 rippleFragment(VSOut in [[stage_in]],
                              constant Uniforms& u [[buffer(0)]],
                              texture2d<float> imgTex [[texture(0)]]) {
    float2 uv = in.uv;
    // Displace UVs along the radial direction from the touch center
    float2 dir = normalize(uv - u.touch);
    float disp = ripple(uv, u.touch, u.time, u.amplitude, u.frequency);
    float2 warped = uv + dir * disp * 0.03; // scale to reasonable pixels
    constexpr sampler texSampler(address::clamp_to_edge, filter::linear);
    float2 center = float2(0.5, 0.5);
    float aspect = float(imgTex.get_width()) / float(imgTex.get_height());
    float halfY = 0.25;
    float halfX = halfY * aspect;
    float maxHalfX = 0.35;
    if (halfX > maxHalfX) { halfX = maxHalfX; halfY = halfX / max(aspect, 1e-5); }
    float2 halfSize = float2(halfX, halfY);
    float2 minC = center - halfSize;
    float2 maxC = center + halfSize;
    float corner = min(halfX, halfY) * 0.20;
    float sd = sdRoundRect(uv, center, halfSize, corner);
    float3 col = float3(1.0, 1.0, 1.0);
    if (sd <= 0.0) {
        float2 p = (warped - minC) / (maxC - minC);
        p.y = 1.0 - p.y;
        col = imgTex.sample(texSampler, clamp(p, 0.0, 1.0)).rgb;
    }
    float e = fwidth(sd) * 1.5;
    float alpha = clamp(1.0 - smoothstep(0.0, e, sd), 0.0, 1.0);
    float sdShadow = sdRoundRect(uv + float2(0.0, 0.03), center, halfSize, corner);
    float shadow = exp(-pow(max(sdShadow, 0.0) * 30.0, 2.0)) * 0.15;
    float3 bg = float3(1.0, 1.0, 1.0) * (1.0 - shadow);
    col = mix(bg, col, alpha);
    return float4(col, 1.0);
}

struct SwirlUniforms {
    float time;
    float2 center;
    float strength;
    float radius;
};

fragment float4 swirlFragment(VSOut in [[stage_in]], constant SwirlUniforms& u [[buffer(0)]],
                              texture2d<float> imgTex [[texture(0)]]) {
    float2 uv = in.uv;
    float2 d = uv - u.center;
    float r = length(d) + 1e-5;
    float fall = smoothstep(u.radius, 0.0, r);
    float theta = u.strength * (u.radius - r) * fall;
    float sVal = sin(theta);
    float cVal = cos(theta);
    float2 rot = float2(cVal * d.x - sVal * d.y, sVal * d.x + cVal * d.y);
    float2 warped = u.center + rot;
    constexpr sampler texSampler(address::clamp_to_edge, filter::linear);
    float2 center = float2(0.5, 0.5);
    float aspect = float(imgTex.get_width()) / float(imgTex.get_height());
    float halfY = 0.25;
    float halfX = halfY * aspect;
    float maxHalfX = 0.35;
    if (halfX > maxHalfX) { halfX = maxHalfX; halfY = halfX / max(aspect, 1e-5); }
    float2 halfSize = float2(halfX, halfY);
    float2 minC = center - halfSize;
    float2 maxC = center + halfSize;
    float corner = min(halfX, halfY) * 0.20;
    float sd = sdRoundRect(uv, center, halfSize, corner);
    float3 col = float3(1.0, 1.0, 1.0);
    if (sd <= 0.0) {
        float2 p = (warped - minC) / (maxC - minC);
        p.y = 1.0 - p.y;
        col = imgTex.sample(texSampler, clamp(p, 0.0, 1.0)).rgb;
    }
    float e = fwidth(sd) * 1.5;
    float alpha = clamp(1.0 - smoothstep(0.0, e, sd), 0.0, 1.0);
    float sdShadow = sdRoundRect(uv + float2(0.0, 0.03), center, halfSize, corner);
    float shadow = exp(-pow(max(sdShadow, 0.0) * 30.0, 2.0)) * 0.15;
    float3 bg = float3(1.0, 1.0, 1.0) * (1.0 - shadow);
    col = mix(bg, col, alpha);
    return float4(col, 1.0);
}

struct LUTUniforms {
    float time;
    float intensity;
};

// Placeholder LUT effect simulating tone mapping shift over time
fragment float4 colorLUTFragment(VSOut in [[stage_in]], constant LUTUniforms& u [[buffer(0)]],
                                 texture2d<float> imgTex [[texture(0)]]) {
    float2 uv = in.uv;
    constexpr sampler texSampler(address::clamp_to_edge, filter::linear);
    float2 center = float2(0.5, 0.5);
    float2 halfSize = float2(0.35, 0.25);
    float2 minC = center - halfSize;
    float2 maxC = center + halfSize;
    bool inside = all(uv >= minC) && all(uv <= maxC);
    float3 base;
    if (!inside) {
        base = float3(1.0, 1.0, 1.0);
    } else {
        float2 p = (uv - minC) / (maxC - minC);
        p.y = 1.0 - p.y;
        base = imgTex.sample(texSampler, clamp(p, 0.0, 1.0)).rgb;
    }
    // Simple tone-map-like curve driven by intensity
    float gamma = mix(1.0, 1.6, u.intensity);
    float3 mapped = pow(base, float3(1.0 / gamma));
    float3 col = mix(base, mapped, u.intensity);
    float2 uvShadow = uv + float2(0.0, -0.02);
    float2 q2 = abs(uvShadow - center) - (halfSize + float2(0.01, 0.01));
    float d3 = length(max(q2, 0.0));
    float shadow2 = exp(-pow(d3 * 80.0, 2.0)) * 0.22;
    col = max(col - shadow2, 0.0);
    return float4(col, 1.0);
}


