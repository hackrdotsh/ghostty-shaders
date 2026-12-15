// Each leap writes a different little melody.
const float MIN_JUMP = 3.0; // In line heights
const float DURATION = 0.52;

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
    if (dir.x < 0.0)
        dir = -dir;
    vec2 p = (fragCoord - start - 0.5 * jump) * mat2(dir, vec2(-dir.y, dir.x)) / unit;
    float u = p.x * unit / span + 0.5;
    if (u <= 0.0 || u >= 1.0 || abs(p.y) > 2.5)
        return;

    float wave = 0.42 * sin(6.283 * (u - t)) * sin(3.142 * u);
    p.y -= wave;
    float line = abs(p.y - 0.25 * clamp(round(p.y * 4.0), -2.0, 2.0));
    float fade = 1.0 - smoothstep(0.25, 1.0, t);
    float staff = (1.0 - smoothstep(0.15, 1.0, line * unit)) * smoothstep(0.0, 0.08, min(u, 1.0 - u));
    fragColor.rgb = mix(fragColor.rgb, vec3(0.48, 0.53, 0.84), staff * fade * 0.77);

    float count = floor(span / (1.55 * unit));
    float note = floor(u * count);
    float pitch = fract(sin(note * 12.3 + floor(iTimeCursorChange * 10.0)) * 143.2);
    float age = t - 0.19 * (dot(jump, dir) > 0.0 ? note : count - note - 1.0) / count;
    if (age < 0.0)
        return;
    vec2 q = vec2((fract(u * count) - 0.5) * span / (count * unit),
        p.y - 0.125 * floor(pitch * 9.0 - 4.0) - 1.2 * age * age);
    float head = length(vec2(q.x * 0.7, q.y - 0.34 * q.x)) - 0.133;
    float stem = max(abs(q.x - 0.16) - 0.033, abs(q.y - 0.45) - 0.43);
    float flag = max(abs(q.x - 0.33) - 0.16, abs(q.y - 1.0 + 1.8 * q.x * q.x) - 0.075);
    float ink = min(head, stem);
    if (mod(note, 3.0) != 1.0)
        ink = min(ink, flag);
    vec3 color = mix(vec3(0.04, 0.69, 0.74), vec3(0.94, 0.19, 0.48), pitch);
    fragColor.rgb = mix(fragColor.rgb, color, (1.0 - smoothstep(-0.5, 0.5, ink * unit)) * fade);
}
