-- Developed by Aron Scolaro
-- SPDX-License-Identifier: GPL-3.0-only
PluginInfo = {
  Name = "Utilities~Icon Library",
  Version = "1.0.1.0",
  BuildVersion = "1.0.1.0",
  Id = "3209cb64-f1b3-4571-92b5-eb3676dbc294",
  Author = "Aron Scolaro",
  Description = "Search and reuse still or animated icon controls in a Q-SYS UCI."
}

local PAGES = { "Library", "Slots 01–04", "Slots 05–08", "Slots 09–12" }
local SOURCES = { "All", "Animated AV", "Lucide" }
local MODES = {
  "Automatic", "Static", "Follow Level", "Transition to Level",
  "Cycle While Active", "Rotate While Active", "Pulse While Active", "Slide While Active"
}
local PRIMARY_COLOR, ACCENT_COLOR = "#B7A6FF", "#FFCE75"
local RESULT_PAGE_SIZE = 24
local SLOT_COUNT = #STARTERS

local function numbered(label, slot)
  return string.format("%s %02d", label, slot)
end

function GetColor()
  return { 97, 41, 217 }
end

function GetPrettyName()
  return "Icon Library"
end

function GetPages()
  local result = {}
  for _, page in ipairs(PAGES) do result[#result + 1] = { name = page } end
  return result
end

function GetProperties()
  return {}
end

function GetControls()
  local controls = {}
  local function add(name, kind, properties, input)
    local control = { Name = name, ControlType = kind }
    for key, value in pairs(properties or {}) do control[key] = value end
    if input then control.UserPin, control.PinStyle = true, "Input" end
    controls[#controls + 1] = control
  end
  local function text(name, value, input)
    add(name, "Text", { DefaultValue = value }, input)
  end
  local function number(name, units, minimum, maximum, value, input)
    add(name, "Knob", { ControlUnit = units, Min = minimum, Max = maximum, DefaultValue = value }, input)
  end
  local function indicator(name, value)
    add(name, "Indicator", { IndicatorType = "Text", DefaultValue = value })
  end

  text("Source", SOURCES[1])
  text("Search", "")
  text("Result", "")
  text("Target Slot", numbered("Slot", 1))
  indicator("Results", "")
  indicator("Library Status", "")
  for _, trigger in ipairs({ "Previous", "Next", "Apply" }) do
    add(trigger, "Button", { ButtonType = "Trigger" })
  end
  add("Preview", "Button", { ButtonType = "Toggle" })

  for slot, starter in ipairs(STARTERS) do
    local function name(label) return numbered(label, slot) end
    add(name("Icon"), "Button", { ButtonType = "Toggle" })
    text(name("Selection"), starter.id)
    indicator(name("Icon Name"), starter.name)
    text(name("Mode"), MODES[1])
    text(name("Primary"), PRIMARY_COLOR, true)
    text(name("Accent"), ACCENT_COLOR, true)
    number(name("Level"), "Position", 0, 1, 0, true)
    add(name("Active"), "Button", { ButtonType = "Toggle", DefaultValue = false }, true)
    number(name("Stroke"), "Float", 0.6, 4, 1.8)
    number(name("Duration"), "Seconds", 0.4, 10, 1.2)
  end
  return controls
end

function GetControlLayout(props)
  local layout, graphics = {}, {}
  local page = props and props.page_index and props.page_index.Value or 1
  local background, panel = { 26, 22, 39 }, { 39, 33, 55 }
  local field, border = { 51, 44, 68 }, { 75, 67, 93 }
  local ink, muted, accent = { 248, 245, 255 }, { 200, 193, 219 }, { 99, 59, 210 }

  local function box(x, y, width, height, fill)
    graphics[#graphics + 1] = {
      Type = "GroupBox", Text = "", Position = { x, y }, Size = { width, height },
      Fill = fill, StrokeColor = border, StrokeWidth = 1, ZOrder = -100 + #graphics
    }
  end
  local function label(text, x, y, width, height, size, color)
    graphics[#graphics + 1] = {
      Type = "Label", Text = text, Position = { x, y }, Size = { width, height },
      Color = color or ink, TextColor = color or ink,
      HTextAlign = "Left", VTextAlign = "Center", FontSize = size or 13
    }
  end
  local function widget(name, style, x, y, width, height, properties)
    local control = {
      Style = style, Position = { x, y }, Size = { width, height }, PrettyName = name,
      Color = field, TextColor = ink, StrokeColor = border, FontSize = 13, CornerRadius = 4
    }
    for key, value in pairs(properties or {}) do control[key] = value end
    layout[name] = control
  end
  local function button(name, legend, x, y, width, height, style, color)
    widget(name, "Button", x, y, width, height, {
      ButtonStyle = style or "Trigger", ButtonVisualStyle = "Flat", HTextAlign = "Center",
      Legend = legend, Color = color or field, Margin = 0, Padding = 3
    })
  end
  local function readout(name, x, y, width, height)
    widget(name, "Text", x, y, width, height, { TextBoxStyle = "NoBackground", HTextAlign = "Left" })
  end
  local function icon(name, x, y, width, height, placeholder)
    button(name, placeholder, x, y, width, height, "Toggle", background)
    layout[name].StrokeWidth = 0
    layout[name].FontSize = 11
  end

  box(0, 0, 960, 583, background)
  label("Icon Library", 24, 16, 420, 33, 26)
  label("Developed by Aron Scolaro  ·  GPLv3", 626, 19, 310, 25, 13, muted)
  if page == 1 then
    label(LIBRARY_SIZE .. " icons  ·  Copy the numbered controls to a UCI in Design mode.", 25, 54, 880, 22, 13, muted)
    box(24, 90, 542, 469, panel)
    box(582, 90, 354, 469, panel)
    label("Copy to UCI", 39, 104, 445, 23, 18)

    for slot = 1, SLOT_COUNT do
      local x = 38 + ((slot - 1) % 4) * 130
      local y = 139 + math.floor((slot - 1) / 4) * 132
      box(x, y, 123, 120, background)
      label(numbered("Slot", slot), x + 9, y + 5, 104, 18, 12, muted)
      icon(numbered("Icon", slot), x + 8, y + 25, 107, 65, numbered("Icon", slot))
      readout(numbered("Icon Name", slot), x + 7, y + 94, 112, 20)
    end

    label("Browse Library", 598, 104, 300, 23, 18)
    label("Source", 598, 141, 120, 19, 12, muted)
    label("Search", 723, 141, 197, 19, 12, muted)
    widget("Source", "ComboBox", 598, 162, 113, 30)
    widget("Search", "Text", 723, 162, 196, 30)
    label("Icon", 598, 204, 321, 19, 12, muted)
    widget("Result", "ComboBox", 598, 226, 321, 31)
    button("Previous", "Previous", 598, 268, 78, 28)
    readout("Results", 683, 269, 153, 27)
    button("Next", "Next", 843, 268, 76, 28)
    label("Selection preview", 598, 307, 321, 19, 12, muted)
    icon("Preview", 598, 330, 321, 103, "Emulate to browse")
    label("Target slot", 598, 445, 148, 19, 12, muted)
    widget("Target Slot", "ComboBox", 598, 468, 143, 34)
    button("Apply", "Apply to Slot", 752, 468, 167, 34, "Trigger", accent)
    readout("Library Status", 598, 515, 324, 26)
    return layout, graphics
  end

  label("Wire Level and Active pins to equipment feedback. Set the palette and animation in Emulate.", 25, 54, 890, 22, 13, muted)
  local firstSlot = 1 + (page - 2) * 4
  for slot = firstSlot, math.min(firstSlot + 3, SLOT_COUNT) do
    local index = slot - firstSlot
    local x = 24 + index % 2 * 464
    local y = 90 + math.floor(index / 2) * 238
    local function name(title) return numbered(title, slot) end
    box(x, y, 448, 222, panel)
    label(numbered("Slot", slot), x + 14, y + 10, 90, 27, 18)
    readout(name("Icon Name"), x + 99, y + 11, 332, 25)
    icon(name("Icon"), x + 14, y + 46, 91, 86, name("Icon"))
    button(name("Active"), "Active", x + 14, y + 146, 91, 29, "Toggle")
    label("Animation", x + 120, y + 43, 312, 17, 12, muted)
    widget(name("Mode"), "ComboBox", x + 120, y + 63, 312, 29)
    label("Primary color", x + 120, y + 99, 150, 19, 12, muted)
    label("Accent color", x + 282, y + 99, 150, 19, 12, muted)
    widget(name("Primary"), "Text", x + 120, y + 119, 150, 28)
    widget(name("Accent"), "Text", x + 282, y + 119, 150, 28)
    label("Level", x + 120, y + 158, 94, 18, 12, muted)
    label("Duration", x + 227, y + 158, 94, 18, 12, muted)
    label("Stroke", x + 334, y + 158, 98, 18, 12, muted)
    widget(name("Level"), "Fader", x + 120, y + 179, 96, 28, { ShowTextbox = true })
    widget(name("Duration"), "Fader", x + 227, y + 179, 96, 28, { ShowTextbox = true })
    widget(name("Stroke"), "Fader", x + 334, y + 179, 98, 28, { ShowTextbox = true })
  end
  return layout, graphics
end
