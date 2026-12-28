--- @param palette witch.Palette
--- @param palette_name witch.PaletteName
return function(palette, palette_name)
	return {
		-- ====================================================================
		-- MASON-SCOUT: UI
		-- ====================================================================
		{ "MasonScoutTabActive", link = "PmenuSel" },
		{ "MasonScoutCursor", link = "CursorLine" },
		{ "MasonScoutRecommended", fg = palette.orange },
	}
end
