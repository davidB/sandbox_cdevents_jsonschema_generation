// meta/repository.cue
package cdevents

_repositoryContent: {
	type: "object"
	properties: {
		name: {
			type:        "string"
			description: "Repository name"
		}
		owner: {
			type:        "string"
			description: "Repository owner or organization"
		}
		url: {
			type:        "string"
			description: "Clone URL"
		}
		viewUrl: {
			type:        "string"
			description: "Web view URL"
		}
	}
}

// #RepositorySubjectSchema builds a JSON Schema for a repository subject.
#RepositorySubjectSchema: {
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
			type: {const: "repository"}
			content: _content
		}
	}
}

#RepositorySubjects: {
	created:  (#RepositorySubjectSchema & {_content: _repositoryContent}).out
	modified: (#RepositorySubjectSchema & {_content: _repositoryContent}).out
	deleted:  (#RepositorySubjectSchema & {_content: _repositoryContent}).out
}
