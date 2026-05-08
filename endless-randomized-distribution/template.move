module your_addr::lottery_random_template {
    use endless_framework::account;
    use endless_framework::endless_account;
    use endless_framework::event;
    use endless_framework::object;
    use endless_framework::randomness;
    use endless_framework::timestamp;
    use std::signer;
    use std::vector;

    struct Lottery has key {
        admin: address,
        ended: bool,
        expire_at: u64,
        prize_pool: u128,
        remaining_pool: u128,
        remaining_winners: u64,
        claimed: vector<address>,
    }

    #[event]
    struct Claimed has drop, store {
        winner: address,
        amount: u128,
    }

    const E_ENDED: u64 = 1;
    const E_EXPIRED: u64 = 2;
    const E_ALREADY_CLAIMED: u64 = 3;
    const E_BAD_STATE: u64 = 4;
    const E_NOT_ADMIN: u64 = 5;

    entry fun close(admin: &signer, lottery_addr: address) acquires Lottery {
        let lot = borrow_global_mut<Lottery>(lottery_addr);
        assert!(signer::address_of(admin) == lot.admin, E_NOT_ADMIN);
        lot.ended = true;
    }

    // Sponsored claim for gasless user experience
    entry sponsored fun claim(winner: &signer, lottery_addr: address) acquires Lottery {
        let winner_addr = signer::address_of(winner);
        let lot = borrow_global_mut<Lottery>(lottery_addr);
        assert!(!lot.ended, E_ENDED);
        assert!(timestamp::now_seconds() <= lot.expire_at, E_EXPIRED);
        assert!(!vector::contains(&lot.claimed, &winner_addr), E_ALREADY_CLAIMED);
        assert!(lot.remaining_winners > 0, E_BAD_STATE);

        let amount = calc_prize_amount(lot);
        vector::push_back(&mut lot.claimed, winner_addr);

        if (!account::exists_at(winner_addr) && !object::is_object(winner_addr)) {
            endless_account::create_account(winner_addr);
        };
        // TODO: transfer prize coin/token amount to winner_addr

        event::emit(Claimed { winner: winner_addr, amount });
    }

    fun calc_prize_amount(lot: &mut Lottery): u128 {
        let amount = if (lot.remaining_winners == 1) {
            lot.remaining_pool
        } else {
            let upper_bound = lot.remaining_pool * 2 / (lot.remaining_winners as u128);
            // Ensure after this claim: remaining_pool_after >= remaining_winners_after
            if (upper_bound > lot.remaining_pool - (lot.remaining_winners as u128) + 2) {
                upper_bound = lot.remaining_pool - (lot.remaining_winners as u128) + 2;
            };
            randomness::u128_range(1, upper_bound)
        };

        lot.remaining_pool = lot.remaining_pool - amount;
        lot.remaining_winners = lot.remaining_winners - 1;
        assert!(lot.remaining_pool >= (lot.remaining_winners as u128), E_BAD_STATE);
        amount
    }
}

