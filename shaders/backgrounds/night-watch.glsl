// A lighthouse, a slow sweep across the bay and a broken reflection.
const float strength = 1.0;
const float speed = 1.15;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float t = iTime * speed;
    float pixel = max(1.0, floor(min(iResolution.x, iResolution.y) / 165.0));
    vec2 p = floor((fragCoord - iResolution.xy * vec2(0.81, 0.18)) / pixel);
    float x = abs(p.x);
    float y = p.y;
    vec3 ink = mix(iForegroundColor, iPalette[4], 0.53);
    vec3 amber = mix(iPalette[3], iForegroundColor, 0.35);
    vec3 scene = iBackgroundColor;
    if (y < 0.0) {
        float wave = sin(p.x * 0.11 + y * 3.2 + t * 0.38) + sin(y * 5.4 - p.x * 0.036);
        scene = mix(scene, ink, 0.055 + 0.07 * smoothstep(1.2, 1.9, wave));
        float reflection = 1.0 - smoothstep(1.0, 5.0 - y * 0.65, abs(p.x + wave * 6.0));
        scene = mix(scene, amber, 0.19 * reflection * smoothstep(-0.6, 1.0, wave));
    } else {
        float beam = abs(y - 34.0 - x * (0.055 + 0.09 * sin(t * 0.105)));
        float cone = 1.0 - smoothstep(0.06 * x, 2.0 + 0.15 * x, beam);
        scene = mix(scene, amber, 0.16 * cone * exp(-x / 135.0) * step(p.x, 0.0));
        if (y < 31.0 && x <= 5.5 - y * 0.085)
            scene = mix(scene, ink, mod(floor(y / 6.0), 2.0) < 1.0 ? 0.14 : 0.25);
        if (x <= 3.0 && y >= 32.0 && y <= 36.0)
            scene = mix(scene, amber, x == 3.0 ? 0.15 : 0.44);
        if ((y == 31.0 && x <= 6.0) || (y >= 37.0 && x <= 41.0 - y))
            scene = mix(scene, ink, 0.32);
        if (y < 8.0 - x * 0.18 + 1.3 * sin(p.x * 0.37) + sin(p.x * 0.91))
            scene = mix(iBackgroundColor, ink, 0.20);
    }
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((scene + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
