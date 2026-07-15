extends SceneTree

var failures: Array[String] = []

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func finish() -> void:
	if failures.is_empty():
		print("PASS")
		quit(0)
		return
	for message in failures:
		push_error(message)
	quit(1)
