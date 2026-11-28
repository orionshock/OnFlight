-- Development checkout only. Flight selection goes through OnFlight's normal TakeTaxiNode wrapper.
-- luacheck: globals CreateFrame TaxiFrame NumTaxiNodes TaxiNodeGetType TaxiIsDirectFlight
-- luacheck: globals GetNumRoutes TakeTaxiNode UnitFactionGroup hooksecurefunc
local _, addonCore = ...

local panel = CreateFrame("Frame", nil, TaxiFrame)
panel:SetSize(300, 46)
panel:SetPoint("BOTTOMLEFT", TaxiFrame, "TOPLEFT", 8, 2)
panel:Hide()

local status = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
status:SetPoint("TOPLEFT", 4, 0)

local function FindNextSlot(session, directOnly)
    local sourceID = session.sourceID
    local defaults = addonCore.svDefaults.global.flightTimes[UnitFactionGroup("player")]
    local defaultRoutes = defaults and defaults[sourceID]
    local firstRecordedDirectSlot

    for slot = 1, NumTaxiNodes() do
        local destinationID = session.slotToID[slot]
        if destinationID and destinationID ~= sourceID and TaxiNodeGetType(slot) == "REACHABLE" then
            local hops = GetNumRoutes(slot)
            if hops > 0 and (not directOnly or (hops == 1 and TaxiIsDirectFlight(slot)))
                and addonCore:GetTaxiRoute(destinationID) then
                local duration = addonCore:GetFlightDuration(sourceID, destinationID)
                -- AceDB materializes bundled defaults and strips equal values on save.
                if duration == nil or (defaultRoutes and duration == defaultRoutes[destinationID]) then
                    return slot
                end
                firstRecordedDirectSlot = firstRecordedDirectSlot or slot
            end
        end
    end

    if directOnly then
        return firstRecordedDirectSlot
    end
end

local function CreateButton(label, width, x, directOnly, noRouteMessage)
    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    button:SetSize(width, 24)
    button:SetPoint("BOTTOMLEFT", x, 0)
    button:SetText(label)
    button:SetScript("OnClick", function()
        local session = addonCore:GetTaxiSession()
        if not session then
            panel:Hide()
            return
        end
        local slot = FindNextSlot(session, directOnly)
        if slot then
            status:SetText("")
            TakeTaxiNode(slot)
        else
            status:SetText(noRouteMessage)
        end
    end)
end

CreateButton("Next 1-Hop", 106, 0, true, "No reachable one-hop route.")
CreateButton("Next Unrecorded Route", 174, 110, false, "No reachable unrecorded route.")

addonCore:RegisterCallback("OnFlight_TaxiMapReady", function()
    status:SetText("")
    panel:Show()
end, panel)

TaxiFrame:HookScript("OnHide", function()
    panel:Hide()
end)

hooksecurefunc("SetTaxiMap", function()
    if not addonCore:GetTaxiSession() then
        panel:Hide()
    end
end)
