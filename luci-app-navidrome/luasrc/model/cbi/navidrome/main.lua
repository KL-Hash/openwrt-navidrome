m = Map("navidrome", translate("Navidrome Music Server"),
	translate("Service status, startup and storage paths. The music library, users, playlists and playback are managed in the Navidrome native WebUI after the service starts."))

status = m:section(SimpleSection, translate("Service status"))
status.template = "cbi/navidrome_status"

basic = m:section(TypedSection, "navidrome", translate("Startup and basic settings"))
basic.anonymous = true
basic.addremove = false

e = basic:option(Flag, "enabled", translate("Start service on boot"))
e.rmempty = false

music = basic:option(Value, "musicfolder", translate("Music library folder"),
	translate("Directory where your music files are stored. Point this to a mounted disk or persistent storage; it can be read-only."))
music.default = "/srv/navidrome/music"
music.rmempty = false

data = basic:option(Value, "datafolder", translate("Application data folder (database)"),
	translate("Stores the SQLite database and application state. Keep this on persistent storage, not tmpfs."))
data.default = "/etc/navidrome/data"
data.rmempty = false

cache = basic:option(Value, "cachefolder", translate("Cache folder"),
	translate("Transcoding and artwork cache. Safe to clear; a tmpfs path is fine."))
cache.default = "/var/cache/navidrome"
cache.rmempty = false

p = basic:option(Value, "port", translate("WebUI port"))
p.datatype = "port"
p.default = "4533"
p.rmempty = false

a = basic:option(Value, "address", translate("Bind address"))
a.default = "0.0.0.0"
a.rmempty = false

b = basic:option(Value, "baseurl", translate("Base URL"),
	translate("Base URL when behind a reverse proxy, e.g. /music. Leave empty for root."))
b.rmempty = true

ll = basic:option(ListValue, "loglevel", translate("Log level"))
ll:value("error", "error")
ll:value("warn", "warn")
ll:value("info", "info")
ll:value("debug", "debug")
ll:value("trace", "trace")
ll.default = "info"
ll.rmempty = false

ff = basic:option(Value, "ffmpegpath", translate("FFmpeg executable path"),
	translate("Leave empty to look up ffmpeg in PATH. Transcoding requires the ffmpeg package; direct streaming does not."))
ff.rmempty = true

scan = basic:option(Flag, "scan_on_startup", translate("Scan library on startup"))
scan.default = "1"
scan.rmempty = false

u = basic:option(Value, "user", translate("Run as user"))
u.default = "root"
u.rmempty = false

g = basic:option(Value, "group", translate("Run as group"))
g.default = "root"
g.rmempty = false

return m
