
##
## Used for uploading multiple file but under the same field [br][br]
##
## an example would be uploading screenshots instead of using multiple HTTPUpload which can lead to
## separated file upload, using  HTTPUploadMultiple allows to upload multiple file yet they all will
## stay in the same field kinda like selecting multiple file in an upload form
##
class_name HTTPUploadMultiple extends Resource

##
## this ensure that all the file listed will have the exact same upload name but only if the upload
## resource does not specify a file name
##
@export var upload_name: String

##
## the files
##
@export var files: Array[HTTPUpload]


func _init(uploads: Array[HTTPUpload], p_upload_name: String = "") -> void:
	
	upload_name = p_upload_name
	files = uploads
