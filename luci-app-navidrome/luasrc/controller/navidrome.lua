module("luci.controller.navidrome", package.seeall)

function index()
	if not nixio.fs.access("/etc/config/navidrome") then
		return
	end

	entry({"admin", "services", "navidrome"},
		cbi("navidrome/main"),
		_("Navidrome"), 60).dependent = false

	entry({"admin", "services", "navidrome", "status"},
		call("action_status")).leaf = true

	entry({"admin", "services", "navidrome", "start"},
		call("action_start")).leaf = true

	entry({"admin", "services", "navidrome", "stop"},
		call("action_stop")).leaf = true

	entry({"admin", "services", "navidrome", "restart"},
		call("action_restart")).leaf = true
end

function action_status()
	local sys = require "luci.sys"
	local uci = require "luci.model.uci".cursor()
	local out = sys.exec("/usr/libexec/navidrome/status") or ""
	local running = out:find('"running":true') ~= nil
	local webui_port = uci:get("navidrome", "main", "port") or "4533"
	if not tonumber(webui_port) then
		webui_port = "4533"
	end
	luci.http.prepare_content("application/json")
	luci.http.write_json({ running = running, raw = out, webui_port = webui_port })
end

function run_init(action)
	local sys = require "luci.sys"
	sys.exec("/etc/init.d/navidrome " .. action)
end

function action_start()
	run_init("start")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "navidrome"))
end

function action_stop()
	run_init("stop")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "navidrome"))
end

function action_restart()
	run_init("restart")
	luci.http.redirect(luci.dispatcher.build_url("admin", "services", "navidrome"))
end
