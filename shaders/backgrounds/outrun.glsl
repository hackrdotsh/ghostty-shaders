// A very slow drive into a striped sunset.
const float strength = 1.0;
const float speed = 1.15;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float unit = min(iResolution.x, iResolution.y);
    vec2 p = (fragCoord - iResolution.xy * vec2(0.70, 0.24)) / unit;
    vec3 sky = mix(iBackgroundColor, iPalette[5], 0.095 * exp(-9.0 * abs(p.y)));
    if (p.y > 0.0) {
        float sun = length(p - vec2(0.0, 0.074));
        float stripe = fract(p.y * 41.0);
        float gap = smoothstep(0.0, 0.13, stripe - max(0.0, 0.58 - p.y * 4.2));
        float disc = 1.0 - smoothstep(0.127, 0.127 + 1.0 / unit, sun);
        vec3 glow = mix(iPalette[1], iPalette[3], smoothstep(0.0, 0.19, p.y));
        sky = mix(sky, glow, 0.27 * disc * max(gap, step(0.14, p.y)));
    }
    // Project the ground plane; fade the grid before it aliases at the horizon.
    float depth = max(0.01, -p.y);
    vec2 plane = vec2(p.x * 1.45, 0.46) / depth;
    plane.y -= iTime * speed * 0.12;
    vec2 dist = abs(fract(plane + 0.5) - 0.5) / max(fwidth(plane), vec2(0.0001));
    float grid = 1.0 - smoothstep(0.0, 1.2, min(dist.x, dist.y));
    sky = mix(sky, iPalette[6], 0.19 * grid * smoothstep(0.025, 0.105, depth));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((sky + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
