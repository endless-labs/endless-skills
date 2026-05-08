module your_addr::lottery_contract_template {
    use endless_framework::account;
    use endless_framework::endless_account;
    use endless_framework::event;
    use endless_framework::object;
    use endless_framework::randomness;
    use endless_framework::timestamp;
    use std::signer;
    use std::vector;

    struct LotteryConfig has key {
        admin: address,
        start_at: u64,
        end_at: u64,
        ended: bool,
    }

    struct LotteryPool has key {
        total_pool: u128,
        remaining_pool: u128,
        total_winners: u64,
        remaining_winners: u64,
    }

    struct LotteryLedger has key {
        participants: vector<address>,
        claimed: vector<address>,
    }

    #[event]
    struct LotteryCreated has drop, store {
        creator: address,
        total_pool: u128,
        total_winners: u64,
    }

    #[event]
    struct Joined has drop, store {
        user: address,
    }

    #[event]
    struct Claimed has drop, store {
        user: address,
        amount: u128,
    }

    const E_NOT_ADMIN: u64 = 1;
    const E_NOT_STARTED: u64 = 2;
    const E_EXPIRED: u64 = 3;
    const E_ENDED: u64 = 4;
    const E_ALREADY_JOINED: u64 = 5;
    const E_ALREADY_CLAIMED: u64 = 6;
    const E_BAD_STATE: u64 = 7;

    public entry fun create_lottery(
        admin: &signer,
        start_at: u64,
        end_at: u64,
        total_pool: u128,
        total_winners: u64
    ) {
        let admin_addr = signer::address_of(admin);
        move_to(admin, LotteryConfig {
            admin: admin_addr,
            start_at,
            end_at,
            ended: false,
        });
        move_to(admin, LotteryPool {
            total_pool,
            remaining_pool: total_pool,
            total_winners,
            remaining_winners: total_winners,
        });
        move_to(admin, LotteryLedger {
            participants: vector[],
            claimed: vector[],
        });
        event::emit(LotteryCreated { creator: admin_addr, total_pool, total_winners });
    }

    entry sponsored fun join(user: &signer, admin_addr: address) acquires LotteryConfig, LotteryLedger {
        let cfg = borrow_global<LotteryConfig>(admin_addr);
        assert!(!cfg.ended, E_ENDED);
        let now = timestamp::now_seconds();
        assert!(now >= cfg.start_at, E_NOT_STARTED);
        assert!(now <= cfg.end_at, E_EXPIRED);

        let ledger = borrow_global_mut<LotteryLedger>(admin_addr);
        let user_addr = signer::address_of(user);
        assert!(!vector::contains(&ledger.participants, &user_addr), E_ALREADY_JOINED);
        vector::push_back(&mut ledger.participants, user_addr);
        event::emit(Joined { user: user_addr });
    }

    public entry fun close(admin: &signer) acquires LotteryConfig {
        let cfg = borrow_global_mut<LotteryConfig>(signer::address_of(admin));
        assert!(cfg.admin == signer::address_of(admin), E_NOT_ADMIN);
        cfg.ended = true;
    }

    entry sponsored fun claim(user: &signer, admin_addr: address) acquires LotteryConfig, LotteryPool, LotteryLedger {
        let cfg = borrow_global<LotteryConfig>(admin_addr);
        assert!(!cfg.ended, E_ENDED);

        let user_addr = signer::address_of(user);
        let ledger = borrow_global_mut<LotteryLedger>(admin_addr);
        assert!(vector::contains(&ledger.participants, &user_addr), E_BAD_STATE);
        assert!(!vector::contains(&ledger.claimed, &user_addr), E_ALREADY_CLAIMED);

        let pool = borrow_global_mut<LotteryPool>(admin_addr);
        assert!(pool.remaining_winners > 0, E_BAD_STATE);
        let amount = calc_amount(pool);

        // Update state before transfer
        vector::push_back(&mut ledger.claimed, user_addr);

        if (!account::exists_at(user_addr) && !object::is_object(user_addr)) {
            endless_account::create_account(user_addr);
        };
        // TODO: transfer amount from pool asset to user_addr

        event::emit(Claimed { user: user_addr, amount });
    }

    fun calc_amount(pool: &mut LotteryPool): u128 {
        let amount = if (pool.remaining_winners == 1) {
            pool.remaining_pool
        } else {
            let upper_bound = pool.remaining_pool * 2 / (pool.remaining_winners as u128);
            if (upper_bound > pool.remaining_pool - (pool.remaining_winners as u128) + 2) {
                upper_bound = pool.remaining_pool - (pool.remaining_winners as u128) + 2;
            };
            randomness::u128_range(1, upper_bound)
        };

        pool.remaining_pool = pool.remaining_pool - amount;
        pool.remaining_winners = pool.remaining_winners - 1;
        assert!(pool.remaining_pool >= (pool.remaining_winners as u128), E_BAD_STATE);
        amount
    }
}

