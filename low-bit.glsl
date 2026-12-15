// A 12-bit workstation palette with a tiny ordered dither matrix.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    const float bayer[16] = float[16](
         0,  8,  2, 10,
        12,  4, 14,  6,
         3, 11,  1,  9,
        15,  7, 13,  5);
    ivec2 cell = ivec2(mod(floor(fragCoord), 4.0));
    float threshold = (bayer[cell.x + 4 * cell.y] + 0.5) / 16.0;
    // Dither in display space so dark themes keep their shadow detail.
    vec3 rgb = src.rgb / max(src.a, 0.001);
    vec3 display = max(1.055 * pow(rgb, vec3(1.0 / 2.4)) - 0.055, 0.0);
    vec3 levels = floor(display * 15.0 + threshold) / 15.0;
    vec3 quantized = pow((levels + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, quantized * src.a, 0.68 * strength), src.a);
}
