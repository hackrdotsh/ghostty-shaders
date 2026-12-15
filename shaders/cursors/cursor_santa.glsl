// A midnight delivery. Distances are in terminal line heights.
const float MIN_JUMP = 3.0;
const float DURATION = 0.78;

// Two eight-pixel strips per row, read from the high nibble down.
// 0 clear, 1 holly red, 2 snow, 3 peach, 4 gold, 5 ink, 6 pine,
// 7 chestnut, 8 caramel, 9 cranberry.
const vec3 paint[10] = vec3[](
    vec3(0), vec3(1, 0.025, 0.045), vec3(1, 0.97, 0.88),
    vec3(1, 0.52, 0.23), vec3(1, 0.64, 0.08), vec3(0.06, 0.018, 0.025),
    vec3(0.02, 0.46, 0.19), vec3(0.36, 0.105, 0.035),
    vec3(0.76, 0.33, 0.09), vec3(0.45, 0.005, 0.028));

const uvec2 sleigh[16] = uvec2[](
    uvec2(0x00000011u, 0x11000000u),
    uvec2(0x00002111u, 0x11100000u),
    uvec2(0x00000022u, 0x22220000u),
    uvec2(0x00000023u, 0x35300000u),
    uvec2(0x00040022u, 0x33330000u),
    uvec2(0x00646012u, 0x22200000u),
    uvec2(0x06464111u, 0x22002000u),
    uvec2(0x06464111u, 0x11122000u),
    uvec2(0x44441151u, 0x55500044u),
    uvec2(0x01114444u, 0x44444410u),
    uvec2(0x00111111u, 0x11111100u),
    uvec2(0x00991111u, 0x11119000u),
    uvec2(0x00099999u, 0x99990000u),
    uvec2(0x00004000u, 0x00400004u),
    uvec2(0x04444444u, 0x44444440u),
    uvec2(0x00000000u, 0x00000000u));

const uvec2 deer[12] = uvec2[](
    uvec2(0x00000000u, 0x70070000u),
    uvec2(0x00000070u, 0x70770000u),
    uvec2(0x00000007u, 0x77700000u),
    uvec2(0x00000000u, 0x07888000u),
    uvec2(0x00000000u, 0x08858000u),
    uvec2(0x00000000u, 0x07888881u),
    uvec2(0x02000000u, 0x78223330u),
    uvec2(0x02200001u, 0x11200000u),
    uvec2(0x00788888u, 0x84000000u),
    uvec2(0x00788878u, 0x80000000u),
    uvec2(0x00777888u, 0x00000000u),
    uvec2(0x00770077u, 0x00000000u));

uint pixel(uvec2 row, int x)
{
    return (row[x / 8] >> uint(28 - 4 * (x % 8))) & 15u;
}

uint team(vec2 p, float beat)
{
    ivec2 q = ivec2(floor(p));
    if (q.y < 0 || q.y >= 16)
        return 0u;
    if (q.x >= 0 && q.x < 16)
        return pixel(sleigh[q.y], q.x);
    if (q.x < 16 || q.x >= 54)
        return 0u;

    bool lead = q.x >= 35;
    int x = q.x - (lead ? 38 : 19);
    float stride = sin(beat + (lead ? 1.6 : 0.0));
    int y = q.y + int(round(stride));
    if (x >= 0 && y >= 0 && y < 12) {
        uint color = pixel(deer[y], x);
        if (color != 0u)
            return !lead && color == 1u && y == 5 ? 5u : color;
    }
    // Hooves stretch out and fold back under the belly.
    if (y >= 12 && y <= 14) {
        int reach = int(round(float(y - 11) * (0.4 + stride)));
        if (x == 2 - reach || x == 7 + reach)
            return y == 14 ? 5u : 8u;
    }
    return x < 9 && q.y == 8 ? 4u : 0u;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    fragColor = texture(iChannel0, fragCoord / iResolution.xy);
    float t = (iTime - iTimeCursorChange) / DURATION;
    float unit = max(iCurrentCursor.w, 2.0 * iCurrentCursor.z);
    vec2 start = iPreviousCursor.xy + iPreviousCursor.zw * vec2(0.5, -0.5);
    vec2 jump = iCurrentCursor.xy + iCurrentCursor.zw * vec2(0.5, -0.5) - start;
    float span = length(jump);
    if (t < 0.0 || t >= 1.0 || unit <= 0.0 || span < MIN_JUMP * unit || iPreviousCursor.w <= 0.0)
        return;

    // Stay upright on vertical jumps and bank away from the top edge.
    float facing = jump.x < 0.0 ? -1.0 : 1.0;
    if (abs(jump.x) < 2.0 * unit)
        facing = start.x < iResolution.x * 0.5 ? -1.0 : 1.0;
    float scale = max(1.0, round(unit / 12.0));
    float lift = min(2.4 * unit, 0.22 * span);
    if (start.y + 0.5 * jump.y + lift + unit > iResolution.y)
        lift = -lift;
    float travel = smoothstep(0.0, 0.85, t);
    vec2 nose = start + jump * travel + vec2(0, lift * sin(3.141593 * travel));
    vec2 p = (fragCoord - round(nose)) * vec2(facing, -1) / scale + vec2(53, 5);
    if (p.x < -30.0 || p.x > 58.0 || p.y < -5.0 || p.y > 21.0)
        return;

    float alpha = smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.84, 1.0, t));
    uint color = team(p, t * 26.0);
    if (color != 0u) {
        fragColor.rgb = mix(fragColor.rgb, paint[color] * fragColor.a, alpha);
        return;
    }
    vec2 glow = p - vec2(53.5, 5.5 - round(sin(t * 26.0 + 1.6)));
    float light = 0.52 * exp(-0.26 * dot(glow, glow));
    fragColor.rgb = mix(fragColor.rgb, vec3(1, 0.02, 0.01) * fragColor.a, alpha * light);
    if (p.x < 2.0) {
        vec2 dust = floor(p + vec2(81.0 * t, 0));
        float r = fract(sin(dot(dust, vec2(17.1, 91.7))) * 4375.0);
        if (r > 0.87 + 0.016 * abs(p.y - 12.0))
            fragColor.rgb = mix(fragColor.rgb, paint[4] * fragColor.a, alpha * smoothstep(-30.0, 0.0, p.x));
    }
}
