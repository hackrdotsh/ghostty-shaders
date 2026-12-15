// A desktop aquarium. Fish cruise in opposite directions at different depths.
const float strength = 1.0;
const float speed = 1.15;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float t = iTime * speed;
    float scale = clamp(min(iResolution.x, iResolution.y) / 200.0, 1.5, 4.0);
    vec2 p = floor(fragCoord / scale);
    vec2 size = iResolution.xy / scale;
    vec3 water = mix(iBackgroundColor, iPalette[6], 0.065 * exp(-p.y / 55.0));
    for (int i = 0; i < 5; ++i) {
        float n = float(i);
        float dir = mod(n, 2.0) * 2.0 - 1.0;
        float x = mod(size.x * (0.76 + n * 0.63) + 20.0 + dir * t * (3.3 + n), size.x + 40.0) - 20.0;
        float y = size.y * (0.14 + n * 0.136) + 4.0 * sin(t * 0.45 + n * 3.0);
        vec2 q = (p - floor(vec2(x, y))) * vec2(dir, 1.0);
        float tail = q.y + round(sin(t * 2.0 + n));
        bool body = abs(q.x) + 1.6 * abs(q.y) <= 9.0 && abs(q.y) <= 4.0;
        bool fin = q.x < -5.0 && q.x >= -12.0 && abs(tail) <= (-q.x - 5.0) * 0.65;
        if (body || fin) {
            vec3 paint = i == 0 || i == 3 ? iPalette[3] : iPalette[6];
            if (abs(q.x + 2.0) <= 1.0 || abs(q.x - 3.0) <= 1.0)
                paint = iForegroundColor;
            water = mix(water, paint, q.x == 5.0 && q.y == 1.0 ? 0.0 : 0.28);
        }
    }
    // Stagger the columns so the bubbles never rise in lockstep.
    float lane = floor(p.x / 73.0);
    float h = mod(p.y - 5.0 * t + lane * 31.0, 58.0);
    vec2 b = vec2(mod(p.x, 73.0) - 29.0 - 3.0 * sin(p.y * 0.1 + lane), h - 29.0);
    float ring = abs(length(b) - (1.6 + sin(lane + p.y * 0.04)));
    water = mix(water, iForegroundColor, 0.14 * (1.0 - smoothstep(0.15, 0.75, ring)));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((water + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
