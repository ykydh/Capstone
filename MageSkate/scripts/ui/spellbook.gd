## Pause-overlay that lists the player's spells, one page per spell.
##
## Self-contained: drop scenes/ui/spellbook.tscn into any gameplay scene.
## Press the toggle key (Tab by default) or click the top-right button to open;
## Tab, Esc or the Close button closes it.
## Left/right (or the buttons) flip pages. The game is paused while open.
class_name Spellbook
extends CanvasLayer

signal opened()
signal closed()

@export var toggle_key: Key = KEY_TAB
## Every SpellInfo (.tres) in this folder gets a page, in file-name order.
@export_dir var spells_dir := "res://resources/spells"

var spells: Array[SpellInfo] = []
var page := 0

var _was_paused := false

@onready var _overlay: Control = %Overlay
@onready var _open_button: Button = %OpenButton
@onready var _sigil: SigilView = %SigilView
@onready var _spell_name: Label = %SpellName
@onready var _effect: Label = %EffectText
@onready var _preview_viewport: SubViewport = %PreviewViewport
@onready var _no_preview: Label = %NoPreview
@onready var _page_label: Label = %PageLabel


func _ready() -> void:
	# Keep running while the rest of the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay.visible = false
	_open_button.pressed.connect(open)
	%PrevButton.pressed.connect(flip.bind(-1))
	%NextButton.pressed.connect(flip.bind(1))
	%CloseButton.pressed.connect(close)
	load_spells()


func load_spells() -> void:
	spells.clear()
	var files := Array(ResourceLoader.list_directory(spells_dir))
	files.sort()
	for file in files:
		var resource := load(spells_dir.path_join(file))
		if resource is SpellInfo:
			spells.append(resource)
	page = clampi(page, 0, maxi(spells.size() - 1, 0))


# _input (not _unhandled_input) so focused buttons can't swallow Tab/arrows first.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == toggle_key:
		toggle()
	elif not is_open():
		return
	elif event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("ui_left"):
		flip(-1)
	elif event.is_action_pressed("ui_right"):
		flip(1)
	else:
		return
	get_viewport().set_input_as_handled()


func is_open() -> bool:
	return _overlay.visible


func toggle() -> void:
	if is_open():
		close()
	else:
		open()


func open() -> void:
	if is_open():
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	_overlay.visible = true
	_open_button.visible = false
	_show_page()
	opened.emit()


func close() -> void:
	if not is_open():
		return
	_overlay.visible = false
	_open_button.visible = true
	_clear_preview()
	get_tree().paused = _was_paused # don't unpause if something else had paused
	closed.emit()


## Move forward (+1) or back (-1) a page, wrapping around at the ends.
func flip(direction: int) -> void:
	if spells.is_empty():
		return
	page = wrapi(page + direction, 0, spells.size())
	_show_page()


func _show_page() -> void:
	_clear_preview()
	if spells.is_empty():
		_spell_name.text = "No spells yet"
		_effect.text = "Add SpellInfo files to %s." % spells_dir
		_sigil.template = null
		_page_label.text = "0 / 0"
		_no_preview.visible = true
		return

	var spell := spells[page]
	_spell_name.text = spell.display_name
	_effect.text = spell.effect
	_sigil.template = spell.gesture
	_page_label.text = "%d / %d" % [page + 1, spells.size()]
	if spell.preview_scene:
		_preview_viewport.add_child(spell.preview_scene.instantiate())
	_no_preview.visible = spell.preview_scene == null


func _clear_preview() -> void:
	for child in _preview_viewport.get_children():
		child.queue_free()
