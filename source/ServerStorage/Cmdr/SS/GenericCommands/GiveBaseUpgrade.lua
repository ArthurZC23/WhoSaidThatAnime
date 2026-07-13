return {
    Name = "GiveBaseUpgrade";
	Aliases = {"GiveBaseUpgrade"};
	Description = "GiveBaseUpgrade. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
		{
			Type = "player";
			Name = "player";
			Description = "Target player.";
		},
        {
			Type = "number";
			Name = "quantity";
			Description = "quantity.";
		},
	}
}