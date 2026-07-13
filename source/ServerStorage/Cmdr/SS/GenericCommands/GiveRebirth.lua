return {
    Name = "GiveRebirth";
	Aliases = {"GiveRebirth"};
	Description = "Give Rebirth to target player. Super User Only.";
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
			Description = "Rebirth quantity.";
		},
	}
}