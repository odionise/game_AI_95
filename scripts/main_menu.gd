class_name MainMenu
extends Control

signal start_game_requested

@onready var main_card: PanelContainer = %MainCard
@onready var stats_card: PanelContainer = %StatsCard
@onready var tutorial_panel: PanelContainer = %TutorialPanel
@onready var settings_panel: PanelContainer = %SettingsPanel
@onready var tutorial_overlay: ColorRect = %TutorialOverlay
@onready var settings_overlay: ColorRect = %SettingsOverlay
@onready var best_label: Label = %BestLabel
@onready var total_points_label: Label = %TotalPointsLabel
@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var master_value: Label = %MasterValue
@onready var music_value: Label = %MusicValue
@onready var sfx_value: Label = %SfxValue

var start_after_tutorial := false


func _ready() -> void:
	_style_interface()
	_connect_buttons()
	_load_saved_values()
	%StartButton.grab_focus()


func _style_interface() -> void:
	UIStyle.style_panel(main_card)
	UIStyle.style_panel(stats_card, true)
	UIStyle.style_panel(tutorial_panel)
	UIStyle.style_panel(settings_panel)
	UIStyle.style_button(%StartButton, true)
	UIStyle.style_button(%HowToButton)
	UIStyle.style_button(%SettingsButton)
	UIStyle.style_button(%TutorialCloseButton, true)
	UIStyle.style_button(%SettingsCloseButton, true)


func _connect_buttons() -> void:
	%StartButton.pressed.connect(_on_start_pressed)
	%HowToButton.pressed.connect(_on_how_to_pressed)
	%SettingsButton.pressed.connect(_on_settings_pressed)
	%TutorialCloseButton.pressed.connect(_on_tutorial_closed)
	%SettingsCloseButton.pressed.connect(_on_settings_closed)
	master_slider.value_changed.connect(_on_volume_changed.bind("master"))
	music_slider.value_changed.connect(_on_volume_changed.bind("music"))
	sfx_slider.value_changed.connect(_on_volume_changed.bind("sfx"))


func _load_saved_values() -> void:
	best_label.text = "РЕКОРД  %.2f км" % (SaveManager.get_best_distance_m() / 1000.0)
	total_points_label.text = "НАКОПЛЕНО  %d" % SaveManager.get_total_points()
	master_slider.value = SaveManager.get_audio_value("master") * 100.0
	music_slider.value = SaveManager.get_audio_value("music") * 100.0
	sfx_slider.value = SaveManager.get_audio_value("sfx") * 100.0
	_refresh_volume_labels()


func _on_start_pressed() -> void:
	if not SaveManager.is_tutorial_seen():
		start_after_tutorial = true
		tutorial_overlay.visible = true
		%TutorialCloseButton.grab_focus()
		return
	start_game_requested.emit()


func _on_how_to_pressed() -> void:
	start_after_tutorial = false
	tutorial_overlay.visible = true
	%TutorialCloseButton.grab_focus()


func _on_tutorial_closed() -> void:
	tutorial_overlay.visible = false
	SaveManager.mark_tutorial_seen()
	if start_after_tutorial:
		start_after_tutorial = false
		start_game_requested.emit()
	else:
		%HowToButton.grab_focus()


func _on_settings_pressed() -> void:
	settings_overlay.visible = true
	%SettingsCloseButton.grab_focus()


func _on_settings_closed() -> void:
	settings_overlay.visible = false
	SaveManager.save_data()
	%SettingsButton.grab_focus()


func _on_volume_changed(value: float, bus_name: String) -> void:
	SaveManager.set_audio_value(bus_name, value / 100.0)
	_refresh_volume_labels()


func _refresh_volume_labels() -> void:
	master_value.text = "%d%%" % roundi(master_slider.value)
	music_value.text = "%d%%" % roundi(music_slider.value)
	sfx_value.text = "%d%%" % roundi(sfx_slider.value)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if settings_overlay.visible:
		_on_settings_closed()
		get_viewport().set_input_as_handled()
	elif tutorial_overlay.visible:
		start_after_tutorial = false
		_on_tutorial_closed()
		get_viewport().set_input_as_handled()
