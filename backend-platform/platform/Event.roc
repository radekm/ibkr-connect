Event := [
	Connected,
	Disconnected(Str),
	# Prijali jsme celou zpravu pres TCP.
	Received(List(U8)),
	# Posilani zpravy pres TCP bylo dokonceno, lze posilat dalsi.
	Sent,
	Tick(U64),
]
