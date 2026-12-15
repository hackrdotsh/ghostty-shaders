// Model railway skyline. A few office lights change as the night wears on.
const float strength = 1.0;
const float speed = 1.15;

float hash(vec2 p)
{
    return fract(52.982 * fract(dot(p, vec2(0.06711, 0.00584))));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float t = iTime * speed;
    float pixel = max(1.0, floor(min(iResolution.x, iResolution.y) / 210.0));
    vec2 p = floor(fragCoord / pixel);
    vec2 size = iResolution.xy / pixel;
    vec3 skyline = mix(iBackgroundColor, iPalette[5], 0.08 * exp(-p.y / 48.0));
    float plane = mod(t * 5.0 + 0.72 * size.x, size.x + 50.0);
    if (p.y == floor(size.y * 0.71) && p.x < plane)
        skyline = mix(skyline, iPalette[1], 0.45 * exp((p.x - plane) / 9.0));
    if (p.y < 90.0) {
        for (int layer = 0; layer < 2; ++layer) {
            float pitch = layer == 0 ? 16.0 : 24.0;
            float block = floor(p.x / pitch);
            float x = mod(p.x, pitch);
            float seed = hash(vec2(block, pitch));
            float roof = floor((16.0 + 57.0 * seed) * (layer == 0 ? 1.0 : 0.62));
            float antenna = abs(x - pitch * 0.5);
            bool mast = seed > 0.64 && antenna < 1.0 && p.y <= roof + 11.0;
            bool tower = x < pitch - 1.0 && p.y < roof - (antenna > pitch * 0.3 ? 3.0 : 0.0);
            if (tower || mast) {
                vec3 stone = mix(iPalette[4], iForegroundColor, 0.45);
                skyline = mix(iBackgroundColor, stone, layer == 0 ? 0.13 : 0.065);
                float room = hash(floor(p / 4.0) + pitch);
                float light = smoothstep(0.72, 0.81, room + 0.09 * sin(43.0 * room + t * 0.19));
                if (tower && p.y < roof - 5.0 && mod(x, 4.0) == 1.0 && mod(p.y, 4.0) < 2.0)
                    skyline = mix(skyline, iPalette[3], 0.34 * light);
                if (mast && p.y == roof + 11.0)
                    skyline = mix(skyline, iPalette[1], 0.30 + 0.16 * sin(t + block));
            }
        }
    }
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((skyline + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
