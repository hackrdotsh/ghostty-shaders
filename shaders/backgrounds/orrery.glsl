// Brass clockwork: a little planetarium tucked into the lower right.
const float strength = 1.0;
const float speed = 1.15;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float scale = min(iResolution.x, iResolution.y);
    vec2 p = fragCoord - iResolution.xy * vec2(0.76, 0.32);
    float r = length(p);
    float angle = atan(p.y, p.x + 0.0001);
    float unit = max(14.0, scale * 0.067);
    float track = abs(r - unit * clamp(round(r / unit), 1.0, 6.0));
    float lines = 0.095 * (1.0 - smoothstep(0.0, 1.2, track));
    // Engraved divisions around the outside of the dial.
    float tick = abs(sin(60.0 * angle)) * r / 60.0;
    float tickLength = cos(24.0 * angle) > 0.98 ? 9.0 : 4.0;
    lines += 0.12 * (1.0 - smoothstep(0.0, 1.2, tick))
           * step(unit * 6.0, r) * step(r, unit * 6.0 + tickLength);
    float brass = 0.27 * (1.0 - smoothstep(0.39 * unit, 0.39 * unit + 1.0, r));
    for (int i = 1; i <= 6; ++i) {
        float n = float(i);
        float a = n * 2.4 + iTime * speed * 0.034 / (n * sqrt(n));
        vec2 q = p - unit * n * vec2(cos(a), sin(a));
        float radius = unit * (i == 4 ? 0.29 : 0.10 + 0.025 * mod(n, 3.0));
        brass += 0.26 * (1.0 - smoothstep(radius, radius + 1.0, length(q)));
        if (i == 4) {
            float ring = length(vec2(q.x, 3.0 * q.y - q.x));
            brass += 0.19 * (1.0 - smoothstep(0.0, 2.0, abs(ring - radius * 1.9)));
        }
    }
    vec3 chart = mix(iBackgroundColor, iForegroundColor, lines);
    chart = mix(chart, mix(iPalette[3], iForegroundColor, 0.38), brass);
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((chart + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
