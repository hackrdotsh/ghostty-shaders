// Blossoms open along a branch, then drift away.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.62;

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
    if (u <= 0.0 || u >= 1.0 || abs(p.y) > 3.0)
        return;
    float count = floor(span / (1.45 * unit));
    float index = floor(u * count);
    float seed = fract(index * 0.618 + 0.31);
    float side = 2.0 * mod(index, 2.0) - 1.0;
    float age = t - 0.16 * (index + 0.5) / count;
    float bend = 0.22 * sin(p.x * 1.6) * sin(3.142 * u);
    float x = (fract(u * count) - 0.5) * span / (count * unit);
    float y = (p.y - bend) * side;
    float height = 0.43 + 0.52 * seed;
    float twig = max(abs(x + 0.57 * (height - y)) - 0.033, abs(y - height * 0.5) - height * 0.5);
    float wood = min(abs(y) - 0.08 * (1.0 - u), twig);
    float fade = 1.0 - smoothstep(0.31, 0.74, t);
    fragColor.rgb = mix(fragColor.rgb, vec3(0.52, 0.28, 0.24), fade * (1.0 - smoothstep(0.0, 0.05, wood)));
    if (age <= 0.0)
        return;

    vec2 q = vec2(x, y - height - 1.7 * age * age);
    float a = atan(q.y, q.x + 0.00001) + seed * 7.0 + age * 3.0;
    float r = length(q);
    float size = (0.32 + 0.27 * seed) * smoothstep(0.0, 0.08, age);
    float petals = r - size * (0.76 + 0.24 * cos(5.0 * a));
    vec3 pink = mix(vec3(0.92, 0.12, 0.36), vec3(1.0, 0.64, 0.78), smoothstep(0.0, 0.34, r));
    if (r < size * 0.21)
        pink = vec3(1.0, 0.78, 0.12);
    float bloom = 1.0 - smoothstep(-0.5, 0.5, petals * unit);
    fragColor.rgb = mix(fragColor.rgb, pink, bloom * (1.0 - smoothstep(0.27, 0.84, age)));
}
