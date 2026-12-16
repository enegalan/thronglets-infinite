class_name WorldClip
extends Resource
## One image or animation under resources/sprites/world, and the frame id it starts at.
## Code refers to world sprites by frame id (see AssetFrames, ThrongClips, ThrongAnimFrames).

## Frame id of the first image. The next images take the ids that follow.
@export var first := 0
## Path under resources/sprites/world: a .png for one image, else a folder of 00.png, 01.png, ...
@export var path := ""
## Number of images in the folder (1 for a single .png).
@export var count := 1


## Path under resources/sprites/world of image k of this clip.
func frame_file(k: int) -> String:
	if path.ends_with(".png"):
		return path
	return "%s/%02d.png" % [path, k]
