local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ViewUtils = Mod:find({"Gui", "ViewUtils"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local Text1 = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="Text1"})
local TextLeft = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="TextLeft"})
local TextBottom = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="TextBottom"})

local View = {}
View.__index = View
View.className = "TutorialsView"
View.TAG_NAME = View.className

local function setAttributes()

end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
    }
    setmetatable(self, View)
    if not self:getFields() then return end

    return self
end

function View:setText1(text)
    local maid = Maid.new()

    maid:Add2(function()
        Text1.Text = ""
    end)
    Text1.Text = text

    return maid
end

function View:setTextLeft(text)
    local maid = Maid.new()

    maid:Add2(function()
        TextLeft.Text = ""
    end)
    TextLeft.Text = text

    return maid
end

function View:setTextBottom(text)
    local maid = Maid.new()

    maid:Add2(function()
        TextBottom.Text = ""
    end)
    TextBottom.Text = text

    return maid
end

function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    if kwargs.text1 then
        maid:Add2(self:setText1(kwargs.text1))
    end

    if kwargs.textleft then
        maid:Add2(self:setTextLeft(kwargs.textleft))
    end

    if kwargs.textBottom then
        maid:Add2(self:setTextBottom(kwargs.textBottom))
    end

    maid:Add2(function()
        GuiFrame.Visible = false
    end)
    GuiFrame.Visible = true
end

function View:close()
    ViewUtils.close(self)
end

function View:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function View:Destroy()
    self._maid:Destroy()
end

return View