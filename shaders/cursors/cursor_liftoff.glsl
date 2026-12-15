// A pixel rocket races ahead of its exhaust.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.46;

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
    vec2 p = (fragCoord - start) * mat2(dir, vec2(-dir.y, dir.x)) * 8.0 / unit;
    float nose = span * 8.0 / unit * (1.0 - pow(1.0 - t, 3.0));
    if (p.x < 0.0 || p.x > nose || abs(p.y) > 8.0)
        return;
    float x = floor(nose - p.x);
    float y = floor(abs(p.y) + 0.5);
    vec3 paint = vec3(1.0, 0.12, 0.08);
    float alpha = 1.0 - smoothstep(0.62, 0.87, t);
    if (x < 13.0 && y <= min(3.0, floor(x * 0.65))) {
        if (x >= 5.0)
            paint = p.y > -1.5 ? vec3(0.87, 0.94, 1.0) : vec3(0.34, 0.46, 0.68);
        float window = length(vec2(x - 8.0, y));
        if (window < 2.3)
            paint = vec3(0.04, 0.08, 0.23);
        if (window < 1.5)
            paint = vec3(0.06, 0.75, 1.0);
    } else if (x >= 10.0 && x <= 15.0 && y >= 3.0 && y <= min(5.0, x - 7.0)) {
        paint = vec3(0.92, 0.08, 0.12);
    } else if (x >= 13.0 && y < 3.0 && x + y * 3.0 < 23.0 + 2.0 * sin(86.0 * t)) {
        paint = y < 1.0 ? vec3(1.0, 0.91, 0.25) : vec3(1.0, 0.32, 0.02);
    } else if (x > 17.0) {
        vec2 cell = floor(p / 2.0);
        float noise = fract(sin(dot(cell, vec2(17.1, 91.7))) * 4375.0);
        if (noise < 0.52 + abs(p.y) * 0.065)
            return;
        paint = mix(vec3(0.96, 0.19, 0.04), vec3(1.0, 0.78, 0.12), fract(noise * 14.0));
        alpha = 1.0 - smoothstep(0.0, 1.0, t - 0.35 * p.x / nose);
    } else
        return;
    fragColor.rgb = mix(fragColor.rgb, paint, alpha);
}
