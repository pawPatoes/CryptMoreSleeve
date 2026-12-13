local orig_apply = CardSleeves.Sleeve.obj_table["sleeve_cry_infinite_sleeve"].apply
CardSleeves.Sleeve.obj_table["sleeve_cry_infinite_sleeve"].config.asc_level = 2
CardSleeves.Sleeve:take_ownership("sleeve_cry_infinite_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_infinite" then
            key = self.key .. "_alt"
            vars = {
                self.config.asc_level
            }
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_infinite" then
            return orig_apply(self)
        else
            G.GAME.sunlevel = (G.GAME.sunlevel or 1) + self.config.asc_level
            G.GAME.sunnumber = G.GAME.sunnumber or { modest = 0, not_modest = 0 }
            G.GAME.sunnumber.modest = G.GAME.sunnumber.modest + 0.1 * self.config.asc_level
            G.GAME.sunnumber.not_modest = G.GAME.sunnumber.not_modest + 0.05 * self.config.asc_level
            -- bro aint no way we gotta do all this bro cryptid add a function with no card obj pweaaaaaaaaaaaaase :3
        end
    end,
    -- trigger_effect = function(self, args) end, idk why cryptid does this
    attributes = { "hand_size", "play_limit", "discard_limit", "asc_power" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)