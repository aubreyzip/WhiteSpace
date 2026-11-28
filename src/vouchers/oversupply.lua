-- Extra Voucher offers use Steamodded's G.GAME.modifiers.extra_vouchers, which
-- SMODS.get_next_vouchers reads when filling the shop's Voucher list.
-- SMODS.change_voucher_limit also adds the new Voucher to the shop that is open
-- right now, so the effect starts in the shop it was bought in. That Voucher is
-- appended to G.GAME.current_round.voucher, so it is saved with the run and the
-- next shop in the same Ante shows it again instead of generating another one.
-- Redeemed outside a shop (e.g. a Voucher Tag), the next shop tops the list up.

local function change_extra_vouchers(amount)
    if amount > 0 then
        SMODS.change_voucher_limit(amount)
    else
        -- SMODS doesn't clamp, so keep the floor at 0 for unredeem
        G.GAME.modifiers.extra_vouchers = math.max(0, (G.GAME.modifiers.extra_vouchers or 0) + amount)
    end
end

SMODS.Voucher({
    key = 'oversupply',
    atlas = 'aws_placeholders',
    pos = { x = 0, y = 3 },

    config = {
        extra = {
            vouchers = 1
        }
    },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.vouchers } }
    end,

    redeem = function(self, card)
        change_extra_vouchers(card.ability.extra.vouchers)
    end,

    -- Called by mods that can remove Vouchers (e.g. Cryptid)
    unredeem = function(self, card)
        change_extra_vouchers(-card.ability.extra.vouchers)
    end
})

SMODS.Voucher({
    key = 'oversupply_plus',
    atlas = 'aws_placeholders',
    pos = { x = 1, y = 3 },

    requires = { 'v_aws_oversupply' },

    config = {
        extra = {
            vouchers = 1
        }
    },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.vouchers } }
    end,

    redeem = function(self, card)
        change_extra_vouchers(card.ability.extra.vouchers)
    end,

    unredeem = function(self, card)
        change_extra_vouchers(-card.ability.extra.vouchers)
    end
})
