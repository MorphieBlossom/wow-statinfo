local addonName, addon = ...

addon.MBLib:AddSlashTrigger("/si")
addon.MBLib:SetIcon("Interface\\AddOns\\" .. addonName .. "\\Media\\statinfo-icon.png")

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("ADDON_LOADED")
initFrame:SetScript("OnEvent", function(self, _, name)
  if name == addonName then
    addon.MBLib:Init()
    if addon.StatInfo and addon.StatInfo.Init then
      addon.StatInfo:Init()
    end
    self:UnregisterEvent("ADDON_LOADED")
    self:SetScript("OnEvent", nil)
  end
end)
