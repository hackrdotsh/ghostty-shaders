// Mid-century fabric: quarter circles, stripes and the occasional four-petal block.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float tile = clamp(min(iResolution.x, iResolution.y) / 6.0, 52.0, 145.0);
    vec2 id = floor(fragCoord / tile);
    vec2 p = fract(fragCoord / tile);
    float seed = fract(52.982 * fract(dot(id, vec2(0.06711, 0.00584))));
    if (fract(seed * 11.0) > 0.5)
        p.x = 1.0 - p.x;
    if (fract(seed * 23.0) > 0.5)
        p.y = 1.0 - p.y;
    float edge = length(p) - 0.98;
    if (seed < 0.25) {
        edge = abs(length(p) - 0.68) - 0.21;
    } else if (seed < 0.5) {
        edge = abs(fract(3.0 * (p.x + p.y)) - 0.5) / 4.24 - 0.044;
    } else if (seed < 0.75) {
        vec2 q = abs(p - 0.5);
        edge = max(length(q - vec2(0.5, 0)), length(q - vec2(0, 0.5))) - 0.49;
    }
    vec3 dye = seed < 0.5 ? iPalette[6] : iPalette[1];
    if (fract(seed * 7.0) < 0.33)
        dye = iPalette[3];
    float motif = 1.0 - smoothstep(-0.7 / tile, 0.7 / tile, edge);
    vec3 quilt = mix(iBackgroundColor, dye, 0.025 + 0.09 * motif);
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((quilt + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
