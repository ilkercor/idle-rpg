extends Node2D

# Pair the bend below the house with a strip of the meadow's existing dirt road.
# Each row gives the world centre and the corresponding texture centre.
const ROAD := [
	Vector4(256,408,702,540), Vector4(267,432,719,557),
	Vector4(294,453,742,574), Vector4(332,474,760,595),
	Vector4(360,500,752,615), Vector4(374,530,734,638),
	Vector4(376,562,723,659), Vector4(365,597,732,688),
	Vector4(349,632,751,711), Vector4(341,665,760,736),
	Vector4(344,697,748,762), Vector4(345,728,757,790),
	Vector4(334,757,761,815), Vector4(312,778,745,845),
	Vector4(284,791,728,872), Vector4(253,795,724,898),
	Vector4(218,794,715,918), Vector4(169,791,715,935)]
const OFFSETS := [-40,-30,30,40]

func _draw() -> void:
	var texture: Texture2D = get_parent().texture
	var vertices := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in ROAD.size():
		var row: Vector4 = ROAD[i]
		var tangent: Vector4 = ROAD[mini(i+1,ROAD.size()-1)] - ROAD[maxi(0,i-1)]
		var normal := Vector2(tangent.y,-tangent.x).normalized()
		var uv_normal := Vector2(tangent.w,-tangent.z*0.65).normalized()
		for j in OFFSETS.size():
			var offset: int = OFFSETS[j]
			var point := Vector2(row.x,row.y) + normal*offset
			var n := vertices.size()
			vertices.append(point)
			uvs.append((Vector2(row.z,row.w)+uv_normal*offset)/texture.get_size())
			var edge := absi(offset)==40 or i==0 or i==ROAD.size()-1
			colors.append(Color(1,1,1,0 if edge else 1))
			if i>0 and j>0:
				indices.append_array([n-5,n-4,n,n-5,n,n-1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indices,vertices,colors,uvs,PackedInt32Array(),PackedFloat32Array(),texture.get_rid())
