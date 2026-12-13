-- Developed by Aron Scolaro
-- SPDX-License-Identifier: GPL-3.0-only
-- Run with Lua 5.3 after building the standalone plugin.
local loadPlugin = assert(loadfile("dist/Icon Library.qplug"))
loadPlugin()
assert(type(GetProperties()) == "table" and next(GetProperties()) == nil)
assert(#GetPages() == 4)
for page = 1, 4 do
  local layout, graphics = GetControlLayout({page_index={Value=page}})
  assert(next(layout))
  local credit = false
  for _, g in ipairs(graphics) do
    if (g.Text or ""):find("Developed by Aron Scolaro", 1, true) then credit = true end
  end
  assert(credit)
end

-- Mock the SDK boundary while checking the actual SVG and selection logic.
Controls = {}
for _, definition in ipairs(GetControls()) do
  local default = definition.DefaultValue
  Controls[definition.Name] = {
    String = type(default) == "string" and default or "",
    Value = type(default) == "number" and default or 0,
    Boolean = default == true,
  }
end
Timer = { Now = function() return 100 end, New = function()
  return { Start = function(self) self.running = true end,
    Stop = function(self) self.running = false end,
    IsRunning = function(self) return self.running end }
end }
Crypto = { Base64Encode = function(svg)
  assert(svg:find("<svg", 1, true) and svg:find("</svg>", 1, true))
  return svg
end }
package.preload.rapidjson = function()
  return { encode = function(data) return data.IconData end }
end
loadPlugin()
assert(#Controls.Result.Choices == 24)
Controls.Next.EventHandler()
assert(not Controls.Previous.IsDisabled)
Controls.Search.String = "camera"
Controls.Search.EventHandler()
assert(Controls.Previous.IsDisabled and #Controls.Result.Choices > 0)
Controls["Target Slot"].String = "Slot 12"
local first = Controls["Selection 01"].String
Controls.Apply.EventHandler()
assert(Controls["Library Status"].String:find("Slot 12", 1, true))
assert(Controls["Selection 01"].String == first)
local selection = Controls["Selection 12"].String
Controls.Search.String = "qsysunmatchedword123456"
Controls.Search.EventHandler()
assert(Controls.Apply.IsDisabled)
Controls.Apply.EventHandler()
assert(Controls["Selection 12"].String == selection)
print("Icon Library: four pages, search, paging, slot isolation and empty results passed.")
