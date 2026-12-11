# Platforma, ktera dela 2 veci:
# - Komunikuje s jednim TCP serverem
# - a provozuje HTTP server, ktery poskytuje staticke soubory z adresare wwwroot
#   a obsluhuje pozadavky na REST API pod cestou `/api/`.
platform ""
	requires {
		# `init!` muze cist konfiguracni soubor, takze muze selhat s chybou.
		# `on_event!` ani `on_http!` nemohou selhat.
		[State : state] for init! : () => Try({ state : state, config : Config }, Str),
		on_http! : State, Http.Request => { state : State, response : Http.Response, send : TcpSend },
		on_event! : State, Event => { state : State, send : TcpSend }
	}
	exposes [Config, Http, Event, Log, File]
	packages {}
	provides {
		"roc_init_for_host": init_for_host!,
		"roc_on_http_for_host": on_http_for_host!,
		"roc_on_event_for_host": on_event_for_host!,
		"roc_drop_state_for_host": drop_state_for_host!,
	}
	hosted {
		"roc_error": Log.error!,
		"roc_warn": Log.warn!,
		"roc_info": Log.info!,
		"roc_read_all": File.read_all!,
	}
	targets: {
		inputs_dir: "targets/",
		x64musl: { inputs: ["rcrt1.o", "libhost.a", app, "libc.a", "libzigc.a", "libcompiler_rt.a"] },
		arm64musl: { inputs: ["rcrt1.o", "libhost.a", app, "libc.a", "libzigc.a", "libcompiler_rt.a"] },
		arm64mac: { inputs: ["libhost.a", app] },
		x64win: { inputs: ["host.lib", app, "kernel32.lib", "ntdll.lib"] },
	}

import Config
import Http
import Event
import Log
import File

TcpSend : [Nothing, Send(List(U8))]

init_for_host! : () => Try({ state : Box(State), config : Config }, Str)
init_for_host! = || {
	initial = init!()?
	Ok({ state: Box.box(initial.state), config: initial.config })
}

# Reaguje na HTTP requesty na adrese `/api/`.
#
# Na stav by mela existovat jedina reference a melo to tak zustat.
# Diky tomu muze Roc pri zmenach delat in-place mutaci.
on_http_for_host! : Box(State), Http.Request => { state : Box(State), response : Http.Response, send : TcpSend }
on_http_for_host! = |boxed, request| {
	result = on_http!(Box.unbox(boxed), request)
	{ state: Box.box(result.state), response: result.response, send: result.send }
}

# Reaguje na udalosti mimo HTTP requesty.
on_event_for_host! : Box(State), Event => { state : Box(State), send : TcpSend }
on_event_for_host! = |boxed, event| {
	result = on_event!(Box.unbox(boxed), event)
	{ state: Box.box(result.state), send: result.send }
}

# Kod v Zigu nemuze uvolnit `Box(_)`.
# Musime to uvolnit z Rocu. Stejne to dela `roc-ray`.
drop_state_for_host! : Box(State) => {}
drop_state_for_host! = |_| {}
