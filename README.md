# sandbox for CDEvents json-schema (and doc) generation from a "meta" schema description

Experiement to generate the json schema and documentation of every CDEvents json schema from a "meta" schema.

## Goals

Today [CDEvents Specification](https://github.com/cdevents.dev/spec) define lot of schemas (json-schema), one per tuple `subject` + `predicate`. All thoses schemas share same structure, definitions that at are duplicated and not enforced (manual maintenance).

The purpose of this project is to explore a solution to:

- keep duplicate parts synchronized (every context,...), by generating them
- define rules to create a CDEvents
- simplify updates (change the meta schema then regenerate)

Priorities:

- Generating the json-schema is a MUST,
- Generating samples is a NICE TO HAVE,
- Generating markdown documentation is a NICE TO HAVE,

Validation:

- Compare extisting json-schema with generated
- Validate generated json-schema against conformance's samples
- Start with 2+ subjects, with predicates (predicate's name can conflict between subject)

## Medium

try with `cuelang`, then maybe fallback to `pkl` or ???
