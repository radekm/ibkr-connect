# Konfiguraci vytvari funkce `init!`.
Config := {
	http_server : {
		host : Str,
		port : U16,
		# Kdyz serveru prijde GET pozadavek, tak se serviruje soubor z tohoto adresare.
		wwwroot : Str,
		# Requesty s vetsim poctem bajtu (po dekompresi) dostavaji 413.
		# `on_http!` se pro tyto requesty nezavola vubec.
		max_request_body_size : U32,

	},

	tcp_client : {
		host : Str,
		port : U16,
		# Kdyz je prichozi nebo odchozi zprava vetsi, tak se spojeni na TCP server uzavre.
		max_incoming_body_size : U32,
		max_outgoing_body_size : U32,
	},

	tick_ms : U32,
}
