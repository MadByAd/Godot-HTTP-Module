
##
## a class used for storing HTTPRequest result
##
class_name HTTPResult extends Resource


##
## the HTTPRequest result
##
@export var result: HTTPRequest.Result

##
## the response code from the server
##
@export var response_code: int

##
## the headers returned from the server
##
@export var headers: PackedStringArray

##
## the body or the content returned from the server as a PackedByteArray, may be an Image file or
## a text file
##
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

##
## if the body was a text file, the string content will be stored here
##
@export var body_text: String

##
## if the body was a json file, the data will be stored here
##
@export var body_json: Dictionary

##
## if the body was a json array file, the data will be stored here
##
@export var body_array: Array


#
