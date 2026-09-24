shader_type canvas_item;

uniform float reveal : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    // 将 UV 原点移到中心，范围变为 -0.5 到 0.5
    vec2 centered_uv = UV - vec2(0.5, 0.5);
    
    // 计算当前展开高度占整个纹理的比例
    float half_height = reveal * 0.5;
    
    // 0 或 1 的掩码
    float reveal_mask = step(abs(centered_uv.y), half_height);
    
    // RGB 直接用纹理原色
    COLOR.rgb = texture(TEXTURE, UV).rgb;
    
    // Alpha：可视区域内保持 modulate.a 原值，区域外为 0
    COLOR.a *= reveal_mask;
}