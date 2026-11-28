-- Native TaxiFrame chrome, panel sizing, and map-side toggle.
-- luacheck: globals TaxiFrame TaxiRouteMap GetTaxiMapID C_Map C_Texture CreateVector2D CreateFrame hooksecurefunc
-- luacheck: globals GetUIPanelWidthUnscaled SetUIPanelAttribute UpdateUIPanelPositions NineSliceUtil
local _, addonCore = ...

local taxiWidth = TaxiFrame:GetWidth()
local taxiPanelWidth = GetUIPanelWidthUnscaled(TaxiFrame)
local browserExtent = 430
local expandedWidth = taxiWidth + browserExtent
local expandedPanelWidth = taxiPanelWidth + browserExtent + C_Texture.GetAtlasInfo("common-sidetab").width
local taxiBorder = {
    TopLeftCorner = TaxiFrame.TopLeftCorner,
    TopRightCorner = TaxiFrame.TopRightCorner,
    BottomLeftCorner = TaxiFrame.BotLeftCorner,
    BottomRightCorner = TaxiFrame.BotRightCorner,
    TopEdge = TaxiFrame.TopBorder,
    BottomEdge = TaxiFrame.BottomBorder,
    LeftEdge = TaxiFrame.LeftBorder,
    RightEdge = TaxiFrame.RightBorder,
    Center = TaxiFrame.Bg,
}
local borderLayer

local function StyleTaxiFrame()
    -- NineSlice's legacy lookup lets the modern border reuse TaxiFrame's existing regions.
    TaxiFrame.GetNineSlicePiece = function(_, piece)
        return taxiBorder[piece]
    end
    for piece, texture in pairs(taxiBorder) do
        if piece ~= "Center" then
            texture:SetDrawLayer("OVERLAY")
        end
    end
    NineSliceUtil.ApplyLayoutByName(TaxiFrame, "ButtonFrameTemplateNoPortrait")
    TaxiFrame.GetNineSlicePiece = nil
    TaxiFrame.TitleBg:Hide()

    -- Keep the corners and trim above both the map artwork and the browser background.
    borderLayer = CreateFrame("Frame", nil, TaxiFrame)
    borderLayer:SetAllPoints(TaxiFrame)
    borderLayer:EnableMouse(false)
    TaxiFrame.TopLeftCorner:SetParent(borderLayer)
    TaxiFrame.TopRightCorner:SetParent(borderLayer)
    TaxiFrame.BotLeftCorner:SetParent(borderLayer)
    TaxiFrame.BotRightCorner:SetParent(borderLayer)
    TaxiFrame.LeftBorder:SetParent(borderLayer)
    TaxiFrame.RightBorder:SetParent(borderLayer)
    TaxiFrame.BottomBorder:SetParent(borderLayer)
    borderLayer:SetFrameLevel(TaxiRouteMap:GetFrameLevel() + 2)
    -- The native close button overlaps the top-right corner.
    TaxiFrame.CloseButton:SetFrameLevel(borderLayer:GetFrameLevel() + 1)
end

function addonCore.SetTaxiFrameExpanded(expanded)
    if not borderLayer then
        StyleTaxiFrame()
        -- Keep Blizzard's 580x580 map fixed in both layouts.
        TaxiFrame.InsetBg:ClearAllPoints()
        TaxiFrame.InsetBg:SetPoint("TOPLEFT", TaxiFrame, "TOPLEFT", 4, -24)
        TaxiFrame.InsetBg:SetPoint("BOTTOMRIGHT", TaxiFrame, "TOPLEFT", 584, -604)
    end
    TaxiFrame:SetWidth(expanded and expandedWidth or taxiWidth)
    SetUIPanelAttribute(TaxiFrame, "width", expanded and expandedPanelWidth or taxiPanelWidth)
    if TaxiFrame:IsShown() then
        UpdateUIPanelPositions(TaxiFrame)
    end
end

function addonCore:CreateTaxiFrameToggle()
    if self.taxiFrameToggle then return self.taxiFrameToggle end
    local toggle = CreateFrame("Button", "OnFlight_TaxiFrameToggleButton", TaxiFrame)
    self.taxiFrameToggle = toggle
    toggle:SetSize(32, 32)
    toggle:SetPoint("CENTER", TaxiFrame, "TOPLEFT", taxiWidth - 60, -45)
    toggle:SetFrameLevel(TaxiFrame:GetFrameLevel() + 5)
    toggle:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    local icon = toggle:CreateTexture(nil, "BACKGROUND")
    icon:SetTexture(132172)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER")
    local border = toggle:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(54, 54)
    border:SetPoint("TOPLEFT")
    return toggle
end
