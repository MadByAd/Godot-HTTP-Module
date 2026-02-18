
class_name HTTPResult extends Resource


@export var result: HTTPRequest.Result

@export var response_code: int

@export var headers: PackedStringArray

@export var body: PackedByteArray:
	set(new_body):
		body = new_body
		body_text = new_body.get_string_from_utf8()
		
		var json_factory = JSON.new()
		var error = json_factory.parse(body_text)
		if error == OK:
			if json_factory.data is Dictionary:
				body_json = json_factory.data
			if json_factory.data is Array:
				body_array = json_factory.data

@export var body_text: String

@export var body_json: Dictionary

@export var body_array: Array


#
