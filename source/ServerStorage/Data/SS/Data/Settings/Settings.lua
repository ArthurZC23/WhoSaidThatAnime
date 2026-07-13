local module = {}

module.nameData = {
    Music = {
        LayoutOrder = 1,
        _type = "toogle",
        Header = {
            Text = "Music",
        },
        Description  = {
            Text = "",
        },
        data = {
            startValue = true,
        },
    },
    HideOtherPets = {
        LayoutOrder = 2,
        _type = "toogle",
        Header = {
            Text = "Hide Other Pets"
        },
        Description  = {
            Text = "",
        },
        data = {
            startValue = false,
        },
    },
    HideAllPets = {
        LayoutOrder = 3,
        _type = "toogle",
        Header = {
            Text = "Hide All Pets"
        },
        Description  = {
            Text = "",
        },
        data = {
            startValue = false,
        },
    },
}

return module