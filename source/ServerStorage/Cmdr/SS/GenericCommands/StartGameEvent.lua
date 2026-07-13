return {
    Name = "StartAdminGameEvent";
	Aliases = {"StartAdminGameEvent"};
	Description = "Start Admin Game Event. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
        {
			Type = "string";
			Name = "Admin Game Event Name";
			Description = "Admin Game Event Name.";
		},
	}
}