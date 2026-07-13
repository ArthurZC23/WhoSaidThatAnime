return {
    Name = "GlobalCollectableSpawn";
	Aliases = {"GlobalCollectableSpawn"};
	Description = "Global Collectable Spawn. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
        {
			Type = "string";
			Name = "collectableId";
			Description = "collectable Id.";
		},
        {
			Type = "number";
			Name = "duration";
			Description = "duration.";
		},
        {
			Type = "number";
			Name = "interval";
			Description = "interval.";
		},
	}
}