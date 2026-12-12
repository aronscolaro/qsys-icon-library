  local json = require("rapidjson")
  local TICK = 0.1
  local STEPS = 20
  local MODES_BY_NAME = {
    [MODES[1]] = "auto", [MODES[2]] = "static", [MODES[3]] = "follow", [MODES[4]] = "transition",
    [MODES[5]] = "cycle", [MODES[6]] = "rotate", [MODES[7]] = "pulse", [MODES[8]] = "slide"
  }
  local EFFECTS = { rotate = true, pulse = true, slide = true }
  local LOOPS = { cycle = true, rotate = true, pulse = true, slide = true }
  local ACCENTED = {
    ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["é"] = "e", ["ê"] = "e",
    ["í"] = "i", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ú"] = "u", ["ç"] = "c",
    ["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["É"] = "e", ["Ê"] = "e",
    ["Í"] = "i", ["Ó"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ú"] = "u", ["Ç"] = "c"
  }

  local byId, byLabel, slots, bySlotLabel = {}, {}, {}, {}
  for _, asset in ipairs(iconData) do
    asset.source = asset.frames and SOURCES[2] or SOURCES[3]
    asset.label = asset.name .. (asset.frames and " [AV]" or " [Lucide]")
    byId[asset.id], byLabel[asset.label] = asset, asset
  end

  local function clamp(value, low, high, fallback)
    local number = tonumber(value)
    if not number or number ~= number then return fallback end
    return math.min(high, math.max(low, number))
  end

  local function color(value, fallback)
    local hex = (value or ""):match("^%s*#?(%x%x%x%x%x%x)%s*$")
    return hex and "#" .. hex:upper() or fallback
  end

  local function svgNumber(value)
    return (string.format("%.3f", value):gsub(",", "."))
  end

  local function makeLegend(body, primary, accent, stroke)
    body = body:gsub("__UCI_PRIMARY__", primary):gsub("__UCI_ACCENT__", accent)
    body = body:gsub("__UCI_WIDTH_([%d.]+)__", function(factor)
      return svgNumber(stroke * tonumber(factor))
    end)
    local svg = '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 48 48"' ..
      ' fill="none" stroke="' .. primary .. '" stroke-width="' .. svgNumber(stroke) ..
      '" stroke-linecap="round" stroke-linejoin="round">' .. body .. '</svg>'
    return json.encode({ DrawChrome = false, IconData = Crypto.Base64Encode(svg) })
  end

  local function baseArtwork(asset, phase)
    if not asset.frames then return asset.art end
    local index = 1 + math.floor(phase * (#asset.frames - 1) + 0.5)
    return asset.frames[index]
  end

  local function motionArtwork(body, mode, phase)
    if mode == "rotate" then
      return '<g transform="rotate(' .. svgNumber(360 * phase) .. ' 24 24)">' ..
        '<g transform="translate(4.32 4.32)"><g transform="scale(.82)">' .. body .. '</g></g></g>'
    end
    local wave = (1 - math.cos(phase * 2 * math.pi)) / 2
    if mode == "pulse" then
      local scale = 0.75 + 0.25 * wave
      local center = svgNumber(24 * (1 - scale))
      return '<g opacity="' .. svgNumber(0.52 + 0.48 * wave) .. '">' ..
        '<g transform="translate(' .. center .. ' ' .. center .. ')"><g transform="scale(' ..
        svgNumber(scale) .. ')">' .. body .. '</g></g></g>'
    end
    return '<g transform="translate(0 ' .. svgNumber(8 * (wave - 0.5)) .. ')">' .. body .. '</g>'
  end

  local function paint(slot, phase)
    local artwork = slot.asset
    local frame = math.floor(clamp(phase, 0, 1, 0) * STEPS + 0.5)
    local moving = slot.loopStart ~= nil
    local stroke = clamp(slot.stroke.Value, 0.6, 4, 1.8)
    local primary = color(slot.primary.String, PRIMARY_COLOR)
    local accent = color(slot.accent.String, ACCENT_COLOR)
    local signature = table.concat({ artwork.id, slot.mode, frame, moving and 1 or 0, primary, accent, stroke }, "|")
    if signature == slot.signature then return end

    local amount = frame / STEPS
    local body = baseArtwork(artwork, EFFECTS[slot.mode] and (artwork.preview or 0) or amount)
    if slot.mode == "cycle" and artwork.hideWhenStopped and not moving then
      body = ""
    elseif moving and EFFECTS[slot.mode] then
      body = motionArtwork(body, slot.mode, amount)
    elseif not artwork.frames and (slot.mode == "follow" or slot.mode == "transition") then
      body = '<g opacity="' .. svgNumber(0.22 + 0.78 * amount) .. '">' .. body .. '</g>'
    end
    slot.icon.Legend = makeLegend(body, primary, accent, stroke)
    slot.signature = signature
  end

  local function level(slot)
    return clamp(slot.level.Position, 0, 1, 0)
  end

  local function duration(slot)
    return clamp(slot.duration.Value, 0.4, 10, 1.2)
  end

  -- A single timer advances every moving slot and stops when the last movement ends.
  IconLibraryTimer = Timer.New()

  local function syncTimer()
    local requested = false
    for _, slot in ipairs(slots) do
      if slot.transition or slot.loopStart then
        requested = true
        break
      end
    end
    if requested and not IconLibraryTimer:IsRunning() then IconLibraryTimer:Start(TICK)
    elseif not requested and IconLibraryTimer:IsRunning() then IconLibraryTimer:Stop() end
  end

  local function advanceSlot(slot, now)
    if slot.transition then
      local move = slot.transition
      local progress = clamp((now - move.start) / move.duration, 0, 1, 0)
      slot.phase = move.from + (move.target - move.from) * progress
      if progress >= 1 then slot.phase, slot.transition = move.target, nil end
    elseif slot.loopStart then
      local cycle = math.max(0, now - slot.loopStart) / slot.loopDuration
      if slot.mode == "cycle" and not slot.asset.spin then
        local stretch = cycle % 2
        slot.phase = stretch <= 1 and stretch or 2 - stretch
      else
        slot.phase = cycle % 1
      end
    end
    paint(slot, slot.phase)
  end

  IconLibraryTimer.EventHandler = function()
    local now = Timer.Now()
    for _, slot in ipairs(slots) do
      if slot.loopStart or slot.transition then advanceSlot(slot, now) end
    end
    syncTimer()
  end

  local function updateActive(slot)
    if not LOOPS[slot.mode] then return end
    slot.loopStart = slot.active.Boolean and Timer.Now() or nil
    slot.loopDuration = duration(slot)
    slot.phase = 0
    paint(slot, slot.phase)
    syncTimer()
  end

  local function configure(slot)
    slot.mode = MODES_BY_NAME[slot.modeChoice.String] or "auto"
    slot.loopStart, slot.transition = nil, nil
    if slot.mode == "auto" then
      if slot.asset.spin then slot.mode = "cycle"
      elseif slot.asset.frames then slot.mode = "follow"
      else slot.mode = "static" end
    elseif slot.mode == "cycle" and not slot.asset.frames then
      slot.mode = "pulse"
    end
    if LOOPS[slot.mode] then
      updateActive(slot)
      return
    end
    slot.phase = slot.mode == "static" and (slot.asset.preview or 0) or level(slot)
    paint(slot, slot.phase)
    syncTimer()
  end

  local function changeLevel(slot)
    if slot.mode == "follow" then
      slot.phase = level(slot)
      paint(slot, slot.phase)
      return
    end
    if slot.mode ~= "transition" then return end
    local now, target = Timer.Now(), level(slot)
    if slot.transition then advanceSlot(slot, now) end
    local span = math.abs(target - slot.phase) * duration(slot)
    if span <= TICK then
      slot.phase, slot.transition = target, nil
      paint(slot, slot.phase)
    else
      slot.transition = { from = slot.phase, target = target, start = now, duration = span }
    end
    syncTimer()
  end

  local function changeDuration(slot)
    if slot.loopStart then
      local now, nextDuration = Timer.Now(), duration(slot)
      local cycles = math.max(0, now - slot.loopStart) / slot.loopDuration
      slot.loopStart, slot.loopDuration = now - cycles * nextDuration, nextDuration
    elseif slot.transition then
      changeLevel(slot)
    end
  end

  local function selectIcon(slot, asset)
    slot.asset = asset
    slot.selection.String = asset.id
    slot.title.String = asset.name
    configure(slot)
  end

  local slotLabels = {}
  for index, starter in ipairs(STARTERS) do
    local function at(label) return Controls[numbered(label, index)] end
    local slot = {
      icon = at("Icon"), selection = at("Selection"), title = at("Icon Name"), modeChoice = at("Mode"),
      primary = at("Primary"), accent = at("Accent"), level = at("Level"), active = at("Active"),
      stroke = at("Stroke"), duration = at("Duration")
    }
    slots[index] = slot
    local slotLabel = numbered("Slot", index)
    slotLabels[index], bySlotLabel[slotLabel] = slotLabel, slot
    slot.modeChoice.Choices = MODES
    local function refresh() paint(slot, slot.phase) end
    slot.primary.EventHandler, slot.accent.EventHandler, slot.stroke.EventHandler = refresh, refresh, refresh
    slot.modeChoice.EventHandler = function() configure(slot) end
    slot.level.EventHandler = function() changeLevel(slot) end
    slot.active.EventHandler = function() updateActive(slot) end
    slot.duration.EventHandler = function() changeDuration(slot) end
    selectIcon(slot, byId[slot.selection.String] or byId[starter.id])
  end

  local result, target = Controls.Result, Controls["Target Slot"]
  local previous, nextPage = Controls.Previous, Controls.Next
  local apply, results = Controls.Apply, Controls.Results
  local status, preview = Controls["Library Status"], Controls.Preview
  local matches, visible, page = {}, {}, 1

  local function updatePreview()
    local asset = visible[result.String] and byLabel[result.String]
    apply.IsDisabled = not asset
    local body = asset and baseArtwork(asset, asset.preview or 0) or ""
    preview.Legend = makeLegend(body, PRIMARY_COLOR, ACCENT_COLOR, 1.8)
  end

  local function showResults()
    local pages = math.max(1, math.ceil(#matches / RESULT_PAGE_SIZE))
    page = math.max(1, math.min(page, pages))
    local first = 1 + (page - 1) * RESULT_PAGE_SIZE
    local choices = {}
    visible = {}
    for index = first, math.min(first + RESULT_PAGE_SIZE - 1, #matches) do
      local label = matches[index].label
      choices[#choices + 1] = label
      visible[label] = true
    end
    local current = result.String
    result.Choices = choices
    result.String = visible[current] and current or choices[1] or ""
    previous.IsDisabled, nextPage.IsDisabled = page <= 1, page >= pages
    results.String = string.format("%d found · %d / %d", #matches, page, pages)
    updatePreview()
  end

  local function filterLibrary()
    local source = Controls.Source.String
    local query = Controls.Search.String or ""
    query = query:gsub("[\194-\244][\128-\191]+", function(character) return ACCENTED[character] or " " end)
    local words = {}
    for word in query:lower():gmatch("[a-z0-9]+") do words[#words + 1] = word end
    matches = {}
    for _, asset in ipairs(iconData) do
      if source == SOURCES[1] or source == asset.source then
        local matchesQuery = true
        for _, word in ipairs(words) do
          if not asset.search:find(word, 1, true) then
            matchesQuery = false
            break
          end
        end
        if matchesQuery then matches[#matches + 1] = asset end
      end
    end
    page = 1
    status.String = ""
    showResults()
  end

  Controls.Source.Choices = SOURCES
  if Controls.Source.String ~= SOURCES[2] and Controls.Source.String ~= SOURCES[3] then
    Controls.Source.String = SOURCES[1]
  end
  target.Choices = slotLabels
  if not bySlotLabel[target.String] then target.String = slotLabels[1] end
  Controls.Source.EventHandler, Controls.Search.EventHandler = filterLibrary, filterLibrary
  result.EventHandler = updatePreview
  previous.EventHandler = function() page = page - 1; showResults() end
  nextPage.EventHandler = function() page = page + 1; showResults() end
  apply.EventHandler = function()
    local asset = visible[result.String] and byLabel[result.String]
    local slot = bySlotLabel[target.String]
    if not asset or not slot then return end
    selectIcon(slot, asset)
    status.String = asset.name .. " → " .. target.String
  end
  filterLibrary()
