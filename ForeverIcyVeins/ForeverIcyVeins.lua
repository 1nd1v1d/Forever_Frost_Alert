local addonName = ...
local _, playerClass = UnitClass("player")
if playerClass ~= "MAGE" then
    return
end

-- Blizzard's built-in proc overlay art; no external textures or libraries.
-- Frost: the Fingers of Frost proc aura (not the talent or Icy Veins), left wing at 1 charge, right at 2.
-- Arcane: the Missile Barrage proc aura (SoD ID and the Forever client ID); it does not stack, so both wings show.
local PROCS = {
    frost = { key = "FingersOfFrost", texture = 449489, spells = { [400670] = true }, charges = true },
    arcane = { key = "MissileBarrage", texture = 449486, spells = { [400589] = true, [1326083] = true } },
}
-- Stack icons: spell icon, stack count and remaining seconds, side by side on one movable anchor.
-- Heating Up (fire, 20 s, 3 stacks in Forever).
-- Arcane Blast (400573, 18 s) is a debuff on the mage. Blizzard forbids filtering player debuffs by spell ID,
-- so this slot takes any debuff the player cast on themself; for a mage that is Arcane Blast.
local STACK_ICONS = {
    { key = "HeatingUp", spellID = 400625, maxStacks = 3, filter = "HELPFUL",
        candidateFilters = { includeSpellIDs = { [400625] = true } } },
    { key = "ArcaneBlast", spellID = 400573, maxStacks = 4, filter = "HARMFUL|PLAYER" },
}
-- Stack icon positions are relative to the wings' center.
local DEFAULTS = {
    scale = 1, alpha = 0.9, x = 0, y = 0, blink = true, drain = false, gap = 145,
    HeatingUpX = 0, HeatingUpY = 0, ArcaneBlastX = -76, ArcaneBlastY = 0, HeatingUpScale = 1, ArcaneBlastScale = 1,
    HeatingUpAlpha = 0.9, ArcaneBlastAlpha = 0.9, WingsShown = true, HeatingUpShown = true, ArcaneBlastShown = true,
}
-- Native wings are restricted after setup, so spacing is an inline-art offset around this anchor.
local BASE_GAP = 145
-- Both procs last 15 s; the preview aura lasts 5 s.
local DRAIN_SECONDS, PREVIEW_SECONDS = 15, 5
local VERSION = "0.5.1"
local L = GetLocale() == "deDE" and {
    preview = "5 Sekunden Vorschau: %s; mit deinen Anzeige-Einstellungen.",
    spellHelp = "Bei abweichender Eisige-Finger-Buff-ID: /fiv spell ID; Standard wiederherstellen: /fiv spell auto",
    names = { frost = "Eisige Finger", arcane = "Geschosssalve", heatingup = "Aufwaermen", arcaneblast = "Arkanschlag",
        wings = "Fluegel" },
    info = { wings = "Eisige Finger (links 1, rechts 2 Aufladungen) und Geschosssalve.",
        heatingup = "Symbol mit Stapeln und Restzeit. Position relativ zur Fluegelmitte.",
        arcaneblast = "Symbol mit Stapeln und Restzeit. Position relativ zur Fluegelmitte." },
    status = "Version %s; Eisige Finger, Geschosssalve, Aufwaermen und Arkanschlag; Skalierung %.2f; Deckkraft %.2f; Position %.0f / %.0f; Blinken %s; Buff-ID %s.",
    combat = "Vorschau und Einstellungen sind ausserhalb des Kampfes verfuegbar.",
    position = "Position: /fiv pos [heatingup|arcaneblast] X Y (z.B. /fiv pos 0 -50)",
    scaleHelp = "Groesse: /fiv scale [heatingup|arcaneblast] 0.5-2",
    alphaHelp = "Deckkraft: /fiv alpha [heatingup|arcaneblast] 0-1",
    gapHelp = "/fiv gap 0-600",
    spell = "/fiv spell ID oder /fiv spell auto",
    saved = "Gespeichert. Mit /fiv test ansehen.",
    failed = "Die Forever-Auraanzeige konnte nicht gestartet werden: ",
    shown = "Anzeigen",
    blink = "Blinken in den letzten 5 Sekunden",
    drain = "Symbol leert sich ueber die gesamte Laufzeit",
    drainHelp = "/fiv drain on oder /fiv drain off",
    transparency = "Transparenz: %d%%",
    scale = "Groesse: %d%%",
    x = "Horizontal: %d",
    y = "Vertikal: %d",
    gap = "Abstand der Aufladungen: %d",
    previewButton = "Vorschau",
    resetButton = "Zuruecksetzen",
    close = "Schliessen",
    menuHint = "Wird sofort pro Charakter gespeichert. Aenderungen nur ausserhalb des Kampfes.",
    enabled = "an",
    disabled = "aus",
    blinkHelp = "/fiv blink on oder /fiv blink off",
} or {
    preview = "Showing a preview of %s for 5 seconds, using your display settings.",
    spellHelp = "Override the Fingers of Frost buff ID: /fiv spell ID; restore the default: /fiv spell auto",
    names = { frost = "Fingers of Frost", arcane = "Missile Barrage", heatingup = "Heating Up", arcaneblast = "Arcane Blast",
        wings = "Wings" },
    info = { wings = "Fingers of Frost (left 1, right 2 charges) and Missile Barrage.",
        heatingup = "Icon with stacks and time left. Position is relative to the wings' center.",
        arcaneblast = "Icon with stacks and time left. Position is relative to the wings' center." },
    status = "Version %s; Fingers of Frost, Missile Barrage, Heating Up and Arcane Blast; Scale %.2f; Opacity %.2f; Position %.0f / %.0f; Blinking %s; Buff ID %s.",
    combat = "Preview and settings are available outside combat.",
    position = "Position: /fiv pos [heatingup|arcaneblast] X Y (e.g. /fiv pos 0 -50)",
    scaleHelp = "Size: /fiv scale [heatingup|arcaneblast] 0.5-2",
    alphaHelp = "Opacity: /fiv alpha [heatingup|arcaneblast] 0-1",
    gapHelp = "/fiv gap 0-600",
    spell = "/fiv spell ID or /fiv spell auto",
    saved = "Saved. Use /fiv test to preview.",
    failed = "Could not start the Forever aura display: ",
    shown = "Show this display",
    blink = "Blink during the last 5 seconds",
    drain = "Icon drains over the whole duration",
    drainHelp = "/fiv drain on or /fiv drain off",
    transparency = "Transparency: %d%%",
    scale = "Size: %d%%",
    x = "Horizontal: %d",
    y = "Vertical: %d",
    gap = "Charge spacing: %d",
    previewButton = "Preview",
    resetButton = "Reset",
    close = "Close",
    menuHint = "Saved immediately per character. Change settings outside combat.",
    enabled = "on",
    disabled = "off",
    blinkHelp = "/fiv blink on or /fiv blink off",
}
-- Everything /fiv pos|scale|alpha|test can address; both wing procs share the root position, size and opacity.
local ELEMENTS = {
    { name = "frost", label = "wings", proc = PROCS.frost, x = "x", y = "y", scale = "scale", alpha = "alpha",
        shown = "WingsShown" },
    { name = "arcane", proc = PROCS.arcane, x = "x", y = "y", scale = "scale", alpha = "alpha", shown = "WingsShown" },
    { name = "heatingup", icon = STACK_ICONS[1], x = "HeatingUpX", y = "HeatingUpY", scale = "HeatingUpScale",
        alpha = "HeatingUpAlpha", shown = "HeatingUpShown" },
    { name = "arcaneblast", icon = STACK_ICONS[2], x = "ArcaneBlastX", y = "ArcaneBlastY", scale = "ArcaneBlastScale",
        alpha = "ArcaneBlastAlpha", shown = "ArcaneBlastShown" },
}
-- The menu shows the shared wings once as one tab; the frost preview stands for both, also in the all-in-one preview.
local MENU_ELEMENTS = { ELEMENTS[1], ELEMENTS[3], ELEMENTS[4] }
local SpellTexture = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture
local settings, root, wingFrame, container, options, appliedBlink
local previews = {}
local nativeWings = {}
local previewGeneration = 0

local function Say(message)
    print("|cff80dfffForever Mage Procs:|r " .. message)
end

local function Number(value, fallback, minimum, maximum)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return fallback
    end
    return math.min(maximum, math.max(minimum, value))
end

local function FindElement(name)
    name = name:lower()
    if name == "" then return ELEMENTS[1] end
    for _, element in ipairs(ELEMENTS) do
        if element.name == name then return element end
    end
end

local function SlotKey(proc, side)
    return proc.key .. (side == -1 and "Left" or "Right")
end

local function SpellFilters(proc)
    local spells = proc.spells
    if proc.charges and settings.spellID then
        spells = { [settings.spellID] = true }
    end
    return { includeSpellIDs = spells }
end

local function UpdateSpellFilters()
    for _, side in ipairs({ -1, 1 }) do
        container:SetAuraSlotCandidateFilters(SlotKey(PROCS.frost, side), SpellFilters(PROCS.frost))
    end
end

-- Inline artwork of one wing; fraction < 1 crops the top, keeping the bottom edge in place.
local function WingArt(proc, side, fraction)
    local left, right = 0, 128
    if side == 1 then
        left, right = 128, 0
    end
    local height = math.max(1, math.floor(256 * fraction + 0.5))
    return string.format("|T%d:%d:128:%d:%d:128:256:%d:%d:%d:256|t",
        proc.texture, height, side * (settings.gap - BASE_GAP), -(256 - height) / 2, left, right, 256 - height)
end

local function BlinkFormatter(proc, side, drainSeconds)
    local art = WingArt(proc, side, 1)
    local formatter = C_StringUtil.CreateNumericRuleFormatter()
    if settings.drain then
        -- Same preconfigured-rule approach: crop steps spread over the whole duration.
        local steps = 30
        for step = 0, steps - 1 do
            formatter:AddBreakpoint({ threshold = drainSeconds * step / steps, format = WingArt(proc, side, (step + 1) / steps) })
        end
        formatter:AddBreakpoint({ threshold = drainSeconds, format = art })
        return formatter
    end
    if not settings.blink then
        formatter:AddBreakpoint({ threshold = 0, format = art })
        return formatter
    end
    -- Preconfigure a display rule for every half-cycle. Blizzard evaluates
    -- these against the real remaining duration; Lua never reads secret time.
    -- Frequency rises continuously from 1 Hz at 5 seconds to 4 Hz at expiry:
    -- phase(t) = t + 0.3*t*t, with t = seconds since the warning began.
    for halfCycle = 25, 1, -1 do
        local elapsed = (math.sqrt(1 + 0.6 * halfCycle) - 1) / 0.6
        formatter:AddBreakpoint({
            threshold = math.max(0, 5 - elapsed),
            format = (halfCycle - 1) % 2 == 0 and art or "",
        })
    end
    formatter:AddBreakpoint({ threshold = 5, format = art })
    return formatter
end

local function CreateWing(parent, proc, side, drainSeconds)
    -- Inline artwork lets a native duration text binding render or clear the
    -- wing using the formatter, without comparing hidden aura data in Lua.
    local wing = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    wing:SetSize(512, 300)
    wing:SetPoint("CENTER", parent, "CENTER", side * BASE_GAP, 0)
    wing:SetWordWrap(false)
    wing:SetJustifyH("CENTER")
    wing:SetJustifyV("MIDDLE")
    local binding = C_DurationUtil.CreateDurationTextBinding()
    binding:SetFormatter(BlinkFormatter(proc, side, drainSeconds))
    binding:SetExpiredText("")
    binding:SetZeroDurationText("")
    binding:SetUpdateInterval(0.02)
    return wing, binding
end

local function ApplySettings()
    root:ClearAllPoints()
    root:SetPoint("CENTER", UIParent, "CENTER", settings.x, settings.y)
    root:SetScale(settings.scale)
    -- Opacity sits on each display's own plain parent, so wings and icons fade independently.
    wingFrame:SetAlpha(settings.alpha)
    -- Hiding the plain parent hides the native display and its preview; the protected buttons stay untouched.
    wingFrame:SetShown(settings.WingsShown)
    -- Native icons are anchored to these plain frames, so moving them never touches the protected buttons.
    for _, element in ipairs(ELEMENTS) do
        if element.icon then
            element.icon.anchor:ClearAllPoints()
            element.icon.anchor:SetPoint("CENTER", root, "CENTER", settings[element.x], settings[element.y])
            element.icon.anchor:SetSize(64 * settings[element.scale], 64 * settings[element.scale])
            element.icon.anchor:SetAlpha(settings[element.alpha])
            element.icon.anchor:SetShown(settings[element.shown])
        end
    end
    if container and appliedBlink ~= tostring(settings.blink) .. tostring(settings.drain) .. settings.gap then
        -- Native binding configuration may be changed outside combat. Rebind
        -- explicitly: do not rely on copied formatters sharing mutable state.
        for _, record in ipairs(nativeWings) do
            record.binding:SetFormatter(BlinkFormatter(record.proc, record.side, DRAIN_SECONDS))
            record.button:SetDurationText(record.wing, { binding = record.binding })
        end
        for _, preview in pairs(previews) do
            for side, binding in pairs(preview.bindings) do
                binding:SetFormatter(BlinkFormatter(preview.proc, side, PREVIEW_SECONDS))
            end
        end
        appliedBlink = tostring(settings.blink) .. tostring(settings.drain) .. settings.gap
    end
end

local function StopPreview()
    previewGeneration = previewGeneration + 1
    for _, preview in pairs(previews) do
        preview:Hide()
        for _, binding in pairs(preview.bindings) do
            binding:Disable()
        end
    end
    if container then
        container:Show()
        for _, slot in ipairs(STACK_ICONS) do slot.container:Show() end
    end
end

local function CreateWingPreview(proc)
    local preview = CreateFrame("Frame", nil, wingFrame)
    preview:SetAllPoints(root)
    preview:EnableMouse(false)
    preview.proc, preview.wings, preview.bindings = proc, {}, {}
    for _, side in ipairs({ -1, 1 }) do
        local holder = CreateFrame("Frame", nil, preview)
        holder:SetAllPoints(preview)
        holder:EnableMouse(false)
        local wing, binding = CreateWing(holder, proc, side, PREVIEW_SECONDS)
        binding:SetFontString(wing)
        preview.wings[side], preview.bindings[side] = holder, binding
    end
    return preview
end

-- Mirrors the native stack icon: spell icon, stack count rising to its maximum, seconds left.
local function CreateIconPreview(slot)
    local preview = CreateFrame("Frame", nil, slot.anchor)
    preview:SetPoint("TOPLEFT", slot.anchor, "TOPLEFT")
    preview:SetPoint("BOTTOMRIGHT", slot.anchor, "BOTTOMRIGHT")
    preview:EnableMouse(false)
    preview.bindings = {}
    local icon = preview:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(preview)
    icon:SetTexture(SpellTexture(slot.spellID) or 134400)
    local count = preview:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    count:SetPoint("BOTTOMRIGHT", preview, "BOTTOMRIGHT", -2, 2)
    local remaining = preview:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    remaining:SetPoint("TOP", preview, "BOTTOM", 0, -2)
    preview.count, preview.remaining = count, remaining
    -- The preview's own timer is plain Lua time, not secret aura data.
    preview:SetScript("OnUpdate", function(self)
        local left = math.max(0, self.expires - GetTime())
        local stacks = 1 + math.floor((PREVIEW_SECONDS - left) * slot.maxStacks / PREVIEW_SECONDS)
        count:SetText(tostring(math.min(slot.maxStacks, stacks)))
        remaining:SetText(tostring(math.ceil(left)))
    end)
    return preview
end

local function ShowPreview(elements)
    -- Separate, ordinary frames: never fake a buff on the native AuraButton.
    StopPreview()
    container:Hide()
    for _, slot in ipairs(STACK_ICONS) do slot.container:Hide() end
    local generation = previewGeneration
    local duration = C_DurationUtil.CreateDuration()
    duration:SetTimeFromStart(GetTime(), PREVIEW_SECONDS)
    local names = {}
    for _, element in ipairs(elements) do
        local preview = previews[element.name]
        if not preview then
            preview = element.icon and CreateIconPreview(element.icon) or CreateWingPreview(element.proc)
            previews[element.name] = preview
        end
        preview.expires = GetTime() + PREVIEW_SECONDS
        for side, binding in pairs(preview.bindings) do
            preview.wings[side]:Show()
            binding:SetDuration(duration)
            binding:Enable()
        end
        preview:Show()
        if element.proc and element.proc.charges then
            -- Two charges, then one.
            C_Timer.After(2.5, function()
                if generation == previewGeneration then
                    preview.wings[1]:Hide()
                end
            end)
        end
        names[#names + 1] = L.names[element.name]
    end
    C_Timer.After(5, function()
        if generation == previewGeneration then
            StopPreview()
        end
    end)
    Say(string.format(L.preview, table.concat(names, ", ")))
end

local function OpenOptions()
    if not options then
        local panel = CreateFrame("Frame", "ForeverFrostAlertOptions", UIParent, "BasicFrameTemplateWithInset")
        options = panel
        panel:SetSize(440, 530)
        panel:SetPoint("CENTER", UIParent, "CENTER")
        panel:SetFrameStrata("DIALOG")
        panel:SetClampedToScreen(true)
        panel:SetMovable(true)
        panel:EnableMouse(true)
        panel:RegisterForDrag("LeftButton")
        panel:SetScript("OnDragStart", panel.StartMoving)
        panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
        panel.TitleText:SetText("Forever Mage Procs")
        table.insert(UISpecialFrames, "ForeverFrostAlertOptions")

        panel.element = 1
        local function Selected() return MENU_ELEMENTS[panel.element] end
        local function IsWings() return Selected().proc ~= nil end

        local function Change(key, value)
            if type(key) == "function" then key = key() end
            if InCombatLockdown() then
                panel:Hide()
                Say(L.combat)
                return
            end
            settings[key] = value
            ApplySettings()
            panel.Refresh()
        end

        local function Check(label, key, y)
            -- key may be a function, so one checkbox can follow the selected tab.
            local check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
            check:SetPoint("TOPLEFT", panel, "TOPLEFT", 30, y)
            local caption = check:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            caption:SetPoint("LEFT", check, "RIGHT", 4, 0)
            caption:SetText(label)
            check:SetScript("OnClick", function(self)
                Change(key, self:GetChecked() == true)
            end)
            return check
        end

        local function Slider(key, label, minimum, maximum, step, y, fromSetting, toSetting, visible)
            local slider = CreateFrame("Slider", nil, panel)
            slider:SetSize(360, 18)
            slider:SetPoint("TOPLEFT", panel, "TOPLEFT", 40, y)
            slider:SetOrientation("HORIZONTAL")
            slider:EnableMouse(true)
            local track = slider:CreateTexture(nil, "BACKGROUND")
            track:SetPoint("LEFT", slider, "LEFT", 0, 0)
            track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
            track:SetHeight(6)
            track:SetColorTexture(0.3, 0.35, 0.4, 1)
            slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
            slider:GetThumbTexture():SetSize(16, 24)
            slider:SetMinMaxValues(minimum, maximum)
            slider:SetValueStep(step)
            slider:SetObeyStepOnDrag(true)
            local text = slider:CreateFontString(nil, "ARTWORK", "GameFontNormal")
            text:SetPoint("BOTTOMLEFT", slider, "TOPLEFT", 0, 6)
            slider:SetScript("OnValueChanged", function(_, value)
                if panel.syncing then return end
                value = math.floor(value / step + 0.5) * step
                Change(key, toSetting(value))
            end)
            return { slider = slider, text = text, label = label, value = fromSetting, visible = visible }
        end
        local function Identity(value) return value end
        -- Every control follows the tab picked above it.
        panel.controls = {
            Slider(function() return Selected().alpha end, L.transparency, 0, 100, 1, -142,
                function() return (1 - settings[Selected().alpha]) * 100 end, function(value) return 1 - value / 100 end),
            Slider(function() return Selected().scale end, L.scale, 50, 200, 5, -197,
                function() return settings[Selected().scale] * 100 end, function(value) return value / 100 end),
            Slider("gap", L.gap, 0, 600, 5, -362, function() return settings.gap end, Identity, IsWings),
            Slider(function() return Selected().x end, L.x, -1500, 1500, 5, -252,
                function() return settings[Selected().x] end, Identity),
            Slider(function() return Selected().y end, L.y, -1000, 1000, 5, -307,
                function() return settings[Selected().y] end, Identity),
        }

        -- One tab per display; the selected one is disabled, as Blizzard's own tabs are.
        panel.tabs = {}
        for index, element in ipairs(MENU_ELEMENTS) do
            local tab = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
            tab:SetSize(128, 24)
            tab:SetPoint("TOPLEFT", panel, "TOPLEFT", 20 + (index - 1) * 136, -34)
            tab:SetText(L.names[element.label or element.name])
            tab:SetScript("OnClick", function()
                panel.element = index
                panel.Refresh()
            end)
            panel.tabs[index] = tab
        end
        local info = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        info:SetPoint("TOPLEFT", panel, "TOPLEFT", 20, -66)
        info:SetSize(400, 24)

        panel.display = Check(L.shown, function() return Selected().shown end, -94)
        panel.blink = Check(L.blink, "blink", -392)
        panel.drain = Check(L.drain, "drain", -417)

        panel.Refresh = function()
            panel.syncing = true
            for index, tab in ipairs(panel.tabs) do
                tab:SetEnabled(index ~= panel.element)
            end
            info:SetText(L.info[Selected().label or Selected().name])
            panel.display:SetChecked(settings[Selected().shown])
            panel.blink:SetChecked(settings.blink)
            panel.drain:SetChecked(settings.drain)
            panel.blink:SetShown(IsWings())
            panel.drain:SetShown(IsWings())
            for _, control in ipairs(panel.controls) do
                local value = math.floor(control.value() + 0.5)
                control.slider:SetValue(value)
                control.text:SetText(string.format(control.label, value))
                local shown = not control.visible or control.visible()
                control.slider:SetShown(shown)
                control.text:SetShown(shown)
            end
            panel.syncing = false
        end
        local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        hint:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 20, 60)
        hint:SetSize(400, 28)
        hint:SetText(L.menuHint)

        local function Button(label, x, callback)
            local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
            button:SetSize(100, 24)
            button:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", x, 20)
            button:SetText(label)
            button:SetScript("OnClick", callback)
            return button
        end
        panel.preview = Button(L.previewButton, 20, function()
            if InCombatLockdown() then return end
            ShowPreview(MENU_ELEMENTS)
        end)
        panel.reset = Button(L.resetButton, 170, function()
            if InCombatLockdown() then return end
            for key, value in pairs(DEFAULTS) do settings[key] = value end
            settings.spellID = nil
            UpdateSpellFilters()
            ApplySettings()
            panel.Refresh()
        end)
        panel.close = Button(L.close, 320, function() panel:Hide() end)
        panel:SetScript("OnShow", panel.Refresh)
    end
    options.Refresh()
    options:Show()
end

local function Help()
    Say("/fiv options | test [arcane|heatingup|arcaneblast] | blink on/off | drain on/off | scale [heatingup|arcaneblast] 0.5-2 | alpha [heatingup|arcaneblast] 0-1 | pos [heatingup|arcaneblast] X Y | gap 0-600 | reset | status")
    Say(L.spellHelp)
end

local function Command(message)
    local command, arguments = message:match("^%s*(%S*)%s*(.-)%s*$")
    command = command:lower()
    if command == "status" then
        Say(string.format(L.status, VERSION, settings.scale, settings.alpha, settings.x, settings.y,
            settings.blink and L.enabled or L.disabled,
            settings.spellID and tostring(settings.spellID) or "400670"))
        return
    end
    if command == "help" then
        Help()
        return
    end
    if InCombatLockdown() then
        Say(L.combat)
        return
    end

    if command == "" or command == "options" then
        OpenOptions()
        return
    elseif command == "test" then
        local element = FindElement(arguments)
        if not element then
            Help()
            return
        end
        ShowPreview({ element })
        return
    elseif command == "reset" then
        for key, value in pairs(DEFAULTS) do
            settings[key] = value
        end
        settings.spellID = nil
        UpdateSpellFilters()
    elseif command == "blink" then
        arguments = arguments:lower()
        if arguments ~= "on" and arguments ~= "off" then
            Say(L.blinkHelp)
            return
        end
        settings.blink = arguments == "on"
    elseif command == "drain" then
        arguments = arguments:lower()
        if arguments ~= "on" and arguments ~= "off" then
            Say(L.drainHelp)
            return
        end
        settings.drain = arguments == "on"
    elseif command == "scale" then
        local name, value = arguments:match("^(%a*)%s*(%S+)$")
        local element = name and FindElement(name)
        value = Number(value, nil, 0.5, 2)
        if not element or not value then
            Say(L.scaleHelp)
            return
        end
        settings[element.scale] = value
    elseif command == "alpha" then
        local name, value = arguments:match("^(%a*)%s*(%S+)$")
        local element = name and FindElement(name)
        value = Number(value, nil, 0, 1)
        if not element or not value then
            Say(L.alphaHelp)
            return
        end
        settings[element.alpha] = value
    elseif command == "pos" then
        local name, x, y = arguments:match("^(%a*)%s*(%S+)%s+(%S+)$")
        local element = name and FindElement(name)
        x = Number(x, nil, -1500, 1500)
        y = Number(y, nil, -1000, 1000)
        if not element or not x or not y then
            Say(L.position)
            return
        end
        settings[element.x], settings[element.y] = x, y
    elseif command == "gap" then
        local value = Number(arguments, nil, 0, 600)
        if not value then
            Say(L.gapHelp)
            return
        end
        settings.gap = value
    elseif command == "spell" then
        local spellID = tonumber(arguments)
        if arguments:lower() == "auto" then
            settings.spellID = nil
        elseif spellID and spellID > 0 and spellID < 10000000 and spellID == math.floor(spellID) then
            settings.spellID = spellID
        else
            Say(L.spell)
            return
        end
        UpdateSpellFilters()
    else
        Help()
        return
    end
    ApplySettings()
    if options then options.Refresh() end
    Say(L.saved)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, loadedAddon)
    if event == "PLAYER_REGEN_DISABLED" then
        -- No preview may survive into combat and look like a real active buff.
        StopPreview()
        if options then options:Hide() end
        return
    end
    if loadedAddon ~= addonName then
        return
    end
    self:UnregisterEvent("ADDON_LOADED")

    settings = type(ForeverIcyVeinsDB) == "table" and ForeverIcyVeinsDB or {}
    settings.scale = Number(settings.scale, DEFAULTS.scale, 0.5, 2)
    settings.alpha = Number(settings.alpha, DEFAULTS.alpha, 0, 1)
    if type(settings.blink) ~= "boolean" then settings.blink = DEFAULTS.blink end
    if type(settings.drain) ~= "boolean" then settings.drain = DEFAULTS.drain end
    for _, element in ipairs(ELEMENTS) do
        if type(settings[element.shown]) ~= "boolean" then settings[element.shown] = true end
        settings[element.x] = Number(settings[element.x], DEFAULTS[element.x], -1500, 1500)
        settings[element.y] = Number(settings[element.y], DEFAULTS[element.y], -1000, 1000)
        settings[element.scale] = Number(settings[element.scale], DEFAULTS[element.scale], 0.5, 2)
        -- Icons used to share the wings' opacity; keep that look until changed.
        settings[element.alpha] = Number(settings[element.alpha], settings.alpha, 0, 1)
    end
    settings.gap = Number(settings.gap, DEFAULTS.gap, 0, 600)
    -- Replaced by per-icon positions before release.
    settings.iconX, settings.iconY = nil, nil
    local spellID = Number(settings.spellID, nil, 1, 9999999)
    settings.spellID = spellID and math.floor(spellID) or nil
    -- Migrate an explicit override from 0.1.0 to the corrected proc.
    if settings.spellID == 429125 or settings.spellID == 425121 then
        settings.spellID = nil
    end
    ForeverIcyVeinsDB = settings

    root = CreateFrame("Frame", "ForeverIcyVeinsFrame", UIParent)
    root:SetSize(512, 256)
    root:SetFrameStrata("HIGH")
    root:EnableMouse(false)
    wingFrame = CreateFrame("Frame", nil, root)
    wingFrame:SetAllPoints(root)
    wingFrame:EnableMouse(false)
    for _, slot in ipairs(STACK_ICONS) do
        slot.anchor = CreateFrame("Frame", nil, root)
        slot.anchor:SetSize(64, 64)
        slot.anchor:EnableMouse(false)
    end
    ApplySettings()

    -- Set up the native button before PLAYER_LOGIN. Afterwards its layout is
    -- protected. Later changes only transform the independent parent frame or
    -- reconfigure native duration bindings outside combat; no layout is changed.
    local ok, result = pcall(function()
        local native = CreateFrame("AuraContainer", nil, wingFrame, "CustomAuraContainerTemplate")
        native:SetAllPoints(root)
        native:EnableMouse(false)
        for _, style in ipairs({ "frost", "arcane" }) do
            local proc = PROCS[style]
            for _, side in ipairs({ -1, 1 }) do
                native:AddAuraSlot(SlotKey(proc, side), "HELPFUL", {
                    candidateFilters = SpellFilters(proc),
                    initializeFrame = function(button)
                        button:SetSize(512, 256)
                        button:SetPoint("CENTER", native, "CENTER")
                        button:EnableMouse(false)
                        -- Non-stacking auras report no applications, so only frost wings sit on a charge bar.
                        local holder = CreateFrame(proc.charges and "StatusBar" or "Frame", nil, button)
                        holder:SetAllPoints(button)
                        holder:EnableMouse(false)
                        local wing, binding = CreateWing(holder, proc, side, DRAIN_SECONDS)
                        if proc.charges then
                            button:SetApplicationBar(holder, {
                                minApplications = side == -1 and 1 or 2,
                                maxApplications = 2,
                            })
                        end
                        button:SetDurationText(wing, { binding = binding })
                        nativeWings[#nativeWings + 1] = {
                            button = button, wing = wing, binding = binding, side = side, proc = proc,
                        }
                    end,
                })
            end
        end
        native:SetUnit("player")
        for _, slot in ipairs(STACK_ICONS) do
        -- One container per icon, inside its anchor, so the anchor's opacity fades only this icon.
        slot.container = CreateFrame("AuraContainer", nil, slot.anchor, "CustomAuraContainerTemplate")
        slot.container:SetAllPoints(slot.anchor)
        slot.container:EnableMouse(false)
        slot.container:AddAuraSlot(slot.key, slot.filter, {
            candidateFilters = slot.candidateFilters,
            initializeFrame = function(button)
                -- Size follows the plain anchor frame, so resizing never touches the protected button.
                button:SetPoint("TOPLEFT", slot.anchor, "TOPLEFT")
                button:SetPoint("BOTTOMRIGHT", slot.anchor, "BOTTOMRIGHT")
                button:EnableMouse(false)
                local icon = button:CreateTexture(nil, "ARTWORK")
                icon:SetAllPoints(button)
                button:SetIcon(icon)
                -- Blizzard's default count hides a single stack, so a rule per stack shows "1" too.
                local stacks = C_StringUtil.CreateNumericRuleFormatter()
                for count = 1, 10 do
                    stacks:AddBreakpoint({ threshold = count, format = tostring(count) })
                end
                local count = button:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
                count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
                button:SetApplicationCount(count, { formatter = stacks })
                -- Empty options: Blizzard's default seconds formatter counts the remaining time down.
                local remaining = button:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
                remaining:SetPoint("TOP", button, "BOTTOM", 0, -2)
                button:SetDurationText(remaining, {})
            end,
        })
        slot.container:SetUnit("player")
        end
        return native
    end)
    if not ok then
        root:Hide()
        Say(L.failed .. tostring(result))
        return
    end
    container = result
    appliedBlink = tostring(settings.blink) .. tostring(settings.drain) .. settings.gap
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    SLASH_FOREVERICYVEINS1 = "/fiv"
    SlashCmdList.FOREVERICYVEINS = Command
end)
