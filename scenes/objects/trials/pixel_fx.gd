@tool
extends RefCounted

const ROOT := "res://assets/art/environment16/motion/"
const LAMP := preload("res://assets/art/environment16/devices/relay.png")
const SHIELD := preload(ROOT+"shield.png")
const LOCK := preload(ROOT+"lock.png")
const ARROWS := preload(ROOT+"arrows.png")
const MARK := preload(ROOT+"marker.png")
const BRAID := preload(ROOT+"braid.png")
const SPOOL := preload(ROOT+"spool.png")
const DIAL := preload(ROOT+"dial.png")
const SPARK := preload(ROOT+"spark.png")
const LIVE := [preload(ROOT+"live0.png"),preload(ROOT+"live1.png"),preload(ROOT+"live2.png"),preload(ROOT+"live3.png")]
const QUAKE := [preload(ROOT+"quake0.png"),preload(ROOT+"quake1.png"),preload(ROOT+"quake2.png"),preload(ROOT+"quake3.png")]

static func timer(item: CanvasItem, at: Vector2, progress: float, tint: Color) -> void:
	var frame := clampi(roundi(progress*16),0,16)
	item.draw_texture_rect_region(DIAL,Rect2(at-Vector2(8,8),Vector2(16,16)),Rect2(frame*16,0,16,16),tint)

# Crop the last repeat at the precise hazard boundary.
static func band(item: CanvasItem, tex: Texture2D, foot: Vector2, width: float, tint := Color.WHITE) -> void:
	var h := tex.get_height()
	for x in range(0,ceili(width),tex.get_width()):
		var w := minf(tex.get_width(),width-x)
		item.draw_texture_rect_region(tex,Rect2(foot.x+x,foot.y-h,w,h),Rect2(0,0,w,h),tint)

static func strip(item: CanvasItem, tex: Texture2D, start: Vector2, end: Vector2, tint: Color) -> void:
	item.draw_set_transform(start,(end-start).angle())
	band(item,tex,Vector2(0,tex.get_height()*0.5),start.distance_to(end),tint)
	item.draw_set_transform(Vector2.ZERO)
