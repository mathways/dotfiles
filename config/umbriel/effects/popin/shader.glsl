// Pop-in for scratchpad show/hide: the window grows from 90% to full size while
// fading in, and reverses when hiding. The full-screen dim/blur backdrop goes
// through this shader too, so anything output-sized only fades (no visible edges).
vec4 animation(vec2 uv) {
  float v = umbriel_direction > 0.0 ? umbriel_clamped_progress : 1.0 - umbriel_clamped_progress;
  bool backdrop = max(umbriel_size.x, umbriel_size.y) >= 1900.0 && min(umbriel_size.x, umbriel_size.y) >= 1060.0;
  if (backdrop) return umbriel_sample(uv) * v;
  float s = mix(0.90, 1.0, v);
  vec2 src = (uv - 0.5) / s + 0.5;
  if (src.x < 0.0 || src.x > 1.0 || src.y < 0.0 || src.y > 1.0) return vec4(0.0);
  return umbriel_sample(src) * v;
}
