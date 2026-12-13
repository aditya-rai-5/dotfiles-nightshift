-- NIGHTSHIFT yazi: free disk space in the status bar (bottom right), for the drive
-- of the folder you're in, e.g. "󰋊 21.0G free / 194G · 89%". Green when plenty is
-- free, yellow above 85 % used, red above 95 %.
-- df runs at most once every 5 s per folder, not on every redraw.

local cache = { dir = "", at = 0, text = nil, used = 0 }

local function disk_info(dir)
	local now = os.time()
	if dir == cache.dir and now - cache.at < 5 and cache.text then
		return cache.text, cache.used
	end
	cache.dir, cache.at = dir, now

	local p = io.popen("df -P -B1 -- '" .. dir:gsub("'", "'\\''") .. "' 2>/dev/null")
	if not p then
		return nil, 0
	end
	p:read("*l") -- header
	local line = p:read("*l") or ""
	p:close()

	local size, used, avail = line:match("^%S+%s+(%d+)%s+(%d+)%s+(%d+)")
	if not size then
		cache.text = nil
		return nil, 0
	end
	size, used, avail = tonumber(size), tonumber(used), tonumber(avail)
	local pct = math.floor(used * 100 / math.max(used + avail, 1) + 0.5)
	cache.text = string.format("%s free / %s · %d%%", ya.readable_size(avail), ya.readable_size(size), pct)
	cache.used = pct
	return cache.text, pct
end

Status:children_add(function(self)
	local text, pct = disk_info(tostring(self._current.cwd))
	if not text then
		return ""
	end
	local color = pct >= 95 and "#ff4d6d" or pct >= 85 and "#facc15" or "#39ff14"
	return ui.Line {
		ui.Span("󰋊 "):fg(color),
		ui.Span(text):fg(color),
		ui.Span("  "),
	}
end, 500, Status.RIGHT)
