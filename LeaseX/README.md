# LeaseX 🏠 – Smart Rental Agreement on Stacks Blockchain

**LeaseX** is a decentralized property rental management smart contract built using the Clarity language for the Stacks blockchain. It facilitates transparent and trustless agreements between landlords and tenants, managing rent payments, deposits, and lease settlements.

---

## 🚀 Features

* **List Property**: Landlords can list properties with custom rent, deposit rate, and lease duration.
* **Rent Property**: Tenants can rent available properties, provided they have sufficient balance.
* **Settle Lease**: Landlords can settle expired lease agreements and return deposits appropriately.
* **Balance Tracking**: Each user's balance is tracked within the contract.
* **Status States**: Rental agreements have status states: `AVAILABLE`, `OCCUPIED`, and `SETTLED`.

---

## 📜 Smart Contract: `LeaseX`

### Constants

```clojure
ERR-ACCESS-DENIED        ;; u300 - Caller is not allowed to perform this action
ERR-PROPERTY-OCCUPIED    ;; u301 - Property already has a tenant
ERR-ACCOUNT-DEFICIT      ;; u302 - Insufficient funds
ERR-LEASE-EXPIRED        ;; u303 - Lease has expired or doesn't exist
ERR-RENT-NOT-DUE         ;; u304 - Rent or lease action attempted before due
```

---

## 🧠 Data Structures

### Maps

#### `rental-agreements`

Holds property rental data keyed by `property-id`.

Fields:

* `landlord`: Address of the property owner
* `tenant`: Optional tenant address
* `monthly-rent`: Rent amount
* `deposit-rate`: Percentage (e.g., 10 = 10%)
* `lease-period`: Lease duration (in blocks)
* `move-in-block`: Optional block height of move-in
* `agreement-status`: `"AVAILABLE"`, `"OCCUPIED"`, `"SETTLED"`

#### `tenant-accounts`

Tracks each principal's current balance (used for rent and settlements).

---

## 🔧 Public Functions

### 1. `(list-property monthly-rent deposit-rate lease-period)`

Allows a landlord to list a property.

* **Returns**: `(ok property-id)`

---

### 2. `(rent-property property-id)`

Allows a tenant to rent a listed property.

* Deducts rent from tenant balance
* Credits landlord balance
* Updates agreement status

**Checks**:

* Property is unoccupied

* Tenant has sufficient funds

* **Returns**: `(ok true)` or `(err ...)`

---

### 3. `(settle-lease property-id)`

Allows a landlord to finalize a lease after its duration.

* Validates lease period

* Transfers final rent + deposit back to tenant

* Updates agreement status

* **Returns**: `(ok true)` or `(err ...)`

---

## 🔍 Read-Only Functions

### `(get-rental-agreement property-id)`

Returns full data of a rental agreement.

---

### `(get-account-balance user)`

Returns a user's current account balance.

---

## 🧪 Example Flow

1. **List Property**

```clojure
(list-property u1000 u10 u300) ;; Rent = 1000, Deposit = 10%, Lease = 300 blocks
```

2. **Tenant Preloads Balance**

```clojure
;; Suppose the contract is extended to allow funding accounts
(map-set tenant-accounts tx-sender u1000)
```

3. **Rent Property**

```clojure
(rent-property u1)
```

4. **After Lease Period Expires**

```clojure
(settle-lease u1)
```

---

## ⛓ Future Improvements

* **Add top-up function** for tenants to fund accounts directly.
* **Support recurring rent payments**.
* **Emit events/logs** for listing, renting, and settling.
* **Optional metadata** like property description or location.
* **Multiple property ownership per user with filters**.

---

## 🔐 Security Considerations

* Tenant cannot rent a property already occupied.
* Landlord cannot settle before the lease period expires.
* All token movements are internal (requires integration with a real fungible token for production).

---

## 🧱 Requirements

* [Clarity Language](https://docs.stacks.co/docs/write-smart-contracts/clarity-overview)
* Deployed on a Stacks-compatible blockchain network (e.g., mainnet/testnet)

---