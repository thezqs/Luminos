@abstract @tool class_name GameplayTools extends Object

static func to_seconds(steps: float, bpm: float, step_per_beat: int) -> float:
	if bpm == 0.0:
		return 0.0
	return (steps * 60.0) / (bpm * step_per_beat)


static func to_steps(seconds: float, bpm: float, step_per_beat: int) -> float:
	return seconds * ((bpm / 60) * step_per_beat)
