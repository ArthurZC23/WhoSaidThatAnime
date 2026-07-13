local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")
local AssetTypeEncoder = require(Data.Assets.AssetTypeCodec).encoder
local S = require(Data.Strings.Strings)

local module = {}

module.idData = {
    ["2"] = {
            -- spawnToTest = true,
            hipHeight = 1.283,
            prettyName = "Pocoyo",
            LayoutOrder = 1,
            rigType = "R15",
            scales = {
                BodyTypeScale = 0,
                ProportionScale = 1,
                DepthScale = 1,
                HeadScale = 1,
                HeightScale = 1,
                WidthScale = 1,
            },
            classiClothes = {
                shirt = 13969315744,
                pants = 13969321861,
                -- tshirt = 0,
            },
            bodyColors = {
                he = "1030",
                lA = "1030",
                lL = "1030",
                rA = "1030",
                rL = "1030",
                to = "1030",
            },
            assets = {
                {
                    id = "110510405117935",
                    AccessoryType = Enum.AccessoryType.Hat,
                    Order = 1,
                },
            },
            bodyParts = {
                -- -- Torso
                -- ["74783904662340"] = {
                --     tId = AssetTypeEncoder.Torso,
                -- },
                -- -- RightArm
                -- ["113639972056587"] = {
                --     tId = AssetTypeEncoder.RightArm,
                -- },
                -- -- LeftArm
                -- ["99202050006786"] = {
                --     tId = AssetTypeEncoder.LeftArm,
                -- },
                -- -- LeftLeg
                -- ["121862601563801"] = {
                --     tId = AssetTypeEncoder.LeftLeg,
                -- },
                -- -- RightLeg
                -- ["117223012893230"] = {
                --     tId = AssetTypeEncoder.RightLeg,
                -- },
                -- -- Head
                -- ["103541693719488"] = {
                --     tId = AssetTypeEncoder.Head,
                -- },
            },
            vpf = {
                CameraAngles = Vector3.new(0, 0, 0),
                CameraPosition = Vector3.new(1, 3, -6),
                CameraPositionOffset = Vector3.new(0, 1, 0),
            },
            rewards = {
                shop = {
                    _type = "free",
                    -- _type = "Money",
                    -- moneyType = S.Money_1,
                    -- price = 200,
                },
            },
    },
    ["3"] = {
            -- spawnToTest = true,
            hipHeight = 2.675,
            prettyName = "67",
            LayoutOrder = 3,
            rigType = "R15",
            scales = {
                BodyTypeScale = 0,
                ProportionScale = 1,
                DepthScale = 2,
                HeadScale = 2,
                HeightScale = 2,
                WidthScale = 2,
            },
            classiClothes = {
                -- shirt = 0,
                -- pants = 0,
                -- tshirt = 0,
            },
            bodyColors = {
                he = "1030",
                lA = "1030",
                lL = "1030",
                rA = "1030",
                rL = "1030",
                to = "1030",
            },
            assets = {

            },
            bodyParts = {
                -- Torso
                ["74460646047874"] = {
                    tId = AssetTypeEncoder.Torso,
                },
                -- RightArm
                ["123548721791396"] = {
                    tId = AssetTypeEncoder.RightArm,
                },
                -- LeftArm
                ["122321019857996"] = {
                    tId = AssetTypeEncoder.LeftArm,
                },
                -- LeftLeg
                ["103425135276141"] = {
                    tId = AssetTypeEncoder.LeftLeg,
                },
                -- RightLeg
                ["89766825468114"] = {
                    tId = AssetTypeEncoder.RightLeg,
                },
                -- Head
                ["72251835928290"] = {
                    tId = AssetTypeEncoder.Head,
                },
            },
            vpf = {
                CameraAngles = Vector3.new(0, 0, 0),
                CameraPosition = Vector3.new(1, 3, -6),
                CameraPositionOffset = Vector3.new(0, 1, 0),
            },
            rewards = {
                shop = {
                    _type = "free",
                    -- _type = "Money",
                    -- moneyType = S.Money_1,
                    -- price = 200,
                },
            },
    },
    ["4"] = {
            -- spawnToTest = true,
            hipHeight = 1.498,
            prettyName = "Pink Bubu",
            LayoutOrder = 5,
            rigType = "R15",
            scales = {
                BodyTypeScale = 0,
                ProportionScale = 1,
                DepthScale = 2,
                HeadScale = 2,
                HeightScale = 2,
                WidthScale = 2,
            },
            classiClothes = {
                -- shirt = 0,
                -- pants = 0,
                -- tshirt = 0,
            },
            bodyColors = {
                he = "192",
                lA = "192",
                lL = "192",
                rA = "192",
                rL = "192",
                to = "192",
            },
            assets = {

            },
            bodyParts = {
                -- Torso
                ["98904505080130"] = {
                    tId = AssetTypeEncoder.Torso,
                },
                -- RightArm
                ["138123551635495"] = {
                    tId = AssetTypeEncoder.RightArm,
                },
                -- LeftArm
                ["107685780243774"] = {
                    tId = AssetTypeEncoder.LeftArm,
                },
                -- LeftLeg
                ["110885342418665"] = {
                    tId = AssetTypeEncoder.LeftLeg,
                },
                -- RightLeg
                ["104553000506903"] = {
                    tId = AssetTypeEncoder.RightLeg,
                },
                -- Head
                ["105820937518830"] = {
                    tId = AssetTypeEncoder.Head,
                },
            },
            vpf = {
                CameraAngles = Vector3.new(0, 0, 0),
                CameraPosition = Vector3.new(1, 3, -6),
                CameraPositionOffset = Vector3.new(0, 1, 0),
            },
            rewards = {
                shop = {
                    _type = "free",
                    -- _type = "Money",
                    -- moneyType = S.Money_1,
                    -- price = 200,
                },
            },
    },
    ["5"] = {
            -- spawnToTest = true,
            hipHeight = 1.498,
            prettyName = "Pink Bubu",
            LayoutOrder = 5,
            rigType = "R15",
            scales = {
                BodyTypeScale = 0,
                ProportionScale = 1,
                DepthScale = 2,
                HeadScale = 2,
                HeightScale = 2,
                WidthScale = 2,
            },
            classiClothes = {
                -- shirt = 0,
                -- pants = 0,
                -- tshirt = 0,
            },
            bodyColors = {
                he = "1016",
                lA = "1016",
                lL = "1016",
                rA = "1016",
                rL = "1016",
                to = "1016",
            },
            assets = {

            },
            bodyParts = {
                -- Torso
                ["98904505080130"] = {
                    tId = AssetTypeEncoder.Torso,
                },
                -- RightArm
                ["138123551635495"] = {
                    tId = AssetTypeEncoder.RightArm,
                },
                -- LeftArm
                ["107685780243774"] = {
                    tId = AssetTypeEncoder.LeftArm,
                },
                -- LeftLeg
                ["110885342418665"] = {
                    tId = AssetTypeEncoder.LeftLeg,
                },
                -- RightLeg
                ["104553000506903"] = {
                    tId = AssetTypeEncoder.RightLeg,
                },
                -- Head
                ["105820937518830"] = {
                    tId = AssetTypeEncoder.Head,
                },
            },
            vpf = {
                CameraAngles = Vector3.new(0, 0, 0),
                CameraPosition = Vector3.new(1, 3, -6),
                CameraPositionOffset = Vector3.new(0, 1, 0),
            },
            rewards = {
                shop = {
                    _type = "free",
                    -- _type = "Money",
                    -- moneyType = S.Money_1,
                    -- price = 200,
                },
            },
    },
}

local function setBodyColors(humanoidDescription, bodyColors)
    local headColorId = bodyColors.he
    if headColorId then
        local headBrickColor = BrickColor.new(headColorId)
        humanoidDescription.HeadColor = Color3.new(headBrickColor.r, headBrickColor.g, headBrickColor.b)
    end

    local leftArmColorId = bodyColors.lA
    if leftArmColorId then
        local leftArmBrickColor = BrickColor.new(leftArmColorId)
        humanoidDescription.LeftArmColor = Color3.new(leftArmBrickColor.r, leftArmBrickColor.g, leftArmBrickColor.b)
    end

    local leftLegColorId = bodyColors.lL
    if leftLegColorId then
        local leftLegBrickColor = BrickColor.new(leftLegColorId)
        humanoidDescription.LeftLegColor = Color3.new(leftLegBrickColor.r, leftLegBrickColor.g, leftLegBrickColor.b)
    end

    local rightArmColorId = bodyColors.rA
    if rightArmColorId then
        local rightArmBrickColor = BrickColor.new(rightArmColorId)
        humanoidDescription.RightArmColor = Color3.new(rightArmBrickColor.r, rightArmBrickColor.g, rightArmBrickColor.b)
    end

    local rightLegColorId = bodyColors.rL
    if rightLegColorId then
        local rightLegBrickColor = BrickColor.new(rightLegColorId)
        humanoidDescription.RightLegColor = Color3.new(rightLegBrickColor.r, rightLegBrickColor.g, rightLegBrickColor.b)
    end

    local torsoColorId  = bodyColors.to
    if torsoColorId then
        local torsoBrickColor = BrickColor.new(torsoColorId)
        humanoidDescription.TorsoColor = Color3.new(torsoBrickColor.r, torsoBrickColor.g, torsoBrickColor.b)
    end
end

local function setScales(humanoidDescription, scales)
    for scaleName, value in pairs(scales) do
        humanoidDescription[scaleName] = value
    end
end

local function setBodyParts(humanoidDescription, bodyParts)
    for id, asset in pairs(bodyParts) do
        if asset.tId == AssetTypeEncoder.Torso then
            humanoidDescription.Torso = id
        elseif asset.tId == AssetTypeEncoder.RightArm then
            humanoidDescription.RightArm = id
        elseif asset.tId == AssetTypeEncoder.LeftArm then
            humanoidDescription.LeftArm = id
        elseif asset.tId == AssetTypeEncoder.RightLeg then
            humanoidDescription.RightLeg = id
        elseif asset.tId == AssetTypeEncoder.LeftLeg then
            humanoidDescription.LeftLeg = id
        elseif asset.tId == AssetTypeEncoder.Head then
            humanoidDescription.Head = id
        end
    end
end

local function getAccessoryTable( accs)
    local accessoryTable = {}
    for id, data in ipairs(accs) do
        local assetId = tonumber(data.id)
        local Order = data.Order or 1
        table.insert(accessoryTable, {
            Order = Order,
            AssetId = assetId,
            AccessoryType = data.AccessoryType,
            tId = data.tId,
        })
    end
    return accessoryTable
end

local dummyProto = ReplicatedStorage.Assets.Morphs.Dummy
for id, data in pairs(module.idData) do
    if data.premadeRig then
        data.model = ReplicatedStorage.Assets.Morphs[id]
    else
        local Model = dummyProto:Clone()
        Model.Name = id
        local humanoid = Model.Humanoid

        data.model = Model
        Model.Parent = ReplicatedStorage.Assets.Morphs

        local humanoidDescription = Instance.new("HumanoidDescription")

        local accessoryTable = getAccessoryTable(data.assets)
        humanoidDescription:SetAccessories(accessoryTable, false)

        if data.classiClothes.shirt then
            humanoidDescription.Shirt = data.classiClothes.shirt
        end
        if data.classiClothes.pants then
            humanoidDescription.Pants = data.classiClothes.pants
        end
        if data.classiClothes.tshirt then
            humanoidDescription.GraphicTShirt = data.classiClothes.tshirt
        end
        setBodyColors(humanoidDescription, data.bodyColors)
        setBodyParts(humanoidDescription, data.bodyParts)
        setScales(humanoidDescription, data.scales)
        if data.face then
            humanoidDescription.Face = data.face
        end
        humanoid:ApplyDescription(humanoidDescription)

        data.model.Humanoid.HipHeight = data.hipHeight
        data.model.HumanoidRootPart.Anchored = false
    end


    if RunService:IsStudio() and data.spawnToTest then
        task.defer(function()
            local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
            local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
            local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
            local dummyTest = data.model:Clone()
            dummyTest.HumanoidRootPart.Anchored = true
            local MorphsStudio = SharedSherlock:find({"EzRef", "Get"}, {inst=workspace.Map.Worlds["1"], refName="MorphsStudio"})
            local SRef = MorphsStudio.SRef
            dummyTest:PivotTo(SRef:GetPivot())
            dummyTest.Parent = MorphsStudio
        end)
    end
end

return module
