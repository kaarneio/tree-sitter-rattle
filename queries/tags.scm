; Tags for Rattle. Based on tree-sitter-rust's tags query, with the Rattle forms added.
; Capture names follow tree-sitter's tags convention: @definition.<kind> / @reference.<kind>, @name.

; ADT definitions

(struct_item
    name: (type_identifier) @name) @definition.class

(enum_item
    name: (type_identifier) @name) @definition.class

(union_item
    name: (type_identifier) @name) @definition.class

; type aliases, and associated types (`type X;`, `pub type X: Bound;`)

(type_item
    name: (type_identifier) @name) @definition.type

(associated_type
    name: (type_identifier) @name) @definition.type

; constants and statics

(const_item
    name: (identifier) @name) @definition.constant

(static_item
    name: (identifier) @name) @definition.static

; method definitions: a function, or a signature without a body, inside an impl or a trait

(impl_item
    body: (declaration_list
        (function_item
            name: (identifier) @name) @definition.method))

(trait_item
    body: (declaration_list
        [(function_item
            name: (identifier) @name)
         (function_signature_item
            name: (identifier) @name)] @definition.method))

; function definitions

(function_item
    name: (identifier) @name) @definition.function

(function_signature_item
    name: (identifier) @name) @definition.function

; trait definitions
(trait_item
    name: (type_identifier) @name) @definition.interface

; module definitions
(mod_item
    name: (identifier) @name) @definition.module

; macro definitions

(macro_definition
    name: (identifier) @name) @definition.macro

; Rattle: a contract clause is a tag of its own, of kind contract.<clause word>
; (definition.contract.requires, .ensures, .always, .canceled, .panics_only_if, .spec, .total_if,
; .ghost, .for). A named clause (`ensures sorted { .. }`, `for "target" { .. }`) is tagged by
; its name; an unnamed one by its clause word. (A tags query allows no other captures, so the
; kind travels in the tag's kind.)

(contract_clause
    kind: (clause_kind "requires")
    name: (identifier) @name) @definition.contract.requires
(contract_clause
    kind: (clause_kind "requires") @name
    !name) @definition.contract.requires

(contract_clause
    kind: (clause_kind "ensures")
    name: (identifier) @name) @definition.contract.ensures
(contract_clause
    kind: (clause_kind "ensures") @name
    !name) @definition.contract.ensures

(contract_clause
    kind: (clause_kind "always")
    name: (identifier) @name) @definition.contract.always
(contract_clause
    kind: (clause_kind "always") @name
    !name) @definition.contract.always

(contract_clause
    kind: (clause_kind "canceled")
    name: (identifier) @name) @definition.contract.canceled
(contract_clause
    kind: (clause_kind "canceled") @name
    !name) @definition.contract.canceled

(contract_clause
    kind: (clause_kind "panics_only_if")
    name: (identifier) @name) @definition.contract.panics_only_if
(contract_clause
    kind: (clause_kind "panics_only_if") @name
    !name) @definition.contract.panics_only_if

(contract_clause
    kind: (clause_kind "spec")
    name: (identifier) @name) @definition.contract.spec
(contract_clause
    kind: (clause_kind "spec") @name
    !name) @definition.contract.spec

(contract_clause
    kind: (clause_kind "total_if")
    name: (identifier) @name) @definition.contract.total_if
(contract_clause
    kind: (clause_kind "total_if") @name
    !name) @definition.contract.total_if

; `ghost name: { .. }` as a clause
(contract_clause
    name: (identifier) @name
    ":") @definition.contract.ghost

; `for "target" { .. }`
(contract_clause
    name: (string_literal) @name) @definition.contract.for

; Rattle: ghost members (`ghost Name = { .. };`, `ghost name: { T };`) and ghost struct fields

(ghost_member
    name: (identifier) @name) @definition.ghost_member

(ghost_field
    name: (field_identifier) @name) @definition.ghost_field

; Rattle: a named impl, `impl Trait for T as Name { .. }`

(impl_item
    name: (identifier) @name) @definition.implementation

; references

(call_expression
    function: (identifier) @name) @reference.call

(call_expression
    function: (field_expression
        field: (field_identifier) @name)) @reference.call

(macro_invocation
    macro: (identifier) @name) @reference.call

; implementations

(impl_item
    trait: (type_identifier) @name) @reference.implementation

(impl_item
    type: (type_identifier) @name
    !trait) @reference.implementation
