local vim = vim
local type, require, pairs = type, require, pairs
local g, api = vim.g, vim.api
local nvim_set_hl, autocmd = api.nvim_set_hl, api.nvim_create_autocmd

local M = {}
local PLUG_NAME = "witch"

local config = require("witch.config")
local modules = config.modules

--- @class witch.Palette
--- @field [string] integer|string

--- @type table<witch.BuiltinPaletteName, string>
local BUILTIN_PALETTES = {
	dark = "witch.palette.dark",
	light = "witch.palette.light",
	umber = "witch.palette.umber",
	parchment = "witch.palette.parchment",
	nocturne = "witch.palette.nocturne",
}
local FALLBACK_PALETTE = "dark"

---
--- Cache for loaded palettes to avoid redundant require calls.
--- @type table<witch.PaletteName, witch.Palette>
local PALETTE_DICT = setmetatable({}, {
	__index = function(t, name)
		local found_path = BUILTIN_PALETTES[name]
		local palette = found_path and require(found_path)
			-- The config palette name must be PascalCase (e.g., "DarkPalette")
			or config.palettes[name:gsub("^%l", string.upper)]
		rawset(t, name, palette)
		return palette
	end,
})

local active_palette_name

--- Get a sorted list of all available theme names (built-in + custom).
--- @return witch.PaletteName[]
M.available_palette_names = function()
	local seen = {}
	for name, _ in pairs(BUILTIN_PALETTES) do
		seen[name] = true
	end

	-- Add custom themes from config
	if config.palettes then
		for name, _ in pairs(config.palettes) do
			--- User provided palette name must be PascalCase (e.g., "DarkPalette")
			if name:match("^%l") then seen[name] = true end
		end
	end

	return vim.tbl_keys(seen)
end

--- Get the name of the currently active palette.
--- @return witch.PaletteName
M.active_palette_name = function() return active_palette_name or FALLBACK_PALETTE end

--- Get the currently active palette table.
--- @return witch.Palette
M.active_palette = function() return PALETTE_DICT[M.active_palette_name()] end

--- Get the palette table for a given palette name.
--- @param name witch.PaletteName
--- @return witch.Palette
M.palette = function(name) return PALETTE_DICT[name] end

--- Cache of already-loaded module names for the current palette.
--- @type table<string, boolean>
local loaded_modules = {}

--- Load and apply a single theme module by name.
--- @param name string Module name.
--- @param palette witch.Palette The active palette.
--- @param palette_name witch.PaletteName The active palette name.
local function load_module_inner(name, palette, palette_name)
	local module = modules[name]
	if not module then return end

    local build_func = module.build
    local build_func_type = type(build_func)

    if build_func_type == "string" then
        build_func = require(build_func)
        build_func_type = type(build_func)
    end

	if build_func_type == "function" then
		local highlights = build_func(palette, palette_name)

		if type(highlights) == "table" then
			for i = 1, #highlights do
				local hl = highlights[i]
				local hl_name = hl[1]

				-- Remove group_name from the entry because it is an invalid field for nvim_set_hl.
				hl[1] = nil
				nvim_set_hl(0, hl_name, hl)
			end
		end
	end
	api.nvim_exec_autocmds("User", { pattern = "WitchModuleLoaded", data = name })
end

--- Keep this function local to avoid polluting the global namespace.
--- Ensure a module is loaded only once.
--- @param name string
--- @return boolean loaded
M.load_module_once = function(name)
	if loaded_modules[name] then return false end
	loaded_modules[name] = true
	load_module_inner(name, M.active_palette(), M.active_palette_name())
	return true
end

--- Set up lazy loading for all modules based on `ft` or `event` triggers.
--- This batches all filetype and event triggers into single autocmds for performance.
--- @param augroup integer The autocmd group ID to use for the lazy loading autocmds.
local function setup_lazy_modules(augroup)
	local buckets = {
		--- Filetype → modules. Batched into a single `FileType` autocmd below.
		--- @type table<string, string[]>
		ft = {},

		--- User event name → modules. Batched into a single `User` autocmd below.
		--- @type table<string, string[]>
		user_event = {},

		--- Pattern-less event_name → modules. Batched into a single autocmd below.
		--- @type table<string, string[]>
		event = {},

		--- Link-substring → modules. Used by a global nvim_set_hl hook below.
		--- @type table<string, string[]>
		link_contains = {},
	}

	--- Append `name` to a module list keyed by `key` in `bucket`.
	--- @param bucket table<string, string[]>
	--- @param key string
	--- @param name string
	local function register(bucket, key, name)
		local list = bucket[key]
		if not list then
			list = {}
			bucket[key] = list
		end
		list[#list + 1] = name
	end

	--- Remove a loaded module from all trigger buckets so stale triggers do not keep pending work.
	--- @param name string
	local function purge_loaded(name)
		for _, b in pairs(buckets) do
			for k, names in pairs(b) do
				for j = #names, 1, -1 do
					if names[j] == name then table.remove(names, j) end
				end
				if names[1] == nil then b[k] = nil end
			end
		end
	end

	--- Pop the module list stored at `bucket[key]`, load each module, and
	--- report whether `bucket` is now empty (so the caller can self-destruct
	--- its autocmd).
	--- @param bucket table<string, string[]> Trigger bucket (trigger key -> module names).
	--- @param key string Trigger key to drain.
	--- @return boolean empty `true` when the bucket has no remaining triggers.
	local function drain_trigger(bucket, key)
		local names = bucket[key]
		if names then
			bucket[key] = nil
			for i = 1, #names do
				local name = names[i]
				if M.load_module_once(name) then purge_loaded(name) end
			end
		end
		return next(bucket) == nil
	end

	-- 1. Group modules by their triggers, spawn per-module autocmds immediately
	--    for glob pattern events (non-User).
	for name, mod in pairs(modules) do
		if mod.enabled then
			if mod.lazy == false then
				M.load_module_once(name)
			else
				local ft = mod.ft
				local ft_type = type(ft)
				if ft_type == "string" then
					register(buckets.ft, ft, name)
				elseif ft_type == "table" then
					for _, f in ipairs(ft) do
						register(buckets.ft, f, name)
					end
				end

				local lc = mod.link_contains
				local lc_type = type(lc)
				if lc_type == "string" then
					register(buckets.link_contains, lc, name)
				elseif lc_type == "table" then
					for _, pat in ipairs(lc) do
						register(buckets.link_contains, pat, name)
					end
				end

				local event = mod.event
				local event_type = type(event)
				if event_type == "string" then
					register(buckets.event, event, name)
				elseif event_type == "table" then
					for ev, pattern in pairs(event) do
						local ev_type = type(ev)
						if ev_type == "number" then
							-- event = { "InsertEnter", "CmdlineEnter" }
							---@cast pattern string
							register(buckets.event, pattern, name)
						elseif ev_type == "string" then
							local pattern_type = type(pattern)
							if ev == "User" then
								-- event = { User = "LazyLoad" }
								-- event = { User = { "LazyLoad", "VeryLazy" } }
								if pattern_type == "string" then
									register(buckets.user_event, pattern, name)
								elseif pattern_type == "table" then
									for _, ue in ipairs(pattern) do
										register(buckets.user_event, ue, name)
									end
								else
									-- event = { User = true }
									register(buckets.event, "User", name)
								end
							elseif pattern_type == "string" or pattern_type == "table" then
								-- event = { BufEnter = "*.lua" } — glob, not batched
								autocmd(ev, {
									group = augroup,
									once = true,
									pattern = pattern,
									callback = function()
										if M.load_module_once(name) then purge_loaded(name) end
									end,
								})
							else
								-- event = { InsertEnter = true }
								register(buckets.event, ev, name)
							end
						end
					end
				end
			end
		end
	end

	-- 2. Single batched FileType autocmd
	if next(buckets.ft) then
		autocmd("FileType", {
			group = augroup,
			pattern = vim.tbl_keys(buckets.ft),
			callback = function(args) return drain_trigger(buckets.ft, args.match) end,
		})

		vim.schedule(function()
			-- Catch buffers already open before setup
			local opts = { buf = 0 }
			for _, buf in ipairs(api.nvim_list_bufs()) do
				if api.nvim_buf_is_valid(buf) then
					opts.buf = buf
					drain_trigger(buckets.ft, api.nvim_get_option_value("filetype", opts))
				end
			end
		end)
	end

	-- 3. Single batched autocmd for standard (pattern-less) events.
	--    One entry per event type; `return true` deletes the entry when its
	--    bucket is drained. Entries that fired earlier become no-ops.
	if next(buckets.event) then
		autocmd(vim.tbl_keys(buckets.event), {
			group = augroup,
			once = true,
			callback = function(args) return drain_trigger(buckets.event, args.event) end,
		})
	end

	-- 4. Single batched `User` autocmd — pattern = union of all names,
	--    dispatch by args.match (= the fired user event name).
	if next(buckets.user_event) then
		autocmd("User", {
			group = augroup,
			pattern = vim.tbl_keys(buckets.user_event),
			callback = function(args) return drain_trigger(buckets.user_event, args.match) end,
		})
	end

	-- 5. Load modules on demand when another plugin links to a matching highlight.
	if next(buckets.link_contains) then
		local dispatch
		dispatch = function(ns_id, name, val)
			if next(buckets.link_contains) then
				local link = val.link_global or val.link
				if type(link) == "string" then
					for pattern in pairs(buckets.link_contains) do
						if link:find(pattern, 1, true) then
							if drain_trigger(buckets.link_contains, pattern) then
								dispatch = nvim_set_hl
								rawset(vim.api, "nvim_set_hl", nvim_set_hl)
							end
							break
						end
					end
				end
			end
			return nvim_set_hl(ns_id, name, val)
		end

		rawset(vim.api, "nvim_set_hl", function(ns_id, name, val)
			return dispatch(ns_id, name, val)
		end)
	end
end

--- Apply a theme palette by name.
--- @param palette_name witch.PaletteName|nil The name of the palette to apply. Defaults to `DEFAULT_PALETTE`.
M.apply_palette = function(palette_name)
	--- @type string
	palette_name = palette_name or FALLBACK_PALETTE

	if active_palette_name == palette_name then return end

	-- Clear the current highlight cache
	if g.colors_name and g.colors_name ~= "" then api.nvim_command("hi clear") end

	-- Resolve and set the active palette
	local active_palette = PALETTE_DICT[palette_name]

	-- No palette found, return early
	if not active_palette then return end
	active_palette_name = palette_name

	-- Re-apply highlights for all modules that were already loaded
	for name in pairs(loaded_modules) do
		load_module_inner(name, active_palette, active_palette_name)
	end

	g.colors_name = PLUG_NAME .. "-" .. active_palette_name

	-- 1. Notify the Neovim ecosystem (lualine, nvim-tree, etc.)
	api.nvim_exec_autocmds("ColorScheme", { pattern = g.colors_name })

	-- 2. Notify custom listeners (specific to Witch)
	api.nvim_exec_autocmds("User", { pattern = "WitchPaletteChanged", data = active_palette_name })
end

--- Set up the Witch plugin.
--- @param opts table|witch.Config|nil User configuration options.
M.setup = function(opts)
	if opts then config(opts) end
	vim.o.termguicolors = true

	M.apply_palette(config.palette)

	local group = api.nvim_create_augroup(PLUG_NAME, { clear = true })
	setup_lazy_modules(group)

	-- Register the :Witch command with autocomplete
	-- This allows switching palettes by name with `:Witch <name>`
	-- This supports switching between built-in palettes by name and custom palettes too
	api.nvim_create_user_command("Witch", function(args) M.apply_palette(vim.trim(args.args)) end, {
		nargs = 1,
		force = true,
		complete = function(arg_lead)
			local candidates = M.available_palette_names()

			if vim.trim(arg_lead) == "" then return candidates end

			return vim.fn.matchfuzzy(candidates, arg_lead)
		end,
	})

	-- Initialize dimming feature if enabled
	local dim_config = config.dim
	if dim_config.enabled then
		autocmd("WinNew", {
			group = group,
			once = true,
			callback = function()
				local dim = require("witch.dim")
				dim.config(dim_config.excluded, dim_config.level, dim_config.fade_bg)
				dim.enable()

				api.nvim_create_user_command("WitchDimToggle", dim.toggle, {
					desc = "Toggle Witch dimming",
					force = true,
				})
			end,
		})
	end
end

return M
