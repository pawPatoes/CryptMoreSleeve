SMODS.Atlas{
	key = "achievements",
	path = "achievements.png",
	px = 153,
	py = 153,
}
SMODS.Achievement{
	key = "crime",
	bypass_all_unlocked = true,
	atlas = "cry_css_achievements",
	pos = {x=1,y=0},
	hidden_pos = {x=0,y=0},
    loc_txt = {
        name = "Crime Against Humanity",
        description = {
            "Use the Antimatter deck",
            "on the Antimatter sleeve"
        },
    },
	hidden_text = true,
	unlock_condition = function(self, args)
		return args.type == "unlock_crime"
	end,
}