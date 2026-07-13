-- local AvatarEditorService = game:GetService("AvatarEditorService")
-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local RunService = game:GetService("RunService")

-- if not RunService:IsStudio() then return end

-- local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
-- local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
-- local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
-- local TableUtils = Mod:find({"Table", "Utils"})

-- local catalogSearchParams = CatalogSearchParams.new()
-- local assetTypes = {
--     Enum.AvatarAssetType.HairAccessory,
-- }
-- catalogSearchParams.AssetTypes = assetTypes

-- local pagesObject = AvatarEditorService:SearchCatalog(catalogSearchParams)
-- local currentPage = pagesObject:GetCurrentPage()
-- for i = 1, #currentPage do
--   local item = currentPage[i]
--   print("--------------------------------------")
--   TableUtils.print(item)
--   print("--------------------------------------")
-- end