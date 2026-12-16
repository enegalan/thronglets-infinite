class_name WorldFrameTable
extends Resource
## Every image drawn in the world, keyed by frame id. Each image keeps its dirt mask
## next to it with DIRT_SUFFIX added to the file name.

## The table the game loads.
const TABLE := "res://resources/sprites/world/world_frames.tres"
## Folder the clip paths are relative to.
const ROOT := "res://resources/sprites/world/"
## Added to an image's file name for its dirt mask.
const DIRT_SUFFIX := "_dirt"

## Images and animations, each starting at its own frame id.
@export var clips: Array[WorldClip] = []

static var _shared: WorldFrameTable

## Frame id -> res:// path; filled on first lookup.
var _paths := {}


## The table at TABLE, loaded once.
static func shared() -> WorldFrameTable:
	if _shared == null:
		_shared = load(TABLE)
	return _shared


## res:// path of a frame's image, or "" when no clip holds that id.
func path_of(frame: int) -> String:
	if _paths.is_empty():
		for clip in clips:
			for k in clip.count:
				_paths[clip.first + k] = ROOT + clip.frame_file(k)
	return str(_paths.get(frame, ""))


## res:// path of a frame's dirt mask, or "" when no clip holds that id.
func dirt_path_of(frame: int) -> String:
	var path := path_of(frame)
	if path == "":
		return ""
	return path.get_basename() + DIRT_SUFFIX + ".png"
