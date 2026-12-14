---@param palette witch.Palette
---@param palette_name witch.PaletteName
return function(palette, palette_name)
    return {
        -- ====================================================================
        -- URL-OPEN: INLINE LINKS
        -- ====================================================================
        -- Every detected link in the buffer.
        { "UrlOpenLink", underline = true },

        -- The link the cursor would open (under the cursor / next on row).
        {
            "UrlOpenLinkActive",
            fg = palette.link,
            underline = true,
        },

        -- ====================================================================
        -- URL-OPEN: CONFIRM WINDOW
        -- ====================================================================
        { "UrlOpenConfirmBorder", link = "FloatBorder" },
        { "UrlOpenConfirmBorderWarning", fg = palette.warn },
        { "UrlOpenConfirmTitle", link = "FloatTitle" },
        { "UrlOpenConfirmTitleWarning", fg = palette.warn, bold = true },
        { "UrlOpenConfirmFooter", link = "FloatFooter" },
        { "UrlOpenConfirmLink", fg = palette.link },
        { "UrlOpenConfirmWarning", fg = palette.warn },
    }
end
