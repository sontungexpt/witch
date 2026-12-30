--- @param palette witch.Palette
--- @param palette_name witch.PaletteName
return function(palette, palette_name)
	local bg, fg = palette.bg, palette.fg_muted
	local accent, accent_alt = palette.orange, palette.cyan

	return {
		-- Mason
		{ "MasonNormal", link = "NormalFloat" },
		{ "MasonBackdrop", bg = palette.bg_bar },
		{ "MasonHeading", fg = palette.fg_strong, bold = true },
		{ "MasonHeader", fg = bg, bg = accent, bold = true },
		{ "MasonHeaderSecondary", fg = bg, bg = accent_alt, bold = true },

		{ "MasonHighlight", fg = accent_alt },
		{ "MasonHighlightBlock", fg = bg, bg = accent_alt },
		{ "MasonHighlightBlockBold", link = "MasonHeaderSecondary" },
		{ "MasonHighlightSecondary", fg = accent },
		{ "MasonHighlightBlockSecondary", fg = bg, bg = accent },
		{ "MasonHighlightBlockBoldSecondary", link = "MasonHeader" },
		{ "MasonLink", link = "MasonHighlight" },

		{ "MasonMuted", fg = fg },
		{ "MasonMutedBlock", fg = bg, bg = palette.border },
		{ "MasonMutedBlockBold", fg = bg, bg = palette.border, bold = true },
		{ "MasonError", link = "ErrorMsg" },
		{ "MasonWarning", link = "WarningMsg" },

		-- Mason Scout (uses default links; no extra highlights needed. It already link to Mason Highlight)
	}
end
