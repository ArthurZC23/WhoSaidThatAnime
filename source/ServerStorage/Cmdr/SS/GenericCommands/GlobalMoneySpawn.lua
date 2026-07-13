return {
    Name = "GlobalMoneySpawn";
	Aliases = {"GlobalMoneySpawn"};
	Description = "Global Money Spawn. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
        {
			Type = "number";
			Name = "moneyValue";
			Description = "moneyValue.";
		},
        {
			Type = "number";
			Name = "duration";
			Description = "duration.";
		},
	}
}