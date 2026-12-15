// Two imperfectly registered ink plates on flecked stock.
const float strength = 1.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    vec4 src = texture(iChannel0, uv);
    vec2 dx = vec2(1.0 / iResolution.x, 0.0);
    vec3 left = texture(iChannel0, max(uv - dx, dx * 0.5)).rgb;
    vec3 right = texture(iChannel0, min(uv + dx, 1.0 - dx * 0.5)).rgb;
    vec3 plates = vec3(left.r, right.g, right.b);

    float grain = fract(52.982 * fract(dot(floor(fragCoord), vec2(0.06711, 0.00584))));
    vec2 screen = fract(mat2(4.0, 3.0, -3.0, 4.0) * fragCoord / 25.0) - 0.5;
    float dots = 1.0 - smoothstep(0.10, 0.32, length(screen));
    float light = smoothstep(0.4, 0.7, dot(iBackgroundColor, vec3(0.299, 0.587, 0.114)));
    vec3 paper = mix(vec3(1.0, 0.69, 0.48), vec3(0.46, 0.21, 0.05), light);
    vec3 printColor = mix(src.rgb, plates, 0.13);
    printColor = mix(printColor, paper * src.a, 0.035 + 0.045 * dots + 0.032 * (grain - 0.5));
    fragColor = vec4(mix(src.rgb, printColor, strength), src.a);
}
