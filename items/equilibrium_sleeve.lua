local orig_set_cost = Card.set_cost
function Card:set_cost(...)
    orig_set_cost(self, ...)
    if Cryptid.safe_get(G, "GAME", "modifiers", "cry_css_random_cost") and self.cost and self.cost > 0 then
        local mult = 0.1 + pseudorandom("sleeve_cry_equilibrium_sleeve") * 3.4
        self.cost = math.max(1, math.floor(self.cost * mult + 0.5))
        self.sell_cost = math.max(1, math.floor(self.cost / 2)) + (self.ability.extra_value or 0)
    end
end
local orig_apply = CardSleeves.Sleeve.obj_table["sleeve_cry_equilibrium_sleeve"].apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_equilibrium_sleeve", {
    loc_vars = function(self)
            local key, vars
            if self.get_current_deck_key() == "b_cry_equilibrium" then
                key = self.key .. "_alt"
                vars = {}
            else
                key = self.key
                vars = {}
            end
            return { key = key, vars = vars }
        end,
        apply = function(self)
            if self.get_current_deck_key() ~= "b_cry_equilibrium" then
                return orig_apply(self)
            else
                G.GAME.modifiers.cry_css_random_cost = true
            end
        end,
}, false)