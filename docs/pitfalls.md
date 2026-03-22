# Pitfalls

What makes a game config go wrong, as symptom, cause and what to do.

## A registry edit does not reach the prefix

Editing a value in a `.conf` after the first launch does not update the prefix:
`set_prefix_registry_value` is set-once, querying the value first and skipping the write if the
value exists, and `set_prefix_registry_values` inherits this per entry. Delete the registry
value or recreate the prefix.
