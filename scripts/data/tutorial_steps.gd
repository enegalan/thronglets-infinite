class_name TutorialSteps
extends Object

## Index of step [param id], or -1 when unknown.
static func index_of(id: String) -> int:
	for i in Constants.STEPS.size():
		if str(Constants.STEPS[i].id) == id:
			return i
	return -1
