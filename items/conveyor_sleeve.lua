local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_conveyor_sleeve"]
local orig_apply = orig.apply
orig.config.extra = { manipulate = 1.75 }
CardSleeves.Sleeve:take_ownership("sleeve_cry_conveyor_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_conveyor" then
            key = self.key .. "_alt"
            vars = {
                self.config.extra.manipulate
            }
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_conveyor" then
            return orig_apply(self)
        end
    end,
    attributes = { "position", "generation", "destroy_card", "joker", "value_manip", "modify_card" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
    calculate = function(self, sleeve, context)
        if self.get_current_deck_key() ~= "b_cry_conveyor" or #G.jokers.cards == 0 then return end
        if context.ante_change and context.ante_end then
            local odd, even, modify = false, false, false
            if (#G.jokers.cards % 2) == 0 then
                even = true
            else
                odd = true
            end
            if odd then
                modify = G.jokers.cards[math.ceil(#G.jokers.cards / 2)]
            elseif even then
                modify = G.jokers.cards[#G.jokers.cards / 2 + pseudorandom(self.key, 0, 1)]
            end
            if Cryptid.manipulate(modify, { value = sleeve.config.extra.manipulate }) then
                SMODS.calculate_effect({
                    message = localize("k_upgrade_ex"),
                    colour = G.C.FILTER
                }, modify)
            end
        end
    end
}, false)
