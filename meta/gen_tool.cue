// meta/gen_tool.cue
package cdevents

import (
	"encoding/json"
	"tool/file"
)

// Maps output filenames (derived from $id) to their schemas.
// Run with: cue cmd gen ./meta/
_schemas: {
	"pipelinerun-queued-event":   PipelineRunQueued
	"pipelinerun-started-event":  PipelineRunStarted
	"pipelinerun-finished-event": PipelineRunFinished
	"repository-created-event":   RepositoryCreated
	"repository-modified-event":  RepositoryModified
	"repository-deleted-event":   RepositoryDeleted
}

command: gen: {
	for name, schema in _schemas {
		"write_\(name)": file.Create & {
			filename: "schemas/\(name).json"
			contents: json.Indent(json.Marshal(schema), "", "  ")
		}
	}
}
