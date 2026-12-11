Http := [].{

	Method : [POST, Other(Str)]

	Request : {
		content_type : Str,
		body : List(U8),
		method : Method,
		path : Str,
		query : Str,
	}

	Response : {
		content_type : Str,
		body : List(U8),
		status : U16,
	}
}
