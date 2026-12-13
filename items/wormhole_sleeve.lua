local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_wormhole_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_wormhole_sleeve", {
    loc_vars = function(self)
        local key, vars
        if self.get_current_deck_key() == "b_cry_wormhole" then
            key = self.key .. "_alt"
            vars = {}
        else
            key = self.key
            vars = {}
        end
        return { key = key, vars = vars }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_wormhole" then
            return orig_apply(self)
        end
    end,
    attributes = { "rarity", "joker", "joker_slot", "edition" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
local orig_gateway = SMODS.Consumable.obj_table["c_cry_gateway"]
local orig_get_weight = orig_gateway and orig_gateway.get_weight
SMODS.Consumable:take_ownership("c_cry_gateway", {
    get_weight = function(self, weight, args)
        local w = orig_get_weight and orig_get_weight(self, weight, args) or (orig_gateway and orig_gateway.weight) or weight or 0.03
        if CryptidXCardsleeves.is_alt_sleeve("sleeve_cry_wormhole_sleeve", "b_cry_wormhole") then
            return w * 2.5
        end
        return w
    end,
    use = function(self, card, area, copier)
        local destroy = not CryptidXCardsleeves.is_alt_sleeve("sleeve_cry_wormhole_sleeve", "b_cry_wormhole")
        local deletable_jokers = {}
        for k, v in pairs(G.jokers.cards) do
            if not SMODS.is_eternal(v) then
                deletable_jokers[#deletable_jokers + 1] = v
            end
        end
        local _first_dissolve = nil
        G.E_MANAGER:add_event(Event({
            trigger = "before",
            delay = 0.75,
            func = function()
                for k, v in pairs(deletable_jokers) do
                    if v.config.center.rarity == "cry_exotic" then
                        check_for_unlock({ type = "what_have_you_done" })
                    end
                    if destroy or v.config.center.rarity == 1 or v.config.center.rarity == 2 then
                        v:start_dissolve(nil, _first_dissolve)
                        _first_dissolve = true
                    end
                end
                return true
            end,
        }))
		G.E_MANAGER:add_event(Event({
			trigger = "after",
			delay = 0.4,
			func = function()
				play_sound("timpani")
				local card = create_card("Joker", G.jokers, nil, "cry_exotic", nil, nil, nil, "cry_gateway")
				card:add_to_deck()
				G.jokers:emplace(card)
                ---@diagnostic disable-next-line: param-type-mismatch
				card:juice_up(0.3, 0.5)
				return true
			end,
		}))
		delay(0.6)
	end,
    can_use = function(self, card)
        -- there was a comment here i massacred
        if #G.jokers.cards + G.GAME.joker_buffer < G.jokers.config.card_limit then
            return true
        end
        local is_alt = CryptidXCardsleeves.is_alt_sleeve("sleeve_cry_wormhole_sleeve", "b_cry_wormhole")
        for _, v in pairs(G.jokers.cards) do
            if not SMODS.is_eternal(v) and (not is_alt or v.config.center.rarity == 1 or v.config.center.rarity == 2) then
                return true
            end
        end
        return false
    end
}, true)