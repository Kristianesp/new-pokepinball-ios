// A picture of the frontend's (premultiplied) on the machine's backglass, as
// a screen of finer pixels than the LED panel under it: the shop and the
// evolution choice (fe_board.c). vNormal.xy, the place on the panel, in LEDs.
#include "table_block.glsl"
#include "table_inputs.glsl"
void main() {
    MED vec4 c = texture(uTex0, vUv);
    // Its pixels, four to a LED, while each has enough of the scene's to be
    // seen without beating against them.
    vec2 p = vNormal.xy * 4.0, w = fwidth(p);
    vec2 f = abs(fract(p) - 0.5);
    MED float seam = max(smoothstep(0.3, 0.5, f.x), smoothstep(0.3, 0.5, f.y));
    c.rgb *= 1.0 - 0.12 * seam * smoothstep(0.4, 0.2, max(w.x, w.y));
    // A little less light towards the corners, as the LED panel's.
    MED vec2 off = (vNormal.xy - uDisplay.xy) * uDisplay.zw;
    c.rgb *= 1.0 - 0.18 * smoothstep(0.6, 1.9, dot(off, off));
    fragColour = vec4(c.rgb * SCENE_SCALE, c.a) * uMaterial.a;
}
