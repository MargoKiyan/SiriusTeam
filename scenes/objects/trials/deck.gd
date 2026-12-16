@tool
extends Node2D

@export var size := Vector2(96, 32):
	set(value):
		size = value
		queue_redraw()
@export_enum("Copper", "Steel", "Galvanized", "Foundry", "Ceramic") var finish := 0:
	set(value):
		finish = value
		queue_redraw()
@export var hazard_surface := false:
	set(value):
		hazard_surface = value
		queue_redraw()
@export var mark_left_edge := false:
	set(value):
		mark_left_edge = value
		queue_redraw()
@export var mark_right_edge := false:
	set(value):
		mark_right_edge = value
		queue_redraw()
@export var grip_panel := false:
	set(value):
		grip_panel = value
		queue_redraw()
@export var return_surface := false:
	set(value):
		return_surface = value
		queue_redraw()

func _draw() -> void:
	var tiles := preload("res://assets/art/environment16/atlases/masonry.png")
	for y in range(0,ceili(size.y),16):
		var row: int = [12,13,12,13,12][finish] if y==0 else [5,7,15,6,10][finish] if y==16 else 3
		if grip_panel or size.y>100: row = 6
		if return_surface: row = 4
		for x in range(0,ceili(size.x),16):
			var span := Vector2(minf(size.x-x,16),minf(size.y-y,16))
			draw_texture_rect_region(tiles,Rect2(Vector2(x,y),span),Rect2(Vector2(0,row*16),span))
	if hazard_surface or return_surface:
		for x in range(0,int(size.x),16):
			var w := minf(16,size.x-x)
			draw_texture_rect_region(preload("res://assets/art/environment16/campaign/ram.png"),Rect2(x,0,w,5),Rect2(0,4,w,5),Color.WHITE if hazard_surface else Color("85e4ff"))
	for side in [0,1]:
		if mark_left_edge if side==0 else mark_right_edge:
			draw_texture_rect_region(tiles,Rect2((size.x-12)*side,0,12,4),Rect2(0,192,12,4),Color("fff1ba"))
