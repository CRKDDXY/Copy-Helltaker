shader_type canvas_item;

uniform float white_blend : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // 进入时 COLOR = tex_color * modulate（已含节点的染色和透明度）
    // 保存进入时的值，作为"原始带 modulate 的颜色"
    vec4 base_color = COLOR;

    // 纯白色，但保留 base_color 的 alpha
    vec4 white_color = vec4(1.0, 1.0, 1.0, base_color.a);

    // 混合 RGB：在"带 modulate 的原色"和白色之间插值
    COLOR.rgb = mix(base_color.rgb, white_color.rgb, white_blend);

    // alpha 保持 base_color.a（即 tex_color.a * modulate.a），不动即可
    COLOR.a = base_color.a;
}