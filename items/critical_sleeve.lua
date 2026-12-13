local orig = CardSleeves.Sleeve.obj_table["sleeve_cry_critical_sleeve"]
local orig_effect = orig.trigger_effect
CardSleeves.Sleeve:take_ownership("sleeve_cry_critical_sleeve", {
    loc_vars = function(self)
        local is_alt = self.get_current_deck_key() == "b_cry_critical"
        local key = is_alt and (self.key .. "_alt") or self.key
        local _, miss_denom = SMODS.get_probability_vars(self, 1, self.config.cry_crit_miss_rate, "Critical Sleeve")
        local crit_num, crit_denom = SMODS.get_probability_vars(
            self,
            1,
            self.config.cry_crit_rate,
            "Critical Sleeve"
        )
        return { key = key, vars = { crit_num, crit_denom, miss_denom } }
    end,
    trigger_effect = function(self, args)
        if self.get_current_deck_key() ~= "b_cry_critical" then
            return orig_effect(self, args)
        end
        if args.context == "final_scoring_step" then
            local crit_hit_chips = SMODS.pseudorandom_probability(
                self,
                "cry_critical",
                1,
                self.config.cry_crit_rate,
                "Critical Sleeve"
            )
            local crit_miss_hit_chips = SMODS.pseudorandom_probability(
                self,
                "cry_critical",
                1,
                self.config.cry_crit_miss_rate,
                "Critical Sleeve"
            )
            if crit_hit_chips then
                args.chips = args.chips ^ 2
                update_hand_text({ delay = 0 }, { mult = args.mult, chips = args.chips })
                G.E_MANAGER:add_event(Event({
                    func = function()
                        play_sound("talisman_echip", 1) -- why is it echip here but {C:echipS} like bro
                        attention_text({
                            scale = 1.4,
                            text = localize("cry_critical_chip_ex"),
                            hold = 2,
                            align = "cm",
                            offset = { x = 0, y = -1.5 },
                            major = G.play,
                        })
                        return true
                    end,
                }))
                delay(0.6)
            elseif crit_miss_hit_chips then
                args.chips = args.chips ^ 0.5
                update_hand_text({ delay = 0 }, { mult = args.mult, chips = args.chips })
                G.E_MANAGER:add_event(Event({
                    func = function()
                        play_sound("timpani", 1)
                        attention_text({
                            scale = 1.4,
                            text = localize("cry_critical_miss_chip_ex"),
                            hold = 2,
                            align = "cm",
                            offset = { x = 0, y = -1.5 },
                            major = G.play,
                        })
                        return true
                    end,
                }))
                delay(0.6)
            end
            return args.chips, args.mult
        end
    end,
    attributes = { "emult", "chance" },
    cry_credits = {
        code = { "pawPatoes" },
        idea = { "pawPatoes" },
    },
}, false)
