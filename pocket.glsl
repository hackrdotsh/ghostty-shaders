// A calculator LCD with the segments floating just above the reflector.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    vec2 px = 1.0 / iResolution.xy;
    vec2 offset = uv + vec2(-2.0, 2.0) * px;
    vec3 under = texture(iChannel0, clamp(offset, px * 0.5, 1.0 - px * 0.5)).rgb;
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4)) * src.a;
    float shadow = smoothstep(0.08, 0.8, length(under - bg));
    float blank = 1.0 - smoothstep(0.02, 0.35, length(src.rgb - bg));

    vec3 luma = vec3(0.299, 0.587, 0.114);
    float light = smoothstep(0.35, 0.7, dot(iBackgroundColor, luma));
    vec3 glass = mix(vec3(0.025, 0.09, 0.08), vec3(0.62, 0.72, 0.39), light);
    vec3 ink = mix(vec3(0.64, 1.0, 0.82), vec3(0.08, 0.19, 0.14), light);
    vec2 cell = mod(floor(fragCoord), 4.0);
    float seam = step(3.0, max(cell.x, cell.y));
    float coverage = smoothstep(0.0, 0.85, length(src.rgb - bg));
    vec3 lcd = mix(src.rgb, ink * src.a, 0.17 * coverage);
    vec3 backing = glass * (1.0 - 0.25 * shadow - 0.10 * seam);
    lcd = mix(lcd, mix(src.rgb, backing * src.a, 0.32), blank);
    fragColor = vec4(mix(src.rgb, lcd, strength), src.a);
}
