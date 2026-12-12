## Info for the spellbook (in file-name order).
@tool
class_name SpellInfo
extends Resource

@export var display_name := ""
## The gesture (sigil) that casts this spell (a .tres from resources/gestures/).
@export var gesture: GestureTemplate
## What the spell does, shown in the spellbook.
@export_multiline var effect := ""
## Optional looping demo of the spell, shown in the spellbook's preview box.
## Any scene works; it is shown in its own small viewport, so place its
## content around (0, 0) to (240, 135).
@export var preview_scene: PackedScene
