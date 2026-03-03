import { readdir } from "node:fs/promises";
import { join } from "node:path";

const VERSION = "0.5.0";
const SUBJECTS_DIR = join(import.meta.dir, "meta", "subjects");
const SCHEMAS_DIR = join(import.meta.dir, "schemas");

interface SubjectDef {
  version: string;
  contentVariants: Record<string, unknown>;
  predicates: Record<string, string>;
}

const contextTemplate = await Bun.file(
  join(import.meta.dir, "meta", "context.schema.json"),
).json();

function makeContext(eventType: string) {
  return {
    ...contextTemplate,
    properties: {
      ...contextTemplate.properties,
      type: {
        const: eventType,
        description: contextTemplate.properties.type.description,
      },
    },
  };
}

function makeSubject(subjectDef: SubjectDef, variantName: string) {
  return {
    type: "object",
    required: ["id", "type"],
    additionalProperties: false,
    properties: {
      id: {
        type: "string",
        minLength: 1,
        description: "Unique identifier of the subject",
      },
      source: {
        type: "string",
        description: "Source of the subject, if different from event source",
      },
      content: subjectDef.contentVariants[variantName],
    },
  };
}

async function makeJsonSchemas() {
  const subjectFiles = (await readdir(SUBJECTS_DIR)).filter((f) =>
    f.endsWith(".schema.json"),
  );

  for (const file of subjectFiles) {
    const subjectName = file.replace(".schema.json", "");
    const subjectDef: SubjectDef = await Bun.file(
      join(SUBJECTS_DIR, file),
    ).json();

    for (const [predicate, variantName] of Object.entries(
      subjectDef.predicates,
    )) {
      const eventType = `dev.cdevents.${subjectName}.${predicate}.${subjectDef.version}`;
      const event = {
        $schema: "https://json-schema.org/draft/2020-12/schema",
        $id: `https://cdevents.dev/${VERSION}/schema/${subjectName}-${predicate}-event`,
        description: `CDEvent for ${subjectName} ${predicate}`,
        type: "object",
        required: ["context", "subject"],
        additionalProperties: false,
        properties: {
          context: makeContext(eventType),
          subject: makeSubject(subjectDef, variantName),
        },
      };

      const outputPath = join(
        SCHEMAS_DIR,
        `${subjectName}-${predicate}-event.json`,
      );
      await Bun.write(outputPath, JSON.stringify(event, null, 2));
      console.log(`Generated: ${subjectName}-${predicate}-event.json`);
    }
  }
}

//main
await makeJsonSchemas();
