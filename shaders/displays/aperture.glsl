// Aperture-grille monitor: vertical phosphor strips under gently shaded glass.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    vec2 dx = vec2(1.0 / iResolution.x, 0.0);
    vec3 beam = 0.5 * (texture(iChannel0, max(uv - dx, dx * 0.5)).rgb
                     + texture(iChannel0, min(uv + dx, 1.0 - dx * 0.5)).rgb);
    float column = mod(floor(fragCoord.x), 3.0);
    vec3 grille = 1.0 - step(0.5, abs(column - vec3(0, 1, 2)));
    vec2 p = 2.0 * uv - 1.0;
    float edge = dot(p * p, p * p);
    float light = smoothstep(0.35, 0.7, dot(iBackgroundColor, vec3(0.299, 0.587, 0.114)));
    vec3 tube = mix(src.rgb, beam, mix(0.035, 0.085, light));
    tube *= 1.0 + (grille - 0.3333) * mix(0.23, 0.12, light);
    tube *= 1.0 - 0.065 * edge;
    // Faint reflection along the top of the glass.
    tube += vec3(0.004, 0.006, 0.008) * src.a * smoothstep(0.57, 1.0, uv.y);
    fragColor = vec4(mix(src.rgb, clamp(tube, 0.0, src.a), strength), src.a);
}
