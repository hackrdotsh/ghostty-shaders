// A rotating molecular ladder unwinds from the old cursor.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.43;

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
    float u = p.x * unit / span;
    if (u <= 0.0 || u >= 1.0 || abs(p.y) > 1.3)
        return;
    float fade = smoothstep(t * t, t * t + 0.12, u) * (1.0 - smoothstep(0.92, 1.0, u));
    float phase = p.x * 1.1 - t * 8.0;
    float radius = 0.88 * fade * (1.0 - t * t);
    float h = sin(phase) * radius;
    float dx = mod(p.x, 0.48) - 0.24;
    float rung = max(abs(dx) - 0.037, abs(p.y) - abs(h));
    fragColor.rgb = mix(fragColor.rgb, vec3(0.54, 0.56, 0.96),
        0.75 * fade * (1.0 - smoothstep(0.0, 0.05, rung)));
    // Paint the far strand first so the crossings alternate.
    for (int i = 0; i < 2; i++) {
        float side = (i == 0 ? -1.0 : 1.0) * sign(cos(phase));
        float depth = side * cos(phase);
        float dy = p.y - side * h;
        float bead = length(vec2(dx, dy)) - 0.139 - 0.035 * depth;
        float d = min(bead, abs(dy) - 0.061);
        vec3 color = side > 0.0 ? vec3(0.12, 0.91, 0.72) : vec3(0.93, 0.26, 0.78);
        color *= 0.78 + 0.22 * depth;
        color += 0.5 * exp(-390.0 * dot(vec2(dx, dy - 0.05), vec2(dx, dy - 0.05)));
        fragColor.rgb = mix(fragColor.rgb, color, fade * (1.0 - smoothstep(-0.5, 0.5, d * unit)));
    }
}
