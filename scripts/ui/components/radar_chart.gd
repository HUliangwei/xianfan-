extends Control
class_name RadarChart

## 可复用的六维雷达图组件（参考角色详情页样式）
## 使用方式：
##   var radar = RadarChart.new()
##   radar.set_labels(["智", "体", "武", "骑", "统", "魅"])
##   radar.set_values([45, 60, 35, 10, 38, 50])
##   add_child(radar)

signal value_changed(index: int, value: float)

var _labels: Array[String] = ["智", "体", "武", "骑", "统", "魅"]
var _raw_values: Array[int] = [0, 0, 0, 0, 0, 0]
var max_value: float = 100.0
var _chart: Control = null
var _label_nodes: Array[Label] = []
var _data_polygon: Polygon2D = null
var _grid_polygons: Array[Polygon2D] = []


func _ready() -> void:
	custom_minimum_size = Vector2(220, 220)
	_build_chart()


func set_labels(new_labels: Array) -> void:
	_labels.clear()
	for l in new_labels:
		_labels.append(String(l))
	_rebuild()


func set_values(new_values: Array) -> void:
	_raw_values.clear()
	for i in _labels.size():
		var v: int = 0
		if i < new_values.size():
			v = int(clamp(float(new_values[i]), 0, max_value))
		_raw_values.append(v)
	_update_data_polygon()
	_update_labels()


func set_value(index: int, value: int) -> void:
	if index < 0 or index >= _raw_values.size():
		return
	_raw_values[index] = int(clamp(value, 0, max_value))
	_update_data_polygon()
	_update_labels()


func get_values() -> Array[int]:
	return _raw_values.duplicate()


func _build_chart() -> void:
	_chart = Control.new()
	_chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chart.clip_contents = true
	add_child(_chart)

	var n = _labels.size()
	var center = Vector2(110, 108)
	var max_radius = 72.0

	# 3层网格环（0.33, 0.66, 1.0）
	for ring in [0.33, 0.66, 1.0]:
		var poly = Polygon2D.new()
		var pts = PackedVector2Array()
		for i in n:
			var angle = -PI / 2.0 + TAU * float(i) / float(n)
			pts.append(center + Vector2(cos(angle), sin(angle)) * max_radius * ring)
		poly.polygon = pts
		poly.color = Color(0.45, 0.32, 0.16, 0.18)
		_chart.add_child(poly)
		_grid_polygons.append(poly)

	# 轴线
	for i in n:
		var angle = -PI / 2.0 + TAU * float(i) / float(n)
		var end_pt = center + Vector2(cos(angle), sin(angle)) * max_radius
		var line = Line2D.new()
		line.add_point(center)
		line.add_point(end_pt)
		line.default_color = Color(0.45, 0.32, 0.16, 0.25)
		line.width = 1.0
		_chart.add_child(line)

	# 数据多边形
	_data_polygon = Polygon2D.new()
	var data = PackedVector2Array()
	for i in n:
		data.append(center)
	_data_polygon.polygon = data
	_data_polygon.color = Color(0.95, 0.62, 0.2, 0.42)
	_chart.add_child(_data_polygon)

	# 标签（名+数值）
	_label_nodes.clear()
	for i in n:
		var angle = -PI / 2.0 + TAU * float(i) / float(n)
		var label = Label.new()
		label.text = "%s%d" % [_labels[i], 0]
		label.position = center + Vector2(cos(angle), sin(angle)) * (max_radius + 16.0) - Vector2(18, 8)
		label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		label.add_theme_font_size_override("font_size", 12)
		_chart.add_child(label)
		_label_nodes.append(label)


func _rebuild() -> void:
	if _chart != null:
		_chart.queue_free()
		_chart = null
	_raw_values.clear()
	for i in _labels.size():
		_raw_values.append(0)
	_build_chart()


func _update_data_polygon() -> void:
	if _data_polygon == null:
		return
	var n = _labels.size()
	var center = Vector2(110, 108)
	var max_radius = 72.0
	var data = PackedVector2Array()
	for i in n:
		var angle = -PI / 2.0 + TAU * float(i) / float(n)
		var raw: int = _raw_values[i] if i < _raw_values.size() else 0
		var ratio: float = clamp(float(raw) / max_value, 0.05, 1.0)
		data.append(center + Vector2(cos(angle), sin(angle)) * max_radius * ratio)
	_data_polygon.polygon = data


func _update_labels() -> void:
	for i in _label_nodes.size():
		if i < _labels.size() and i < _raw_values.size():
			_label_nodes[i].text = "%s%d" % [_labels[i], _raw_values[i]]
