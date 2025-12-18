class_name UnitSelectionUI
extends Control

# ---------------------------------------------------------
# 유닛 선택 UI (Unit Selection UI)
# "깔끔하고 고전적인(Old)" 느낌의 UI를 코드로 생성합니다.
# ---------------------------------------------------------

signal start_game_requested(selected_units)

var available_units = [] # Load from resources
var selected_units = [] # Array of UnitData
var current_cost = 0
var max_cost = 1000

# UI Nodes
var panel_bg: Panel
var scroll_container: ScrollContainer
var vbox_units: VBoxContainer
var lbl_cost: Label
var btn_start: Button
var list_selected: VBoxContainer

func _ready():
	# 1. UI 스타일 및 레이아웃 설정
	_setup_ui_layout()
	
	# 2. 유닛 데이터 로드
	_load_available_units()
	
	# 3. UI 업데이트
	_update_ui()

func initialize(cost_limit: int):
	max_cost = cost_limit
	_update_cost_label()

# ---------------------------------------------------------
# UI 생성 (Code-based Layout)
# ---------------------------------------------------------
func _setup_ui_layout():
	# 전체 배경 (고전적인 어두운 갈색 톤)
	panel_bg = Panel.new()
	panel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var style_bg = StyleBoxFlat.new()
	style_bg.bg_color = Color(0.15, 0.12, 0.1, 1.0) # Dark Brown
	panel_bg.add_theme_stylebox_override("panel", style_bg)
	add_child(panel_bg)
	
	# 제목
	var lbl_title = Label.new()
	lbl_title.text = "Army Recruitment"
	lbl_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_title.position.y = 20
	lbl_title.add_theme_font_size_override("font_size", 32)
	lbl_title.modulate = Color(0.9, 0.8, 0.6) # Parchment color
	panel_bg.add_child(lbl_title)

	# --- 왼쪽: 사용 가능한 유닛 목록 ---
	scroll_container = ScrollContainer.new()
	scroll_container.position = Vector2(50, 100)
	scroll_container.size = Vector2(400, 500)
	panel_bg.add_child(scroll_container)
	
	vbox_units = VBoxContainer.new()
	scroll_container.add_child(vbox_units)

	# --- 오른쪽: 선택된 유닛 목록 ---
	var lbl_selected = Label.new()
	lbl_selected.text = "Selected Units"
	lbl_selected.position = Vector2(600, 70)
	lbl_selected.add_theme_font_size_override("font_size", 24)
	panel_bg.add_child(lbl_selected)
	
	var scroll_selected = ScrollContainer.new()
	scroll_selected.position = Vector2(600, 100)
	scroll_selected.size = Vector2(400, 400)
	# 배경 스타일
	var style_sel = StyleBoxFlat.new()
	style_sel.bg_color = Color(0.1, 0.1, 0.1, 0.5)
	scroll_selected.add_theme_stylebox_override("panel", style_sel)
	panel_bg.add_child(scroll_selected)
	
	list_selected = VBoxContainer.new()
	scroll_selected.add_child(list_selected)

	# --- 하단: 코스트 및 시작 버튼 ---
	lbl_cost = Label.new()
	lbl_cost.position = Vector2(600, 520)
	lbl_cost.add_theme_font_size_override("font_size", 24)
	panel_bg.add_child(lbl_cost)
	
	btn_start = Button.new()
	btn_start.text = "March to Battle"
	btn_start.position = Vector2(600, 580)
	btn_start.size = Vector2(200, 60)
	btn_start.pressed.connect(_on_start_pressed)
	# 버튼 스타일
	var style_btn = StyleBoxFlat.new()
	style_btn.bg_color = Color(0.3, 0.2, 0.1)
	style_btn.border_width_bottom = 4
	style_btn.border_color = Color(0.1, 0.05, 0.0)
	btn_start.add_theme_stylebox_override("normal", style_btn)
	
	panel_bg.add_child(btn_start)

# ---------------------------------------------------------
# 데이터 로직
# ---------------------------------------------------------
func _load_available_units():
	# resources/units/ 폴더에서 .tres 파일 로드
	var dir = DirAccess.open("res://resources/units/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var unit_data = load("res://resources/units/" + file_name)
				if unit_data is UnitData:
					available_units.append(unit_data)
			file_name = dir.get_next()
	
	# 이름순 정렬
	available_units.sort_custom(func(a, b): return a.unit_name < b.unit_name)
	
	# UI 생성
	for u in available_units:
		_create_unit_button(u)

func _create_unit_button(data: UnitData):
	var btn = Button.new()
	btn.text = data.unit_name + " (" + str(data.cost) + " G)"
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.icon = data.icon
	btn.expand_icon = true
	# 아이콘 크기 제한 로직이 필요할 수 있음
	
	# 스타일
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.18, 0.15, 1.0)
	style.set_content_margin_all(10)
	btn.add_theme_stylebox_override("normal", style)
	
	btn.pressed.connect(func(): _on_unit_selected(data))
	vbox_units.add_child(btn)

func _on_unit_selected(data: UnitData):
	if current_cost + data.cost > max_cost:
		# TODO: 시각적 경고 (붉은색 깜빡임 등)
		return
		
	selected_units.append(data)
	current_cost += data.cost
	
	# 선택된 목록에 추가
	var item = Label.new()
	item.text = "- " + data.unit_name
	list_selected.add_child(item)
	
	_update_cost_label()

func _update_cost_label():
	lbl_cost.text = "War Funds: " + str(current_cost) + " / " + str(max_cost)
	if current_cost > max_cost:
		lbl_cost.modulate = Color.RED
		btn_start.disabled = true
	else:
		lbl_cost.modulate = Color.WHITE
		btn_start.disabled = false

func _on_start_pressed():
	# 최소 1기 이상, (추후 왕 포함 조건 등 추가 가능)
	if selected_units.size() > 0:
		emit_signal("start_game_requested", selected_units)
		self.visible = false
