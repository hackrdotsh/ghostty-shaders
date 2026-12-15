// Two engraved ribbons, like the fine linework inside a vintage banknote.
const float strength = 1.0;
const float speed = 1.15;

float ribbon(vec2 p, float t)
{
    float axis = 0.14 * sin(p.x * 4.0 + t) + 0.055 * cos(p.x * 7.0 - t);
    float spread = 0.12 + 0.095 * cos(p.x * 5.0 + t * 0.72);
    float strand = (p.y - axis) * 10.0 / spread;
    float width = max(fwidth(strand), 0.001);
    float line = 1.0 - smoothstep(0.0, width, abs(strand - round(strand)));
    return line * (1.0 - smoothstep(0.36, 0.92, width)) * step(abs(strand), 10.5);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    vec2 p = (fragCoord - iResolution.xy * vec2(0.5, 0.30)) / iResolution.y;
    float t = iTime * speed * 0.075;
    float a = ribbon(p, t);
    float b = ribbon(vec2(-p.x + 0.32, p.y - 0.18 * p.x), t + 1.8);
    vec3 weave = mix(iBackgroundColor, iPalette[6], 0.20 * a);
    weave = mix(weave, iPalette[5], 0.18 * b);
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((weave + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
