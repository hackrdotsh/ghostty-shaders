// Isometric parquet. Three rhombi form each block of the repeating mosaic.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    float tile = clamp(iResolution.y / 12.0, 30.0, 76.0);
    vec2 p = fragCoord / tile;
    vec2 repeatSize = vec2(2.0, 3.0);
    vec2 a = mod(p, repeatSize) - 0.5 * repeatSize;
    vec2 b = mod(p + 0.5 * repeatSize, repeatSize) - 0.5 * repeatSize;
    vec2 q = abs(a.y) + 0.5 * abs(a.x) < 1.0 ? a : b;
    vec2 id = p - q;
    float seed = fract(dot(id, vec2(0.618, 0.347)));
    vec3 dye = seed < 0.33 ? iPalette[4] : (seed < 0.66 ? iPalette[6] : iPalette[5]);
    float side = q.y - 0.5 * abs(q.x);
    float face = side > 0.0 ? 0.035 : (q.x < 0.0 ? 0.095 : 0.16);
    float seam = min(1.0 - abs(q.x), 1.0 - abs(q.y) - 0.5 * abs(q.x));
    vec3 wood = mix(iBackgroundColor, dye, face * smoothstep(0.0, 1.2 / tile, seam));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 art = pow((wood + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, art * src.a, strength * blank), src.a);
}
