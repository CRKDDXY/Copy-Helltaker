shader_type canvas_item;

// 导出一个混合参数，范围0~1
uniform float white_blend : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // 获取原始纹理颜色
    vec4 tex_color = texture(TEXTURE, UV);
    
    // 如果透明度为0（完全透明），直接输出原始颜色，不做任何处理
    if (tex_color.a == 0.0) {
        COLOR = tex_color;
    }
    
    // 纯白色（保留原始透明度）
    vec4 white_color = vec4(1.0, 1.0, 1.0, tex_color.a);
    
    // 根据 white_blend 混合原始颜色和白色
    COLOR = mix(tex_color, white_color, white_blend);
}