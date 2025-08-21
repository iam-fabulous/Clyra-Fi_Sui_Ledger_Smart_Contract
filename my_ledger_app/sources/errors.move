// my_ledger_app/sources/errors.move
#[allow(duplicate_alias, unused_use, unused_const)]
module my_ledger_app::errors;

// CONSTANTS ARE INTERNAL. They cannot have 'public' modifier.
// To use them in other modules, we'll provide public getter functions.
const ENotAdmin: u64 = 0;
const ECompanyAlreadyExists: u64 = 1;
const ECompanyNotFound: u64 = 2;

const ENotLedgerOwner: u64 = 3;
const ERecordIndexOutOfBounds: u64 = 4;

// Public getter functions for error codes

public fun not_admin(): u64 { ENotAdmin }
public fun company_already_exists(): u64 { ECompanyAlreadyExists }
public fun company_not_found(): u64 { ECompanyNotFound }
public fun not_ledger_owner(): u64 { ENotLedgerOwner }
public fun record_index_out_of_bounds(): u64 { ERecordIndexOutOfBounds }