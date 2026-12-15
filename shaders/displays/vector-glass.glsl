// Storage-tube display. A warm or cold phosphor trace blooms around the source.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    vec3 luma = vec3(0.299, 0.587, 0.114);
    float light = smoothstep(0.35, 0.70, dot(iBackgroundColor, luma));
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4)) * src.a;
    float halo = 0.0;
    for (int i = 0; i < 8; ++i) {
        float a = float(i) * 0.785398;
        vec2 offset = vec2(cos(a), sin(a)) * (2.0 + mod(float(i), 2.0));
        vec2 tap = clamp(uv + px * offset, 0.5 * px, 1.0 - 0.5 * px);
        halo += dot(texture(iChannel0, tap).rgb - bg, luma) / 8.0;
    }
    vec3 phosphor = mix(vec3(0.26, 1.0, 0.72), vec3(0.35, 0.70, 1.0), light);
    vec3 trace = dot(src.rgb - bg, luma) * phosphor;
    vec3 screen = mix(src.rgb, bg + trace, 0.29);
    screen += halo * phosphor * mix(0.085, 0.18, light);
    screen += mix(vec3(0.0, 0.009, 0.005), vec3(0.0, -0.022, -0.066), light) * src.a;
    fragColor = vec4(mix(src.rgb, clamp(screen, 0.0, src.a), strength), src.a);
}
