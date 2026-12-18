--- @since 26.9.1
-- Show every file and folder with a Finder tag, like clicking a tag in Finder's sidebar.
-- `plugin tag-search` searches the home folder, `plugin tag-search here` the current folder.
-- Results open as a search view (the same as `s`), filled from Spotlight by `tag --find`.

local M = {}
local search = require("search")

local KEYS = "rgybopawcdefhijklmnqstuvxz"

local function warn(content) ya.notify { title = "Tag search", content = tostring(content), timeout = 5, level = "warn" } end

local cwd = ya.sync(function() return cx.active.current.cwd end)

-- Tags in use under `root`, most used first.
local function tags_in_use(root)
	local out, err = Command("tag"):arg({ "--find", "*", "--tags", tostring(root) }):output()
	if not out then
		return nil, err
	end
	local count = {}
	for line in out.stdout:gmatch("[^\n]+") do
		for t in (line:match("\t(.+)$") or ""):gmatch("[^,]+") do
			count[t] = (count[t] or 0) + 1
		end
	end
	local tags = {}
	for t in pairs(count) do
		tags[#tags + 1] = t
	end
	table.sort(tags, function(a, b) return count[a] > count[b] or (count[a] == count[b] and a < b) end)
	return tags, nil, count
end

function M:entry(job)
	local root = job.args[1] == "here" and cwd().physical or Url(os.getenv("HOME")).physical
	if not root or not root.is_absolute then
		return warn("Only local folders can be searched")
	end

	local tags, err, count = tags_in_use(root)
	if not tags then
		return warn("Cannot run `tag`: " .. tostring(err))
	elseif #tags == 0 then
		return warn("No tagged files in " .. ya.readable_path(tostring(root)))
	end

	local cands = {}
	for i, t in ipairs(tags) do
		if i > #KEYS then
			break
		end
		cands[i] = { on = KEYS:sub(i, i), desc = string.format("%s (%d)", t, count[t]) }
	end
	local choice = ya.which { cands = cands }
	if not choice then
		return
	end

	ya.emit("cd", {
		Url { root, scheme = "tagged", domain = "default", data = { "tag " .. tags[choice], tag = tags[choice] } },
		raw = true,
		scope = job.scope,
	})
end

function M:provide(job)
	local op = job.op
	if op == "Capabilities" then
		return { file = 1, read_dir = 1, revalidate = 1 }
	elseif op == "File" then
		return search.file(job.url)
	elseif op == "Revalidate" then
		return search.file(job.file.url)
	elseif op ~= "ReadDir" then
		return false, Err("Unsupported search operation: %s", op)
	end

	if job.url ~= job.url.base then
		return search.read_dir(job.url)
	end

	return ya.co(function()
		local root = tostring(job.url.physical)
		local child, err = Command("tag")
			:arg({ "--find", job.url.spec.data.tag, root })
			:stdout(Command.PIPED)
			:spawn()
		if not child then
			return nil, Err("Failed to start `tag`, error: %s", err)
		end

		-- `tag` prints absolute paths; the search view wants them relative to the root.
		local prefix = root:gsub("/$", "") .. "/"
		local child <close> = child
		ya.iter(function() return child:read_line() end)
			:take_while(function(_, event) return event == 0 end)
			:map(function(line)
				return line:sub(1, #prefix) == prefix and search.relative_url(job.url, line:sub(#prefix + 1)) or nil
			end)
			:map(search.file)
			:each(coroutine.yield)

		child:wait()
	end)
end

return M
