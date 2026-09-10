class_name MathHelper

# 随机值去除中间段落
static func randf_no_middle(lo: float, hi: float, mid_lo: float, mid_hi: float) -> float:
	if randf() < 0.5:
		return randf_range(lo, mid_lo)
	return randf_range(mid_hi, hi)
