
##
## used to make sending HTTPRequest easier
##
class_name HTTPModule extends Node


##
## if [b]TRUE[/b] then POST, PUT, and PATCH data will be sended using JSON instead of www-form-urlencoded
##
@export var use_json_body: bool = true

##
## the boundary for file upload
##
const _upload_boundary: String = "----GodotBoundary"


##
## send a generic GET request
##
func send(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	http_request.request_completed.connect(_handle_http_response.bind(
		on_success,
		on_failed,
		http_request))
	
	http_request.request(_sanitize_url(url, data), headers, HTTPClient.METHOD_GET)


##
## send a more complex request with a structured data, either JSON or form depending on the
## configurations
##
func send_with_structure_data(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
	http_method: HTTPClient.Method
):
	
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	http_request.request_completed.connect(_handle_http_response.bind(
		on_success,
		on_failed,
		http_request))
	
	if use_json_body:
		headers.push_back("Content-Type: application/json")
		http_request.request(
			url,
			headers,
			http_method,
			JSON.stringify(data))
	else:
		headers.push_back("Content-Type: application/x-www-form-urlencoded")
		http_request.request(
			url,
			headers,
			http_method,
			_query_string_from_dict(data))


##
## send a PATCH request [br][br]
##
## PATCH is a request used to make small minor edits on a resource
##
func patch(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	send_with_structure_data(url, headers, data, on_success, on_failed, HTTPClient.METHOD_PATCH)


##
## send a DELETE request [br][br]
##
## DELETE is a request used to delete a resource entirely
##
func delete(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	send_with_structure_data(url, headers, data, on_success, on_failed, HTTPClient.METHOD_DELETE)


##
## send a POST request [br][br]
##
## POST is a request used create a new resource
##
func post(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	send_with_structure_data(url, headers, data, on_success, on_failed, HTTPClient.METHOD_POST)


##
## send a PUT request [br][br]
##
## PUT is a request used make big edit on a resource
##
func put(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	send_with_structure_data(url, headers, data, on_success, on_failed, HTTPClient.METHOD_PUT)


##
## upload a files and send a POST request
##
func upload(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	http_request.request_completed.connect(_handle_http_response.bind(
		on_success,
		on_failed,
		http_request))
	
	headers.push_back("Content-Type: multipart/form-data; boundary=" + _upload_boundary)
	http_request.request_raw(url, headers, HTTPClient.METHOD_POST, _generate_body_payload(data))


##
## function used for handling http response
##
func _handle_http_response(
	result: HTTPRequest.Result,
	response_code: int,
	response_headers: PackedStringArray,
	response_body: PackedByteArray,
	success_callable: Callable,
	failed_callable: Callable,
	http_request: HTTPRequest
):
	
	var http_result: HTTPResult = HTTPResult.new()
	http_result.result = result
	http_result.response_code = response_code
	http_result.headers = response_headers
	http_result.body = response_body
	
	if result == HTTPRequest.Result.RESULT_SUCCESS:
		success_callable.call(http_result)
	else:
		failed_callable.call(http_result)
	
	http_request.queue_free()


##
## used to convert dictionary to a string of form-urlencoded format
##
func _query_string_from_dict(dict: Dictionary) -> String:
	
	var query: String = ""
	for key in dict:
		var value: Variant = dict[key]
		
		if value is Array:
			var index: int = 0
			for array_value in value:
				query += "%s[%d]=%s&" % [key, index, array_value]
				index += 1
			continue
		
		if value is Dictionary:
			query += "%s=%s&" % [key, JSON.stringify(value).uri_encode()]
			continue
		
		if value is int:
			query += "%s=%d&" % [key, value]
			continue
		
		if value is float:
			query += "%s=%f&" % [key, value]
			continue
		
		if value is bool:
			if value:
				query += "%s=true&" % key
			else:
				query += "%s=false&" % key
			continue
		
		query += "%s=%s&" % [key, str(value)]
	
	return query.trim_suffix("&")


##
## sanitize and make small correction on url
##
func _sanitize_url(url: String, params: Dictionary = {}) -> String:
	
	if not url.begins_with("http://") and not url.begins_with("https://"):
		url = "http://" + url
	
	# check if there's a '/' after the '://' part
	var protocol_end = url.find("://") + 3
	if url.find("/", protocol_end) == -1:
		url += "/"
	
	if params.size() > 0:
		var query: String = _query_string_from_dict(params)
		url += "?" + query
	
	return url


##
## generate the body payload[br][br]
##
## the body payload are mostly used for file uploads
##
func _generate_body_payload(data: Dictionary) -> PackedByteArray:
	
	var body: PackedByteArray
	
	for key: String in data:
		
		var value: Variant = data[key]
		
		if value is HTTPUpload:
			var upload_resource: HTTPUpload = value
			if upload_resource.file_name == "":
				if upload_resource.file_path == "":
					upload_resource.file_name = key
				else:
					upload_resource.file_name = upload_resource.file_path.get_file()
			_generate_upload_body(body, upload_resource)
			continue
		
		if value is HTTPUploadMultiple:
			var upload_multiple_resource: HTTPUploadMultiple = value
			if upload_multiple_resource.upload_name == "":
				upload_multiple_resource.upload_name = key
			_generate_upload_multiple_body(body, upload_multiple_resource)
			continue
		
		if value is String or value is bool or value is int or value is float:
			_generate_form_body(body, key, str(value))
	
	_generate_closing_body(body)
	
	return body


##
## generate the payload for form data
##
func _generate_form_body(body: PackedByteArray, field_name: String, value: String) -> void:
	
	var field_part = (
		"--" + _upload_boundary + "\r\n" +
		"Content-Disposition: form-data; name=\"%s\"\r\n\r\n" % field_name +
		value + "\r\n"
	).to_utf8_buffer()
	
	body.append_array(field_part)


##
## generate the payload for uploading a file
##
func _generate_upload_body(body: PackedByteArray, upload_resource: HTTPUpload) -> void:
	
	var part_header: PackedByteArray = (
		"--" + _upload_boundary + "\r\n" +
		"Content-Disposition: form-data; name=\"%s\"; filename=\"%s\"\r\n" % [upload_resource.file_name, upload_resource.file_name] +
		"Content-Type: application/octet-stream\r\n\r\n"
	).to_utf8_buffer()
	
	body.append_array(part_header)
	body.append_array(upload_resource.file_data)
	body.append_array("\r\n".to_utf8_buffer())


##
## generate the payload for uploading multiple files
##
func _generate_upload_multiple_body(
	body: PackedByteArray,
	upload_multiple_resource: HTTPUploadMultiple,
) -> void:
	
	var index: int = 0
	for upload_resource: HTTPUpload in upload_multiple_resource.files:
		
		if upload_resource.file_name == "":
			upload_resource.file_name = str(index) + "_" + upload_multiple_resource.upload_name
		
		var part_header: PackedByteArray = (
			"--" + _upload_boundary + "\r\n" +
			"Content-Disposition: form-data; name=\"%s[]\"; filename=\"%s\"\r\n" % [
				upload_multiple_resource.upload_name,
				upload_resource.file_name
			] +
			"Content-Type: application/octet-stream\r\n\r\n"
		).to_utf8_buffer()
		
		body.append_array(part_header)
		body.append_array(upload_resource.file_data)
		body.append_array("\r\n".to_utf8_buffer())
		
		index += 1


##
## generate the closing body to close the multipart form data body
##
func _generate_closing_body(body: PackedByteArray) -> void:
	
	body.append_array(("--" + _upload_boundary + "--\r\n").to_utf8_buffer())


#
