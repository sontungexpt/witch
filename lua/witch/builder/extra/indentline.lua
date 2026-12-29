--- @param palette witch.Palette
--- @param palette_name witch.PaletteName
return function(palette, palette_name)
	return {
		-- Indent Blankline
		{ "IblScope", fg = palette.purple, nocombine = true },
		{ "IblIndent", fg = palette.border_subtle, nocombine = true },

		-- Blink Indent
		{ "BlinkIndent", link = "IblIndent" },

		-- Snacks Indent
		{ "SnacksIndent", link = "IblIndent" },
		{ "SnacksIndentScope", fg = palette.purple, nocombine = true },
		{ "SnacksIndentChunk", link = "SnacksIndentScope" },
	}
end
