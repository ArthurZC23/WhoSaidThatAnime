return {
    Name = "GlobalChat";
	Aliases = {"GlobalChat"};
	Description = "Global Chat. Super User Only.";
	Group = "DefaultAdmin";
	Args = {
        {
			Type = "string";
			Name = "Message";
			Description = "Message.";
		},
	}
}