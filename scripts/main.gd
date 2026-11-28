extends Control
class_name LumaAudio

const SAMPLE_RATE := 44100.0
const BUFFER_LENGTH := 0.12
const TAU_F := 6.28318530718

var is_playing := false
var audio_player: AudioStreamPlayer
var generator: AudioStreamGeneratorPlayback
var phase := 0.0
var sample_clock := 0.0
var master_volume := 0.16
var tempo := 82.0
var energy := 0.35
var warmth := 0.58
var movement := 0.28
var active_layers := {
	"pad": true,
	"keys": true,
	"bass": true,
	"texture": false,
	"pulse": false
}
var layer_levels := {
	"pad": 0.55,
	"keys": 0.32,
	"bass": 0.22,
	"texture": 0.12,
	"pulse": 0.18
}
var frequencies := [110.0, 130.81, 164.81, 196.0]
var current_preset := "Dreamy"
var status_label: Label
var play_button: Button
var visualizer: Control
var export_button: Button
var _ui_theme: Theme

func _ready() -> void:
	_build_theme()
	_build_interface()
	_setup_audio()
	set_process(true)

func _process(_delta: float) -> void:
	if is_playing and generator != null:
		_fill_audio_buffer()
	if visualizer != null:
		visualizer.queue_redraw()

func _build_theme() -> void:
	_ui_theme = Theme.new()
	_ui_theme.default_font_size = 14
	_ui_theme.set_color("font_color", "Label", Color("#dce2ec"))
	_ui_theme.set_color("font_color", "Button", Color("#e8edf5"))
	_ui_theme.set_color("font_hover_color", "Button", Color.WHITE)
	_ui_theme.set_color("font_pressed_color", "Button", Color.WHITE)
	_ui_theme.set_color("font_color", "LineEdit", Color("#e8edf5"))
	_ui_theme.set_color("font_color", "OptionButton", Color("#e8edf5"))
	_ui_theme.set_color("font_color", "CheckBox", Color("#dce2ec"))
	_ui_theme.set_color("font_color", "HSlider", Color("#dce2ec"))
	_ui_theme.set_stylebox("panel", "PanelContainer", _style(Color("#111722"), 12, Color("#202a39"), 1))
	_ui_theme.set_stylebox("normal", "Button", _style(Color("#202a38"), 8))
	_ui_theme.set_stylebox("hover", "Button", _style(Color("#2a3749"), 8))
	_ui_theme.set_stylebox("pressed", "Button", _style(Color("#34465d"), 8))
	_ui_theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	_ui_theme.set_stylebox("normal", "LineEdit", _style(Color("#151e2b"), 7, Color("#293548"), 1))
	_ui_theme.set_stylebox("slider", "HSlider", _style(Color("#273244"), 4))
	_ui_theme.set_stylebox("grabber_area", "HSlider", _style(Color("#7b9ac4"), 4))
	theme = _ui_theme

func _style(bg: Color, radius: int, border: Color = Color.TRANSPARENT, border_size: int = 0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	box.border_color = border
	box.border_width_left = border_size
	box.border_width_right = border_size
	box.border_width_top = border_size
	box.border_width_bottom = border_size
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 9
	box.content_margin_bottom = 9
	return box

func _build_interface() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 0)
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var header := _panel(Color("#0c111a"), 0)
	header.custom_minimum_size.y = 68
	root.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.alignment = BoxContainer.ALIGNMENT_CENTER
	header_row.add_theme_constant_override("separation", 18)
	header.add_child(header_row)
	_pad(header_row, 22, 16, 22, 16)
	var brand := Label.new()
	brand.text = "luma"
	brand.add_theme_font_size_override("font_size", 25)
	brand.add_theme_color_override("font_color", Color("#f0f4fb"))
	header_row.add_child(brand)
	var subbrand := Label.new()
	subbrand.text = "A M B I E N T   S T U D I O"
	subbrand.add_theme_font_size_override("font_size", 10)
	subbrand.add_theme_color_override("font_color", Color("#8290a5"))
	header_row.add_child(subbrand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	status_label = Label.new()
	status_label.text = "●  READY TO CREATE"
	status_label.add_theme_color_override("font_color", Color("#8da995"))
	status_label.add_theme_font_size_override("font_size", 11)
	header_row.add_child(status_label)
	var export_btn := Button.new()
	export_btn.text = "Export WAV"
	export_btn.pressed.connect(_export_wav)
	header_row.add_child(export_btn)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 0)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)

	var sidebar := _panel(Color("#111722"), 0)
	sidebar.custom_minimum_size.x = 286
	body.add_child(sidebar)
	var side_col := VBoxContainer.new()
	side_col.add_theme_constant_override("separation", 18)
	sidebar.add_child(side_col)
	_pad(side_col, 20, 22, 20, 20)
	_section_title(side_col, "ATMOSPHERE")
	var preset_grid := GridContainer.new()
	preset_grid.columns = 2
	preset_grid.add_theme_constant_override("h_separation", 8)
	preset_grid.add_theme_constant_override("v_separation", 8)
	side_col.add_child(preset_grid)
	for preset in ["Dreamy", "Melancholic", "Mysterious", "Peaceful"]:
		var preset_button := Button.new()
		preset_button.text = preset
		preset_button.custom_minimum_size = Vector2(112, 42)
		preset_button.pressed.connect(_apply_preset.bind(preset))
		preset_grid.add_child(preset_button)
	_section_title(side_col, "CHARACTER")
	_add_slider(side_col, "Energy", energy, 0.0, 1.0, func(v): energy = v)
	_add_slider(side_col, "Warmth", warmth, 0.0, 1.0, func(v): warmth = v)
	_add_slider(side_col, "Movement", movement, 0.0, 1.0, func(v): movement = v)
	_section_title(side_col, "PROJECT")
	_add_slider(side_col, "Tempo", tempo, 55.0, 130.0, func(v): tempo = v, " BPM")
	_add_slider(side_col, "Master level", master_volume, 0.0, 0.35, func(v): master_volume = v)

	var workspace := VBoxContainer.new()
	workspace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	workspace.add_theme_constant_override("separation", 0)
	body.add_child(workspace)

	var title_area := VBoxContainer.new()
	title_area.add_theme_constant_override("separation", 5)
	workspace.add_child(title_area)
	_pad(title_area, 34, 30, 34, 20)
	var heading := Label.new()
	heading.text = "Shape a feeling."
	heading.add_theme_font_size_override("font_size", 30)
	heading.add_theme_color_override("font_color", Color("#f0f4fb"))
	title_area.add_child(heading)
	var description := Label.new()
	description.text = "Build a gentle soundscape, one layer at a time."
	description.add_theme_color_override("font_color", Color("#8997aa"))
	title_area.add_child(description)

	var canvas_panel := _panel(Color("#0f1621"), 14)
	canvas_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workspace.add_child(canvas_panel)
	_pad(canvas_panel, 26, 22, 26, 22)
	var canvas_col := VBoxContainer.new()
	canvas_col.add_theme_constant_override("separation", 18)
	canvas_panel.add_child(canvas_col)
	var canvas_header := HBoxContainer.new()
	canvas_col.add_child(canvas_header)
	_section_title(canvas_header, "SOUND LAYERS")
	var canvas_spacer := Control.new()
	canvas_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_header.add_child(canvas_spacer)
	var hint := Label.new()
	hint.text = "Toggle layers and shape their presence"
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color("#7d8ba0"))
	canvas_header.add_child(hint)

	_add_layer(canvas_col, "pad", "Ambient pad", "A soft harmonic bed that fills the space.", "01")
	_add_layer(canvas_col, "keys", "Soft keys", "Slow, gentle notes above the atmosphere.", "02")
	_add_layer(canvas_col, "bass", "Deep bass", "A low foundation with very little movement.", "03")
	_add_layer(canvas_col, "texture", "Texture", "A subtle layer of filtered noise.", "04")
	_add_layer(canvas_col, "pulse", "Soft pulse", "A quiet rhythmic throb to add motion.", "05")

	var visual_panel := _panel(Color("#111a27"), 12)
	visual_panel.custom_minimum_size.y = 150
	canvas_col.add_child(visual_panel)
	visualizer = Control.new()
	visualizer.custom_minimum_size.y = 130
	visual_panel.add_child(visualizer)
	visualizer.draw.connect(_draw_visualizer)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	workspace.add_child(footer)
	_pad(footer, 26, 18, 26, 20)
	play_button = Button.new()
	play_button.text = "▶   Play preview"
	play_button.custom_minimum_size = Vector2(170, 48)
	play_button.pressed.connect(_toggle_playback)
	footer.add_child(play_button)
	var footer_note := Label.new()
	footer_note.text = "Preview is generated live. Export creates a short WAV sketch."
	footer_note.add_theme_color_override("font_color", Color("#7d8ba0"))
	footer_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(footer_note)

func _panel(color: Color, radius: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(color, radius, Color("#202a39"), 1))
	return panel

func _pad(control: Control, left: int, top: int, right: int, bottom: int) -> void:
	control.add_theme_constant_override("margin_left", left)
	control.add_theme_constant_override("margin_top", top)
	control.add_theme_constant_override("margin_right", right)
	control.add_theme_constant_override("margin_bottom", bottom)

func _section_title(parent: Node, text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("#8494aa"))
	parent.add_child(label)

func _add_slider(parent: VBoxContainer, title: String, initial: float, minimum: float, maximum: float, callback: Callable, suffix: String = "") -> void:
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation", 4)
	parent.add_child(group)
	var row := HBoxContainer.new()
	group.add_child(row)
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", Color("#cbd4e1"))
	row.add_child(label)
	var value_label := Label.new()
	value_label.text = str(roundi(initial)) + suffix
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value_label.add_theme_color_override("font_color", Color("#8292a8"))
	row.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = 1.0 if suffix != "" else 0.01
	slider.value = initial
	group.add_child(slider)
	slider.value_changed.connect(func(value: float):
		callback.call(value)
		value_label.text = str(roundi(value)) + suffix
	)

func _add_layer(parent: VBoxContainer, key: String, title: String, description: String, number: String) -> void:
	var panel := _panel(Color("#151f2d"), 9)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var toggle := CheckBox.new()
	toggle.button_pressed = active_layers[key]
	toggle.toggled.connect(func(enabled: bool): active_layers[key] = enabled)
	row.add_child(toggle)
	var labels := VBoxContainer.new()
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.add_theme_constant_override("separation", 3)
	row.add_child(labels)
	var name_label := Label.new()
	name_label.text = number + "   " + title
	name_label.add_theme_color_override("font_color", Color("#e0e7f1"))
	labels.add_child(name_label)
	var desc := Label.new()
	desc.text = description
	desc.add_theme_font_size_override("font_size", 11)
	desc.add_theme_color_override("font_color", Color("#8290a4"))
	labels.add_child(desc)
	var level := HSlider.new()
	level.custom_minimum_size.x = 100
	level.min_value = 0.0
	level.max_value = 1.0
	level.step = 0.01
	level.value = layer_levels[key]
	level.value_changed.connect(func(value: float): layer_levels[key] = value)
	row.add_child(level)

func _setup_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = SAMPLE_RATE
	stream.buffer_length = BUFFER_LENGTH
	audio_player.stream = stream
	audio_player.volume_db = 0.0
	add_child(audio_player)

func _toggle_playback() -> void:
	if is_playing:
		is_playing = false
		audio_player.stop()
		generator = null
		play_button.text = "▶   Play preview"
		status_label.text = "●  PAUSED"
		return
	audio_player.play()
	generator = audio_player.get_stream_playback() as AudioStreamGeneratorPlayback
	is_playing = true
	play_button.text = "Ⅱ   Pause preview"
	status_label.text = "●  PLAYING"
	_fill_audio_buffer()

func _fill_audio_buffer() -> void:
	if generator == null:
		return
	var frames := generator.get_frames_available()
	for i in range(frames):
		var t := sample_clock
		var beat := sin(t * TAU_F * (tempo / 60.0) * 0.5)
		var chord_index := int(floor(t / 8.0)) % 4
		var root_frequency: float = frequencies[chord_index]
		var left := 0.0
		var right := 0.0
		if active_layers["pad"]:
			var pad_amp: float = layer_levels["pad"] * (0.045 + energy * 0.025)
			var pad := sin(TAU_F * root_frequency * t) * 0.42
			pad += sin(TAU_F * root_frequency * 1.25 * t + 0.3) * 0.24
			pad += sin(TAU_F * root_frequency * 1.5 * t + 0.7) * 0.18
			left += pad * pad_amp
			right += pad * pad_amp * 0.94
		if active_layers["keys"]:
			var key_envelope := pow(maxf(0.0, sin(t * 0.42)), 2.0)
			var keys := sin(TAU_F * root_frequency * 2.0 * t) * key_envelope
			keys += sin(TAU_F * root_frequency * 2.5 * t + 0.2) * key_envelope * 0.35
			left += keys * layer_levels["keys"] * 0.035
			right += keys * layer_levels["keys"] * 0.031
		if active_layers["bass"]:
			var bass := sin(TAU_F * (root_frequency * 0.5) * t)
			left += bass * layer_levels["bass"] * 0.055
			right += bass * layer_levels["bass"] * 0.052
		if active_layers["pulse"]:
			var pulse := maxf(0.0, sin(TAU_F * tempo / 60.0 * t)) * 0.5
			left += pulse * layer_levels["pulse"] * movement * 0.025
			right += pulse * layer_levels["pulse"] * movement * 0.023
		if active_layers["texture"]:
			var noise := sin(t * 1291.7) * sin(t * 337.1) * 0.012
			left += noise * layer_levels["texture"] * (0.5 + warmth)
			right += noise * layer_levels["texture"] * (0.48 + warmth)
		var frame := Vector2(left, right) * master_volume * 5.0
		generator.push_frame(frame)
		sample_clock += 1.0 / SAMPLE_RATE

func _apply_preset(preset: String) -> void:
	current_preset = preset
	match preset:
		"Dreamy":
			energy = 0.25
			warmth = 0.7
			movement = 0.25
			tempo = 76.0
			active_layers = {"pad": true, "keys": true, "bass": false, "texture": true, "pulse": false}
		"Melancholic":
			energy = 0.3
			warmth = 0.42
			movement = 0.18
			tempo = 68.0
			active_layers = {"pad": true, "keys": true, "bass": true, "texture": false, "pulse": false}
		"Mysterious":
			energy = 0.42
			warmth = 0.25
			movement = 0.38
			tempo = 88.0
			active_layers = {"pad": true, "keys": false, "bass": true, "texture": true, "pulse": true}
		"Peaceful":
			energy = 0.16
			warmth = 0.8
			movement = 0.12
			tempo = 72.0
			active_layers = {"pad": true, "keys": true, "bass": false, "texture": false, "pulse": false}
	status_label.text = "●  " + preset.to_upper() + " PRESET"
	# Update the visible layer checkboxes after changing the preset.
	for child in get_tree().get_nodes_in_group("layer_toggle"):
		pass

func _draw_visualizer() -> void:
	if visualizer == null:
		return
	var size := visualizer.size
	var center_y := size.y * 0.5
	var count := 72
	for i in range(count):
		var x := 18.0 + float(i) * (size.x - 36.0) / float(count)
		var envelope := 0.18 + 0.82 * absf(sin(float(i) * 0.17 + sample_clock * 0.35))
		var height := (10.0 + energy * 38.0) * envelope
		if not is_playing:
			height *= 0.45
		visualizer.draw_rect(Rect2(x, center_y - height * 0.5, 3.0, height), Color("#718cac").lerp(Color("#b4c9e5"), envelope, 0.6), true)

func _export_wav() -> void:
	status_label.text = "●  RENDERING WAV..."
	var sample_count := int(SAMPLE_RATE * 20.0)
	var data := PackedByteArray()
	data.resize(sample_count * 4)
	var write_index := 0
	var export_time := 0.0
	for i in range(sample_count):
		var chord := int(floor(export_time / 8.0)) % 4
		var root_frequency: float = frequencies[chord]
		var sample := 0.0
		if active_layers["pad"]:
			sample += sin(TAU_F * root_frequency * export_time) * 0.035 * layer_levels["pad"]
			sample += sin(TAU_F * root_frequency * 1.5 * export_time) * 0.012 * layer_levels["pad"]
		if active_layers["keys"]:
			sample += sin(TAU_F * root_frequency * 2.0 * export_time) * 0.025 * layer_levels["keys"] * pow(maxf(0.0, sin(export_time * 0.42)), 2.0)
		if active_layers["bass"]:
			sample += sin(TAU_F * root_frequency * 0.5 * export_time) * 0.035 * layer_levels["bass"]
		if active_layers["pulse"]:
			sample += maxf(0.0, sin(TAU_F * tempo / 60.0 * export_time)) * 0.015 * layer_levels["pulse"] * movement
		if active_layers["texture"]:
			sample += sin(export_time * 1291.7) * sin(export_time * 337.1) * 0.006 * layer_levels["texture"]
		var fade := minf(1.0, float(i) / (SAMPLE_RATE * 0.8)) * minf(1.0, float(sample_count - i) / (SAMPLE_RATE * 1.5))
		var value := clampf(sample * master_volume * 5.0 * fade, -1.0, 1.0)
		var packed := int(value * 32767.0)
		data.encode_s16(write_index, packed)
		data.encode_s16(write_index + 2, packed)
		write_index += 4
		export_time += 1.0 / SAMPLE_RATE
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = int(SAMPLE_RATE)
	wav.stereo = true
	wav.data = data
	var save_path := "user://luma_sketch.wav"
	var error := wav.save_to_wav(save_path)
	if error == OK:
		status_label.text = "●  EXPORTED: " + save_path
	else:
		status_label.text = "●  EXPORT FAILED"
