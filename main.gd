extends Control


@onready var http_module: HTTPModule = $HTTPModule


func _ready() -> void:
	
	http_module.send("http://localhost:8000", [],
	{
		"foo" : "Hello",
		"bar" : "World",
	}
	, func(result: HTTPResult):
		print("request success")
		print(result.body_text)
	, func(result: HTTPResult):
		print("request failed")
		print(result.body_text)
	)
	
	#http_module.delete("http://localhost:8000", [],
	#{
		#"name"	 : "Aditya Wahyu Santoso",
		##"age"	 : "18",
		##"gender" : "male",
		##"hobby"	 : ["programming", "writing", "drawing"],
	#}
	#, func(result: HTTPResult):
		#print("request success")
		#print(result.body_text)
	#, func(result: HTTPResult):
		#print("request failed")
		#print(result.body_text)
	#)
	
	#http_module.upload("http://localhost:8000", [],
	#{
		#"files" : HTTPUpload.new("res://icon.svg")
	#}
	#, func(result: HTTPResult):
		#print("request success")
		#print(result.body_text)
	#, func(result: HTTPResult):
		#print("request failed")
		#print(result.body)
		#print(result.response_code)
	#)

#
