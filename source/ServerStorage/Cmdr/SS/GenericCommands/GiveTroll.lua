return {
    Name = "GiveTroll";
	Aliases = {"giveTroll"};
	Description = "Give Troll. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
		{
			Type = "player";
			Name = "player";
			Description = "Target player.";
		},
        {
			Type = "string";
			Name = "id";
			Description = "Id.";
		},
        {
			Type = "number";
			Name = "value";
			Description = "Value.";
		},
	}
}