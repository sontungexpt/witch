--- @param palette witch.Palette
--- @param palette_name witch.PaletteName
return function(palette, palette_name)
	return {
		-- ====================================================================
		-- MASON: BASE
		-- ====================================================================
		{ "MasonNormal", link = "NormalFloat" },
		{ "MasonBackdrop", bg = palette.bg_bar },
		{ "MasonHeading", fg = palette.fg_strong, bold = true },

		-- ====================================================================
		-- MASON: HEADERS
		-- ====================================================================
		{ "MasonHeader", fg = palette.bg, bg = palette.orange, bold = true },
		{ "MasonHeaderSecondary", fg = palette.bg, bg = palette.cyan, bold = true },

		-- ====================================================================
		-- MASON: HIGHLIGHTS
		-- ====================================================================
		{ "MasonHighlight", fg = palette.cyan },
		{ "MasonHighlightBlock", fg = palette.bg, bg = palette.cyan },
		{ "MasonHighlightBlockBold", fg = palette.bg, bg = palette.cyan, bold = true },
		{ "MasonHighlightSecondary", fg = palette.orange },
		{ "MasonHighlightBlockSecondary", fg = palette.bg, bg = palette.orange },
		{ "MasonHighlightBlockBoldSecondary", fg = palette.bg, bg = palette.orange, bold = true },
		{ "MasonLink", link = "MasonHighlight" },

		-- ====================================================================
		-- MASON: MUTED / STATUS
		-- ====================================================================
		{ "MasonMuted", fg = palette.fg_muted },
		{ "MasonMutedBlock", fg = palette.bg, bg = palette.fg_muted },
		{ "MasonMutedBlockBold", fg = palette.bg, bg = palette.fg_muted, bold = true },
		{ "MasonError", link = "ErrorMsg" },
		{ "MasonWarning", link = "WarningMsg" },
	}
end
