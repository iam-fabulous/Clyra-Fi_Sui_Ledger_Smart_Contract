// my_ledger_app/sources/ledger_registry.move
#[allow(duplicate_alias, unused_use, unused_mut_ref)]
module my_ledger_app::ledger_registry; // Corrected: Using module label syntax

use sui::object::{Self, UID, ID};
use sui::tx_context;
use sui::transfer;
use sui::table::{Self, Table};
use sui::event;
use std::option::{Self, Option};
use std::vector;
use std::string::{Self, String};


use my_ledger_app::company_ledger::{Self, CompanyLedger};
use my_ledger_app::errors;
use my_ledger_app::events;
use my_ledger_app::errors::not_admin;

public struct LedgerRegistry has key, store {
    id: UID,
    company_ledgers: Table<String, ID>,
    next_company_id: u64,
    admin: address,
}

public fun get_admin(registry: &LedgerRegistry): address {
    registry.admin
}

public fun new(admin_address: address, ctx: &mut TxContext): LedgerRegistry {
    LedgerRegistry {
        id: object::new(ctx),
        company_ledgers: table::new(ctx),
        next_company_id: 0,
        admin: admin_address,
    }
}

public fun create_company_ledger(
    registry: &mut LedgerRegistry,
    company_name: String,
    ctx: &mut TxContext,
): ID {
    // Ensure only the admin can create a new company ledger
    assert!(tx_context::sender(ctx) == registry.admin, errors::not_admin());
    // Ensure the company does not already exist
    assert!(!table::contains(&registry.company_ledgers, company_name), errors::company_already_exists());

    // Create the new CompanyLedger object
    let new_ledger = company_ledger::new(company_name, tx_context::sender(ctx), ctx);
    let ledger_id = object::id(&new_ledger);

    // Register the ledger ID in the registry
    table::add(&mut registry.company_ledgers, company_name, ledger_id);
    registry.next_company_id = registry.next_company_id + 1;

    // Share the new ledger object
    transfer::public_share_object(new_ledger);

    // Emit an event for the new ledger creation
    events::emit_company_ledger_created(
        object::id(registry),
        company_name,
        ledger_id,
        tx_context::sender(ctx), 
    );

    // Return the new ledger's ID
    ledger_id
}


public fun get_company_ledger_id_by_name(registry: &LedgerRegistry, company_name: String): Option<ID> {
    if (table::contains(&registry.company_ledgers, company_name)) {
        option::some(*table::borrow(&registry.company_ledgers, company_name))
    } else {
        option::none()
    }
}

// public fun get_company_ledger(
//     registry: &LedgerRegistry,
//     company_name: String
// ): &CompanyLedger {
//     // Ensure the company exists in the registry
//     assert!(table::contains(&registry.company_ledgers, company_name), errors::company_not_found());

//     // Get the ledger ID from the table
//     let ledger_id = table::borrow(&registry.company_ledgers, company_name);

//     // Borrow the global CompanyLedger object by ID
//     object::borrow_global<CompanyLedger>(*ledger_id)
// }



// public entry fun get_company_record_by_name_and_index(
//     registry: &LedgerRegistry,
//     company_name: String,
//     index: u64
// ): Option<company_ledger::TransactionRecord> {
//     let mut maybe_ledger_id = get_company_ledger_id_by_name(registry, company_name);
//     if (option::is_some(&mut maybe_ledger_id)) {
//         let ledger_id: ID = option::extract(&mut maybe_ledger_id);

//         let ledger = borrow_global<company_ledger::CompanyLedger>(ledger_id);
//         company_ledger::get_record_by_index(&ledger, index)
//     } else {
//         option::none()
//     }
// }
// public fun get_company_ledger_by_name(
//     registry: &LedgerRegistry,
//     company_name: String
// ): &company_ledger::CompanyLedger {
//     let mut maybe_id = get_company_ledger_id_by_name(registry, company_name);
//     assert!(option::is_some(&maybe_id), 0);
//     let id = option::extract(&mut maybe_id);
//     object::borrow_global<company_ledger::CompanyLedger>(&id)
// }



// public fun get_company_record_by_name_and_index(
//     registry: &LedgerRegistry,
//     ledger: &company_ledger::CompanyLedger,
//     company_name: String,
//     index: u64
// ): Option<company_ledger::TransactionRecord> {
//     let mut maybe_ledger_id = get_company_ledger_id_by_name(registry, company_name);
//     if (option::is_some(&mut maybe_ledger_id)) {
//         // You can optionally check that ledger.id matches maybe_ledger_id here
//         company_ledger::get_record_by_index(ledger, index)
//     } else {
//         option::none()
//     }
// }



public fun set_admin(registry: &mut LedgerRegistry, new_admin: address, ctx: &mut tx_context::TxContext) {
    assert!(tx_context::sender(ctx) == registry.admin, errors::not_admin());
    registry.admin = new_admin;
}
