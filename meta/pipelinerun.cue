// meta/pipelinerun.cue
package cdevents

_pipelineRunContentBase: {
	type: "object"
	properties: {
		pipelineName: {
			type:        "string"
			description: "Human-readable name of the pipeline"
		}
		url: {
			type:        "string"
			description: "URL to the pipeline run details"
		}
	}
}

_pipelineRunFinishedContent: {
	type:     "object"
	required: ["outcome"]
	properties: {
		pipelineName: {
			type:        "string"
			description: "Human-readable name of the pipeline"
		}
		url: {
			type:        "string"
			description: "URL to the pipeline run details"
		}
		outcome: {
			type:        "string"
			enum:        ["success", "failure", "error"]
			description: "Final outcome of the pipeline run"
		}
		errors: {
			type:        "string"
			description: "Human-readable error description if outcome is not success"
		}
	}
}

// #PipelineRunSubjectSchema builds a JSON Schema for a pipelineRun subject
// with a specific content schema supplied via _content.
#PipelineRunSubjectSchema: {
	_content: _
	out: {
		type:                 "object"
		required:             ["id", "type"]
		additionalProperties: false
		properties: {
			id: {
				type:        "string"
				minLength:   1
				description: "Unique identifier of the subject"
			}
			source: {
				type:        "string"
				description: "Source of the subject, if different from event source"
			}
			type: {const: "pipelineRun"}
			content: _content
		}
	}
}

#PipelineRunSubjects: {
	queued:   (#PipelineRunSubjectSchema & {_content: _pipelineRunContentBase}).out
	started:  (#PipelineRunSubjectSchema & {_content: _pipelineRunContentBase}).out
	finished: (#PipelineRunSubjectSchema & {_content: _pipelineRunFinishedContent}).out
}
