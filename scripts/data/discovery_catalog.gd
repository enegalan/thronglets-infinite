class_name DiscoveryCatalog

## What the colony can learn from the player. Each entry is one row of [constant TABLE]
## and is learned at most once per run. Dialogue choices name an entry with a "learn"
## key; world events and milestones call SimDiscoveries.learn with the entry id.

## Localization table holding every discovery line.
const TABLE := "SYS.EMAUGS"


## The discovery line for [param id], with {name} and glyph tokens still in it.
static func line(id: String) -> String:
	var entry: Dictionary = Constants.ENTRIES.get(id, {})
	if entry.is_empty():
		return ""
	return LineBook.row(TABLE, int(entry.row))


## The aug burst code for [param id].
static func aug(id: String) -> String:
	return str(Constants.ENTRIES.get(id, {}).get("aug", Constants.AUG_CODES[0]))
