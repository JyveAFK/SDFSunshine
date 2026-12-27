@tool
extends Node3D
class_name SunshineEffector

## A cloud effector with its settings on itself: listed among a [SunshineClouds3Driver]'s effectors,
## its shape, radius, height, strength and falloff are used in place of the driver's
## [CloudEffectorSettings] for it. A sphere or capsule around it that adds coverage to every layer it
## reaches (or takes it away), so clouds grow or clear there within the layers' own shapes. A
## sphere's radius scales with its largest scale; a capsule (along its local Y axis) has its radius
## scaled by the larger of its X and Z scale and its height by its Y scale. The SunshineClouds3
## plugin draws its shape in the editor.

## Its shape. A capsule runs along its local Y axis; rotate it to point it.
@export var shape : CloudEffectorSettings.Shape = CloudEffectorSettings.Shape.SPHERE:
	set(value):
		shape = value
		notify_property_list_changed()
		update_gizmos()

## How far it reaches (m), before its scale.
@export_range(0.0, 100000.0, 1.0, "or_greater", "suffix:m") var radius : float = 1000.0:
	set(value):
		radius = value
		update_gizmos()

## A capsule's full length tip to tip (m), rounded ends included, before its Y scale. At most twice
## the radius, it's a sphere.
@export_range(0.0, 100000.0, 1.0, "or_greater", "suffix:m") var height : float = 4000.0:
	set(value):
		height = value
		update_gizmos()

## Coverage added at its centre: 1 fills the layers, -1 clears them. Beyond either holds that out
## further towards the edge.
@export_range(-1.0, 1.0, 0.01, "or_greater", "or_less") var strength : float = 1.0:
	set(value):
		strength = value
		update_gizmos()

## How much of the radius it fades out over, from its edge in: 0 = a hard edge, 1 = from the centre
## (a capsule's centre line).
@export_range(0.0, 1.0, 0.01) var falloff : float = 0.5:
	set(value):
		falloff = value
		update_gizmos()


func _validate_property(property : Dictionary) -> void:
	if property.name == "height" && shape != CloudEffectorSettings.Shape.CAPSULE:
		property.usage = PROPERTY_USAGE_STORAGE


func _ready() -> void:
	if Engine.is_editor_hint():
		# Basically this is a workaround to ensure this script is never pulled into a actual build as it uses editor interfaces.
		Callable(load("res://addons/SunshineClouds3/Resources/SunshineClouds3EditorSetup.gd"), &"connect_to_driver").call_deferred(self)
