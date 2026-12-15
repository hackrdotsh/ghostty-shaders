// A pair of gates collapse behind the cursor.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.38;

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
    vec2 p = (fragCoord - start) * mat2(dir, vec2(-dir.y, dir.x)) / unit;
    bool arrival = p.x > 0.5 * span / unit;
    if (arrival)
        p.x = span / unit - p.x;
    if (abs(p.x) > 2.4 || abs(p.y) > 2.4)
        return;

    vec3 color = arrival ? vec3(0.04, 0.69, 0.96) : vec3(1.0, 0.39, 0.08);
    float closeTime = smoothstep(arrival ? 0.36 : 0.12, arrival ? 1.0 : 0.76, t);
    vec2 q = p * vec2(1.85, 1.0);
    float angle = atan(q.y, q.x + 0.00001);
    float r = length(q);
    float radius = 1.18 * (1.0 - closeTime);
    float d = abs(r - radius);
    float rim = 1.0 - smoothstep(0.055, 0.13, d);
    float glow = exp(-5.0 * d);
    float arcs = smoothstep(0.0, 0.6, sin(3.0 * angle + 17.0 * t));
    float orbit = abs(r - radius - 0.28 - 0.09 * sin(5.0 * angle - 23.0 * t));
    float sparks = arcs * (1.0 - smoothstep(0.02, 0.085, orbit));
    float fade = 1.0 - closeTime;
    fragColor.rgb = mix(fragColor.rgb, color, fade * max(max(rim, sparks), 0.8 * glow));
    fragColor.rgb = mix(fragColor.rgb, vec3(1.0), fade * rim * arcs * 0.8);
}
