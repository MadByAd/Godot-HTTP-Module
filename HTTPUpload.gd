
##
## used for upload a file via HTTP request
##
class_name HTTPUpload extends Resource

##
## the file path to the file that is being uploaded
##
@export var file_path: String

##
## the file name when its uploaded
##
@export var file_name: String

##
## the file data
##
@export var file_data: PackedByteArray


func _init(upload_data: Variant, upload_name: String = "") -> void:
	
	if upload_data is String:
		file_path = upload_data
		file_data = FileAccess.get_file_as_bytes(upload_data)
	else:
		file_data = upload_data
	
	file_name = upload_name


#
