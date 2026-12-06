#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uTint;
uniform float uIntensity;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  float diag = uv.x * 0.72 + uv.y * 0.28;
  float sweep = sin((diag - uTime * 0.18) * 6.2831853);
  float band = smoothstep(0.35, 1.0, sweep) * 0.55;
  float rim = smoothstep(0.0, 0.14, uv.y) * (1.0 - smoothstep(0.86, 1.0, uv.y));
  float edge = pow(1.0 - abs(uv.y - 0.5) * 2.0, 2.0);
  float alpha = clamp((band * 0.65 + (1.0 - rim) * 0.2 + edge * 0.15) * uIntensity, 0.0, 1.0);
  fragColor = vec4(uTint.rgb * alpha, uTint.a * alpha);
}
