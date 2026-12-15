// A brass slider pulls apart two interlocking rows of teeth.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.44;

float box(vec2 p, vec2 size)
{
    vec2 d = abs(p) - size;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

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
    float end = span / unit;
    if (p.x < 0.0 || p.x > end || abs(p.y) > 2.0)
        return;
    float x = p.x - end * (1.0 - pow(1.0 - t, 3.0));
    float gap = 1.32 * smoothstep(0.0, min(10.0, end), -x);
    float y = abs(p.y) - gap;
    float fade = (1.0 - smoothstep(0.54, 1.0, t)) * smoothstep(0.0, 0.5, end - p.x);
    float tape = 1.0 - smoothstep(0.11, 0.16, abs(y - 0.37));
    vec3 denim = p.y > 0.0 ? vec3(0.07, 0.35, 0.76) : vec3(0.04, 0.59, 0.67);
    fragColor.rgb = mix(fragColor.rgb, denim, tape * fade);
    float tooth = mod(p.x + 0.18 * step(0.0, p.y), 0.36) - 0.18;
    float teeth = box(vec2(tooth, y - 0.16), vec2(0.095, 0.11));
    vec3 gold = vec3(1.0, 0.64, 0.14);
    fragColor.rgb = mix(fragColor.rgb, gold, fade * (1.0 - smoothstep(0.0, 0.05, teeth)));

    float slider = box(vec2(x, p.y), vec2(0.32, 0.32 - 0.19 * x)) - 0.09;
    vec2 tab = vec2(x + 0.59, p.y + 0.24 * x);
    float handle = max(box(tab, vec2(0.58, 0.11)) - 0.1, -box(tab + vec2(0.23, 0.0), vec2(0.19, 0.09)));
    float d = min(slider, handle);
    vec3 metal = handle < 0.0 ? vec3(1.0, 0.85, 0.38) : gold;
    metal *= 0.55 + 0.45 * smoothstep(-0.04, 0.01, -d);
    fragColor.rgb = mix(fragColor.rgb, metal, fade * (1.0 - smoothstep(0.0, 0.05, d)));
}
