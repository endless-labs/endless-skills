module your_addr::game_vault {
    friend your_addr::game_entry;

    use endless_framework::account;
    use endless_framework::endless_account;
    use endless_framework::object;
    use std::signer;

    /// Default recipient-account activation guard.
    fun ensure_recipient_account(recipient: address) {
        if (!account::exists_at(recipient) && !object::is_object(recipient)) {
            endless_account::create_account(recipient);
        };
    }

    /// TODO: Replace this stub with actual prize-asset payout logic.
    /// Suggested production shape:
    /// - withdraw from game vault/resource account
    /// - transfer to recipient
    /// - keep vault bookkeeping in game_state
    public(friend) fun payout_prize(_payer: &signer, recipient: address, _amount: u128) {
        ensure_recipient_account(recipient);
    }
}

