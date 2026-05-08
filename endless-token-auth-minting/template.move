module your_addr::auth_mint_template {
    use endless_framework::account;
    use endless_framework::endless_account;
    use endless_framework::object;
    use std::signer;

    struct AuthStore has key {
        cap: account::SignerCapability,
        admin: address,
    }

    const E_NOT_ADMIN: u64 = 1;

    fun init_module(deployer: &signer) {
        if (!exists<AuthStore>(@your_addr)) {
            let (_, cap) = account::create_resource_account(
                deployer,
                b"auth-mint-seed"
            );
            move_to(deployer, AuthStore { cap, admin: signer::address_of(deployer) });
        }
    }

    entry fun mint_with_auth(admin: &signer, recipient: address, amount: u64) acquires AuthStore {
        let store = borrow_global<AuthStore>(@your_addr);
        assert!(signer::address_of(admin) == store.admin, E_NOT_ADMIN);

        if (!account::exists_at(recipient) && !object::is_object(recipient)) {
            endless_account::create_account(recipient);
        };

        let auth_signer = account::create_signer_with_capability(&store.cap);
        // TODO: call token/fungible mint logic with auth_signer and amount
        let _ = auth_signer;
        let _ = amount;
    }
}

