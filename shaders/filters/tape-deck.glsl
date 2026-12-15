// Composite video: the color signal trails the sharper brightness signal.
const float strength = 1.0;
const float speed = 1.15;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    float t = iTime * speed;
    float y = floor(fragCoord.y);
    vec2 dx = vec2(1.0 / iResolution.x, 0);
    float drift = 0.45 * sin(y * 0.053 + t * 0.6);
    vec3 nearTap = texture(iChannel0, max(uv - dx * (1.0 + drift), 0.5 * dx)).rgb;
    vec3 farTap = texture(iChannel0, max(uv - dx * (3.0 + drift), 0.5 * dx)).rgb;
    vec3 delay = mix(nearTap, farTap, 0.32) - src.rgb;
    vec3 luma = vec3(0.299, 0.587, 0.114);
    vec3 video = src.rgb + 0.32 * (delay - dot(delay, luma)) + 0.045 * delay;
    // Slow head-switching band with a fixed grain pattern, no frame jitter.
    float band = fract(uv.y + t * 0.034) - 0.5;
    float noise = fract(52.982 * fract(dot(floor(fragCoord), vec2(0.06711, 0.00584))));
    float light = smoothstep(0.35, 0.70, dot(iBackgroundColor, luma));
    float grain = (0.28 + noise) * (0.30 + exp(-band * band * 430.0));
    video += grain * mix(0.008, -0.043, light) * src.a;
    video *= 0.98 + 0.02 * cos(y * 2.0944);
    fragColor = vec4(mix(src.rgb, clamp(video, 0.0, src.a), strength), src.a);
}
