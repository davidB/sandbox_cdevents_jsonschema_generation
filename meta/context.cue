// meta/context.cue
package cdevents

// #ContextSchema builds a JSON Schema object for the CDEvents context,
// locking the event `type` field to a specific string via `const`.
#ContextSchema: {
	_type: string
	out: {
		type:                 "object"
		required:             ["specversion", "id", "source", "type", "timestamp"]
		additionalProperties: false
		properties: {
			specversion: {
				type:        "string"
				description: "Spec version, semver format"
			}
			id: {
				type:        "string"
				minLength:   1
				description: "Unique event identifier"
			}
			source: {
				type:        "string"
				format:      "uri"
				minLength:   1
				description: "URI identifying the event producer"
			}
			type: {
				const:       _type
				description: "Fully qualified CDEvents type"
			}
			timestamp: {
				type:        "string"
				format:      "date-time"
				description: "RFC3339 event creation timestamp"
			}
		}
	}
}
