// Pocket atlas: contour lines, heavier index contours and survey crosses.
const float strength = 1.0;
const float speed = 1.15; // Set to zero for the original static map.

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    vec2 p = fragCoord / 92.0;
    float t = iTime * speed * 0.025;
    float h = 3.0 * sin(p.x + 0.8 * cos(p.y + t))
            + 2.0 * cos(p.y * 1.3 - 0.7 * sin(p.x - t * 0.6))
            + 0.7 * sin(2.1 * p.x + 1.8 * p.y);
    float width = max(fwidth(h), 0.001);
    float line = 1.0 - smoothstep(0.0, width, abs(h - round(h)));
    float indexLine = 1.0 - step(0.5, mod(round(h), 4.0));
    vec2 d = abs(mod(floor(fragCoord), 128.0) - 64.0);
    float mark = (1.0 - step(1.0, min(d.x, d.y))) * (1.0 - step(5.0, max(d.x, d.y)));

    // Convert the sRGB theme to the framebuffer's linear light.
    vec3 bg = pow((iBackgroundColor + 0.055) / 1.055, vec3(2.4));
    float paper = 1.0 - smoothstep(0.006, 0.08, length(src.rgb - bg * src.a));
    vec3 pen = mix(iForegroundColor, iPalette[6], 0.55);
    float amount = line * (0.063 + 0.045 * indexLine) + 0.18 * mark;
    vec3 map = mix(iBackgroundColor, pen, amount);
    vec3 linearMap = pow((map + 0.055) / 1.055, vec3(2.4));
    fragColor = vec4(mix(src.rgb, linearMap * src.a, strength * paper), src.a);
}
