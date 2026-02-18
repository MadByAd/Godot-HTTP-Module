
class_name HTTPModule extends Node


func send_get(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	http_request.request(_sanitize_url(url, data), headers, HTTPClient.METHOD_GET)
	http_request.request_completed.connect(_handle_http_response.bind(
		on_success,
		on_failed,
		http_request))


func send_post(
	url: String,
	headers: PackedStringArray,
	data: Dictionary,
	on_success: Callable,
	on_failed: Callable,
):
	
	var http_request: HTTPRequest = HTTPRequest.new()
	add_child(http_request)
	
	headers.push_back("Content-Type: application/x-www-form-urlencoded")
	
	http_request.request(
		url,
		headers,
		HTTPClient.METHOD_POST,
		_query_string_from_dict(data))
	http_request.request_completed.connect(_handle_http_response.bind(
		on_success,
		on_failed,
		http_request))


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


#
