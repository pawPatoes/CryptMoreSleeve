local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_glowing_sleeve"]
-- no orig_apply WHAT
CardSleeves.Sleeve:take_ownership("sleeve_cry_glowing_sleeve", {
    loc_vars = function(self)
        local key, value
        if self.get_current_deck_key() == "b_cry_glowing" then
            key = self.key .. "_alt"
            value = 1.5
        else
            key = self.key
            value = self.config.extra.value
        end
        return { key = key, vars = {
            " ",
            value
            }
        }
    end,
    config = {
        cry_glowing = true,
        extra = {
            value = 1.25
        },
    },
    calculate = function(self, back, context)
        if context.context == "eval" and Cryptid.safe_get(G.GAME, "last_blind", "boss") then
            local is_alt = self.get_current_deck_key() == "b_cry_glowing"
            local value = is_alt and 1.5 or (self.config.extra.value or 1.25)
            for i = 1, #G.jokers.cards do
                if not Card.no(G.jokers.cards[i], "immutable", true) then
                    if Cryptid.manipulate(G.jokers.cards[i], { value = value }) and is_alt then
                        SMODS.calculate_effect({ message = localize("k_upgrade_ex") }, G.jokers.cards[i])
                    end
                end
            end
        end
    end,
    attributes = { "value_manip", "modify_card", "joker" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
SMODS.Back:take_ownership("b_cry_glowing", {
    calculate = function(self, back, context)
        if CryptidXCardsleeves.is_alt_sleeve("sleeve_cry_glowing_sleeve", self.key) then return end
		if context.end_of_round and context.main_eval and context.beat_boss then
			for i = 1, #G.jokers.cards do
				if not Card.no(G.jokers.cards[i], "immutable", true) then
					Cryptid.manipulate(G.jokers.cards[i], { value = 1.25 })
					SMODS.calculate_effect({ message = localize("k_upgrade_ex") }, G.jokers.cards[i])
				end
			end
			return nil, true
		end
	end,
}, true)