// A pocket railway map. The dots are trains, the open circles are stations.
const float strength = 1.0;
const float speed = 1.15;

vec3 route(vec3 paper, vec3 color, vec2 p, float phase)
{
    // Horizontal platforms linked by a 45-degree section.
    float y = p.y - clamp(p.x, -64.0, 64.0);
    float d = abs(y) * (abs(p.x) < 64.0 ? 0.7071 : 1.0);
    float stationX = round(p.x / 64.0) * 64.0;
    float stop = distance(p, vec2(stationX, clamp(stationX, -64.0, 64.0)));
    float line = 0.20 * (1.0 - smoothstep(1.6, 2.6, d));
    float ring = 1.0 - smoothstep(0.6, 1.6, abs(stop - 5.0));
    float trainX = phase + round((p.x - phase) / 288.0) * 288.0;
    float train = distance(p, vec2(trainX, clamp(trainX, -64.0, 64.0)));
    vec3 map = mix(paper, color, line);
    map = mix(map, iBackgroundColor, 1.0 - smoothstep(4.0, 5.0, stop));
    map = mix(map, iForegroundColor, 0.26 * ring);
    return mix(map, color, 0.54 * (1.0 - smoothstep(3.0, 4.0, train)));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    vec2 p = (fragCoord - iResolution.xy * vec2(0.65, 0.39))
           / max(0.8, min(iResolution.x, iResolution.y) / 480.0);
    float t = iTime * speed;
    vec3 map = route(iBackgroundColor, iPalette[6], p, 95.0 + 5.0 * t);
    map = route(map, iPalette[1], vec2(p.y, -p.x), 48.0 - 3.0 * t);
    map = route(map, iPalette[3], vec2(-p.x - 192.0, p.y), 12.0 + 4.0 * t);
    map = route(map, iPalette[5], vec2(p.y + 128.0, p.x - 128.0), 70.0 - 5.5 * t);
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((map + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
