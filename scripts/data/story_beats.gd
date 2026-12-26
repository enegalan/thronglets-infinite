class_name StoryBeats

## Index of the beat named [param id], or -1.
static func index_of(id: String) -> int:
	for i in Constants.BEATS.size():
		if str(Constants.BEATS[i].id) == id:
			return i
	return -1
