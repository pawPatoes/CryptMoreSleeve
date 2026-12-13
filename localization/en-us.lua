return {
    descriptions = {
        Sleeve = {
            sleeve_cry_very_fair_sleeve = {
                name = "Very Fair Sleeve",
                text = {
                    "{C:blue}#1#{} hands, {C:red}#2#{} discards",
                    "every round",
                    "{C:attention}Vouchers{} no longer",
                    "appear in the shop",
                },
            },
            sleeve_cry_very_fair_sleeve_alt = {
                name = "Very Fair Sleeve",
                text = {
                    "{C:red}#1#{} Booster Pack",
                    "every shop",
                },
            },
            sleeve_cry_infinite_sleeve_alt = {
                name = "Unlimited Sleeve",
                text = {
                    "Start run with {C:gold}+#1#{}",
                    "{C:cry_ascendant}Ascendant{} hand level"
                },
            },
            sleeve_cry_equilibrium_sleeve = {
				name = "Balanced Sleeve",
				text = {
					"All cards have the",
					"{C:attention}same chance{} of",
					"appearing in shops,",
					"start run with",
					"{C:attention}+2 Shop Slots", -- no need for overstock plus if it doesnt get redeemed
				},
			},
            sleeve_cry_equilibrium_sleeve_alt = {
                name = "Balanced Sleeve",
                text = {
                    "All {C:green,E:1}Probabilities{} have a",
                    "{C:green}#1# in #2#{} chance of succeeding",
                    "{C:inactive}({C:attention,T:j_oops}Oops all 6s! {C:inactive}is {C:cry_ascendant}BANNED{C:inactive}!){}"
                },
            },
            sleeve_cry_beta_sleeve_alt = {
                name = "Nostalgic Sleeve",
                text = {
                    "{C:attention}Upgrade{} the {C:attention}Shop{}",
                    "for {C:money}$5{} to increase chances",
                    "of {C:green}Uncommon{} and {C:red}Rare{} jokers",
                    "{C:inactive}(Increase price by {C:money}$5{C:inactive} for every upgrade)"
                },
            },
            sleeve_cry_bountiful_sleeve_alt = {
                name = "Bountiful Sleeve",
                text = {
                    "{C:attention}Rerolling{} the {C:attention}Shop{} doesn't",
                    "clear leftover {C:attention}Jokers{}"
                },
            },
            sleeve_cry_ccd_sleeve_alt = {
                name = "CCD Sleeve",
                text = {
                    "CCD Cards can also",
                    "be {C:attention}Purchased{} from {C:attention}Shop{}",
                    "Start run with {C:attention,T:v_magic_trick}Magic Trick{} voucher",
                    "{C:inactive}(This replaces all playing cards with CCD)"
                },
            },
            sleeve_cry_conveyor_sleeve_alt = {
                name = "Conveyor Sleeve",
                text = {
                    "Multiplies middle {C:attention}Joker{}",
                    "values by {C:attention}#1#X{} at end of ante"
                },
            },
            sleeve_cry_critical_sleeve = {
				name = "Critical Sleeve",
				text = {
					"After each hand played,",
					"{C:green}#1# in #2#{} chance for {X:talisman_emult,C:white} ^2 {} Mult",
					"{C:green}#1# in #3#{} chance for {X:talisman_emult,C:white} ^0.5 {} Mult",
				},
			},
            sleeve_cry_critical_sleeve_alt = {
                name = "Critical Sleeve",
                text = {
                    "After each hand played,",
					"{C:green}#1# in #2#{} chance for {X:talisman_echips,C:white} ^2 {} Chips",
                    "{C:green}#1# in #3#{} chance for {X:talisman_echips,C:white} ^0.5 {} Chips",
                },
            },
            sleeve_cry_encoded_sleeve_alt = {
                name = "Encoded Sleeve",
                text = {
                    "Start run with",
                    "{C:attention,T:v_cry_quantum_computing}Quantum Computing{} voucher"
                },
            },
            sleeve_cry_glowing_sleeve = {
				name = "Glowing Sleeve",
				text = {
					"Multiply the values of",
					"all Jokers by {X:dark_edition,C:white} X#2# {}",
					"when Boss Blind is defeated",
					"{X:cry_jolly,C:white,s:0.8} Jolly#1#Open#1#Winner#1#-#1#wawa#1#person", --peak loc_vars right here
                    -- that peak loc_vars is so peak bro i wish i knew that bro
				},
			},
            sleeve_cry_glowing_sleeve_alt = {
				name = "Glowing Sleeve",
				text = {
					"Multiply the values of",
					"all Jokers by {X:dark_edition,C:white} X#2# {}",
					"when Boss Blind is defeated",
					"{X:cry_jolly,C:white,s:0.8} Jolly#1#Open#1#Winner#1#-#1#wawa#1#person", --peak loc_vars right here
                    -- that peak loc_vars is so peak bro i wish i knew that bro
				},
			},
            sleeve_cry_legendary_sleeve_alt = {
                name = "Legendary Sleeve",
                text = {
                    "{C:legendary}Legendary{} jokers can",
                    "appear in the {C:attention}Shop}"
                },
            },
            sleeve_cry_antimatter_sleeve = {
                name = "Antimatter Sleeve",
                text = {
                    "Applies the {C:attention}Effects{}",
					"of selected deck sleeves",
                    "{C:inactive,s:0.8}(Downsides removed){}",
                },
            },
            sleeve_cry_antimatter_sleeve_alt = {
                name = "Antimatter Sleeve",
                text = {
                    "Applies the {C:attention}Special Effects{}",
					"of selected deck sleeves",
                    "{C:inactive,s:0.8}(Downsides removed){}",
                },
            },
            sleeve_cry_misprint_sleeve_alt = {
                name = "Misprinted Sleeve",
                text = {
                    "Randomize almost every value",
                    "thats inside of {C:attention}G.GAME{}",
                    "{C:inactive,s:0.8}(G.GAME holds #1# in current run)"
                },
            },
            sleeve_cry_redeemed_sleeve_alt = {
                name = "Redeemed Sleeve",
                text = {
                    "{C:attention}Vouchers{} restock",
                    "every {C:attention}Round{}"
                },
            },
            sleeve_cry_spooky_sleeve_alt = {
                name = "Spooky Sleeve",
                text = {
                    "All {C:attention}Candy{} jokers",
                    "are {C:dark_edition}Negative{}"
                },
            },
            sleeve_cry_wormhole_sleeve_alt = {
                name = "Wormhole Sleeve",
                text = {
                    "{C:cry_exotic}Gateway{} doesn't destroy",
                    "{C:red}Rare{} or higher rarity {C:attention}Jokers{}",
                    "{C:cry_exotic}Gateway{} is {C:attention}2.5X{} more common"
                },
            },
        },
    },
    misc = {
        dictionary = {
            cry_critical_chip_ex = "Critical Chip Hit!",
            cry_critical_miss_chip_ex = "Critical Chip Miss!",
            run_select_cry_css_antimatter_sleeves = "Antimatter Sleeves",
            run_select_cry_css_antimatter_sleeves_random = "Random Sleeves",
        },
    },
}