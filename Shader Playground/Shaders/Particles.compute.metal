#include <metal_stdlib>
using namespace metal;

struct Particle {
    float2 pos;
    float2 vel;
};

struct SimParams {
    float2 target;
    float dt;
    float strength;
};

kernel void attractor(uint id [[thread_position_in_grid]],
                      device Particle* particles [[buffer(0)]],
                      constant SimParams& p [[buffer(1)]]) {
    Particle prt = particles[id];
    float2 dir = p.target - prt.pos;
    float dist = length(dir) + 1e-4;
    float2 acc = normalize(dir) * (p.strength / (dist));
    prt.vel += acc * p.dt;
    prt.pos += prt.vel * p.dt;
    particles[id] = prt;
}

kernel void flowField(uint id [[thread_position_in_grid]],
                      device Particle* particles [[buffer(0)]],
                      constant SimParams& p [[buffer(1)]]) {
    Particle prt = particles[id];
    float n = sin(prt.pos.x * 10.0 + prt.pos.y * 7.0 + p.dt);
    float2 dir = float2(cos(n), sin(n));
    prt.vel = mix(prt.vel, dir, 0.05);
    prt.pos += prt.vel * p.dt;
    particles[id] = prt;
}

struct TouchParams {
    float2 touch;
    float falloff;
    float dt;
};

kernel void touchRepulse(uint id [[thread_position_in_grid]],
                         device Particle* particles [[buffer(0)]],
                         constant TouchParams& p [[buffer(1)]]) {
    Particle prt = particles[id];
    float2 d = prt.pos - p.touch;
    float r = max(length(d), 1e-3);
    float force = p.falloff / (r * r);
    prt.vel += normalize(d) * force * p.dt;
    prt.pos += prt.vel * p.dt;
    particles[id] = prt;
}


