extends Control


@onready var http_module: HTTPModule = $HTTPModule


func _ready() -> void:
	
	#http_module.send_get("http://localhost:8000", [],
	#{
		#"foo" : "Hello",
		#"bar" : "World",
	#}
	#, func(result: HTTPResult):
		#print("request success")
		#print(result.body_text)
	#, func(result: HTTPResult):
		#print("request failed")
		#print(result.body_text)
	#)
	
	http_module.send_post("http://localhost:8000", [],
	{
		"foo" : "Hello",
		"bar" : "World",
		"array" : ["foo", "bar", "baz"],
		"boolean" : true,
		"int" : 6942,
		"float" : 3.14,
	}
	, func(result: HTTPResult):
		print("request success")
		print(result.body_text)
	, func(result: HTTPResult):
		print("request failed")
		print(result.body_text)
	)

#
