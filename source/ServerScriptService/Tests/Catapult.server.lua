-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local RunService = game:GetService("RunService")

-- if not RunService:IsStudio() then return end

-- local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
-- local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
-- local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

-- local Catapult = SharedSherlock:find({"EzRef", "Get"}, {inst=workspace.Map, refName="Catapult"})
-- local LauncherPP = Catapult.Model.Launcher.PrimaryPart
-- local TweenService = game:GetService("TweenService")
-- local function setAttributes()
--     script:SetAttribute("ThrowTime", 0.5)
--     script:SetAttribute("ResetTime", 1)
-- end
-- setAttributes()

-- local cf0 = LauncherPP.CFrame
-- while true do
--     do
--         local tweenInfo = TweenInfo.new(script:GetAttribute("ThrowTime"), Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
--         local goal = {
--             CFrame = CFrame.Angles(0, 0.5 * math.pi, -math.pi/3) + Vector3.new(-109.025, 74.745, 16.927)
--         }
--         local tween = TweenService:Create(LauncherPP, tweenInfo, goal)
--         tween:Play()
--         tween.Completed:Wait()
--     end
--     task.wait(3)
--     do
--         local tweenInfo = TweenInfo.new(script:GetAttribute("ResetTime"), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
--         local goal = {
--             CFrame = cf0
--         }
--         local tween = TweenService:Create(LauncherPP, tweenInfo, goal)
--         tween:Play()
--         tween.Completed:Wait()
--     end
--     task.wait(3)
-- end


