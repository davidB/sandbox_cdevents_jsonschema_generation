// meta/generator.cue
package cdevents

_version: "0.5.0"

// #MakeEvent builds a complete JSON Schema for a CDEvent
// given a subject name, predicate, and subject schema.
#MakeEvent: {
	_subjectName: string
	_predicate:   string
	_subject:     _
	_eventType:   "dev.cdevents.\(_subjectName).\(_predicate).\(_version)"

	schema: {
		"$schema":             "https://json-schema.org/draft/2020-12/schema"
		"$id":                 "https://cdevents.dev/\(_version)/schema/\(_subjectName)-\(_predicate)-event"
		description:           "CDEvent for \(_subjectName) \(_predicate)"
		type:                  "object"
		required:              ["context", "subject"]
		additionalProperties:  false
		properties: {
			context: (#ContextSchema & {_type: _eventType}).out
			subject: _subject
		}
	}
}

// Wire all pipelineRun events
PipelineRunQueued:   (#MakeEvent & {_subjectName: "pipelinerun", _predicate: "queued",   _subject: #PipelineRunSubjects.queued}).schema
PipelineRunStarted:  (#MakeEvent & {_subjectName: "pipelinerun", _predicate: "started",  _subject: #PipelineRunSubjects.started}).schema
PipelineRunFinished: (#MakeEvent & {_subjectName: "pipelinerun", _predicate: "finished", _subject: #PipelineRunSubjects.finished}).schema

// Wire all repository events
RepositoryCreated:  (#MakeEvent & {_subjectName: "repository", _predicate: "created",  _subject: #RepositorySubjects.created}).schema
RepositoryModified: (#MakeEvent & {_subjectName: "repository", _predicate: "modified", _subject: #RepositorySubjects.modified}).schema
RepositoryDeleted:  (#MakeEvent & {_subjectName: "repository", _predicate: "deleted",  _subject: #RepositorySubjects.deleted}).schema
