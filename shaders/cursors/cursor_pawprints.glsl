// A cat takes the shortest route.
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
    vec2 p = (fragCoord - start) * mat2(dir, vec2(-dir.y, dir.x));
    if (p.x < 0.0 || p.x >= span || abs(p.y) > unit)
        return;

    float stride = span / floor(span / (1.55 * unit));
    float paw = floor(p.x / stride);
    float side = 2.0 * mod(paw, 2.0) - 1.0;
    float age = t - 0.21 * (paw + 0.5) * stride / span;
    if (age < 0.0)
        return;
    p.x -= (paw + 0.5) * stride;
    p.y -= side * 0.28 * unit;
    p /= unit;

    // Mirror two toes and half the pad across the paw's long axis.
    p.y = abs(p.y);
    float pad = min(length(p + vec2(0.07, 0.0)) - 0.16,
        length(p + vec2(0.17, -0.115)) - 0.125);
    float toes = min(length((p - vec2(0.225, 0.107)) * vec2(0.8, 1.0)),
                     length((p - vec2(0.095, 0.285)) * vec2(0.8, 1.0)))
        - 0.083;
    float ink = 1.0 - smoothstep(-0.55, 0.55, min(pad, toes) * unit);
    vec3 color = mix(vec3(0.96, 0.39, 0.49), vec3(0.98, 0.62, 0.23), 0.5 + 0.5 * side);
    fragColor.rgb = mix(fragColor.rgb, color, ink * (1.0 - smoothstep(0.10, 0.79, age)));
}
