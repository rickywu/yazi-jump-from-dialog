local M = {}

M.state = ya.sync(function()
	local selected = {}
	for _, f in pairs(cx.active.selected) do
		selected[#selected + 1] = f.url
	end
	return cx.active.current.cwd, selected
end)

function M:entry(job)
	ya.emit("escape", { visual = true })

	local cwd, selected = M.state()
	if cwd.spec.is_virtual then
		return ya.notify { title = "Jump Fzf", content = "Not supported under virtual filesystems", timeout = 5, level = "warn" }
	end

	local permit = ui.hide()
	local output, err = M.run_with(cwd, selected)
	permit:drop()

	if not output then
		return ya.notify { title = "Jump Fzf", content = tostring(err), timeout = 5, level = "error" }
	end

	local urls = M.split_urls(cwd, output)
	if #urls == 0 then
		return
	elseif #urls == 1 then
		local cha = #selected == 0 and fs.cha(urls[1])
		return ya.emit(cha and cha.is_dir and "cd" or "reveal", { urls[1], raw = true })
	end

	local files = {}
	for _, url in ipairs(urls) do
		files[#files + 1] = fs.file(url)
	end
	if #files > 0 then
		files.state = #selected > 0 and "off" or "on"
		ya.emit("toggle_all", files)
	end
end

function M.run_with(cwd, selected)
	local home = os.getenv("HOME")
	local history_file = home .. "/.local/share/yazi-jump/history"
	local cwd_str = tostring(cwd)

	local cmd = string.format(
		"{ test -f %s && while IFS= read -r p; do [ -e \"$p\" ] && printf '%%s\\n' \"$p\"; done < %s; cd %s && fd -H -a -t f -t d .; } | awk '!seen[$0]++' | fzf -m",
		ya.quote(history_file),
		ya.quote(history_file),
		ya.quote(cwd_str)
	)

	local child, err = Command("sh")
		:arg("-c")
		:arg(cmd)
		:stdin(Command.INHERIT)
		:stdout(Command.PIPED)
		:spawn()

	if not child then
		return nil, err
	end

	local output, err = child:wait_with_output()
	if not output then
		return nil, err
	end
	return output.stdout, nil
end

function M.split_urls(cwd, output)
	local t = {}
	for line in output:gmatch("[^\r\n]+") do
		local u = Url(line)
		t[#t + 1] = u.is_absolute and u or cwd:join(u)
	end
	return t
end

return M
