#version 460 core
#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec4 uColor;
uniform float uIntensity;

out vec4 fragColor;

float causticPattern(vec2 p, float t) {
  vec2 i = p;
  float c = 0.0;
  float inten = 0.045;
  for (int n = 0; n < 3; n++) {
    float tn = t * (1.0 - (3.5 / float(n + 1)));
    i = p + vec2(
      cos(tn - i.x) + sin(tn + i.y),
      sin(tn - i.y) + cos(tn + i.x)
    );
    c += 1.0 / max(length(vec2(
      p.x / (sin(i.x + tn) / inten),
      p.y / (cos(i.y + tn) / inten)
    )), 0.001);
  }
  c /= 3.0;
  c = 1.17 - pow(c, 1.4);
  return pow(abs(c), 8.0);
}

void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 p = mod(uv * 6.2831853, 6.2831853) - 250.0;
  float val = clamp(causticPattern(p, uTime * 0.35), 0.0, 1.0);
  float alpha = clamp(val * uIntensity, 0.0, 1.0);
  fragColor = vec4(uColor.rgb * alpha, uColor.a * alpha);
}
