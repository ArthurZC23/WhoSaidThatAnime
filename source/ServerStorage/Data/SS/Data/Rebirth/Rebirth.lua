local module = {}

module.idData = {
    -- ["1"] = {
    --     rewards = {
    --         money_1Multiplier = 1.1,
    --         money_2Multiplier = 1.1,
    --     },
    --     cumulativeRewards = {
    --         petStorage = 10,
    --     },
    --     rewardsUi = {
    --         {
    --             text1 = "Money",
    --             text2 = "+10 %",
    --         },
    --         {
    --             text1 = "Wins",
    --             text2 = "+10 %",
    --         },
    --         {
    --             text1 = "Pet Storage",
    --             text2 = "+10",
    --         },
    --     },
    --     price = {
    --         Money_1 = {
    --             value = 1e6,
    --         },
    --     },
    -- },
}

for i = 1, 1e1 do
    local id = tostring(i)
    local data = {
        rewards = {
            money_1Multiplier = 1 + 0.1 * i,
            money_2Multiplier = 1 + 0.1 * i,
        },
        cumulativeRewards = {

        },
        rewardsUi = {
            {
                text1 = "Money",
                text2 = ("+%s %%"):format(100 * 0.1 * i),
            },
            {
                text1 = "Wins",
                text2 = ("+%s %%"):format(100 * 0.1 * i),
            },
        },
        price = {
            Money_1 = {
                value = 1e6 * (1 + 0.25 * (i - 1) ^ 2),
            },
        },
    }
    if i <= 15 then
        data.cumulativeRewards.petStorage = 10
        table.insert(data.rewardsUi, {
            text1 = "Pet Storage",
            text2 = "+10",
        })
    end
    module.idData[id] = data
end

return module