// Three layers of cut-paper evergreens and a scattering of lantern bugs.
const float strength = 1.0;
const float speed = 1.15;

float grove(vec2 p)
{
    float tree = floor(p.x);
    float h = 1.5 + fract(tree * 0.618) + 0.53 * sin(tree * 0.56);
    float y = (p.y - 0.46 * sin(p.x * 0.66)) / h;
    float x = abs(fract(p.x) - 0.5);
    float crown = (1.0 - y) * 0.53 + 0.18 * fract(max(0.0, 1.0 - y) * 4.0);
    return 1.0 - smoothstep(-0.02, 0.02, x - crown);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float scale = clamp(min(iResolution.x, iResolution.y) / 420.0, 0.75, 2.5);
    vec2 p = fragCoord / scale;
    vec3 forest = iBackgroundColor;
    if (p.y < 175.0) {
        vec3 pine = mix(iPalette[2], iForegroundColor, 0.42);
        forest = mix(forest, iPalette[6], 0.09 * grove((p - vec2(0, 68)) / 18.0));
        forest = mix(forest, pine, 0.105 * grove((p - vec2(13, 26)) / 25.0));
        forest = mix(forest, pine, 0.14 * grove((p + vec2(5, 29)) / 34.0));
    }
    vec2 id = floor(p / 82.0);
    float seed = fract(52.982 * fract(dot(id, vec2(0.06711, 0.00584))));
    float t = speed * iTime * 0.32 + seed * 24.0;
    vec2 bug = mod(p, 82.0) - 41.0 - vec2(21.0 * cos(t), 23.0 * sin(t * 0.71));
    float d = dot(bug, bug);
    float pulse = (0.55 + 0.45 * sin(t * 1.7)) * (1.0 - smoothstep(90.0, 310.0, p.y));
    forest = mix(forest, iPalette[3], pulse * (0.42 * exp(-d * 0.51) + 0.12 * exp(-d * 0.022)));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((forest + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
