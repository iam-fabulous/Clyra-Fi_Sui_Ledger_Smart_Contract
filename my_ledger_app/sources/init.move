#[allow(duplicate_alias, unused_use, unused_const)]
module my_ledger_app::init;

use sui::tx_context::{Self as tx_context, TxContext}; // Import TxContext type explicitly
use sui::transfer::{Self as transfer};

use my_ledger_app::ledger_registry; // Corrected: Full path for internal package module

/// Initializes the global LedgerRegistry object.
fun init(ctx: &mut TxContext) { // init function *must* take &mut TxContext
    let registry = ledger_registry::new(tx_context::sender(ctx), ctx); // Pass ctx to new()
    transfer::public_share_object(registry);
}
