// opens every story with no studio: the unit tests run, the visual ones are drawn. what it leaves in build/stories is a
// picture of each
import { spawnSync } from "node:child_process";
import { appendFileSync, readdirSync, readFileSync, rmSync } from "node:fs";
import { availableParallelism } from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const REPO = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const ROOT = "dev/shared";
const TEST_ROOT = `${ROOT}/Test/`;
const OUT = path.join(REPO, "build", "stories");
// comes with studio, like the scroll bar's textures. a runner has no studio, so it can't have these
const STUDIO_FILE = "rbxasset://";
// each one holds a renderer of its own
const JOBS = Math.min(8, Math.max(1, Math.floor(availableParallelism() / 2)));

function findStories() {
	return readdirSync(path.join(REPO, ROOT), { recursive: true })
		.map((file) => `${ROOT}/${file.replaceAll("\\", "/")}`)
		.filter((file) => file.endsWith(".story.luau"))
		.sort();
}

function sweep() {
	// a report from before would pass for this one if the sweep never got to write its own
	rmSync(OUT, { recursive: true, force: true });
	const args = ["sweep", "--rojo", "dev.project.json", "--filter", `${ROOT}/`, "--out", OUT];
	args.push("--viewport", "900x700", "--scale", "1", "--jobs", String(JOBS));
	const { error, stderr } = spawnSync("r-interface", args, { cwd: REPO, encoding: "utf8", maxBuffer: 2 ** 28 });
	if (error) throw error;
	try {
		return JSON.parse(readFileSync(path.join(OUT, "report.json"), "utf8")).records;
	} catch {
		throw new Error(`the sweep left no report:\n${stderr}`);
	}
}

// what the sweep's own verdict leaves out: it takes a viewport frame that wasn't drawn for a clean one
function findProblems(story, record) {
	if (!record) return { problems: ["it was never opened"], passed: 0 };
	const missingImages = record.missingImages.filter((image) => !String(image?.message ?? image).startsWith(STUDIO_FILE));
	const problems = [...record.errors, ...record.renderErrors, ...missingImages, ...record.missingFonts];
	if (record.failure) problems.unshift(record.failure);

	let passed = 0;
	if (record.out && story.startsWith(TEST_ROOT)) {
		const { output } = JSON.parse(readFileSync(path.join(OUT, record.out, "summary.json"), "utf8"));
		// Test.luau prints it once all of them have run
		const counts = output.lines.map((line) => /\[test\] (\d+) passed, (\d+) failed$/.exec(line)).find(Boolean);
		passed = Number(counts?.[1] ?? 0);
		if (!counts) problems.push("it didn't get to the end of its tests");
		else if (passed === 0 && counts[2] === "0") problems.push("it has no tests");
	}
	if (!record.clean && problems.length === 0) problems.push(`r-interface has it as "${record.status}"`);
	return { problems: problems.map((problem) => String(problem?.message ?? problem)), passed };
}

const stories = findStories();
if (stories.length === 0) throw new Error(`there are no stories in ${ROOT}`);
const records = new Map(sweep().map((record) => [record.story, record]));

const summary = ["| story | result |", "| --- | --- |"];
let passedCount = 0;
let failedCount = 0;
for (const story of stories) {
	const { problems, passed } = findProblems(story, records.get(story));
	const name = story.slice(ROOT.length + 1);
	const result = passed > 0 ? `${passed} passed` : "drawn";
	passedCount += passed;
	if (problems.length === 0) {
		console.log(`ok    ${name} (${result})`);
		summary.push(`| ${name} | ${result} |`);
	} else {
		failedCount += 1;
		console.log(`FAIL  ${name}`);
		for (const problem of problems) console.log(`      ${problem.replaceAll("\n", "\n      ")}`);
		const cell = problems.join("\n").replaceAll("|", "\\|").replaceAll("<", "&lt;").replaceAll("\n", "<br>");
		summary.push(`| ${name} | **failed** ${cell} |`);
	}
}

const total = `${passedCount} tests passed, ${stories.length - failedCount} of ${stories.length} stories are fine`;
console.log(`\n${total}\npictures: ${path.join(OUT, "stories")}`);
if (process.env.GITHUB_STEP_SUMMARY) {
	appendFileSync(process.env.GITHUB_STEP_SUMMARY, `## stories\n\n${total}\n\n${summary.join("\n")}\n`);
}
process.exitCode = failedCount > 0 ? 1 : 0;
