// A three-pixel landscape out the window. Sun by day, crescent by night.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    vec2 size = iResolution.xy / 3.0;
    vec2 p = floor(fragCoord / 3.0);
    float day = smoothstep(0.35, 0.7, dot(iBackgroundColor, vec3(0.299, 0.587, 0.114)));
    vec3 sky = mix(iPalette[5], iPalette[3], day);
    vec3 hill = mix(iForegroundColor, iPalette[4], 0.6);
    float horizon = min(44.0, size.y * 0.18);
    float farRidge = horizon * (0.70 + 0.16 * sin(p.x * 0.056)
                        + 0.10 * cos(p.x * 0.13) + 0.035 * sin(p.x * 0.41));
    float nearRidge = horizon * (0.34 + 0.14 * cos(p.x * 0.074) + 0.05 * sin(p.x * 0.23));
    vec3 scene = mix(iBackgroundColor, sky, 0.10 * (1.0 - smoothstep(0.0, 2.4 * horizon, p.y)));

    float r = min(13.0, min(size.x, size.y) * 0.07);
    vec2 q = p - floor(vec2(size.x * 0.82, horizon + r * 0.55));
    float disc = (1.0 - step(r, length(q))) * mix(step(r, length(q - r * vec2(0.46, 0.23))), 1.0, day);
    float star = step(0.997, fract(52.982 * fract(dot(p, vec2(0.06711, 0.00584)))));
    scene = mix(scene, mix(iForegroundColor, iPalette[1], day), disc * 0.22 + star * 0.20 * (1.0 - day));
    scene = mix(scene, hill, 0.10 * step(p.y, farRidge));
    scene = mix(scene, hill, 0.12 * step(p.y, nearRidge));

    // Theme colors are sRGB; Ghostty samples the framebuffer in linear light.
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    vec3 linearScene = pow((scene + 0.055) / 1.055, vec3(2.4));
    float blank = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    fragColor = vec4(mix(src.rgb, linearScene * src.a, blank * strength), src.a);
}
