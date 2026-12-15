// Woodblock pond. Expanding rings slip underneath notched lily pads.
const float strength = 1.0;
const float speed = 1.15;

float pad(vec2 p, float radius, float angle)
{
    vec2 axis = vec2(cos(angle), sin(angle));
    float notch = abs(dot(p, vec2(-axis.y, axis.x))) - 0.33 * dot(p, axis);
    return smoothstep(-0.5, 0.5, notch) * (1.0 - smoothstep(radius, radius + 1.0, length(p)));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    vec2 p = fragCoord - iResolution.xy * vec2(0.22, 0.28);
    float unit = clamp(min(iResolution.x, iResolution.y) / 360.0, 0.65, 2.5);
    p /= unit;
    float rings = 0.0;
    for (int i = 0; i < 3; ++i) {
        vec2 center = vec2(-32.0, 13.0);
        if (i == 1) center = iResolution.xy * vec2(0.49, 0.29) / unit;
        if (i == 2) center = iResolution.xy * vec2(0.60, -0.16) / unit;
        float age = fract(iTime * speed / 26.0 + 0.27 * float(i) + 0.38);
        float r = length((p - center) * vec2(1.0, 1.42));
        float d = r - 148.0 * age;
        float crest = abs(d - 13.0 * clamp(round(d / 13.0), -2.0, 0.0));
        rings += (1.0 - smoothstep(0.0, 1.7, crest)) * smoothstep(0.0, 0.22, age)
               * (1.0 - smoothstep(0.45, 1.0, age));
    }
    vec3 pond = mix(iBackgroundColor, mix(iPalette[6], iForegroundColor, 0.5), 0.125 * rings);
    float leaves = 0.16 * pad(p + vec2(31, -9), 33.0, -0.38)
                 + 0.21 * pad(p - vec2(19, -19), 24.0, 2.1)
                 + 0.13 * pad(p - vec2(40, 17), 14.0, 0.6)
                 + 0.16 * pad(p + vec2(47, 39), 11.0, 1.1);
    pond = mix(pond, mix(iPalette[2], iForegroundColor, 0.25), leaves);
    float a = atan(p.y, p.x + 0.001);
    float r = length(p);
    float petal = 13.0 + 6.0 * cos(7.0 * a);
    float flower = 1.0 - smoothstep(petal, petal + 1.0, r);
    pond = mix(pond, mix(iPalette[5], iForegroundColor, 0.4), 0.32 * flower);
    pond = mix(pond, iPalette[3], 0.48 * (1.0 - smoothstep(3.0, 4.0, r)));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((pond + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
