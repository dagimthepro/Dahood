--!strict
-- Theme table: name -> { instance property, colour } (from v3 Menu/Services/Theme/ThemeProperties).
--
-- Fixed: v3 used "ScrollbarImageColor3", which is not a ScrollingFrame property
-- (the real name is ScrollBarImageColor3), so building the dropdown frame
-- errored and took BuilderService.init down with it.
-- Added: Button, Input, Label, Notification and CommandBar entries.

local rgb = Color3.fromRGB

export type PropertyDefinition = { any }

local ThemeProperties: { [string]: PropertyDefinition } = {
    -- Window
    WindowBorder = { "Color", rgb(30, 30, 35) },
    WindowShadow = { "ImageColor3", rgb(0, 0, 0) },
    WindowBackground = { "BackgroundColor3", rgb(19, 19, 23) },
    WindowTopDivider = { "BackgroundColor3", rgb(30, 30, 36) },
    WindowSubTitle = { "TextColor3", rgb(154, 154, 165) },
    WindowTitle = { "TextColor3", rgb(220, 220, 245) },
    WindowHeaderDivider = { "BackgroundColor3", rgb(70, 70, 78) },
    WindowHeaderBorder = { "BackgroundColor3", rgb(70, 70, 85) },
    WindowHeaderBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    WindowRightHeaderBorder = { "Color", rgb(35, 35, 42) },
    WindowRightHeaderBackground = { "BackgroundColor3", rgb(23, 23, 29) },

    -- Tab buttons
    TabButtonBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    TabButtonBorder = { "Color", rgb(70, 70, 85) },
    TabButtonImageSelected = { "ImageColor3", rgb(130, 130, 144) },
    TabButtonImageUnselected = { "ImageColor3", rgb(49, 49, 57) },
    TabButtonTextSelected = { "TextColor3", rgb(220, 220, 245) },
    TabButtonTextUnselected = { "TextColor3", rgb(61, 61, 71) },
    TabButtonTextHover = { "TextColor3", rgb(200, 200, 220) },
    TabButtonImageHover = { "ImageColor3", rgb(100, 100, 112) },
    TabButtonSlideBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    TabButtonSlideBorder = { "Color", rgb(70, 70, 85) },

    -- Sections
    SectionBorder = { "BackgroundColor3", rgb(35, 35, 42) },
    SectionBackground = { "BackgroundColor3", rgb(21, 21, 24) },
    SectionHeaderBackground = { "BackgroundColor3", rgb(26, 26, 31) },
    SectionHeaderTextSelected = { "TextColor3", rgb(194, 194, 207) },
    SectionHeaderTextUnselected = { "TextColor3", rgb(110, 110, 117) },
    SectionHeaderTextHover = { "TextColor3", rgb(150, 150, 160) },
    SectionHeaderLine = { "BackgroundColor3", rgb(168, 168, 180) },
    SectionHeaderImage = { "ImageColor3", rgb(168, 168, 180) },

    -- Elements
    ElementTextUnselected = { "TextColor3", rgb(80, 80, 85) },
    ElementTextHover = { "TextColor3", rgb(150, 150, 160) },
    ElementTextSelectedHover = { "TextColor3", rgb(166, 166, 188) },
    ElementTextSelected = { "TextColor3", rgb(216, 216, 235) },
    ElementBackgroundSelected = { "BackgroundColor3", rgb(95, 95, 113) },
    ElementBackgroundUnselected = { "BackgroundColor3", rgb(29, 29, 34) },
    ElementBorderUnselected = { "Color", rgb(37, 37, 43) },
    ElementBorderSelected = { "Color", rgb(113, 113, 134) },
    ElementBorderHover = { "Color", rgb(42, 42, 49) },

    -- Toggle
    ToggleCircleSelected = { "BackgroundColor3", rgb(184, 184, 212) },
    ToggleCircleUnselected = { "BackgroundColor3", rgb(59, 59, 68) },
    ToggleCircleBorderSelected = { "Color", rgb(114, 114, 132) },
    ToggleCircleBorderUnselected = { "Color", rgb(43, 43, 50) },

    -- Slider
    SliderBarFill = { "BackgroundColor3", rgb(95, 95, 113) },
    SliderBarFillBorder = { "Color", rgb(113, 113, 134) },
    SliderCircleHover = { "BackgroundColor3", rgb(121, 121, 144) },
    SliderCircleSelected = { "BackgroundColor3", rgb(184, 184, 212) },
    SliderCircleUnselected = { "BackgroundColor3", rgb(59, 59, 68) },
    SliderCircleBorderSelected = { "Color", rgb(114, 114, 132) },
    SliderCircleBorderUnselected = { "Color", rgb(43, 43, 50) },
    SliderValueBoxBackgroundSelected = { "BackgroundColor3", rgb(95, 95, 113) },
    SliderValueBoxBackgroundUnselected = { "BackgroundColor3", rgb(29, 29, 34) },
    SliderValueBoxBorderSelected = { "Color", rgb(115, 115, 136) },
    SliderValueBoxBorderUnselected = { "Color", rgb(37, 37, 43) },
    SliderValueTextUnselected = { "TextColor3", rgb(69, 69, 81) },
    SliderValueTextSelected = { "TextColor3", rgb(198, 198, 221) },

    -- Dropdown
    DropdownBoxTextUnselected = { "TextColor3", rgb(69, 69, 81) },
    DropdownBoxTextSelected = { "TextColor3", rgb(198, 198, 221) },
    DropdownDividerUnselected = { "BackgroundColor3", rgb(37, 37, 43) },
    DropdownDividerSelected = { "BackgroundColor3", rgb(116, 116, 134) },
    DropdownImageUnselected = { "ImageColor3", rgb(59, 59, 68) },
    DropdownImageSelected = { "ImageColor3", rgb(184, 184, 212) },
    DropdownOptionTextSelected = { "TextColor3", rgb(195, 195, 213) },
    DropdownOptionTextUnselected = { "TextColor3", rgb(83, 83, 89) },
    DropdownOptionTextHover = { "TextColor3", rgb(150, 150, 160) },
    DropdownOptionImage = { "ImageColor3", rgb(216, 216, 235) },
    DropdownOptionDivider = { "BackgroundColor3", rgb(54, 54, 63) },
    DropdownOptionBackground = { "BackgroundColor3", rgb(33, 33, 39) },
    DropdownOptionBorder = { "Color", rgb(46, 46, 54) },
    DropdownOptionScrollBar = { "ScrollBarImageColor3", rgb(129, 129, 150) },
    DropdownOptionIndicator = { "BackgroundColor3", rgb(216, 216, 235) },
    DropdownOptionHoverBackground = { "BackgroundColor3", rgb(40, 40, 48) },

    -- Button (new)
    ButtonBackground = { "BackgroundColor3", rgb(29, 29, 34) },
    ButtonBorder = { "Color", rgb(37, 37, 43) },
    ButtonBorderHover = { "Color", rgb(113, 113, 134) },
    ButtonText = { "TextColor3", rgb(198, 198, 221) },

    -- Input (new)
    InputBackground = { "BackgroundColor3", rgb(29, 29, 34) },
    InputBorder = { "Color", rgb(37, 37, 43) },
    InputBorderFocused = { "Color", rgb(113, 113, 134) },
    InputText = { "TextColor3", rgb(198, 198, 221) },
    InputPlaceholder = { "PlaceholderColor3", rgb(69, 69, 81) },

    -- Label (new)
    LabelText = { "TextColor3", rgb(110, 110, 117) },

    -- Notifications (new)
    NotificationBackground = { "BackgroundColor3", rgb(21, 21, 24) },
    NotificationBorder = { "Color", rgb(35, 35, 42) },
    NotificationText = { "TextColor3", rgb(216, 216, 235) },
    NotificationAccentInfo = { "BackgroundColor3", rgb(113, 113, 134) },
    NotificationAccentSuccess = { "BackgroundColor3", rgb(95, 180, 120) },
    NotificationAccentWarn = { "BackgroundColor3", rgb(214, 170, 80) },
    NotificationAccentError = { "BackgroundColor3", rgb(210, 85, 85) },

    -- Command bar (new)
    CommandBarBackground = { "BackgroundColor3", rgb(19, 19, 23) },
    CommandBarBorder = { "Color", rgb(70, 70, 85) },
    CommandBarText = { "TextColor3", rgb(220, 220, 245) },
    CommandBarPrompt = { "TextColor3", rgb(130, 130, 144) },
    CommandBarHint = { "TextColor3", rgb(110, 110, 117) },
    CommandBarPlaceholder = { "PlaceholderColor3", rgb(61, 61, 71) },
}

return ThemeProperties
