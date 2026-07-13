local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local MoneyPoolC = {}
MoneyPoolC.__index = MoneyPoolC
MoneyPoolC.className = "MoneyPool"
MoneyPoolC.TAG_NAME = MoneyPoolC.className

MoneyPoolC.bag = {}

function MoneyPoolC.new(_gui)
    local self = {
        _gui = _gui,
        _maid = Maid.new(),
    }
    setmetatable(self, MoneyPoolC)

    if not self:getFields() then return end
    self:handleView()

    return self
end

local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
function MoneyPoolC:handleView()
    do
        local function update()
            if self._maid.isDestroyed then return end
            local uMaid = self._maid:Add2(Maid.new(), "ViewUpdate")
            local MoneyPool = self._gui:GetAttribute("MoneyPool")
            if MoneyPool and MoneyPool > 0 then
                self.Header.Text = "Collect"
                self.MoneyPool.Text = ("$ %s"):format(NumberFormatter.numberToEng(MoneyPool))
            else
                self.Header.Text = ""
                self.MoneyPool.Text = ""
            end
        end
        self._maid:Add(self._gui:GetAttributeChangedSignal("MoneyPool"):Connect(update))
        update()
    end
    do
        local function update()
            if self._maid.isDestroyed then return end
            local uMaid = self._maid:Add2(Maid.new(), "ViewOfflineUpdate")
            local MoneyPoolOffline = self._gui:GetAttribute("MoneyPoolOffline")
            if MoneyPoolOffline and MoneyPoolOffline > 0 then
                self.OfflineHeader.Text = "Offline Prize"
                self.OfflineMoneyPool.Text = ("$ %s"):format(NumberFormatter.numberToEng(MoneyPoolOffline))
            else
                self.OfflineHeader.Text = ""
                self.OfflineMoneyPool.Text = ""
            end
        end
        self._maid:Add(self._gui:GetAttributeChangedSignal("MoneyPoolOffline"):Connect(update))
        update()
    end
end


local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function MoneyPoolC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.MoneyPool = ComposedKey.getFirstDescendant(self._gui, {"OnlineFrame", "MoneyPool"})
            if not self.MoneyPool then return end

            self.Header = ComposedKey.getFirstDescendant(self._gui, {"OnlineFrame", "Header"})
            if not self.Header then return end

            self.OfflineMoneyPool = ComposedKey.getFirstDescendant(self._gui, {"OfflineFrame", "MoneyPool"})
            if not self.OfflineMoneyPool then return end

            self.OfflineHeader = ComposedKey.getFirstDescendant(self._gui, {"OfflineFrame", "Header"})
            if not self.OfflineHeader then return end
            
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

             return true
        end,
        keepTrying=function()
            return self._gui.Parent
        end,
        cooldown=nil
    })
end

function MoneyPoolC:Destroy()
    self._maid:Destroy()
end

return MoneyPoolC