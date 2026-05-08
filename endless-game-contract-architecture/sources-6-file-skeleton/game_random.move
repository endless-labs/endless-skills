module your_addr::game_random {
    friend your_addr::game_core;

    use endless_framework::randomness;
    use your_addr::game_types;

    /// Randomly draw an index from [0, participants_len - 1].
    public(friend) fun draw_index(participants_len: u64): u64 {
        assert!(participants_len > 0, game_types::E_NO_PARTICIPANTS);
        let idx = randomness::u128_range(0, participants_len as u128);
        idx as u64
    }

    /// Safe random prize distribution with boundary correction.
    public(friend) fun calc_prize_amount(game: address): u128 acquires game_types::GameState {
        let state = borrow_global_mut<game_types::GameState>(game);
        assert!(state.winners_remaining > 0, game_types::E_BAD_STATE);

        let amount = if (state.winners_remaining == 1) {
            state.prize_pool_remaining
        } else {
            let upper_bound = state.prize_pool_remaining * 2 / (state.winners_remaining as u128);
            // Ensure after payout: remaining_pool >= remaining_winners
            if (upper_bound > state.prize_pool_remaining - (state.winners_remaining as u128) + 2) {
                upper_bound = state.prize_pool_remaining - (state.winners_remaining as u128) + 2;
            };
            randomness::u128_range(1, upper_bound)
        };

        state.prize_pool_remaining = state.prize_pool_remaining - amount;
        state.winners_remaining = state.winners_remaining - 1;
        assert!(state.prize_pool_remaining >= (state.winners_remaining as u128), game_types::E_BAD_STATE);
        amount
    }
}

