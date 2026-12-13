local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_encoded_sleeve"]
local orig_apply = orig.apply
CardSleeves.Sleeve:take_ownership("sleeve_cry_encoded_sleeve", {
    loc_vars = function(self)
        local key
        if self.get_current_deck_key() == "b_cry_encoded" then
            key = self.key .. "_alt"
        else
            key = self.key
        end
        return { key = key, vars = {} }
    end,
    apply = function(self)
        if self.get_current_deck_key() ~= "b_cry_encoded" then
            return orig_apply(self)
        else
            local vouchers = {
            "v_cry_command_prompt",
            "v_cry_satellite_uplink",
            "v_cry_quantum_computing",
        }
        for _, v in ipairs(vouchers) do
            G.GAME.used_vouchers[v] = true
            G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
            G.E_MANAGER:add_event(Event({
                func = function()
                    Card.apply_to_run(nil, G.P_CENTERS[v])
                    return true
                end,
            }))
        end
        end
    end,
    attributes = { "joker", "code", "consumable", "voucher" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)