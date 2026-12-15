// A springy spectrum with a scattering of four-point stars.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.34;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    float t = (iTime - iTimeCursorChange) / DURATION;
    float unit = max(iCurrentCursor.w, 2.0 * iCurrentCursor.z);
    vec2 start = iPreviousCursor.xy + iPreviousCursor.zw * vec2(0.5, -0.5);
    vec2 jump = iCurrentCursor.xy + iCurrentCursor.zw * vec2(0.5, -0.5) - start;
    float span = length(jump);
    if (t >= 1.0 || unit <= 0.0 || span < MIN_JUMP * unit || iPreviousCursor.w <= 0.0)
        return;

    vec2 dir = jump / span;
    vec2 p = (fragCoord - start) * mat2(dir, vec2(-dir.y, dir.x));
    float u = p.x / span;
    if (u <= 0.0 || u >= 1.0 || abs(p.y) > 4.0 * unit)
        return;

    float arch = 4.0 * u * (1.0 - u);
    float y = p.y / unit - arch * min(0.14 * span / unit, 2.4) * (1.0 - t);
    float width = 0.48 * sqrt(arch) * (1.0 - t);
    float band = clamp(floor(2.5 - 2.5 * y / width), 0.0, 4.0);
    vec3 rainbow = 0.64 + 0.34 * cos(1.18 * band + vec3(0.0, -2.094, 2.094));
    float ribbon = 1.0 - smoothstep(-0.5, 0.5, (abs(y) - width) * unit);

    float cell = p.x / (2.2 * unit);
    float seed = fract(floor(cell) * 0.618);
    vec2 q = abs(vec2(2.2 * (fract(cell) - 0.5), y - sign(seed - 0.5) * (0.64 + 0.45 * seed)));
    float star = length(q) + 12.0 * q.x * q.y;
    float radius = 0.23 + 0.15 * sin(14.0 * t + seed * 20.0);
    float sparkle = 1.0 - smoothstep(-0.7, 0.7, (star - radius) * unit);
    float fade = smoothstep(t * t, t * t + 0.16, u) * (1.0 - t);
    fragColor.rgb = mix(fragColor.rgb, rainbow, ribbon * fade);
    fragColor.rgb = mix(fragColor.rgb, vec3(1.0, 0.73, 0.22), sparkle * fade);
}
