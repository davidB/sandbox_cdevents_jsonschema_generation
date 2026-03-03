import { readdir } from "node:fs/promises";
import { join, resolve } from "node:path";
import { YAML } from "bun";
import { parseArgs } from "util";

const { values } = parseArgs({
  args: Bun.argv,
  options: {
    meta: {
      type: "string",
    },
    output: {
      type: "string",
    },
  },
  strict: true,
  allowPositionals: true,
});
if (!values.meta || !values.output) {
  console.error(
    "Usage: bun run generate.ts --meta <meta-dir> --output <output-dir>",
  );
  process.exit(1);
}

const META_DIR = resolve(values.meta);
const SUBJECTS_DIR = join(META_DIR, "subjects");
const SCHEMAS_DIR = resolve(values.output);
const SPECVERSION = "0.5.1";

interface SubjectDef {
  version: string;
  contentVariants: Record<string, unknown>;
  predicates: Record<string, string>;
}

// biome-ignore lint/suspicious/noExplicitAny: any kind of json struct use as template (and too lay to define a type)
const contextTemplate: any = YAML.parse(
  await Bun.file(join(META_DIR, "context.schema.yaml")).text(),
);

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
    f.endsWith(".schema.yaml"),
  );

  for (const file of subjectFiles) {
    const subjectName = file.replace(".schema.yaml", "");
    const subjectDef = YAML.parse(
      await Bun.file(join(SUBJECTS_DIR, file)).text(),
    ) as SubjectDef;

    for (const [predicate, variantName] of Object.entries(
      subjectDef.predicates,
    )) {
      const eventType = `dev.cdevents.${subjectName}.${predicate}.${subjectDef.version}`;
      const event = {
        $schema: "https://json-schema.org/draft/2020-12/schema",
        $id: `https://cdevents.dev/${SPECVERSION}/schema/${subjectName}-${predicate}-event`,
        description: `CDEvent for ${subjectName} ${predicate}`,
        type: "object",
        required: ["context", "subject"],
        additionalProperties: false,
        properties: {
          context: makeContext(eventType),
          subject: makeSubject(subjectDef, variantName),
        },
      };

      const outputPath = join(SCHEMAS_DIR, `${subjectName}_${predicate}.json`);
      await Bun.write(outputPath, JSON.stringify(event, null, 2));
      console.log(`Generated: ${outputPath}`);
    }
  }
}

//main
await makeJsonSchemas();
