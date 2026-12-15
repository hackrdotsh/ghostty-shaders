// A small broadcast monitor. Bow the raster, not the type.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    vec2 px = 1.0 / iResolution.xy;
    vec2 dx = vec2(px.x * 2.0, 0.0);
    vec2 dy = vec2(0.0, px.y);
    vec2 lo = px * 0.5, hi = 1.0 - lo;
    vec3 halo = 0.25 * (texture(iChannel0, clamp(uv + dx, lo, hi)).rgb
                      + texture(iChannel0, clamp(uv - dx, lo, hi)).rgb
                      + texture(iChannel0, clamp(uv + dy, lo, hi)).rgb
                      + texture(iChannel0, clamp(uv - dy, lo, hi)).rgb);

    vec2 p = uv - 0.5;
    float line = fragCoord.y + 32.0 * p.x * p.x * p.y;
    float scan = 0.045 * (1.0 + cos(2.0 * line));
    // On light backgrounds the glow becomes a soft ink bleed.
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4)) * src.a;
    float light = smoothstep(0.35, 0.7, dot(iBackgroundColor, vec3(0.299, 0.587, 0.114)));
    vec3 spill = (halo - bg) * vec3(0.12, 0.17, 0.15) * mix(0.33, 1.0, light);
    vec3 color = src.rgb + spill - (src.rgb - bg) * scan;
    fragColor = vec4(clamp(mix(src.rgb, color, strength), 0.0, src.a), src.a);
}
