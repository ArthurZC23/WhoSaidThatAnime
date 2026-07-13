-- local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- local RunService = game:GetService("RunService")
-- local ServerStorage = game:GetService("ServerStorage")

-- if not RunService:IsStudio() then return end

-- local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
-- local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
-- local TableUtils = Mod:find({"Table", "Utils"})

-- local CatalogScraper = require(ServerStorage.CatalogScraper)

-- -- --// Create scrape parameters
-- local ScrapeParams = CatalogScraper.ScrapeParams.new()
-- ScrapeParams.Category = "BodyParts" --// Set a category
-- ScrapeParams.Subcategory = "Faces" --// Set a subcategory
-- ScrapeParams.Limit = "10" --// Set the limit of asset results per request
-- ScrapeParams.SortType = "Relevance" --// Set the sort type

-- local Assets = CatalogScraper:Scrape(ScrapeParams,500) --// Scrape 100 assets using the scrape parameters

-- print("CatalogScraper")
-- print("Num assets:", TableUtils.len(Assets))
-- -- for Number,Data in pairs(Assets) do --// Loop through all accessories returned
-- -- 	-- print(Number,"-",Data.Name) --// Print the accessory and it's ranking
-- --     print("--------------------")
-- --     print(Data.Name, Data.AssetType)
-- --     TableUtils.print(Data)
-- --     print("--------------------")
-- -- end
