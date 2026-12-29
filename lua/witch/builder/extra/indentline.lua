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
		{ "SnacksIndentScope", link = "IblScope" },
		{ "SnacksIndentChunk", link = "SnacksIndentScope" },
	}
end
