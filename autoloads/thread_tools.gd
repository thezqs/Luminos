extends Node

var _current_load: int = 0
var _current_work: int = 0

var _results: Dictionary = {}
var _works: Dictionary = {}

signal resource_loaded
signal work_ended

func work_thread(work: Callable) -> Variant:
	var id: int = _current_work
	_current_work += 1

	WorkerThreadPool.add_task(_work.bind(id, work))

	while not _works.has(id):
		await work_ended

	var resource: Variant = _works.get(id)
	_works.erase(id)

	return resource


func _work(id: int, work: Callable) -> void:
	var resoult: Variant = work.call()

	_call_deferred_work_finish.call_deferred(id, resoult)


func _call_deferred_work_finish(id: int, resource: Variant) -> void:
	_works[id] = resource
	work_ended.emit()


func load_thread(path: String) -> Variant:
	if path.is_empty():
		return null

	var id: int = _current_load
	_current_load += 1

	WorkerThreadPool.add_task(_load.bind(id, path))

	while not _results.has(id):
		await resource_loaded

	var resource: Variant = _results.get(id)
	_results.erase(id)

	return resource

func _load(id: int, path: String) -> void:
	var resource := ResourceLoader.load(path)

	if is_instance_valid(self):
		_call_deferred_load_finish.call_deferred(id, resource)

func _call_deferred_load_finish(id: int, resource: Variant) -> void:
	_results[id] = resource
	resource_loaded.emit()
