shader_type canvas_item;

uniform float reveal : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // 将 UV 原点移到中心，范围变为 -0.5 到 0.5
    vec2 centered_uv = UV - vec2(0.5, 0.5);
    
    // 计算当前展开高度占整个纹理的比例
    float half_height = reveal * 0.5;
    
    // 如果当前像素的纵向位置在展开范围外，则丢弃（透明）
    if (abs(centered_uv.y) > half_height) {
        discard;
    }
    
    // 在展开范围内的像素正常采样纹理
    COLOR = texture(TEXTURE, UV);
}