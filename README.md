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
- Generate multiple json-schemas files (one per subject+predicate )

## Try 1: Cuelang (CDEvents data model)

Use `cue` to define the CDEvents datamodel like:

```cue
package cdevents

import (
    "strings"
    "time"
)

// Common reusable constraints — define ONCE
#NonEmptyString: string & strings.MinRunes(1)
#Uri:            string & strings.MinRunes(1) @jsonschema(format="uri")
#UriReference:   string & strings.MinRunes(1) @jsonschema(format="uri-reference")
#DateTime:       time.Time   // RFC3339, format=date-time
#SemVer:         string & =~"^(0|[1-9]\\d*)\\.(0|[1-9]\\d*)\\.(0|[1-9]\\d*)$"

// CDEvents type pattern
#EventTypeString: string & =~"^dev\\.cdevents\\.[a-z]+\\.[a-z]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$"

// Context uses them all
#Context: {
    // Spec version, semver format
    version!:   #SemVer
    // Unique event identifier
    id!:        #NonEmptyString
    // URI identifying the event producer
    source!:    #Uri
    // Fully qualified CDEvents type
    type!:      #EventTypeString
    // Event creation timestamp
    timestamp!: #DateTime
}

// Base for all subjects
#SubjectBase: {
    // Unique identifier of the subject
    id!: string
    // Source of the subject, if different from event source
    source?: string
    type!: string
    content!: {...}
}

// A CI/CD pipeline run execution
#PipelineRunSubject: #SubjectBase & {
    type!: "pipelineRun"
}

// Content fields shared across all pipelineRun predicates
#PipelineRunContentBase: {
    // Human-readable name of the pipeline
    pipelineName?: string
    // URL to the pipeline run details
    url?: string
}

// Content specific to pipelineRun/finished
#PipelineRunFinishedContent: #PipelineRunContentBase & {
    // Final outcome of the pipeline run
    outcome!: "success" | "failure" | "error"
    // Human-readable error description if outcome is not success
    errors?: string
}

// All valid predicates for pipelineRun, with their content types
#PipelineRunPredicates: {
    queued:   #PipelineRunSubject & { content!: #PipelineRunContentBase }
    started:  #PipelineRunSubject & { content!: #PipelineRunContentBase }
    finished: #PipelineRunSubject & { content!: #PipelineRunFinishedContent }
}
```

```cue
// meta/generator.cue
package cdevents

_version: "0.4.0"

// Generates a complete event schema for a given subject+predicate combination
#MakeEvent: {
    _subjectName: string
    _predicate:   string
    _subject:     #SubjectBase

    // The generated JSON Schema structure
    schema: {
        "$schema": "https://json-schema.org/draft/2020-12/schema"
        "$id":     "https://cdevents.dev/\(_version)/schema/\(_subjectName)-\(_predicate)-event"
        description: "CDEvent for \(_subjectName) \(_predicate)"
        type: "object"
        required: ["context", "subject"]
        additionalProperties: false
        properties: {
            context: #Context & {
                properties: type: const: "dev.cdevents.\(_subjectName).\(_predicate).\(_version)"
            }
            subject: _subject
        }
    }
}

// Wire all pipelineRun events
PipelineRunQueued:   (#MakeEvent & { _subjectName: "pipelinerun", _predicate: "queued",   _subject: #PipelineRunPredicates.queued   }).schema
PipelineRunStarted:  (#MakeEvent & { _subjectName: "pipelinerun", _predicate: "started",  _subject: #PipelineRunPredicates.started  }).schema
PipelineRunFinished: (#MakeEvent & { _subjectName: "pipelinerun", _predicate: "finished", _subject: #PipelineRunPredicates.finished }).schema
```

The issues are:

- split of the cue files into several files
- generation of multiple output json
- `cuelang` learning curve (open structs, closed structs, merge)
- hard to translate cue concept/type into json-schema, depends of the json-schema exported from cuelang's toolset

## Try 2: Cuelang as template (CDEvents json-schema datamodel)

Uses CUE only as a template engine to generate CDEvents JSON schemas. CUE's type system, constraint validation, and unification semantics are not actually leveraged — the code does string interpolation and object merging that any scriptinglanguage handles trivially.

The cost: CUE requires a dedicated binary, a non-standard module system, and unfamiliar syntax. Contributors must learn `#Template & {_field: value}` unification, `cue cmd` tool subsystem, and `cue.mod/` layout — all to understand what amounts to "merge two JSON objects and write to a file."

## Try 3: TS/JS + JSON fragments

- JSON fragments are portable, editor-validated, and readable without the generator
- TypeScript is "familiar"; object spread mirrors CUE unification at the level this project needs
- (optional) Single-file Bun script: no node_modules, no build step, bun run generate.ts is the full invocation
- Future goals (sample generation, markdown docs) are trivial to add with the same JSON fragments
